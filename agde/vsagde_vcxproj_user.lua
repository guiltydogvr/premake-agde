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
-- Generate a Visual Studio 201x C++ user file.
--

	m.elements.user = function(cfg)
		return {
			m.debugSettings,
		}
	end

--
-- Output the opening <Project> tag.
--

	function m.userProject()
		local action = p.action.current()
		p.push('<Project ToolsVersion="%s" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">',
				action.vstudio.userToolsVersion or action.vstudio.toolsVersion)
	end



	m.elements.debugSettings = function(cfg)
		return {
			agde.androidLldbPostAttachCommands,
		}
	end

	p.override(vc2010, "debugSettings", function(oldfn, cfg, condition)
		if cfg.system == p.AGDE then
			p.callArray(m.elements.debugSettings, cfg)
		else
			oldfn(cfg, condition)
		end
	end)

	function agde.androidLldbPostAttachCommands(cfg)
		local opts = cfg.androidlldbpostattachcommands
	
		if #opts > 0 then
			opts = table.concat(opts, " ")
			p.w('<AndroidLldbPostAttachCommands>%s</AndroidLldbPostAttachCommands>', opts)
			p.w('<DebuggerFlavor>GoogleAndroidDebugger</DebuggerFlavor>', opts)
		end
	end
 
