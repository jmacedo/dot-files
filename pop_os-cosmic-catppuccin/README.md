# AI GENERATED
Créditos:
- Paleta: [Catppuccin](https://github.com/catppuccin/palette) (MIT). 
- Templates e esquemas de terminal: [catppuccin/cosmic-desktop](https://github.com/catppuccin/cosmic-desktop) (MIT). 
- Derivação: [pop-os/libcosmic](https://github.com/pop-os/libcosmic) `v0.12`.

## Catppuccin para COSMIC (Pop!_OS)
Quatro sabores do Catppuccin — Latte, Frappé, Macchiato e Mocha — com **14 acentos cada**, cantos `slightlyround`, sem transparência e gaps `(0, 8)`. O acento padrão das chaves ativas é **Lavender** em todos os sabores.
Acentos disponíveis em todos os sabores: `rosewater`, `flamingo`, `pink`, `mauve`, `red`, `maroon`, `peach`, `yellow`, `green`, `teal`, `sky`, `sapphire`, `blue`, `lavender`.

### Compatibilidade
- Pop!_OS 24.04 / COSMIC Epoch 1.x: schema `v1`, suporte completo.
- Builds com schema `v2`: use `setup-theme.sh` ou o import do `.ron`.
- Apps que não usam o toolkit COSMIC podem precisar ser reiniciados.
- Somente um tema fica ativo por vez; aplicar outro sabor substitui o tema ativo e o `CosmicTheme.Mode`.

### Aplicar no Pop!_OS
Executar o `setup-theme.sh` pelo login gráfico:
```bash
./setup-theme.sh                 # frappe + lavender (padrão)
./setup-theme.sh mocha           # mocha + lavender
./setup-theme.sh latte blue      # latte + blue
```
O script valida o sabor/acento, exige a sessão do usuário, detecta o subcomando `cosmic-settings appearance import` e aplica o `.ron`. No `cosmic-settings` atual, esse comando converte o `ThemeBuilder`, troca dark/light automaticamente e grava as chaves. Se o subcomando não existir, ele imprime o caminho para importação manual.

Equivalente direto:
```bash
cosmic-settings appearance import themes/cosmic-settings/catppuccin-mocha-lavender+slightlyround.ron
```

Na GUI, o botão **Import theme** pode criar um bundle salvo em vez de aplicar na hora; se o tema aparecer como card em **Dark theme** ou **Light theme**, clique nele para ativar. Os outros acentos estão em `themes/cosmic-settings/`.

#### 3. Aplicar no Terminal padrão do Pop!_OS
COSMIC Terminal → **View → Color schemes… → Import**. Arquivos disponíveis:
```
themes/cosmic-term/catppuccin-latte.ron
themes/cosmic-term/catppuccin-frappe.ron
themes/cosmic-term/catppuccin-macchiato.ron
themes/cosmic-term/catppuccin-mocha.ron
```
Em Latte, os slots claros do template oficial são usados (`normal.black = subtext1`, `normal.white = surface2`, `bright.black = subtext0`, `bright.white = surface1`).

##### Mapeamento de cores

| Papel | Latte | Frappé | Macchiato | Mocha |
|---|---|---|---|---|
| `bg_color` / `gray_2` | `#eff1f5` | `#303446` | `#24273a` | `#1e1e2e` |
| `gray_1` / `neutral_1` | `#e6e9ef` | `#292c3c` | `#1e2030` | `#181825` |
| `neutral_0` | `#dce0e8` | `#232634` | `#181926` | `#11111b` |
| containers | `#ccd0da`, `#bcc0cc` | `#414559`, `#51576d` | `#363a4f`, `#494d64` | `#313244`, `#45475a` |
| `text_tint` | `#4c4f69` | `#c6d0f5` | `#cad3f5` | `#cdd6f4` |
| `neutral_tint` | `None` | `#838ba7` | `#8087a2` | `#7f849c` |
| `accent` (lavender) | `#7287fd` | `#babbf1` | `#b7bdf8` | `#b4befe` |
| `success` | `#40a02b` | `#a6d189` | `#a6da95` | `#a6e3a1` |
| `warning` | `#df8e1d` | `#e5c890` | `#eed49f` | `#f9e2af` |
| `destructive` | `#d20f39` | `#e78284` | `#ed8796` | `#f38ba8` |
