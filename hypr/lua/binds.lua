local function bind_exec(keys, command, opts)
	hl.bind(keys, hl.dsp.exec_cmd(command), opts)
end

local function bind_helium_app(keys, class, command)
	hl.bind(keys, function()
		-- Chromium and Helium use identical web app classes.
		for _, window in ipairs(hl.get_windows({ mapped = true })) do
			if window.class == class then
				local process = io.open("/proc/" .. window.pid .. "/comm")
				if process then
					local name = process:read("*l")
					process:close()
					if name == "helium" then
						hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
						return
					end
				end
			end
		end
		hl.exec_cmd(command)
	end)
end

return function(apps)
	local main_mod = apps.main_mod

	-- system binds
	hl.bind(main_mod .. " + SHIFT + W", hl.dsp.window.close())
	hl.bind(main_mod .. " + E", hl.dsp.exit())
	hl.bind(main_mod .. " + Tab", hl.dsp.window.cycle_next())
	hl.bind(main_mod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ prev = true }))
	bind_exec(main_mod .. "+ CONTROL + Q", apps.lock)
	bind_exec(main_mod .. " + CONTROL + L", apps.lock)
	bind_exec("XF86PowerOff", apps.lock)
	if apps.is_thopter then
		local lid_switch = "Apple SMC power/lid events"
		bind_exec("switch:on:" .. lid_switch, "omarchy-system-lid-close", { locked = true })
		bind_exec("switch:off:" .. lid_switch, "omarchy-hyprland-monitor-clamshell", { locked = true })
	end
	hl.bind(main_mod .. " + H", hl.dsp.focus({ direction = "l" }))
	hl.bind(main_mod .. " + J", hl.dsp.focus({ direction = "d" }))
	hl.bind(main_mod .. " + K", hl.dsp.focus({ direction = "u" }))
	hl.bind(main_mod .. " + L", hl.dsp.focus({ direction = "r" }))

	for workspace = 1, 10 do
		local key = workspace % 10

		hl.bind(main_mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
		hl.bind(main_mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
	end

	hl.bind(main_mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
	hl.bind(main_mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

	hl.bind(main_mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
	hl.bind(main_mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

	bind_exec("XF86AudioRaiseVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+", { locked = true, repeating = true })
	bind_exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
	bind_exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true, repeating = true })
	bind_exec("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true, repeating = true })
	local bar_brightness = 'quickshell ipc -p "$HOME/.config/hypr/bar" call barBrightness step '
	bind_exec(
		"XF86MonBrightnessUp",
		apps.is_thopter and (bar_brightness .. "10 || brightnessctl s 10%+") or "brightnessctl s 10%+",
		{ locked = true, repeating = true }
	)
	bind_exec(
		"XF86MonBrightnessDown",
		apps.is_thopter and (bar_brightness .. "-10 || brightnessctl s 10%-") or "brightnessctl s 10%-",
		{ locked = true, repeating = true }
	)

	bind_exec("XF86AudioNext", "playerctl next", { locked = true })
	bind_exec("XF86AudioPause", "playerctl play-pause", { locked = true })
	bind_exec("XF86AudioPlay", "playerctl play-pause", { locked = true })
	bind_exec("XF86AudioPrev", "playerctl previous", { locked = true })

	-- app binds
	bind_exec(main_mod .. " + T", apps.terminal)
	bind_exec(main_mod .. " + O", apps.bluetooth_manager)
	bind_exec(main_mod .. " + B", apps.personal_browser)
	bind_exec(main_mod .. "+ SHIFT + B", apps.work_browser)
	bind_exec(main_mod .. " + space", apps.launcher)
	bind_exec(main_mod .. " + F", apps.file_manager)
	if apps.is_arm64 then
		bind_helium_app(main_mod .. " + S", "chrome-open.spotify.com__-Default", apps.music)
	else
		bind_exec(main_mod .. " + S", apps.music)
	end
	bind_helium_app(main_mod .. " + W", "chrome-web.whatsapp.com__-Default", apps.whatsapp)
	bind_exec(main_mod .. " + N", apps.sunset_warmer)
	bind_exec(main_mod .. " + SHIFT + N", apps.sunset_cooler)
	bind_exec(main_mod .. " + V", apps.vpn_connect)
	bind_exec(main_mod .. " + SHIFT + V", apps.vpn_disconnect)
	bind_exec("CONTROL + Space", apps.ime_toggle)
	bind_exec(main_mod .. "+ CONTROL + Space", apps.ime_toggle)
	bind_exec(main_mod .. " + SHIFT + S", apps.screenshot_region)
	bind_exec(main_mod .. " + SHIFT + R", apps.screen_record)
	if not apps.is_arm64 then
		bind_exec(main_mod .. "+ P", apps.neg_py)
	end
	bind_exec(main_mod .. " + SHIFT + Print", apps.screenshot_output)
end
