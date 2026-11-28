__ps1_get_git_branch() {
    command -v git >/dev/null 2>&1 || return 0
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

    local git_branch
    git_branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) ||
        git_branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0

    printf "%s" "$git_branch"
}

__ps1_get_user_icon() {
    printf "%s" $'\uE36E' # 
}

# Raspberry PI arch, Pop OS, Ubuntu, Linux Mint, Zorin OS, Deepin, Bazzite/Fedora, Arch, Steam OS, Raspbian and Tux for others.
__ps1_get_os_icon() {
    local os_id=""

    case "$(uname -s)" in
        Darwin)
            printf "%s" $'\uF179' # 
            return 0
            ;;
        Linux)
            if [[ -r /proc/device-tree/model ]] && [[ $(</proc/device-tree/model) == *"Raspberry Pi"* ]]; then
                printf "%s" $'\uF315' # 
                return 0
            fi

            if [[ -r /etc/os-release ]]; then
                os_id="$(. /etc/os-release 2>/dev/null; printf '%s' "${ID:-}")"
                os_id=${os_id,,}
            fi
            ;;
        *)
            printf "%s" $'\uF31A' # 
            return 0
            ;;
    esac

    case "$os_id" in
        pop)
            printf "%s" $'\uF32A' # 
            ;;
        ubuntu)
            printf "%s" $'\uF31B' # 
            ;;
        linuxmint)
            printf "%s" $'\uF30E' # 
            ;;
        zorin)
            printf "%s" $'\uF32F' # 
            ;;
        deepin)
            printf "%s" $'\uF321' # 
            ;;
        debian)
            printf "%s" $'\uF306' # 
            ;;
        bazzite|fedora)
            printf "%s" $'\uF30A' # 
            ;;
        arch)
            printf "%s" $'\uF303' # 
            ;;
        steamos)
            printf "%s" $'\uF1B6' # 
            ;;
        kali)
            printf "%s" $'\uF327' # 
            ;;
        raspbian)
            printf "%s" $'\uF315' # 
            ;;
        *)
            printf "%s" $'\uF31A' # 
            ;;
    esac
}

__ps1_get_dir_icon() {
    printf "%s" $'\uF115' # 
}

__ps1_get_clock_icon() {
    printf "%s" $'\uF017' # 
}

__ps1_get_git_icon() {
    printf "%s" $'\uE725' # 
}

__ps1_get_git_modified_icon() {
    command -v git >/dev/null 2>&1 || return 0
    git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

    if [[ -n $(git status --porcelain --untracked-files=normal 2>/dev/null) ]]; then
        printf "%s" $'\uF044' # 
    fi
}

__ps1_get_success_icon() {
    printf "%s" $'\uF00C' # 
}

__ps1_get_failure_icon() {
    printf "%s" $'\uF00D' # 
}

__ps1_get_prompt_icon() {
    printf "%s" $'\u276F' # ❯
}

__ps1_sty_reset() {
    printf "\\[\e[0m\\]"
}

__ps1_sty_color() {
    local red="$1"
    local green="$2"
    local blue="$3"

    printf "\\[\e[38;2;%s;%s;%sm\\]" "$red" "$green" "$blue"
}

__ps1_get_left_border_up() {
    printf "%s" $'\u256D\u2500' # ╭─
}

__ps1_get_left_border_down() {
    printf "%s" $'\u2570\u2500' # ╰─
}

__ps1_align_three_columns() {
    local left_visible="$1"
    local center_visible="$2"
    local right_visible="$3"
    local left_rendered="$4"
    local center_rendered="$5"
    local right_rendered="$6"
    local terminal_columns="${COLUMNS:-80}"
    local minimum_gap=1
    local left_width
    local center_width
    local right_width
    local center_start
    local right_start

    [[ "$terminal_columns" =~ ^[1-9][0-9]*$ ]] || terminal_columns=120

    # Measure only text without ANSI escape sequences.
    left_width=${#left_visible}
    center_width=${#center_visible}
    right_width=${#right_visible}

    # Terminal columns are zero-indexed for these position calculations.
    center_start=$(( (terminal_columns - center_width) / 2 ))
    right_start=$(( terminal_columns - right_width ))

    # Keep the sections readable when the terminal is too narrow.
    if (( center_start < left_width + minimum_gap )) ||
       (( right_start < center_start + center_width + minimum_gap )); then
        printf '%s %s %s' \
            "$left_rendered" \
            "$center_rendered" \
            "$right_rendered"
        return
    fi

    printf '%s%*s%s%*s%s' \
        "$left_rendered" \
        "$(( center_start - left_width ))" "" \
        "$center_rendered" \
        "$(( right_start - center_start - center_width ))" "" \
        "$right_rendered"
}

__ps1_prompt_command() {
    printf -v current_datetime "%(%d/%m/%Y %H:%M)T" -1
    local current_datetime+="h"

    local git_modified_icon=""
    local current_dir=""
    local left_visible=""
    local center_visible=""
    local right_visible=""
    local left_rendered=""
    local center_rendered=""
    local right_rendered=""
    local top_line=""
    local git_visible=""
    local git_rendered=""
    local last_exec_status=""
    local last_exec_status_color=""

    local last_exec_status_code=$?
    local short_hostname="${HOSTNAME%%.*}" # Match the short host name displayed by \h.
    local _color_green=${THEME_COLOR2_RGB[@]}
    local _color_red=${THEME_COLOR1_RGB[@]}
    local _color_blue=${THEME_COLOR4_RGB[@]}
    local _color_purple=${THEME_ACTIVE_TAB_BACKGROUND_RGB[@]}
    local _color_light_red=${THEME_COLOR9_RGB[@]}
    local _color_gray=${THEME_COLOR8_RGB[@]}
    local _color_yellow=${THEME_COLOR11_RGB[@]}

    local git_branch=$(__ps1_get_git_branch)
    local user_icon=$(__ps1_get_user_icon)
    local os_icon=$(__ps1_get_os_icon)
    local dir_icon=$(__ps1_get_dir_icon)
    local clock_icon=$(__ps1_get_clock_icon)
    local git_icon=$(__ps1_get_git_icon)
    local success_icon=$(__ps1_get_success_icon)
    local failure_icon=$(__ps1_get_failure_icon)
    local prompt_icon=$(__ps1_get_prompt_icon)
    local left_border_up=$(__ps1_get_left_border_up)
    local left_border_down=$(__ps1_get_left_border_down)
    local color_green=$(__ps1_sty_color ${_color_green[@]})
    local color_red=$(__ps1_sty_color ${_color_red[@]})
    local color_blue=$(__ps1_sty_color ${_color_blue[@]})
    local color_purple=$(__ps1_sty_color ${_color_purple[@]})
    local color_light_red=$(__ps1_sty_color ${_color_light_red[@]})
    local color_gray=$(__ps1_sty_color ${_color_gray[@]})
    local color_yellow=$(__ps1_sty_color ${_color_yellow[@]})
    local style_reset=$(__ps1_sty_reset)

    # Convert $PWD to a short path equivalent to \w.
    if [[ "$PWD" == "$HOME" ]]; then
        current_dir="~"
    elif [[ "$PWD" == "$HOME/"* ]]; then
        current_dir="~/${PWD#"$HOME"/}"
    else
        current_dir=$PWD
    fi

    # Build Git sections without and with ANSI escape sequences.
    if [[ -n "$git_branch" ]]; then
        git_modified_icon=$(__ps1_get_git_modified_icon)
        git_visible="${git_icon} ${git_branch}"

        if [[ -n "$git_modified_icon" ]]; then
            git_visible+=" ${git_modified_icon}"
            git_rendered="${color_red}${git_visible}${style_reset}"
        else
            git_rendered="${color_yellow}${git_visible}${style_reset}"
        fi
    fi

    # Handle last command execution status.
    if (( last_exec_status_code == 0 )); then
        # Success.
        last_exec_status=$success_icon
        last_exec_status_color=$color_green
    else
        # Failure.
        last_exec_status="${last_exec_status_code} ${failure_icon}"
        last_exec_status_color=$color_light_red
    fi

    # Left section: border, current directory and Git state.
    left_visible="${left_border_up} ${dir_icon} ${current_dir}"
    left_rendered="${color_gray}${left_border_up}${style_reset} ${color_yellow}${dir_icon} ${current_dir}${style_reset}"

    if [[ -n "$git_visible" ]]; then
        left_visible+=" ${git_visible}"
        left_rendered+=" ${git_rendered}"
    fi

    # Center section: current date and time.
    center_visible="${current_datetime} ${clock_icon}"
    center_rendered="${color_gray}${center_visible}${style_reset}"

    # Right section: exit status, user, host and operating system.
    right_visible="[${last_exec_status}] ${user_icon} ${USER}@${short_hostname} ${os_icon} "
    right_rendered="${last_exec_status_color}[${last_exec_status}]${style_reset} ${color_purple}${user_icon} \u@\h ${os_icon}${style_reset}"

    # Calculate spacing from unstyled sections, then render their styled forms.
    top_line=$(
        __ps1_align_three_columns \
            "$left_visible" \
            "$center_visible" \
            "$right_visible" \
            "$left_rendered" \
            "$center_rendered" \
            "$right_rendered"
    )

    # Update PS1.
    CUSTOM_USER_PS1="${top_line}\n${color_gray}${left_border_down}${style_reset} ${color_blue}${prompt_icon}${style_reset} "
    PS1=$CUSTOM_USER_PS1

    # Maintain the history between terminals.
    builtin history -a
    builtin history -n
}

if [[ -r "$HOME/.config/bash/themes/${THEME_CURRENT:-}.theme.bashrc" ]]; then
    source "$HOME/.config/bash/themes/${THEME_CURRENT:-}.theme.bashrc"
else
    printf 'ps1: missing theme "%s" in %s; applying some fallback.\n' \
        "${THEME_CURRENT:-<vazio>}" "$HOME/.config/bash/themes" >&2

    # Minimal fallback: grants 3 RGB components for __ps1_sty_color().
    THEME_COLOR1_RGB=(231 130 132)
    THEME_COLOR2_RGB=(166 209 137)
    THEME_COLOR4_RGB=(140 170 238)
    THEME_COLOR8_RGB=(98 104 128)
    THEME_COLOR9_RGB=(231 130 132)
    THEME_COLOR11_RGB=(229 200 144)
    THEME_ACTIVE_TAB_BACKGROUND_RGB=(202 158 230)
fi

CUSTOM_USER_PS1="\u@\h - \w"
PROMPT_COMMAND="__ps1_prompt_command"
PS1=$CUSTOM_USER_PS1