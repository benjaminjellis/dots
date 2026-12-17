local host = require("lua.utils")
local is_thopter = host.is_thopter()

return {
	main_mod = "SUPER",
	terminal = "ghostty",
	personal_browser = 'helium-browser --profile-directory="Personal"',
	work_browser = 'helium-browser --profile-directory="Work"',
	launcher = "hyprlauncher",
	file_manager = "io.elementary.files",
	bluetooth_manager = "blueman-manager",
	lock = is_thopter and "omarchy system lock" or "pidof swaylock || swaylock -f",
	music = host.is_arm64() and "chromium --app=https://open.spotify.com/" or "spotify",
	sunset_warmer = "hyprctl hyprsunset temperature -500",
	sunset_cooler = "hyprctl hyprsunset temperature +500",
	vpn_connect = "protonvpn connect --country JP",
	vpn_disconnect = "protonvpn disconnect",
	screenshot_region = "hyprshot -m region",
	screen_record = 'lua "$HOME/.config/hypr/record-screen.lua"',
	neg_py = "QT_SCALE_FACTOR=1.5  ~/Applications/NegPy-0.60.0-x86_64.AppImage",
	screenshot_output = "hyprshot -m output",
	ime_toggle = "sh -c 'fcitx5-remote -t || { fcitx5 -d; sleep 0.2; fcitx5-remote -t; }'",
	autostart = {
		"env DOTS_BAR_BRIGHTNESS=" .. (is_thopter and "1" or "0") .. ' quickshell -n -p "$HOME/.config/hypr/bar"',
		"hyprpaper",
		is_thopter
				and 'mkdir -p "$HOME/.local/state/omarchy/toggles"' .. ' && touch "$HOME/.local/state/omarchy/toggles/bar-off"' .. " && exec omarchy-launch-shell"
			or "hypridle",
		"hyprsunset",
		"fcitx5 -d",
		"systemctl --user start hyprpolkitagent",
		(is_thopter or host.is_host("axlotl")) and "swaync" or nil,
	},
}
