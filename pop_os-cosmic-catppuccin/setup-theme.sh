#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLAVOR="${1:-frappe}"
ACCENT="${2:-lavender}"

usage() {
    echo "Uso: $0 <latte|frappe|macchiato|mocha> [rosewater|flamingo|pink|mauve|red|maroon|peach|yellow|green|teal|sky|sapphire|blue|lavender]" >&2
    echo "Padrao: frappe lavender" >&2
}

case "$FLAVOR" in
    latte|frappe|macchiato|mocha) ;;
    *) usage; exit 2 ;;
esac

case "$ACCENT" in
    rosewater|flamingo|pink|mauve|red|maroon|peach|yellow|green|teal|sky|sapphire|blue|lavender) ;;
    *) usage; exit 2 ;;
esac

RON="$DIR/themes/cosmic-settings/catppuccin-$FLAVOR-$ACCENT+slightlyround.ron"
TERMINAL="$DIR/themes/cosmic-term/catppuccin-$FLAVOR.ron"

for file in "$RON" "$TERMINAL"; do
    if [[ ! -f "$file" ]]; then
        echo "ERRO: arquivo nao encontrado: $file" >&2
        exit 1
    fi
done

if [[ -z "${XDG_RUNTIME_DIR:-}" ]]; then
    echo "ERRO: rode dentro da sessao grafica do usuario (XDG_RUNTIME_DIR vazio)." >&2
    exit 1
fi

if [[ ! -d "${XDG_CONFIG_HOME:-$HOME/.config}/cosmic" ]]; then
    echo "ERRO: ${XDG_CONFIG_HOME:-$HOME/.config}/cosmic nao existe. Abra o COSMIC uma vez antes de rodar." >&2
    exit 1
fi

if command -v cosmic-settings >/dev/null 2>&1 \
   && cosmic-settings appearance import --help >/dev/null 2>&1; then
    cosmic-settings appearance import "$RON"
    echo "Tema $FLAVOR/$ACCENT importado e aplicado via CLI."
else
    echo "CLI sem suporte a 'appearance import'."
    echo "Use Settings > Desktop > Appearance > Import theme > Select file:"
    echo "$RON"
    echo "Se o tema aparecer como card, clique nele para ativar."
fi

echo "Terminal: COSMIC Terminal > View > Color schemes... > Import > $TERMINAL"