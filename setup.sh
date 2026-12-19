#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if (( $# )); then
    echo "Usage: ./setup.sh" >&2
    exit 2
fi

install_packages() {
    local package
    local -a repo=() aur=()
    # The same package can be in a custom repository on one host and the AUR on another.
    while read -r package; do
        [[ -n $package && $package != \#* ]] || continue
        if pacman -T "$package" >/dev/null; then
            continue
        elif pacman -Si "$package" >/dev/null 2>&1; then
            repo+=("$package")
        else
            aur+=("$package")
        fi
    done < <(cat packages.txt paru-packages.txt)
    if (( ${#repo[@]} )); then
        sudo pacman -S --needed "${repo[@]}"
    fi
    if ! rustup show active-toolchain >/dev/null 2>&1; then
        rustup default stable
    fi
    if ! rustup component list --installed | grep '^rust-analyzer-' >/dev/null; then
        rustup component add rust-analyzer
    fi
    if (( ${#aur[@]} )); then
        if ! command -v paru >/dev/null; then
            (
                build=$(mktemp -d)
                trap 'rm -rf "$build"' EXIT
                git clone https://aur.archlinux.org/paru.git "$build/paru"
                cd "$build/paru"
                makepkg -si
            )
        fi
        paru -S --needed "${aur[@]}"
    fi
}

setup_profile() (
    name=$1
    source_dir=$2
    theme="$data/dots-themes/$name"
    prefs="$data/$name/Preferences"
    target=$data
    if [[ -f $prefs ]] && jq -e --arg path "$theme" '.extensions.theme.pack == $path' "$prefs" >/dev/null; then
        if [[ -s "$theme/Cached Theme.pak" ]] && cmp -s "$source_dir/manifest.json" "$theme/manifest.json" &&
            cmp -s "$source_dir/toolbar.png" "$theme/toolbar.png"; then
            exit 0
        fi
        # Recompile an installed theme without opening the live profile.
        target=$(mktemp -d)
        trap 'rm -rf "$target"' EXIT
    elif [[ -L "$data/SingletonLock" ]]; then
        echo "Quit Helium and rerun ./setup.sh to initialize $name." >&2
        exit 1
    fi

    mkdir -p "$target/$name" "$theme"
    if [[ ! -e "$target/$name/Preferences" ]]; then
        jq -n --arg name "$name" '{profile:{name:$name,is_using_default_name:false},helium:{browser:{layout:2}},vertical_tabs:{collapsed_state:true}}' > "$target/$name/Preferences"
    fi
    install -m 644 "$source_dir"/{manifest.json,toolbar.png} "$theme/"
    timeout --kill-after=3s 15s helium-browser --headless --no-first-run \
        --user-data-dir="$target" --profile-directory="$name" \
        --load-extension="$theme" --dump-dom about:blank >/dev/null
    if [[ ! -s "$theme/Cached Theme.pak" ]] ||
       ! jq -e --arg path "$theme" '.extensions.theme.pack == $path' "$target/$name/Preferences" >/dev/null; then
        echo "Helium did not apply the $name theme. Check helium://policy for BrowserThemeColor." >&2
        exit 1
    fi
)

install_packages
mkdir -p "$HOME/.config"
stow --dir "$PWD" --target "$HOME/.config" .
data="$HOME/.config/net.imput.helium"
setup_profile Work helium-theme-work
setup_profile Personal helium-theme
