local function bind_exec(keys, command, opts)
	hl.bind(keys, hl.dsp.exec_cmd(command), opts)
end

local function bind_helium_app(keys, class_pattern, command, startup_seconds)
	local pending_until
	hl.bind(keys, function()
		-- Chromium and Helium use identical web app classes.
		for _, window in ipairs(hl.get_windows({ mapped = true })) do
			if window.class:match(class_pattern) then
				local process = io.open("/proc/" .. window.pid .. "/comm")
				if process then
					local name = process:read("*l")
					process:close()
					if name == "helium" then
						pending_until = nil
						hl.dispatch(hl.dsp.focus({ window = "address:" .. window.address }))
						return
					end
				end
			end
		end
		-- Ignore repeat presses until the app maps a window or startup times out.
		if startup_seconds then
			local now = os.time()
			if pending_until and now < pending_until then
				return
			end
			pending_until = now + startup_seconds
		end
		hl.exec_cmd(command)
	end)
end

return function(apps)
	local main_mod = apps.main_mod

	-- system binds
	hl.bind(main_mod .. " + SHIFT + W", hl.dsp.window.close())
	hl.bind(main_mod .. " + SHIFT + L", hl.dsp.exit())
	hl.bind(main_mod .. " + Tab", hl.dsp.window.cycle_next())
	hl.bind(main_mod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ prev = true }))
	hl.bind(main_mod .. "+ CONTROL + Q", apps.lock)
	hl.bind("XF86PowerOff", apps.lock)
	if apps.is_thopter then
		local lid_switch = "Apple SMC power/lid events"
		hl.bind("switch:on:" .. lid_switch, apps.lock, { locked = true })
		hl.bind("switch:off:" .. lid_switch, apps.lock, { locked = true })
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

	local volume_up = [[
        sink=@DEFAULT_AUDIO_SINK@
        if wpctl get-volume "$sink" | grep -q MUTED; then
            wpctl set-volume "$sink" 5% && wpctl set-mute "$sink" 0
        else
            wpctl set-volume -l 1.0 "$sink" 5%+
        fi
    ]]
	bind_exec("XF86AudioRaiseVolume", volume_up, { locked = true, repeating = true })
	bind_exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
	bind_exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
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
	bind_exec(main_mod .. " + SHIFT + B", apps.work_browser)
	bind_exec(main_mod .. " + space", apps.launcher)
	bind_exec(main_mod .. " + F", apps.file_manager)
	bind_exec(main_mod .. " + R", apps.ardour)
	if apps.is_arm64 then
		bind_helium_app(main_mod .. " + S", "^chrome%-open%.spotify%.com__", apps.music, 10)
	else
		bind_exec(main_mod .. " + S", apps.music)
	end
	bind_helium_app(main_mod .. " + W", "^chrome%-web%.whatsapp%.com__%-Default$", apps.whatsapp)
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
