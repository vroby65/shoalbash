#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

case ${1:-en} in
    en) success='ShoalBash installation complete.' ;;
    it) success='Installazione di ShoalBash completata.' ;;
    *) exit 2 ;;
esac

test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

mkdir -p "$test_dir/bin" "$test_dir/home/.local/share/blesh" "$test_dir/home/.nvm"
printf 'exit 0\n' > "$test_dir/bin/sudo"
printf 'exit 1\n' > "$test_dir/bin/apt-cache"
chmod +x "$test_dir/bin/sudo" "$test_dir/bin/apt-cache"
printf ':\n' > "$test_dir/home/.local/share/blesh/ble.sh"
printf 'nvm() { :; }\n' > "$test_dir/home/.nvm/nvm.sh"
printf 'from_sourced_file=yes\n' > "$test_dir/home/source-test.bash"

export HOME="$test_dir/home"
export PATH="$test_dir/bin:/usr/bin:/bin"

./install.sh > "$test_dir/install.log"
grep -Fq "$success" "$test_dir/install.log"
for config in .bashrc .blerc .inputrc; do
    test "$(grep -Fc '# >>> shoalbash >>>' "$HOME/$config")" -eq 1
done

./install.sh > "$test_dir/install.log"
for config in .bashrc .blerc .inputrc; do
    test "$(grep -Fc '# >>> shoalbash >>>' "$HOME/$config")" -eq 1
    sed -i 's/shoalbash/bash-fish-portable/g' "$HOME/$config"
    cp "$HOME/$config" "$test_dir/$config"
done

./install.sh > "$test_dir/install.log"
for config in .bashrc .blerc .inputrc; do
    cmp "$test_dir/$config" "$HOME/$config"
done
for source in files/*.bash files/*.blerc files/*.inputrc; do
    cmp "$source" "$HOME/.config/bash/${source##*/}"
done
for source in files/fish-functions/*.fish; do
    cmp "$source" "$HOME/.config/fish/functions/${source##*/}"
done

bash --noprofile -ic '
    if alias . &>/dev/null; then
        exit 1
    fi
    . "$HOME/source-test.bash" &&
        [[ $from_sourced_file == yes && $PROMPT_COMMAND == __boxfish_prompt ]] &&
        shopt -q autocd globstar histappend &&
        declare -F t git-ac update-zig >/dev/null
'
