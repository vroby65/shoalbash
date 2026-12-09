# Caricatore interattivo di ShoalBash.
case $- in
    *i*) ;;
    *) return ;;
esac

if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
fi
if [ -r /usr/share/bash-completion/bash_completion ]; then
    source /usr/share/bash-completion/bash_completion
fi
if [ -z "${BLE_VERSION-}" ] && [ -r "$HOME/.local/share/blesh/ble.sh" ]; then
    source "$HOME/.local/share/blesh/ble.sh" --attach=none --rcfile "$HOME/.blerc"
fi

source "$HOME/.config/bash/fish-equivalent.bash"

command -v bfetch >/dev/null 2>&1 && bfetch

if [ -n "${BLE_VERSION-}" ] && [ -z "${BLE_ATTACHED-}" ]; then
    ble-attach
fi
