local host = require("lua.utils")
local is_thopter = host.is_thopter()
local is_arm64 = host.is_arm64()

return {
	is_thopter = is_thopter,
	is_arm64 = is_arm64,
	main_mod = "SUPER",
	terminal = "ghostty",
	personal_browser = 'helium-browser --force-device-scale-factor=1.2 --profile-directory="Personal"',
	work_browser = 'helium-browser --force-device-scale-factor=1.2 --profile-directory="Work"',
	launcher = "hyprlauncher",
	file_manager = "io.elementary.files",
	bluetooth_manager = "blueman-manager",
	lock = is_thopter and "omarchy system lock" or "pidof swaylock || swaylock -f",
	music = is_arm64 and "helium-browser --app=https://open.spotify.com/" or "spotify",
	whatsapp = "helium-browser --app=https://web.whatsapp.com/",
	sunset_warmer = "hyprctl hyprsunset temperature -500",
	sunset_cooler = "hyprctl hyprsunset temperature +500",
	vpn_connect = "protonvpn connect --country JP",
	vpn_disconnect = "protonvpn disconnect",
	screenshot_region = 'hyprshot -m region -o "$HOME/Pictures"',
	screen_record = 'lua "$HOME/.config/hypr/record-screen.lua"',
	neg_py = "QT_SCALE_FACTOR=1.5  ~/Applications/NegPy-0.60.0-x86_64.AppImage",
	screenshot_output = 'hyprshot -m output -o "$HOME/Pictures"',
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
