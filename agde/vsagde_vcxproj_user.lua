--
-- vs2010_vcxproj_user.lua
-- Generate a Visual Studio 201x C/C++ project .user file
-- Copyright (c) Jason Perkins and the Premake project
--

	local p = premake
	local m = p.vstudio.vc2010

	local p = premake

	p.modules.vsagde = { }

	local agde = p.modules.agde
	local vsagde = p.modules.vsagde
	local vc2010 = p.vstudio.vc2010
	local vstudio = p.vstudio
	local project = p.project
	local config = p.config


--
-- Keep native debugger settings intact outside AGDE configurations.
--

	p.override(vc2010.elements, "debugSettings", function(oldfn, cfg)
		if cfg.system == p.AGDE then
			return {
				agde.androidLldbPostAttachCommands,
			}
		end
		return oldfn(cfg)
	end)

	function agde.androidLldbPostAttachCommands(cfg)
		local opts = cfg.androidlldbpostattachcommands
	
		if #opts > 0 then
			opts = table.concat(opts, " ")
			p.w('<AndroidLldbPostAttachCommands>%s</AndroidLldbPostAttachCommands>', opts)
			p.w('<DebuggerFlavor>GoogleAndroidDebugger</DebuggerFlavor>', opts)
		end
	end
 
