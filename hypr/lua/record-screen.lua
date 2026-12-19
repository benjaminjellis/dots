-- Run in a separate shell so region selection never blocks Hyprland.
return [[sh -c '
pkill -INT -u "$(id -u)" -x wf-recorder && exit 0

exec 9>"${XDG_RUNTIME_DIR:?}/dots-screen-record.lock"
flock -n 9 || exit 0

command -v wf-recorder >/dev/null || {
    notify-send "Screen recording" "Install wf-recorder first"
    exit 1
}

geometry=$(slurp) || exit 0
[ -n "$geometry" ] || exit 0
sink=$(pactl get-default-sink) && [ -n "$sink" ] || {
    notify-send "Recording failed" "Could not find the desktop audio output"
    exit 1
}

mkdir -p "$HOME/Videos" || exit 1
output="$HOME/Videos/recording-$(cat /proc/sys/kernel/random/uuid).mp4"

notify-send "Recording started" "Super+Shift+R to stop"
if wf-recorder --geometry "$geometry" --audio="$sink.monitor" --file "$output"; then
    notify-send "Recording saved" "$output"
else
    notify-send "Recording failed" "Check $output"
fi
']]
