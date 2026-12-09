# Equivalenti Bash delle personalizzazioni attive in Fish.

unset -f n handle_control_c __roby_git_prompt __roby_set_prompt 2>/dev/null

if command -v micro >/dev/null 2>&1; then
    export EDITOR=micro
else
    export EDITOR=nano
fi
export VISUAL=$EDITOR
export OLLAMA_API_BASE=http://127.0.0.1:11434
export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height 40%}"

__path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1:$PATH" ;;
    esac
}

__path_append() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$PATH:$1" ;;
    esac
}

__path_prepend "$HOME/bin"
__path_prepend "$HOME/.cargo/bin"
__path_prepend "$HOME/.opencode/bin"
__path_prepend "$HOME/.local/bin"
__path_append "$HOME/.radicle/bin"
export PATH
unset -f __path_prepend __path_append

export PYENV_ROOT="$HOME/.pyenv"
if [ -x "$PYENV_ROOT/bin/pyenv" ]; then
    case ":$PATH:" in
        *":$PYENV_ROOT/bin:"*) ;;
        *) export PATH="$PYENV_ROOT/bin:$PATH" ;;
    esac
    eval "$(pyenv init -)"
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

shopt -s autocd checkwinsize globstar histappend
HISTCONTROL=ignoreboth:erasedups
HISTSIZE=10000
HISTFILESIZE=20000

# In Fish Ctrl-C conserva il comportamento standard.
trap - SIGINT

alias df='df -h'
alias free='free -h'
alias du='du -h'
alias showimg='kitty +kitten icat'
alias h='tldr'
alias mistral='ollama run mistral'
alias deepseek='ollama run deepseek-v3.1:671b-cloud'
alias aider='aider --model ollama/deepseek-v3.2:cloud'
alias ollama-build='go build -trimpath -buildmode=pie -ldflags="-w -s" -o ollama .'

__fish_call() {
    local function_name=$1
    shift
    command fish -c "$function_name \$argv" -- "$@"
}

t() { __fish_call t "$@"; }
git-ac() { __fish_call git-ac "$@"; }
update-zig() { __fish_call update-zig "$@"; }

arduino-ide() {
    flatpak run --command=arduino-ide cc.arduino.IDE2 "$@"
}

inkscape() {
    flatpak run --command=inkscape org.inkscape.Inkscape "$@"
}

whatsie() {
    flatpak run --command=whatsie com.ktechpit.whatsie "$@"
}

save_alias() {
    if [ "$#" -ne 2 ]; then
        echo "Uso: save_alias nome 'comando'"
        return 1
    fi

    local name=$1 command_text=$2
    local config_file="$HOME/.config/bash/fish-equivalent.bash"
    local temporary_file alias_line

    if [[ ! $name =~ ^[[:alpha:]_][[:alnum:]_.-]*$ ]]; then
        echo "Nome alias non valido."
        return 1
    fi
    if [ -z "$command_text" ]; then
        echo "Comando alias non valido."
        return 1
    fi

    temporary_file=$(mktemp "${config_file}.XXXXXX") || return
    awk -v prefix="alias $name=" 'index($0, prefix) != 1' "$config_file" > "$temporary_file"
    printf -v alias_line 'alias %s=%q' "$name" "$command_text"
    printf '%s\n' "$alias_line" >> "$temporary_file"
    mv "$temporary_file" "$config_file"
    eval "$alias_line"
    echo "Alias $name salvato e attivato."
}

config.edit() {
    micro "$HOME/.config/bash/fish-equivalent.bash"
    clear
    source "$HOME/.config/bash/fish-equivalent.bash"
}

unalias mc 2>/dev/null
function mc {
    local path_file destination
    path_file=$(mktemp) || return
    command mc -P "$path_file" "$@"
    if [ -s "$path_file" ]; then
        IFS= read -r destination < "$path_file"
        if [ -d "$destination" ]; then
            builtin cd -- "$destination" || return
        fi
    fi
    rm -f -- "$path_file"
}

ipinfo() {
    local target=$1 ip
    if [[ $target =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
        curl "ipinfo.io/$target"
    else
        ip=$(ping -c 1 "$target" | grep -oP '\(\K[0-9.]+(?=\))' | head -n 1)
        curl "ipinfo.io/$ip"
    fi
}

fsel() {
    local editor_command=${EDITOR:-nano}
    local key row selection
    local -a result

    if [ "$#" -gt 0 ]; then
        builtin cd -- "$1" || return
    fi

    while true; do
        mapfile -t result < <(
            {
                printf '\033[1;35m/\033[0m\t/\n'
                printf '\033[1;35m..\033[0m\t..\n'
                while IFS= read -r item; do
                    if [ -d "$item" ]; then
                        printf '\033[1;34m%s/\033[0m\t%s\n' "$item" "$item"
                    else
                        printf '%s\t%s\n' "$item" "$item"
                    fi
                done < <(find . -maxdepth 1 -mindepth 1 -printf '%P\n' | sort)
            } | fzf --ansi --delimiter=$'\t' --with-nth=1 --height 40% --reverse \
                --prompt="$(__boxfish_pwd) > " --expect=enter,right,left
        )

        [ "${#result[@]}" -gt 0 ] || return
        if [ "${#result[@]}" -gt 1 ]; then
            key=${result[0]:-enter}
            row=${result[1]}
        else
            key=enter
            row=${result[0]}
        fi
        selection=${row#*$'\t'}

        if [ "$key" = left ]; then
            builtin cd .. || return
            continue
        fi

        case $selection in
            /) builtin cd / || return ;;
            ..) builtin cd .. || return ;;
            *)
                if [ -d "$selection" ]; then
                    builtin cd -- "$selection" || return
                elif [ "$key" = right ] && [ -x "$selection" ]; then
                    if [[ $selection == */* ]]; then
                        "$selection"
                    else
                        "./$selection"
                    fi
                    return
                else
                    "$editor_command" "$selection"
                    return
                fi
                ;;
        esac
    done
}

f_edit() {
    local config_file="$HOME/.config/bash/fish-equivalent.bash"
    local line
    if [ "$#" -eq 0 ]; then
        micro "$config_file"
        return
    fi
    line=$(rg -n -m 1 "^${1//./\\.}\\(\\)" "$config_file" | cut -d: -f1)
    if [ -n "$line" ]; then
        micro "+$line" "$config_file"
    else
        micro "$config_file"
    fi
}

words() {
    local config_file="$HOME/.config/bash/fish-equivalent.bash"
    awk '
        /^# / { comment=$0; next }
        /^[[:alnum:]_.-]+\(\) *\{/ {
            name=$1
            sub(/\(\)$/, "", name)
            printf "\033[32mfunction\033[0m %-15s\t\t%s\n", name, comment
            comment=""
        }
    ' "$config_file"
    grep '^alias ' "$config_file"
}

__boxfish_pwd() {
    local prefix rest part short_path=''
    local -a parts

    if [ "$PWD" = / ]; then
        printf '/'
        return
    elif [ "$PWD" = "$HOME" ]; then
        printf '~'
        return
    elif [[ $PWD == "$HOME/"* ]]; then
        # shellcheck disable=SC2088 # Tilde visuale del prompt, non espansione.
        prefix='~/'
        rest=${PWD#"$HOME/"}
    else
        prefix='/'
        rest=${PWD#/}
    fi

    IFS=/ read -r -a parts <<< "$rest"
    if [ "${#parts[@]}" -eq 1 ]; then
        printf '%s%s' "$prefix" "$rest"
        return
    fi

    local index
    for ((index = 0; index < ${#parts[@]} - 1; index++)); do
        part=${parts[index]}
        if [[ $part == .* && $part != . && $part != .. ]]; then
            short_path+=".${part:1:1}/"
        else
            short_path+="${part:0:1}/"
        fi
    done
    printf '%s%s%s' "$prefix" "$short_path" "${parts[-1]}"
}

__boxfish_escape_prompt() {
    REPLY=${1//\\/\\\\}
    REPLY=${REPLY//\$/\\$}
    REPLY=${REPLY//\`/\\\`}
}

__boxfish_prompt() {
    local last_status=$?
    local cwd branch dirty

    history -a
    history -n

    cwd=$(__boxfish_pwd)
    __boxfish_escape_prompt "$cwd"
    cwd=$REPLY
    PS1=''

    if [ "$last_status" -ne 0 ]; then
        PS1+='\[\e[1;37;41m\] ! \[\e[0m\]'
    fi
    PS1+="\\[\\e[30;44m\\] $cwd \\[\\e[0m\\]"

    branch=$(command git symbolic-ref HEAD 2>/dev/null | sed 's|^refs/heads/||')
    if [ -n "$branch" ]; then
        __boxfish_escape_prompt "$branch"
        branch=$REPLY
        dirty=$(command git status -s --ignore-submodules=dirty 2>/dev/null)
        if [ -n "$dirty" ]; then
            PS1+="\\[\\e[30;43m\\] $branch \\[\\e[0m\\]"
        else
            PS1+="\\[\\e[30;42m\\] $branch \\[\\e[0m\\]"
        fi
    fi
    PS1+=' '
}

__boxfish_left() {
    builtin cd .. || return
}

__boxfish_right() {
    local before token
    before=${READLINE_LINE:0:READLINE_POINT}
    token=${before##*[[:space:]]}

    if [ -d "$token" ]; then
        builtin cd -- "$token" || return
        READLINE_LINE=''
        READLINE_POINT=0
    elif [ -f "$token" ]; then
        "./$token"
    elif [ "$READLINE_POINT" -lt "${#READLINE_LINE}" ]; then
        ((READLINE_POINT++))
    fi
}

__boxfish_fzf_open() {
    local mode=${1:-open}
    local before query opener
    local -a selected

    before=${READLINE_LINE:0:READLINE_POINT}
    query=${before##*[[:space:]]}
    mapfile -t selected < <(
        find -L . -mindepth 1 \
            \( -path './.*' -o -path '*/.*' -o -fstype sysfs -o -fstype devfs -o -fstype devtmpfs \) -prune \
            -o \( -type f -o -type d -o -type l \) -print 2>/dev/null \
            | sed 's|^\./||' \
            | fzf -m --height 40% --query="$query"
    )
    [ "${#selected[@]}" -gt 0 ] || return

    if [ "$mode" = editor ]; then
        "${EDITOR:-nano}" "${selected[@]}"
    elif command -v xdg-open >/dev/null 2>&1; then
        opener=xdg-open
        "$opener" "${selected[@]}"
    elif command -v open >/dev/null 2>&1; then
        opener=open
        "$opener" "${selected[@]}"
    else
        echo "Nessun comando disponibile per aprire i file."
        return 1
    fi
    READLINE_LINE=''
    READLINE_POINT=0
}

alias z='t -y'
function : { save_alias "$@"; }

PROMPT_COMMAND=__boxfish_prompt
