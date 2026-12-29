# Okta Dotfiles (Termux, Linux & macOS)

Backup konfigurasi **Termux** yang sudah di-porting agar **otomatis berjalan di terminal mana pun** — **Termux (Android)**, **Arch Linux / Arch ARM / VeloArch**, **Debian / Ubuntu / Kali / WSL**, **Fedora**, **Alpine Linux**, hingga **macOS** — dengan instalasi **1 link `curl` otomatis tanpa setup manual**.

---

## Instalasi Otomatis (1 Link `curl`)

### 1. Instalasi Standar (Direkomendasikan — Paket Inti + CLI Modern)
```bash
curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash
```

### 2. Instalasi Lengkap (`--full` — Tambahan TUI, Network, Media & Fun Tools)
```bash
curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash -s -- --full
```

### 3. Opsi Installer Lainnya
```bash
# Hanya pasang konfigurasi, Oh My Zsh, tema & font (tanpa install paket sistem)
curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash -s -- --no-pkgs

# Jangan ubah default login shell otomatis
curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash -s -- --no-chsh
```

Setelah instalasi selesai, jalankan `exec zsh` (atau buka ulang terminal) — semua sudah langsung aktif tanpa konfigurasi tambahan.

---

## Apa Saja yang Otomatis Terpasang?

| Komponen | Keterangan |
|---|---|
| **Zsh + Oh My Zsh** | Dikonfigurasi cepat (`DISABLE_AUTO_UPDATE`, cache `zcompdump`) + `zsh-autosuggestions` & `zsh-syntax-highlighting` |
| **Tema `okta.zsh-theme`** | Prompt 2-baris bergaya Nerd Font pill dengan ikon OS otomatis (Android/Arch/Linux/macOS), branch Git + indikator dirty, venv Python, durasi perintah (`>=2s`), & status exit code |
| **Startup Banner + Fastfetch** | Animasi logo rainbow + info sistem `fastfetch` side-by-side yang responsif untuk layar HP maupun desktop (`banner` untuk memutar ulang) |
| **CLI Modern + Fallback Aman** | `eza`, `bat` (`batcat`), `fzf` + preview, `fd` (`fdfind`), `ripgrep`, `zoxide` (cached), `micro`, `glow`, `duf`, `tmux`, `jq`, `zstd` |
| **Tampilan Termux & Nerd Font** | Tema **Ayu Dark Slate** (`colors.properties`), 2-row **Extra Keys** dengan popup swipe (`termux.properties`), serta **FiraCode Nerd Font** (`font.ttf`) otomatis dipasang ke `~/.termux/` (Termux) atau `~/.local/share/fonts` / `~/Library/Fonts` (Linux/macOS) |
| **Cheat-Sheet Interaktif (`aliases`)** | Viewer alias berwarna & bisa dicari (`aliases apk`, `aliases -v`) lengkap dengan `buildhelp` untuk kompilasi C/C++/NDK/APK |
| **Helper Scripts (`~/bin`)** | `deskmode` (dashboard tmux 3-panel: `tty-clock` + `btop` + `cava`) & `hpdoc` (Android root system doctor) |
| **Auto-Backup Aman** | File lama di `$HOME` otomatis di-backup ke `~/.dotfiles-backup-<timestamp>/` sebelum ditimpa |

---

## Dukungan Platform (Otomatis Porting)

Installer dan `shell/zshrc` otomatis mendeteksi lingkungan & package manager Anda:

| Platform | Package Manager | Alias `update` / `i` / `r` / `search` | Font & Tampilan |
|---|---|---|---|
| **Termux (Android)** | `pkg` | `pkg update && pkg upgrade -y`, `pkg install -y`, dll. | `~/.termux/{termux.properties,colors.properties,font.ttf}` + `termux-reload-settings` |
| **Arch / Arch ARM / VeloArch** | `pacman` | `pacman -Syu`, `pacman -S --needed`, `pacman -Rns`, dll. | `~/.local/share/fonts/` + `fc-cache` |
| **Debian / Ubuntu / Kali / WSL** | `apt-get` | `apt-get update && upgrade`, otomatis symlink `batcat→bat` & `fdfind→fd` | `~/.local/share/fonts/` + `fc-cache` |
| **Fedora / RHEL** | `dnf` | `dnf upgrade -y`, `dnf install -y`, dll. | `~/.local/share/fonts/` + `fc-cache` |
| **Alpine Linux** | `apk` | `apk update && upgrade`, `apk add`, dll. | `~/.local/share/fonts/` + `fc-cache` |
| **macOS** | `brew` | `brew update && upgrade`, `brew install`, dll. | `~/Library/Fonts/` |

---

## Struktur Proyek

```text
dotfiles/
├── install.sh                    # Installer 1-link curl lintas platform
├── README.md                     # Dokumentasi lengkap
├── shell/
│   ├── zshrc                     # Konfigurasi Zsh portabel (Termux, Linux & macOS)
│   ├── tool-aliases.sh           # Alias CLI modern, yazi wrapper, & helper
│   ├── build-aliases.sh          # Helper kompilasi C/C++/NDK/CMake/Go/Rust & sign APK
│   ├── ls_colors.sh              # Skema warna LS_COLORS
│   └── termux-aliases.md         # Basis data cheat-sheet untuk perintah `aliases`
├── themes/
│   └── okta.zsh-theme            # Tema Zsh 2-baris Nerd Font pill lintas OS
├── fastfetch/
│   ├── config.jsonc              # Konfigurasi modul Fastfetch
│   ├── logo.txt                  # Logo ASCII compact
│   └── startup_banner.py         # Banner animasi rainbow + Fastfetch
├── config/
│   ├── aliases_view.py           # Viewer interaktif untuk perintah `aliases`
│   ├── micro/                    # Konfigurasi editor Micro
│   └── glow/                     # Konfigurasi Markdown viewer Glow
├── termux/
│   ├── termux.properties         # 2-row Extra Keys & pengaturan terminal Termux
│   ├── colors.properties         # Palet warna Ayu Dark Slate
│   └── font.ttf                  # FiraCode Nerd Font
└── bin/
    ├── deskmode                  # Dashboard tmux 3-panel
    └── hpdoc                     # Snapshot & diagnosa sistem Android root
```

---

## Perintah Cepat Setelah Instalasi

- `aliases` / `aliases <kata>` / `aliases -v` — Lihat & cari daftar seluruh alias
- `buildhelp` — Daftar shortcut compile C/C++/NDK/Rust/Go & build/sign APK
- `ff` / `fcd` — Fuzzy finder file (dengan preview `bat`) & folder (`eza`)
- `z <dir>` / `zi` — Lompat cepat ke direktori favorit via `zoxide`
- `banner` — Putar ulang animasi logo + Fastfetch
- `deskmode` — Buka dashboard `tmux` 3-panel
- `syncdot` — Backup perubahan dotfiles lokal ke `~/dotfiles`, commit, dan auto-push ke GitHub

---

## Kustomisasi Nama Prompt

Secara default prompt menampilkan label `okta`. Anda bisa menggantinya kapan saja tanpa mengedit file tema:

```zsh
export OKTA_PROMPT_USER="$USER"
```
