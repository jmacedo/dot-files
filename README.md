# dot-files

Personal desktop setup for Debian-based `x86_64` Linux systems.

- Review the package list and versions inside `setup.sh`.
- The setup makes timestamped backups (`.<timestamp>.bkp`) of every managed destination it replaces.

## Maintainer notes

### Next session tip

- How to load my private github ssh key in a fresh OS installation? The public key comes from github and private key from local personal storage. It is secure to implement some "ssh add" script in repo?
- Criar AGENTS.md na raiz do workspace da AI e na raiz dos projetos.
- Criar skills/commands/...? para automatizar alguns comportamentos, como por exemplo: dentro do projeto X, rodar um /start faz o agente ler o README.md:Next session tip e interagir comigo.
- Como fazer o nvim entender *.bashrc como um arquivo sh?

### Roadmap

- Roadmap 1.0:
  - [x] Configure spaces between ps1 blocks.
  - [x] fzf
  - [x] zoxide
  - [x] yazi
  - [x] SuperFile
  - [ ] Find some top|htop terminal app.
  - [ ] Save Cosmic/Gnome configurations and themes.
  - [ ] Save gedit configurations.
  - [ ] Think about shell aliases.
  - [ ] Research about desktop integration with Google Drive on Linux.
  - [ ] Research, configure and save VSCode shortcuts and plugins.
  - [ ] Create web apps:
    - [ ] WhatsApp Web
    - [ ] Youtube Music
    - [ ] Xmind
    - [ ] TickTick
    - [ ] Casa OS
    - [ ] Proton Mail
    - [ ] Gmail
    - [ ] Google Drive
    - [ ] Dynalist
    - [ ] Google Calendar
    - [ ] Google Contacts
    - [ ] Google Translate
    - [ ] Google Keep
  - [ ] Detect and uninstall:
    - [ ] Libre Office
    - [ ] Thunderbird
  - [ ] Review all keyboard shortcuts.
  - [ ] Review all themes.
  - [ ] Install, if not exists, Firefox browser.
  - [ ] Finalize nvim base configs
    - [ ] LSP with visual completion.
    - [x] Tabs.
    - [x] File explorer with CTRL+O mapped.
    - [ ] Fuzzy finding (CTRL+F) and definitions search (CTRL+ALT+F ???).
    - [x] Code folding.
  - [ ] Study about AI agent development to structure my environment and projects.
- Roadmap 2.0 (totally brainstorming):
  - [ ] Implement "pill style" in ps1 blocks.
  - [ ] Fabrix Bash (.config/fabrix-bash):
  - [ ] ... (TODO)
  - Organize:
    - find X fd differences.
    - [ ] All about "bat".
    - [ ] All about ffmpeg.
    - [x] All about nvim buffers.
- Old packages used to handle manually LSP's:
  - `setup-params.json`:
    - `{ "package_name": "clangd", "custom_commands": [] }`
    - `{ "package_name": "default-jdk", "custom_commands": [] }`
    - `{ "package_name": "golang-go", "custom_commands": [] }`
    - `{ "package_name": "pipx", "custom_commands": [] }`
    - `{ "package_name": "python3-venv", "custom_commands": [] }`
    - `{ "package_name": "php-cli", "custom_commands": [] }`
    - `{ "package_name": "composer", "custom_commands": [] }`
