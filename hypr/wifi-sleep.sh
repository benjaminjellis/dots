#!/usr/bin/env bash
# Work around stuck MT7932 scans after suspend on the Neo.
[[ $HOSTNAME == thopter && -n $XDG_RUNTIME_DIR ]] || exit 0
marker="$XDG_RUNTIME_DIR/hypridle-restore-wifi"
export LC_ALL=C

case $1 in
    before)
        # Bound the delay before Hypridle invokes the screen lock.
        [[ $(timeout 0.5s nmcli radio wifi) == enabled ]] || exit 0
        touch "$marker" || exit 1
        timeout 1s nmcli radio wifi off
        ;;
    after)
        [[ -f $marker ]] || exit 0
        for delay in 0 1 2; do
            sleep "$delay"
            if timeout 3s nmcli radio wifi on; then
                rm -f "$marker"
                exit 0
            fi
        done
        exit 1
        ;;
esac
