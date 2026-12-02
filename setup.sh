#!/usr/bin/env bash

# Set up desktop environment and base apps/packages installations.
# Run from any directory: paths are resolved relative to this script.

# `-u`: nounset - Unset variables raises error. Misspeling variables will not be treated as empty values.
# `-E`: Inherit ERR trap in functions and subshells.
# `-e`: errexit - Exit script on errors.
# `-o pipefail` - Raise errors inside a chain of commands (`cmdA | cmdB | cmdC`) instead of by default use the last command status code.
set -Eeuo pipefail

_install_docker() {
    local apt_source_template="${SCRIPT_DIR:-$HOME}/docker/docker.sources"
    local code_name="" architecture="" apt_source_temp="" gpg_temp=""

    apt_source_temp="$(mktemp)" || return 1
    exclude_temp_path "$apt_source_temp"

    gpg_temp="$(mktemp)" || return 1
    exclude_temp_path "$gpg_temp"

    # Some validations.
    [[ -f "$apt_source_template" ]] || {
        printf "Docker apt template not found: %s\n" "$apt_source_template" >&2
        return 1
    }

    if ! has_kvm; then
        printf "Docker sandboxes requires KVM for local sandboxes (mainly AI).\n"
        return 0
    fi

    # Remove conflicting packages.
    sudo apt remove -y docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc

    # Install gpg keyrings.
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o "$gpg_temp" || return 1
    sudo install -m 0644 "$gpg_temp" /etc/apt/keyrings/docker.asc

    # Docker source list.
    code_name="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"
    architecture="$(dpkg --print-architecture)"

    sed -e "s|@@CODE_NAME@@|${code_name}|g" \
        -e "s|@@ARCHITECTURE@@|${architecture}|g" \
        "$apt_source_template" > "$apt_source_temp" || return 1

    if grep -q '@@' "$apt_source_temp"; then
        printf "Unresolved placeholder in Docker APT template.\n" >&2
        return 1
    fi

    sudo install -m 0644 "$apt_source_temp" "/etc/apt/sources.list.d/docker.sources"
    sudo apt update

    # Main installation.
    sudo apt install -y \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin \
        docker-sbx

    # Permissions.
    sudo groupadd -f docker
    sudo usermod -aG docker,kvm "$(whoami)"

    # Services.
    sudo systemctl enable --now docker.service containerd.service

    # Group membership only applies to new sessions.
    if ! id -nG "$(whoami)" | grep -qw docker; then
        printf '%s\n' \
            "Docker instalado, mas o grupo 'docker' ainda não está ativo nesta sessão." \
            "Faça logout/login ou execute: newgrp docker kvm" >&2
    fi

    if [[ -S /var/run/docker.sock ]]; then
        local socket_group
        socket_group="$(stat -c '%G' /var/run/docker.sock 2>/dev/null || true)"
        if [[ "$socket_group" != "docker" ]]; then
            printf "Atenção: /var/run/docker.sock pertence ao grupo '%s' (esperado: docker).\n" "$socket_group" >&2
        fi
    fi

    return 0
}

_install_nodejs() {
    # TODO: Update to get last version dinamically.
    local version="v26.13.1"
    local platform="linux-x64"
    local package_name="node-${version}-${platform}.tar.gz"
    local binary_download_url="https://nodejs.org/dist/${version}/node-${version}-${platform}.tar.gz"
    local install_directory="$CUSTOM_USER_APPS_DIR/nodejs"
    local temp_file=""
    local temp_dir="$(mktemp -d)"
    exclude_temp_path "$temp_dir"

    backup_path "$install_directory"
    mkdir -p -- "$install_directory"

    curl --fail --silent --show-error --location --output-dir "${temp_dir}" -O "${binary_download_url}"
    tar --extract --gzip --file="${temp_dir}/node-${version}-${platform}.tar.gz" --strip-components=1 -C "$install_directory"

    return 0
}

_install_diff_so_fancy() {
    local repository="so-fancy/diff-so-fancy"
    local version="latest"
    local binary_name="diff-so-fancy"
    local release_api_url="https://api.github.com/repos/${repository}/releases/${version}"
    local install_dir="$CUSTOM_USER_APPS_DIR/$binary_name"
    local tag_name=""
    local binary_download_url=""
    local binary_download_url_cache_file="$SCRIPT_DIR/$binary_name.bin-url.cache"
    local temp_file="$(mktemp)"
    exclude_temp_path "$temp_file"

    # Defines latest tag version and handle local cache.

    if [[ -f "${binary_download_url_cache_file}" ]]; then
        tag_name="$(head -n 1 "$binary_download_url_cache_file")"
        binary_download_url="$(tail -n +2 "$binary_download_url_cache_file")"
    fi

    if [[ -z "$binary_download_url" ]]; then
        if ! tag_name="$(
            curl --fail --silent --show-error --location \
                --header "Accept: application/vnd.github+json" "$release_api_url" |
                jq -re '.tag_name'
        )"; then
            echo "Error installing diff-so-fancy. Unable to get the latest version from github api." >&2
            return 1
        fi

        binary_download_url="https://github.com/${repository}/releases/download/${tag_name}/${binary_name}"
    fi

    # Download binary

    curl --fail --location --silent "$binary_download_url" --output "$temp_file"

    if [[ ! -f "$temp_file" ]]; then
        printf "ERROR: diff-so-fancy: Downloaded binary is invalid: '%s'" "$temp_file"
        return 1
    fi

    printf '%s\n%s\n' "$tag_name" "$binary_download_url" > "$binary_download_url_cache_file"

    # Copy/install files.

    backup_path "$LOCAL_BIN_DIR/$binary_name"
    backup_path "$install_dir"
    mkdir -p -- "$install_dir"

    install -m 755 "${temp_file}" "$install_dir/$binary_name"
    ln -sfn -- "$install_dir/$binary_name" "$LOCAL_BIN_DIR/$binary_name"

    return 0
}

_install_cosmic_configs() {
    local source="${SCRIPT_DIR:-$HOME}/.config/cosmic"
    local destination="${HOME:-}/.config/cosmic"

    if [[ ! -d "$source" ]]; then
        printf "Missing source directory: '%s'\n" "$source" >&2
        return 1
    fi

    # Backup current cosmic configs
    mkdir -p -- "$(dirname -- "$destination")"
    if [[ -e "$destination" ]]; then
        cp -rf -- "${destination}" "${destination}.$START_DATE_TIME.bkp"
    fi

    cp -af -- "$source"/. "$destination"/

    return 0
}

main_import_catppuccin_os_theme() {
    local FLAVOR="${1:-frappe}"
    local ACCENT="${2:-lavender}"
    local RON="${SCRIPT_DIR:-}/pop_os-cosmic-catppuccin/themes/cosmic-settings/catppuccin-${FLAVOR}-${ACCENT}+slightlyround.ron"

    if [[ ! -f "$RON" ]]; then
        echo "ERROR: Theme file not found: '${RON}'" >&2
        return 1
    fi

    if [[ -z "${XDG_RUNTIME_DIR:-}" ]]; then
        echo "ERROR: run inside a user graphical session (empty XDG_RUNTIME_DIR)." >&2
        return 1
    fi

    if command_exists cosmic-settings && cosmic-settings appearance import --help >/dev/null 2>&1; then
        cosmic-settings appearance import "${RON}" || return 1
    else
        echo "CLI sem suporte a 'appearance import'."
        echo "Use Settings > Desktop > Appearance > Import theme > Select file:"
        echo "$RON"
        echo "Se o tema aparecer como card, clique nele para ativar."
    fi

    return 0
}

_main_install_apt() {
    local -a apt_list=()
    local -a custom_commands=()
    local apt_object=""
    local package_name=""
    local command="" parsed_command=""

    json_to_array '.applications.apt.list[]' apt_list < "$JSON_PARAMETERS_PATH" || return 1

    for apt_object in "${apt_list[@]}"; do
        package_name="$(jq -re '.package_name' <<< "$apt_object")" || {
            printf "Apt package without a name: %s\n" "$apt_object" >&2
            return 1
        }

        sudo apt install -y "$package_name" || return 1

        json_to_array '.custom_commands[]' custom_commands <<< "$apt_object" || return 1

        for command in "${custom_commands[@]}"; do
            parsed_command=""

            if [[ -z "$command" ]]; then
                printf "Empty custom command for package '%s'.\n" "$package_name" >&2
                return 1
            fi

            parsed_command=$(expand_variables "$command")

            if ! eval "$parsed_command"; then
                printf "Failed installing '%s'.\nCommand:\n%s\n" "$package_name" "$parsed_command" >&2
                return 1
            fi
        done
    done

    return 0
}

_main_install_binaries() {
    local repo_name="" bin_name="" version="" strip_components="" catppuccin_flavor="" catppuccin_variant=""
    local -a binaries_list=()
    local binary_object=""
    local -r BINARY_ASSET_PATTERN='.*((unknown-)?linux(-gnu)?).*(x86_64|amd64|x64).*\.(tar\.gz|txz|zip)$|.*(x86_64|amd64|x64).*((unknown-)?linux(-gnu)?).*\.(tar\.gz|txz|zip)$'
    local asset_pattern="$BINARY_ASSET_PATTERN"
    local -a custom_commands=()
    local command="" parsed_command=""

    json_to_array '.applications.binary.list[]' binaries_list < "$JSON_PARAMETERS_PATH" || return 1

    for binary_object in "${binaries_list[@]}"; do
        json_to_string '.repo' repo_name <<< "$binary_object" || return 1
        json_to_string '.version' version <<< "$binary_object" || return 1
        json_to_string '.bin_name' bin_name <<< "$binary_object" || return 1
        json_to_string '.strip_components' strip_components <<< "$binary_object" || return 1

        case "$bin_name" in
            kitty) asset_pattern='kitty-.*x86_64\.txz$' ;;
            yazi)
                asset_pattern='x86_64.*linux-gnu\.zip$'

                json_to_string '.catppuccin.flavor' catppuccin_flavor <<< "$binary_object" || return 1

                json_to_string '.catppuccin.variant' catppuccin_variant <<< "$binary_object" || return 1

                if [[ -z "${YAZI_FLAVOR:-}" || -z "${YAZI_FLAVOR_VARIANT:-}" ]]; then
                    export YAZI_FLAVOR="$catppuccin_flavor"
                    export YAZI_FLAVOR_VARIANT="$catppuccin_variant"
                fi
            ;;
            eza) asset_pattern='eza_x86_64-unknown-linux-gnu\.tar\.gz$' ;;
            btop) asset_pattern='btop-x86_64-.*linux-musl\.(tar\.gz|tbz)$' ;;
            create-webapp) asset_pattern='create-webapp.*\.tar\.gz$' ;;
            #create-webapp) asset_pattern='create-webapp.*bash.*\.tar\.gz$' ;;
        esac

        install_bin_from_github "$repo_name" "$version" "$bin_name" "$strip_components" "$asset_pattern" || return 1

        json_to_array '.custom_commands[]' custom_commands <<< "$binary_object" || return 1

        for command in "${custom_commands[@]}"; do
            parsed_command=""

            if [[ -z "$command" ]]; then
                printf "Installation of '%s' failed.\nInvalid empty command '%s'.\n" "$repo_name" "$command"
                return 1
            fi

            parsed_command=$(expand_variables "$command")

            if ! eval "$parsed_command"; then
                printf "Installation of '%s' failed.\nError running the command:\n%s\n" "$repo_name" "$parsed_command"
                return 1
            fi
        done
    done

    return 0
}

_main_install_own() {
    _install_diff_so_fancy || return 1
    _install_docker || return 1
    _install_nodejs || return 1

    return 0
}

main_install() {
    _main_install_apt || return 1
    _main_install_binaries || return 1
    _main_install_own || return 1

    return 0
}

main_flatpaks() {
    local SCRIPT_FLATKPAK_CONFIGS_FOLDER="$SCRIPT_DIR/flatpak-apps-configs"
    local HOME_FLATPAK_CONFIGS_FOLDER="${HOME}/.var/app"
    local VSCODE="com.visualstudio.code"
    local CHROME="com.google.Chrome"
    local GEDIT="org.gnome.gedit"
    local FLATHUB_REPO="https://flathub.org/repo/flathub.flatpakrepo"
    local VSCODE_EXTENSIONS_LIST_FILE="config/Code/User/vscode-extensions.list"
    local HOME_SHARE_APPLICATIONS="${HOME}/.local/share/applications"
    local -a flatpak_list=() custom_commands=()
    local flatpak_object="" package_name="" command="" parsed_command=""

    mkdir -p -- "$HOME_FLATPAK_CONFIGS_FOLDER"
    flatpak remote-add --user --if-not-exists flathub "$FLATHUB_REPO"

    json_to_array ".applications.flatpaks.list[]" flatpak_list < "$JSON_PARAMETERS_PATH"
    for flatpak_object in "${flatpak_list[@]}"; do
        json_to_string ".package_name" package_name <<< "$flatpak_object" || return 1

        flatpak install --user --noninteractive --or-update flathub "$package_name" || return 1

        json_to_array ".custom_commands[]" custom_commands <<< "$flatpak_object" || return 1

        for command in "${custom_commands[@]}"; do
            parsed_command=""

            if [[ -z "$command" ]]; then
                printf "Installation of '%s' failed.\nInvalid empty command '%s'.\n" "$package_name" "$command"
                return 1
            fi

            parsed_command=$(expand_variables "$command")

            if ! eval "$parsed_command"; then
                printf "Installation of '%s' failed.\nError running the command:\n%s\n" "$package_name" "$parsed_command"
                return 1
            fi
        done
    done

    # TODO: Verify if this is a "VM situation", or a real PopOS issue (including new 26.04 update).
    # On PopOS 24.04, some flatpak apps bugged to launch.
    # The code below configures a work-around to fix it, once launchers in `~/.local/share/applications` have priority.
    # Google Chrome launcher (run as X11).
    cp -f -- "${SCRIPT_DIR}/desktop-launchers/${CHROME}.desktop" "$HOME_SHARE_APPLICATIONS"
    # VS Code launcher (run without gpu aceleration).
    cp -f -- "${SCRIPT_DIR}/desktop-launchers/${VSCODE}.desktop" "$HOME_SHARE_APPLICATIONS"

    # Per app config:

    # VS Code
    cp -rf "${SCRIPT_FLATKPAK_CONFIGS_FOLDER}/${VSCODE}" "$HOME_FLATPAK_CONFIGS_FOLDER"
    # Gedit
    cp -rf "${SCRIPT_FLATKPAK_CONFIGS_FOLDER}/${GEDIT}" "$HOME_FLATPAK_CONFIGS_FOLDER"

    # VSCode extensions:
    while IFS= read -r vscode_extension || [ -n "$vscode_extension" ]; do
        [[ -z "$vscode_extension" || "$vscode_extension" == \#* ]] && continue
        flatpak run --env=NODE_NO_WARNINGS=1 --user "${VSCODE}" --install-extension "$vscode_extension" --force
    done < "${SCRIPT_FLATKPAK_CONFIGS_FOLDER}/${VSCODE}/${VSCODE_EXTENSIONS_LIST_FILE}"

    return 0
}

main_configs() {
    local -a dot_files_list=()
    local dot_file=""

    json_to_array ".dot_files[]" dot_files_list < "$JSON_PARAMETERS_PATH" || return 1

    for dot_file in "${dot_files_list[@]}"; do
        install_config "$dot_file"
    done

    _install_cosmic_configs

    backup_path "$HOME/.sbxenv.yaml"
    install -m 644 "$SCRIPT_DIR/docker/.sbxenv.yaml.local" "$HOME/.sbxenv.yaml"

    return 0
}

main_fonts() {
    local -a fonts_list=()
    local font=""

    json_to_array ".fonts.nerd_fonts[]" fonts_list < "$JSON_PARAMETERS_PATH" || return 1
    for font in "${fonts_list}"; do
        install_web_font "$font"
    done

    json_to_array ".fonts.local_fonts[]" fonts_list < "$JSON_PARAMETERS_PATH" || return 1
    for font in "${fonts_list}"; do
        install_local_font "$font"
    done

    fc-cache --really-force

    return 0
}

main_include_external_libraries() {
    while IFS= read -r external_library; do
        source "$SCRIPT_DIR/$external_library"
    done < <(jq -r ".runtime.external_libraries[]" "$JSON_PARAMETERS_PATH")
}

main_folders() {
    # Home folders structure.
    mkdir -p -- "$LOCAL_BIN_DIR" \
        "$CUSTOM_USER_APPS_DIR" \
        "$HOME/.local/share/flatpak" \
        "$HOME/.local/share/applications" \
        "$HOME/.local/share/zoxide"

    # Custom directories.
    json_to_array ".custom_directories.list[]" custom_dir_list < "$JSON_PARAMETERS_PATH" || return 1

    for custom_dir in "${custom_dir_list[@]}"; do
        mkdir -p -- "${HOME}/${custom_dir}"
    done
}

main() {
    sudo apt update -y
    sudo apt upgrade -y
    sudo apt install -y jq || exit 1
    sudo apt autoremove -y
    sudo apt autoclean

    local SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" # Absolute path
    local JSON_PARAMETERS_PATH="$SCRIPT_DIR/setup-params.json"
    local __datetime_pattern="" __bkp_extension="" __apps_dir=""

    if ! jq empty "$JSON_PARAMETERS_PATH"; then
        printf "Could not parse setup parameters in '%s'.\n" "$JSON_PARAMETERS_PATH" >&2
        exit 1
    else
        __datetime_pattern="$(jq -r '.installations_backups.datetime_pattern' "$JSON_PARAMETERS_PATH")" || exit 1
        __bkp_extension="$(jq -r '.installations_backups.backup_extension' "$JSON_PARAMETERS_PATH")" || exit 1
        __apps_dir="$(jq -r '.custom_directories.apps_directory' "$JSON_PARAMETERS_PATH")" || exit 1
    fi

    local LOCAL_BIN_DIR="$HOME/.local/bin"
    local CUSTOM_USER_APPS_DIR="$HOME/$__apps_dir"
    local START_DATE_TIME="$(date "$__datetime_pattern")"
    local BACKUP_EXT="$__bkp_extension"
    local -a custom_dir_list=()
    local custom_dir=""

    main_include_external_libraries
    main_folders

    # Main execution.
    command clear
    main_install
    main_configs
    main_flatpaks
    main_fonts
    # Applies Pop OS Catppuccin theme.
    main_import_catppuccin_os_theme || echo "OS theme not applied." >&2

    # Finalize.
    echo "Finish!"
    echo "Docker: verify if permissions are correct and, just in case, log in to docker sandboxes: 'sbx login'."
}

cleanup_temp_paths() {
    local path=""
    for path in "${CLEANUP_PATHS[@]:-}"; do
        [[ -n "$path" ]] && rm -rf -- "$path"
    done
    return 0
}
CLEANUP_PATHS=()
trap cleanup_temp_paths EXIT

main "$@"
