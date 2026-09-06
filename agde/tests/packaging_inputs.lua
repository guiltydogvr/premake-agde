-- Standalone regression checks: premake5 --file=agde/tests/packaging_inputs.lua check
include "../agde.lua"

newaction {
	trigger = "check",
	description = "Check AGDE additional Gradle input generation",
	execute = function()
		local p = premake
		p.escaper(p.vstudio.vs2010.esc)
		local function render(inputs, system)
			return p.capture(function()
				p.modules.agde.androidPackaging {
					project = { language = "C" },
					architecture = "ARM64",
					system = system or p.AGDE,
					buildcfg = "Debug",
					platform = "Android-arm64-v8a",
					androidenablepackaging = true,
					androidextragradleargs = "",
					androidadditionalgradleinputs = inputs,
				}
			end)
		end
		assert(not render(nil):find("AndroidAdditionalGradleInputs", 1, true))
		assert(not render({}):find("AndroidAdditionalGradleInputs", 1, true))
		local output = render({ "$(RE_SDK_PATH)/engine/libengine.so", "assets/a&b.bin" })
		assert(output:find("<AndroidAdditionalGradleInputs>$(AndroidAdditionalGradleInputs);$(RE_SDK_PATH)/engine/libengine.so;assets/a&amp;b.bin</AndroidAdditionalGradleInputs>", 1, true), output)
		assert(render({ "engine.so" }, "windows") == "")
		print("AGDE packaging input checks passed")
	end,
}
