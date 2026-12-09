#!/usr/bin/env bash
set -euo pipefail

BUNDLE_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
FILES_DIR="$BUNDLE_DIR/files"
TARGET_HOME=$HOME
TARGET_BASH_DIR="$TARGET_HOME/.config/bash"
TARGET_FISH_FUNCTIONS_DIR="$TARGET_HOME/.config/fish/functions"
BACKUP_DIR="$TARGET_BASH_DIR/backups/$(date +%Y%m%d-%H%M%S)"
TASK_TEMP_DIR=

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

cleanup() {
    if [ -n "$TASK_TEMP_DIR" ] && [ -d "$TASK_TEMP_DIR" ]; then
        rm -rf -- "$TASK_TEMP_DIR"
    fi
}

check_platform() {
    [ "$EUID" -ne 0 ] || die "run this script as a regular user without sudo."
    [ -r /etc/os-release ] || die "/etc/os-release is unavailable."

    local distro_id distro_like
    distro_id=$(sed -n 's/^ID=//p' /etc/os-release | tr -d '"')
    distro_like=$(sed -n 's/^ID_LIKE=//p' /etc/os-release | tr -d '"')
    case " $distro_id $distro_like " in
        *' debian '*|*' ubuntu '*|*' linuxmint '*) ;;
        *) die "supported distributions are Debian, Ubuntu, and Linux Mint." ;;
    esac

    command -v sudo >/dev/null 2>&1 || die "sudo is missing."
}

install_packages() {
    local -a packages=(
        bash-completion
        ca-certificates
        curl
        fish
        flatpak
        fzf
        gawk
        git
        iputils-ping
        make
        mc
        openssh-client
        perl
        python3
        ripgrep
        torsocks
        wget
        xdg-utils
    )

    printf 'Updating the APT package index...\n'
    sudo apt-get update
    printf 'Installing dependencies...\n'
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}"
    local optional_package
    for optional_package in micro tldr; do
        if apt-cache show "$optional_package" >/dev/null 2>&1; then
            sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "$optional_package"
        else
            printf 'Skipping %s because it is unavailable in the APT repositories.\n' "$optional_package"
        fi
    done
}

install_blesh() {
    if [ -s "$TARGET_HOME/.local/share/blesh/ble.sh" ]; then
        printf 'ble.sh is already installed.\n'
        return
    fi

    TASK_TEMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/shoalbash.XXXXXX")
    git clone --recursive --depth 1 https://github.com/akinomyoga/ble.sh.git "$TASK_TEMP_DIR/ble.sh"
    make -C "$TASK_TEMP_DIR/ble.sh"
    make -C "$TASK_TEMP_DIR/ble.sh" INSDIR="$TARGET_HOME/.local/share/blesh" install
    rm -rf -- "$TASK_TEMP_DIR"
    TASK_TEMP_DIR=
}

install_nvm() {
    local nvm_dir="$TARGET_HOME/.nvm"
    local latest_tag

    if [ ! -s "$nvm_dir/nvm.sh" ]; then
        [ ! -e "$nvm_dir" ] || die "$nvm_dir exists without a valid NVM installation."
        git clone https://github.com/nvm-sh/nvm.git "$nvm_dir"
        latest_tag=$(git -C "$nvm_dir" describe --abbrev=0 --tags --match 'v[0-9]*' \
            "$(git -C "$nvm_dir" rev-list --tags --max-count=1)")
        git -C "$nvm_dir" checkout "$latest_tag"
    else
        printf 'NVM is already installed.\n'
    fi

    export NVM_DIR="$nvm_dir"
    source "$NVM_DIR/nvm.sh"
    nvm install --lts
    nvm alias default 'lts/*'
}

ensure_backup_dir() {
    [ -d "$BACKUP_DIR" ] || install -d -m 0700 "$BACKUP_DIR"
}

backup_file() {
    local target=$1 backup_name=$2
    [ -e "$target" ] || return 0
    ensure_backup_dir
    cp -a -- "$target" "$BACKUP_DIR/$backup_name"
}

install_file() {
    local source_file=$1 target_file=$2 backup_name=$3
    if [ -f "$target_file" ] && cmp -s "$source_file" "$target_file"; then
        return
    fi
    backup_file "$target_file" "$backup_name"
    install -m 0644 "$source_file" "$target_file"
}

ensure_managed_block() {
    local target_file=$1 block_name=$2 block_line=$3
    local start_marker="# >>> $block_name >>>"
    local end_marker="# <<< $block_name <<<"

    if [ ! -e "$target_file" ]; then
        install -m 0644 /dev/null "$target_file"
    fi
    if grep -Fq -e "$start_marker" -e '# >>> bash-fish-portable >>>' "$target_file"; then
        return
    fi

    backup_file "$target_file" "$(basename "$target_file").before-$block_name"
    printf '\n%s\n%s\n%s\n' "$start_marker" "$block_line" "$end_marker" >> "$target_file"
}

install_configuration() {
    install -d -m 0755 "$TARGET_BASH_DIR" "$TARGET_FISH_FUNCTIONS_DIR"

    install_file "$FILES_DIR/fish-equivalent.bash" \
        "$TARGET_BASH_DIR/fish-equivalent.bash" fish-equivalent.bash
    install_file "$FILES_DIR/fish-equivalent.blerc" \
        "$TARGET_BASH_DIR/fish-equivalent.blerc" fish-equivalent.blerc
    install_file "$FILES_DIR/fish-equivalent.inputrc" \
        "$TARGET_BASH_DIR/fish-equivalent.inputrc" fish-equivalent.inputrc
    install_file "$FILES_DIR/portable-loader.bash" \
        "$TARGET_BASH_DIR/portable-loader.bash" portable-loader.bash

    local fish_function
    for fish_function in t.fish git-ac.fish update-zig.fish; do
        install_file "$FILES_DIR/fish-functions/$fish_function" \
            "$TARGET_FISH_FUNCTIONS_DIR/$fish_function" "$fish_function"
    done

    ensure_managed_block "$TARGET_HOME/.bashrc" shoalbash \
        'source "$HOME/.config/bash/portable-loader.bash"'
    ensure_managed_block "$TARGET_HOME/.blerc" shoalbash \
        'source "$HOME/.config/bash/fish-equivalent.blerc"'
    ensure_managed_block "$TARGET_HOME/.inputrc" shoalbash \
        "\$include $TARGET_BASH_DIR/fish-equivalent.inputrc"
}

report_optional_commands() {
    local -a missing=()
    local command_name
    for command_name in aider bfetch kitty ollama opencode runpy tgpt tldr; do
        command -v "$command_name" >/dev/null 2>&1 || missing+=("$command_name")
    done

    if [ "${#missing[@]}" -gt 0 ]; then
        printf '\nMissing optional commands: %s\n' "${missing[*]}"
        printf 'Install the corresponding applications separately to use their aliases.\n'
    fi
}

main() {
    trap cleanup EXIT
    check_platform
    install_packages
    install_blesh
    install_nvm
    install_configuration
    report_optional_commands

    printf '\nShoalBash installation complete. Start Bash with: exec bash\n'
    if [ -d "$BACKUP_DIR" ]; then
        printf 'Backup of replaced files: %s\n' "$BACKUP_DIR"
    fi
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    main "$@"
fi
