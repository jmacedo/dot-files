function cd() {
    local status=0

    (($#)) || set -- "${HOME:-/}"

    if command -v z >/dev/null 2>&1; then
        z "$@"
    else
        builtin cd "$@"
    fi

    status=$?

    if (( $status == 0 )) && [[ -t 1 ]]; then
        printf '\033[H\033[2J\033[H' # Clear

        if command -v ll >/dev/null 2>&1; then
            ll
        else
            command ls
        fi
    fi

    return "$status"
}

function ls() {
    if [[ -t 1 && $- == *i* && -z ${LL_NO_CLEAR:-} ]]; then
        printf '\033[H\033[2J\033[H'
    fi

    local -a opts=(
        -B -l -h --color=auto --time=mtime
        '--time-style=+%d/%m/%Y %H:%M'
        --file-type --group-directories-first --hyperlink=auto
        --quoting-style=shell-escape -p --classify
    )
    local arg flag

    for arg in "$@"; do
        case $arg in
            all|-A) flag=-A ;;
            size|-S) flag=-S ;;
            invert|-r) flag=-r ;;
            *) flag=$arg ;;
        esac

        opts+=("$flag")
    done

    command -p ls "${opts[@]}"
}

function ll() {
    if [[ -t 1 && $- == *i* && -z ${LL_NO_CLEAR:-} ]]; then
        printf '\033[H\033[2J\033[H'
    fi

    local -a opts=(
        --oneline --long --icons=always --color=always --hyperlink=always
        --absolute=off --group-directories-first --git-ignore
        --show-symlinks --smart-group --header --grid --mounts
        --modified --extended --git --git-repos-no-status
        '--time-style=+%d/%m/%Y [%H:%M]'
    )
    local arg flag
    local status=0
    local target_dir=""

    for arg in "$@"; do
        case $arg in
            all|--all) flag=--all ;;
            size|--total-size) flag=--total-size ;;
            invert|--reverse) flag=--reverse ;;
            *)
                if [[ -d "$arg" ]]; then
                    target_dir="$arg"
                else
                    flag=$arg
                fi
                ;;
        esac

        opts+=("$flag")
    done

    if [[ -z "$target_dir" ]]; then
        target_dir="."
    fi

    if [[ -d "$target_dir" ]]; then
        if [[ -e "$target_dir/.ll_dotfiles" ]]; then
            opts+=("--all")
        fi

        opts+=("$target_dir")
    fi

    if command -v eza >/dev/null 2>&1; then
        eza "${opts[@]}" || status=$?
    else
        ls || status=$?
    fi

    return "$status"
}

alias ..="cd .."
alias grep="grep --color=auto"
alias egrep="egrep --color=auto"
alias ai="sbx env run --force"
alias g="lazygit"
