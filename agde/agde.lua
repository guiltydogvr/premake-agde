
--
-- Create an android namespace to isolate the additions
--
local p = premake

if not p.modules.agde then
	include ( "_preload.lua" )
	
	require ("vstudio")
	p.modules.agde = {}

	if _ACTION < "vs2015" then
		configuration { "AGDE" }
			system "agde"
	--		toolset "gcc"
	end

	-- TODO: configure Android debug environment...

	include("vsagde_vcxproj.lua")
	include("vsagde_vcxproj_user.lua")
	include("vsagde_sln2005.lua")
	include("vsagde_vstudio.lua")
--	include("vsandroid_androidproj.lua")
end

return p.modules.agde
