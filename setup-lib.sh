#!/usr/bin/env bash

has_kvm() {
    while read -r module _; do
        case "${module:-}" in
            kvm|kvm_intel|kvm_amd)
                return 0
                ;;
        esac
    done < /proc/modules

    return 1
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

backup_path() {
    local destination="${1:-}"

    if [[ -e "$destination" || -L "$destination" ]]; then
        mv -f -- "$destination" "$destination.${START_DATE_TIME:-'old'}.bkp"
    fi

    return 0
}

exclude_temp_path() {
    CLEANUP_PATHS+=("${1:-}")

    return 0
}

install_local_font() {
    local font_name="$1"
    local font_path="${2:-$SCRIPT_DIR/.local/share/fonts}"
    local source="$font_path/$font_name"
    local destination="$HOME/.local/share/fonts/$font_name"

    if [[ ! -d "$source" ]]; then
        printf 'Missing local font: %s\n' "$source" >&2
        return 1
    fi

    backup_path "$destination"
    mkdir -p -- "$(dirname -- "$destination")"
    cp -a -- "$source" "$destination"

    return 0
}

install_web_font() {
    local file_name="$1"
    local source_url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$file_name.zip"
    local destination="$HOME/.local/share/fonts/$file_name"
    local download_path="$(mktemp)"
    exclude_temp_path "$download_path"
    local extraction_dir="$(mktemp -d)"
    exclude_temp_path "$extraction_dir"

    backup_path "$destination"
    mkdir -p -- "$destination"

    curl --fail --location "$source_url" --output "$download_path"
    unzip -q -- "$download_path" -d "$extraction_dir"

    cp -a -- "$extraction_dir/." "$destination"

    return 0
}

install_config() {
    local relative_path="${1:-}"
    local source="${SCRIPT_DIR:-$HOME}/$relative_path"
    local destination="$HOME/$relative_path"

    if [[ ! -e "$source" ]]; then
        printf "Missing source file or directory: '%s'\n" "$source" >&2
        return 1
    fi

    backup_path "$destination"
    mkdir -p -- "$(dirname -- "$destination")"

    if [[ -f "$source" ]]; then
        cp -f -- "$source" "$destination"
        return 0
    fi

    if [[ -d "$source" ]]; then
        cp -a -- "$source"/. "$destination"/
        return 0
    fi

    return 1
}

expand_variables() {
    local input="$1"
    local variable=""
    local value=""

    while [[ "$input" =~ @@([A-Za-z_][A-Za-z0-9_]*)@@ ]]; do
        variable="${BASH_REMATCH[1]}"
        value="${!variable}"

        input="${input//@@${variable}@@/$value}"
    done

    printf '%s' "$input"
}

# Parameters:
# @repo_name: Repository name like "<user>/<repo>".
# @version: Version.
# @bin_name: Name of the main binary of the app and also used to name the ~/Apps/<app_name> folder.
# @strip_components: Number of "root folders" inside compressed file before real root level.
# @asset_pattern: Regex única usada para selecionar o asset de release.
install_bin_from_github() {
    local repository="${1:-}"
    local version="${2:-'latest'}"
    local binary_name="${3:-"${repository#*/}"}"
    local strip_components="${4:-0}"
    local filename_pattern="${5:?"Missing asset pattern for github binary"}"

    local release_api_url="https://api.github.com/repos/${repository}/releases/${version}"
    local install_dir="$CUSTOM_USER_APPS_DIR/$binary_name"
    local binary_download_url=""
    local release_json=""
    local binary_download_url_cache_file="$SCRIPT_DIR/$binary_name.bin-url.cache"
    local binary_path=""

    local temp_file="$(mktemp)"
    exclude_temp_path "$temp_file"

    local extraction_dir="$(mktemp -d)"
    exclude_temp_path "$extraction_dir"

    if [[ -z "$repository" ]]; then
        printf "Invalid empty repository for binary install from github.\n"
        return 1
    fi

    local cached_pattern=""
    if [[ -f "$binary_download_url_cache_file" ]]; then
        cached_pattern="$(head -n 1 "$binary_download_url_cache_file")"

        if [[ "$cached_pattern" == "$filename_pattern" ]]; then
            binary_download_url="$(tail -n +2 "$binary_download_url_cache_file")"
        fi
    fi

    if [[ -z "$binary_download_url" ]]; then
        if ! release_json="$(
            curl --fail --silent --show-error --location \
            #    --header "Accept: application/vnd.github+json" "$release_api_url" |
            #    jq -er --arg pattern "$filename_pattern" \
            #        '[.assets[].browser_download_url | select(test($pattern; "i"))] |
            #        if length == 1 then .[0] else empty end'
                --header "Accept: application/vnd.github+json" "$release_api_url"
        )"; then
            printf "Installation of '%s' failed.\nCould not fetch release metadata: %s.\n" "$binary_name" "$release_api_url" >&2
            return 1
        fi

        if ! binary_download_url="$(
            jq -er --arg pattern "$filename_pattern" \
                '[.assets[].browser_download_url | select(test($pattern; "i"))] |
                if length == 1 then .[0] else empty end' <<< "$release_json"
        )"; then
            printf "Installation of '%s' failed.\nNo single release asset matched pattern '%s'.\nAvailable assets:\n" \
                "$binary_name" "$filename_pattern" >&2
                jq -r '.assets[].name' <<< "$release_json" >&2
            return 1
        fi

        printf '%s\n%s\n' "$filename_pattern" "$binary_download_url" > "$binary_download_url_cache_file"
    fi

    # Backup current.
    backup_path "$LOCAL_BIN_DIR/$binary_name"
    backup_path "$install_dir"
    mkdir -p -- "$install_dir"

    curl --fail --location "$binary_download_url" --output "$temp_file"

    # Extract files.
    case "$binary_download_url" in
        *.zip)
            bsdtar -xf "$temp_file" --strip-components "$strip_components" -C "$extraction_dir"
            ;;
        *.tar.gz)
            tar --extract --gzip --strip-components="$strip_components" --file "$temp_file" --directory "$extraction_dir"
            ;;
        *.txz)
            tar --extract --xz --strip-components="$strip_components" --file "$temp_file" --directory "$extraction_dir"
            ;;
        *.tbz|*.tbz2)
            bsdtar -xf "$temp_file" --strip-components "$strip_components" -C "$extraction_dir"
            ;;
        *)
            printf "Invalid archive URL: '%s'\n" "$binary_download_url" >&2
            return 1
            ;;
    esac

    binary_path="$(find "$extraction_dir" -type f -name "$binary_name" -print -quit)"
    if [[ -z "$binary_path" || ! -f "$binary_path" ]]; then # Validates the extracted binary.
        printf "Installation of '%s' failed.\nMissing '%s' binary in release asset: %s\n" "$binary_name" "$binary_download_url" >&2
        return 1
    fi

    # Copy/install files.
    cp -a -- "$extraction_dir/." "$install_dir"

    binary_path="$(find "$install_dir" -type f -name "$binary_name" -print -quit)"
    ln -sfn -- "$binary_path" "$LOCAL_BIN_DIR/$binary_name"

    return 0
}

# Fills an array with a compact line of jq filter.
# Reads the JSON from stdin; returns 1 if jq fails.
json_to_array() {
    local filter="${1:?missing jq filter}"
    local -n out_array="${2:?missing destination array}"
    local output=""

    if ! output="$(jq -cr "$filter")"; then
        printf "jq failed. Filter: %s\n" "$filter" >&2
        return 1
    fi

    out_array=()

    if [[ -n "$output" ]]; then
        mapfile -t out_array <<< "$output"
    fi

    return 0
}

json_to_string() {
    local filter="${1:?missing jq filter}"
    local -n out_string="${2:?missing destination string}"
    local output=""

    out_string="$(jq -re "$filter")"
    #if ! out_string="$(jq -re "$filter")"; then
    #    printf "jq failed. Filter: %s\n" "$filter" >&2
    #    return 1
    #fi

    return 0
}