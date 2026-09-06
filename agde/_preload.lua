--
-- Name:        agde/_preload.lua
-- Purpose:     Define the AGDE API's.
-- Author:      Claire Rogers
-- Copyright:   (c) 2024-2025 Claire Rogers.
-- Copyright:   (c) 2013-2015 Manu Evans and the Premake project
--

	local p = premake
	local api = p.api

--
-- Register the Android extension
--
	p.AGDE = "agde"
	api.addAllowed("system", p.AGDE)
	api.addAllowed("architecture", { "Android-arm64-v8a" })
--	api.addAllowed("vectorextensions", { "NEON" })
--	api.addAllowed("exceptionhandling", {"UnwindTables"})
--	api.addAllowed("flags", { "Thumb" })
--	api.addAllowed("kind", p.PACKAGING)

--	api.addAllowed("toolchainversion", {
--		"4.6", -- NDK GCC versions
--		"4.8",
--		"4.9",
--		"3.4", -- NDK clang versions
--		"3.5",
--		"3.6",
--		"3.8",
--		"5.0", })

--	premake.action._list["vs2015"].valid_kinds = table.join(premake.action._list["vs2015"].valid_kinds, { p.PACKAGING })
--	premake.action._list["vs2017"].valid_kinds = table.join(premake.action._list["vs2017"].valid_kinds, { p.PACKAGING })
--	premake.action._list["vs2019"].valid_kinds = table.join(premake.action._list["vs2019"].valid_kinds, { p.PACKAGING })
--	premake.action._list["vs2022"].valid_kinds = table.join(premake.action._list["vs2022"].valid_kinds, { p.PACKAGING })

	local osoption = p.option.get("os")
	if osoption ~= nil then
		table.insert(osoption.allowed, { "android",  "Android" })
	end

	-- add system tags for android.
	os.systemTags[p.AGDE] = { "agde" }

	api.register {
		name = "androidminsdkversion",
		scope = "config",
		kind = "integer",
	}

	api.register {
		name = "androidndkversion",
		scope = "config",
		kind = "string",
	}

	api.register {
		name = "androidlldbpostattachcommands",
		scope = "config",
		kind = "list:string",
		tokens = true,
	}

	api.register {
		name = "androidextragradleargs",
		scope = "config",
		kind = "string",
		tokens = true,
	}

	api.register {
		name = "androidenablepackaging",
		scope = "config",
		kind = "boolean",
	}

	api.register {
		name = "androidadditionalgradleinputs",
		scope = "config",
		kind = "list:string",
		tokens = true,
	}

	return function(cfg)
		return (cfg.system == p.AGDE)
	end
