-- Generate: premake5 --file=agde/tests/mixed_namespace.lua vs2022
-- Verify:   premake5 --file=agde/tests/mixed_namespace.lua verify
include "../agde.lua"

workspace "AgdeNamespaceChecks"
	configurations { "Debug", "Release" }
	platforms { "x64", "Android-arm64-v8a", "Linux-ARM64" }
	location "out/mixed-namespace"
	language "C"
	kind "SharedLib"

	filter "platforms:x64"
		system "windows"
		architecture "x86_64"
	filter "platforms:Android-arm64-v8a"
		system "agde"
		architecture "Android-arm64-v8a"
		androidenablepackaging "true"
	filter "platforms:Linux-ARM64"
		system "windows"
		architecture "x86_64"
		kind "Makefile"
		buildcommands { "echo Linux build" }
		rebuildcommands { "echo Linux rebuild" }
		cleancommands { "echo Linux clean" }
	filter {}

project "MixedAgde"
project "NativeAgde"
	removeplatforms { "Linux-ARM64" }
project "NativeAndMakefile"
	removeplatforms { "Android-arm64-v8a" }
project "AgdeOnly"
	removeplatforms { "x64", "Linux-ARM64" }
project "CustomNamespace"
	namespace "Custom & Namespace"
project "CustomNativeNamespace"
	removeplatforms { "Linux-ARM64" }
	namespace "Custom.Native"
project "CustomAgdeOnly"
	removeplatforms { "x64", "Linux-ARM64" }
	namespace "Custom.Android"
project "NativeOnly"
	removeplatforms { "Android-arm64-v8a", "Linux-ARM64" }

local outputDir = path.join(_SCRIPT_DIR, "out/mixed-namespace")
newaction {
	trigger = "verify",
	description = "Check AGDE namespace and mixed-project generation",
	execute = function()
		local cases = {
			{ "MixedAgde", "MixedAgde", true },
			{ "NativeAgde", "NativeAgde", false },
			{ "NativeAndMakefile", false, true },
			{ "AgdeOnly", "AgdeOnly", false },
			{ "CustomNamespace", "Custom &amp; Namespace", true },
			{ "CustomNativeNamespace", "Custom.Native", false },
			{ "CustomAgdeOnly", "Custom.Android", false },
			{ "NativeOnly", "NativeOnly", false },
		}
		for _, case in ipairs(cases) do
			local name, namespace, hasMakefile = table.unpack(case)
			local file = assert(io.open(path.join(outputDir, name .. ".vcxproj"), "rb"))
			local output = file:read("*a")
			file:close()
			local _, count = output:gsub("<RootNamespace>", "")
			assert(count == (namespace and 1 or 0), name .. ": namespace count")
			if namespace then
				assert(output:find("<RootNamespace>" .. namespace .. "</RootNamespace>", 1, true), name .. ": namespace value")
			end
			local _, makefiles = output:gsub("<ConfigurationType>Makefile</ConfigurationType>", "")
			assert(makefiles == (hasMakefile and 2 or 0), name .. ": Makefile configurations")
			if hasMakefile then
				assert(output:find("<Keyword>MakeFileProj</Keyword>", 1, true), name .. ": project keyword")
				for _, command in ipairs { "build", "rebuild", "clean" } do
					local _, commands = output:gsub("echo Linux " .. command, "")
					assert(commands == 2, name .. ": Linux " .. command)
				end
			end
		end
		print("AGDE namespace checks passed (8 project layouts)")
	end,
}
