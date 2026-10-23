-- Standalone regression checks: premake5 --file=agde/tests/debug_settings.lua check
include "../agde.lua"

newaction {
	trigger = "check",
	description = "Check native and AGDE debugger user-file generation",
	execute = function()
		local p = premake
		local vc2010 = p.vstudio.vc2010
		p.action.set("vs2022")
		p.escaper(p.vstudio.vs2010.esc)

		workspace "AgdeDebuggerChecks"
			configurations { "Debug", "Release" }
			platforms { "x64", "Android-arm64-v8a" }
			location "out/debug-settings"
			language "C"
			kind "SharedLib"
			filter "platforms:x64"
				system "windows"
				architecture "x86_64"
			filter "platforms:Android-arm64-v8a"
				system "agde"
				architecture "Android-arm64-v8a"
			filter {}

		local cases = {
			{ "Mixed", nil, true },
			{ "NativeOnly", "Android-arm64-v8a", true },
			{ "AgdeOnly", "x64", true },
			{ "EmptyNative", "Android-arm64-v8a", false },
			{ "EmptyAgde", "x64", false },
		}
		for _, case in ipairs(cases) do
			project(case[1])
			if case[2] then
				removeplatforms { case[2] }
			end
			if case[3] then
				filter "platforms:x64"
					debugcommand "$(RE_SDK_PATH)/bin/%{cfg.buildcfg}/launcher.exe"
					debugdir "."
					debugargs { "-game=bin/%{cfg.buildcfg}/" .. case[1] .. ".dll" }
					debugenvs { "AGDE_TEST=1" }
				filter "platforms:Android-arm64-v8a"
					androidlldbpostattachcommands { "process handle --pass true --stop false --notify true SIGILL" }
				filter {}
			end
		end

		p.oven.bake()
		local checked = 0
		for wks in p.global.eachWorkspace() do
			for prj in p.workspace.eachproject(wks) do
				local output = p.capture(function() vc2010.generateUser(prj) end)
				if prj.name:find("Empty", 1, true) then
					assert(output == "", prj.name .. ": no user file expected")
				else
					local groups = {}
					for condition, body in output:gmatch('<PropertyGroup Condition="([^"]+)">(.-)</PropertyGroup>') do
						groups[condition] = body
					end
					for cfg in p.project.eachconfig(prj) do
						local key = "'$(Configuration)|$(Platform)'=='" .. cfg.buildcfg .. "|" .. cfg.platform .. "'"
						local body = assert(groups[key], prj.name .. ": missing " .. key)
						local function expect(tag, value)
							local _, count = body:gsub("<" .. tag .. ">", "")
							assert(count == 1, prj.name .. ": expected one " .. tag)
							assert(body:find("<" .. tag .. ">" .. value .. "</" .. tag .. ">", 1, true), prj.name .. ": " .. tag .. " value")
						end
						if cfg.system == p.AGDE then
							expect("AndroidLldbPostAttachCommands", "process handle --pass true --stop false --notify true SIGILL")
							expect("DebuggerFlavor", "GoogleAndroidDebugger")
							assert(not body:find("LocalDebugger", 1, true), prj.name .. ": desktop settings leaked")
						else
							expect("LocalDebuggerCommand", "$(RE_SDK_PATH)\\bin\\" .. cfg.buildcfg .. "\\launcher.exe")
							expect("LocalDebuggerWorkingDirectory", "..\\..")
							expect("LocalDebuggerCommandArguments", "-game=bin/" .. cfg.buildcfg .. "/" .. prj.name .. ".dll")
							expect("DebuggerFlavor", "WindowsLocalDebugger")
							expect("LocalDebuggerEnvironment", "AGDE_TEST=1")
							assert(not body:find("AndroidLldb", 1, true), prj.name .. ": Android settings leaked")
						end
						checked = checked + 1
					end
				end
			end
		end
		assert(checked == 8, "expected 8 populated configuration groups")
		print("AGDE debugger checks passed (5 project layouts, Debug and Release)")
	end,
}
