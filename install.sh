#!/usr/bin/env bash
# ==============================================================================
# Okta Cross-Platform Dotfiles — Zero-Setup 1-Link Installer
# Supports: Termux, Arch / Arch ARM / VeloArch, Debian / Ubuntu / WSL,
#           Fedora, Alpine Linux, and macOS.
#
# Quick Install (Default — Core + Modern CLI):
#   curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash
#
# Full Install (Includes extra CLI, media, network & TUI tools):
#   curl -fsSL https://raw.githubusercontent.com/Oktaaa-arch/dotfiles/main/install.sh | bash -s -- --full
# ==============================================================================

set -euo pipefail

REPO_URL="${DOTFILES_REPO:-https://github.com/Oktaaa-arch/dotfiles.git}"
REPO_BRANCH="${DOTFILES_BRANCH:-main}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

INSTALL_FULL=0
SKIP_PKGS=0
SKIP_CHSH=0

# Colors
C_RST='\033[0m'
C_CYAN='\033[1;36m'
C_GREEN='\033[1;32m'
C_YELLOW='\033[1;33m'
C_RED='\033[1;31m'
C_PINK='\033[1;35m'

log_info() { printf "${C_CYAN}[*]${C_RST} %s\n" "$*"; }
log_ok()   { printf "${C_GREEN}[+]${C_RST} %s\n" "$*"; }
log_warn() { printf "${C_YELLOW}[!]${C_RST} %s\n" "$*"; }
log_err()  { printf "${C_RED}[x]${C_RST} %s\n" "$*" >&2; }

usage() {
    cat <<'EOF'
Usage: install.sh [OPTIONS]

Options:
  --full       Install extended tool suite (lazygit, yazi, btop, nmap, yt-dlp, dll.)
  --no-pkgs    Skip system package installation (deploy configs & Oh My Zsh only)
  --no-chsh    Skip changing default login shell to zsh
  -h, --help   Show this help message
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --full)    INSTALL_FULL=1 ;;
            --no-pkgs) SKIP_PKGS=1 ;;
            --no-chsh) SKIP_CHSH=1 ;;
            -h|--help) usage; exit 0 ;;
            *) log_warn "Ignoring unknown option: $1" ;;
        esac
        shift
    done
}

# Detect environment & package manager
detect_platform() {
    IS_TERMUX=0
    OS_NAME="$(uname -s 2>/dev/null || echo Linux)"
    PKG_MGR="none"
    SUDO_CMD=""

    if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
        IS_TERMUX=1
        PKG_MGR="pkg"
    else
        if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
            SUDO_CMD="sudo"
        fi
        if command -v pacman >/dev/null 2>&1; then
            PKG_MGR="pacman"
        elif command -v apt-get >/dev/null 2>&1; then
            PKG_MGR="apt"
        elif command -v dnf >/dev/null 2>&1; then
            PKG_MGR="dnf"
        elif command -v apk >/dev/null 2>&1; then
            PKG_MGR="apk"
        elif command -v brew >/dev/null 2>&1; then
            PKG_MGR="brew"
            SUDO_CMD=""
        fi
    fi

    log_info "Detected platform: OS=${OS_NAME} | Termux=${IS_TERMUX} | Package Manager=${PKG_MGR}"
}

run_root_pm() {
    if [[ -n "$SUDO_CMD" ]]; then
        "$SUDO_CMD" "$@" </dev/null
    else
        "$@" </dev/null
    fi
}

install_pkg_list() {
    local pkgs=("$@")
    [[ ${#pkgs[@]} -eq 0 ]] && return 0

    case "$PKG_MGR" in
        pkg)
            pkg install -y "${pkgs[@]}" </dev/null 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    pkg install -y "$p" </dev/null 2>/dev/null || log_warn "Skipped unavailable pkg: $p"
                done
            }
            ;;
        pacman)
            run_root_pm pacman -S --noconfirm --needed "${pkgs[@]}" 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    run_root_pm pacman -S --noconfirm --needed "$p" 2>/dev/null || log_warn "Skipped unavailable pkg: $p"
                done
            }
            ;;
        apt)
            DEBIAN_FRONTEND=noninteractive run_root_pm apt-get install -y "${pkgs[@]}" 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    DEBIAN_FRONTEND=noninteractive run_root_pm apt-get install -y "$p" 2>/dev/null || log_warn "Skipped unavailable pkg: $p"
                done
            }
            ;;
        dnf)
            run_root_pm dnf install -y "${pkgs[@]}" 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    run_root_pm dnf install -y "$p" 2>/dev/null || log_warn "Skipped unavailable pkg: $p"
                done
            }
            ;;
        apk)
            run_root_pm apk add --no-cache "${pkgs[@]}" 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    run_root_pm apk add --no-cache "$p" 2>/dev/null || log_warn "Skipped unavailable pkg: $p"
                done
            }
            ;;
        brew)
            brew install "${pkgs[@]}" </dev/null 2>/dev/null || {
                for p in "${pkgs[@]}"; do
                    brew install "$p" </dev/null 2>/dev/null || log_warn "Skipped unavailable brew formula: $p"
                done
            }
            ;;
    esac
}

install_packages() {
    if [[ "$SKIP_PKGS" -eq 1 ]]; then
        log_info "Skipping package installation (--no-pkgs)."
        return 0
    fi
    if [[ "$PKG_MGR" == "none" ]]; then
        log_warn "No supported package manager found; skipping package install."
        return 0
    fi

    log_info "Updating package indexes (${PKG_MGR})..."
    case "$PKG_MGR" in
        pkg)    pkg update -y </dev/null || true ;;
        pacman) run_root_pm pacman -Sy --noconfirm || true ;;
        apt)    DEBIAN_FRONTEND=noninteractive run_root_pm apt-get update -y || true ;;
        dnf)    run_root_pm dnf makecache -y || true ;;
        apk)    run_root_pm apk update || true ;;
        brew)   brew update </dev/null || true ;;
    esac

    local core_pkgs=()
    local extra_pkgs=()

    case "$PKG_MGR" in
        pkg)
            core_pkgs=(git curl zsh python nano less fastfetch eza bat fzf fd ripgrep zoxide micro glow duf tmux jq unzip zstd)
            extra_pkgs=(lazygit yazi ncdu procs tldr aria2 miniserve gh btop nmap mtr gping hyperfine tokei ffmpeg chafa mpv p7zip cmatrix tty-clock cbonsai cava openssh)
            ;;
        pacman)
            core_pkgs=(git curl zsh python nano less fastfetch eza bat fzf fd ripgrep zoxide micro glow duf tmux jq unzip zstd fontconfig)
            extra_pkgs=(lazygit yazi ncdu procs tealdeer aria2 miniserve github-cli btop nmap mtr gping hyperfine tokei ffmpeg chafa mpv 7zip cmatrix openssh)
            ;;
        apt)
            core_pkgs=(git curl zsh python3 nano less fastfetch eza bat fzf fd-find ripgrep zoxide micro duf tmux jq unzip zstd fontconfig)
            extra_pkgs=(ncdu aria2 gh btop nmap mtr-tiny hyperfine tokei ffmpeg chafa mpv p7zip-full cmatrix openssh-client)
            ;;
        dnf)
            core_pkgs=(git curl zsh python3 nano less fastfetch eza bat fzf fd-find ripgrep zoxide micro duf tmux jq unzip zstd fontconfig)
            extra_pkgs=(ncdu aria2 gh btop nmap mtr hyperfine tokei ffmpeg chafa mpv p7zip cmatrix openssh-clients)
            ;;
        apk)
            core_pkgs=(git curl zsh python3 nano less fastfetch eza bat fzf fd ripgrep zoxide micro duf tmux jq unzip zstd fontconfig)
            extra_pkgs=(ncdu aria2 github-cli btop nmap mtr hyperfine tokei ffmpeg mpv 7zip openssh-client)
            ;;
        brew)
            core_pkgs=(git curl zsh python3 nano fastfetch eza bat fzf fd ripgrep zoxide micro glow duf tmux jq zstd)
            extra_pkgs=(lazygit yazi ncdu procs tlrc aria2 miniserve gh btop nmap mtr gping hyperfine tokei ffmpeg chafa mpv p7zip cmatrix tty-clock cbonsai)
            ;;
    esac

    log_info "Installing core + modern CLI packages..."
    install_pkg_list "${core_pkgs[@]}"

    if [[ "$INSTALL_FULL" -eq 1 ]]; then
        log_info "Installing full extended CLI suite (--full)..."
        install_pkg_list "${extra_pkgs[@]}"
    fi

    # Debian/Ubuntu binary compatibility shims (batcat -> bat, fdfind -> fd)
    mkdir -p "$HOME/.local/bin"
    if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
        ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
    fi
    if ! command -v fd >/dev/null 2>&1 && command -v fdfind >/dev/null 2>&1; then
        ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    fi

    log_ok "Package installation step completed."
}

sync_repo() {
    # If executed locally from inside a cloned dotfiles repo, use it directly.
    local script_dir=""
    if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
        script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    fi
    if [[ -n "$script_dir" && -f "$script_dir/shell/zshrc" && -f "$script_dir/themes/okta.zsh-theme" ]]; then
        SRC_DIR="$script_dir"
        log_info "Using local dotfiles source: $SRC_DIR"
        return 0
    fi

    if ! command -v git >/dev/null 2>&1; then
        log_err "git is required to clone $REPO_URL"
        exit 1
    fi

    if [[ -d "$DOTFILES_DIR/.git" ]]; then
        log_info "Updating existing dotfiles repo at $DOTFILES_DIR..."
        git -C "$DOTFILES_DIR" fetch origin "$REPO_BRANCH" --depth=1 </dev/null || true
        git -C "$DOTFILES_DIR" checkout "$REPO_BRANCH" </dev/null 2>/dev/null || true
        git -C "$DOTFILES_DIR" pull --ff-only origin "$REPO_BRANCH" </dev/null || log_warn "Could not fast-forward $DOTFILES_DIR; using local files."
    else
        if [[ -d "$DOTFILES_DIR" ]]; then
            local bak="${DOTFILES_DIR}.bak.$(date +%Y%m%d%H%M%S)"
            log_warn "Moving existing non-git $DOTFILES_DIR -> $bak"
            mv "$DOTFILES_DIR" "$bak"
        fi
        log_info "Cloning $REPO_URL -> $DOTFILES_DIR..."
        git clone --depth=1 --branch "$REPO_BRANCH" "$REPO_URL" "$DOTFILES_DIR" </dev/null
    fi
    SRC_DIR="$DOTFILES_DIR"
    log_ok "Dotfiles repository ready at $SRC_DIR."
}

install_oh_my_zsh_and_plugins() {
    local omz_dir="$HOME/.oh-my-zsh"
    if [[ ! -d "$omz_dir" ]]; then
        log_info "Installing Oh My Zsh..."
        git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir" </dev/null
    else
        log_ok "Oh My Zsh already installed."
    fi

    local custom_plugins="$omz_dir/custom/plugins"
    mkdir -p "$custom_plugins" "$omz_dir/custom/themes"

    if [[ ! -d "$custom_plugins/zsh-autosuggestions" ]]; then
        log_info "Installing zsh-autosuggestions..."
        git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git "$custom_plugins/zsh-autosuggestions" </dev/null
    fi
    if [[ ! -d "$custom_plugins/zsh-syntax-highlighting" ]]; then
        log_info "Installing zsh-syntax-highlighting..."
        git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$custom_plugins/zsh-syntax-highlighting" </dev/null
    fi
    log_ok "Oh My Zsh & plugins ready."
}

backup_if_exists() {
    local target="$1"
    if [[ -e "$target" && ! -L "$target" ]]; then
        mkdir -p "$BACKUP_DIR"
        local rel="${target#$HOME/}"
        mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
        cp -a "$target" "$BACKUP_DIR/$rel" 2>/dev/null || true
    fi
}

install_file() {
    local src="$1"
    local dst="$2"
    local mode="${3:-}"
    [[ -f "$src" ]] || return 0
    mkdir -p "$(dirname "$dst")"
    backup_if_exists "$dst"
    cp -f "$src" "$dst"
    [[ -n "$mode" ]] && chmod "$mode" "$dst"
}

deploy_configs() {
    BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
    log_info "Deploying dotfiles to $HOME..."

    # Core Zsh & aliases
    install_file "$SRC_DIR/shell/zshrc" "$HOME/.zshrc"
    install_file "$SRC_DIR/shell/tool-aliases.sh" "$HOME/.tool-aliases.sh"
    install_file "$SRC_DIR/shell/build-aliases.sh" "$HOME/.build-aliases.sh"
    install_file "$SRC_DIR/shell/termux-aliases.md" "$HOME/.termux-aliases.md"
    install_file "$SRC_DIR/shell/ls_colors.sh" "$HOME/.bcat/ls_colors.sh"
    touch "$HOME/.hushlogin"

    # Prompt theme
    install_file "$SRC_DIR/themes/okta.zsh-theme" "$HOME/.oh-my-zsh/custom/themes/okta.zsh-theme"

    # Fastfetch & startup banner
    install_file "$SRC_DIR/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    install_file "$SRC_DIR/fastfetch/logo.txt" "$HOME/.config/fastfetch/logo.txt"
    install_file "$SRC_DIR/fastfetch/startup_banner.py" "$HOME/.config/fastfetch/startup_banner.py" 755

    # App configs & alias viewer
    install_file "$SRC_DIR/config/aliases_view.py" "$HOME/.config/aliases_view.py" 755
    install_file "$SRC_DIR/config/micro/settings.json" "$HOME/.config/micro/settings.json"
    install_file "$SRC_DIR/config/micro/bindings.json" "$HOME/.config/micro/bindings.json"
    install_file "$SRC_DIR/config/glow/glow.yml" "$HOME/.config/glow/glow.yml"

    # Helper scripts
    install_file "$SRC_DIR/bin/deskmode" "$HOME/bin/deskmode" 755
    install_file "$SRC_DIR/bin/hpdoc" "$HOME/bin/hpdoc" 755

    # Platform-specific terminal appearance & Nerd Font
    if [[ "$IS_TERMUX" -eq 1 ]]; then
        log_info "Applying Termux theme, extra-keys & Nerd Font..."
        install_file "$SRC_DIR/termux/termux.properties" "$HOME/.termux/termux.properties"
        install_file "$SRC_DIR/termux/colors.properties" "$HOME/.termux/colors.properties"
        install_file "$SRC_DIR/termux/font.ttf" "$HOME/.termux/font.ttf"
        if command -v termux-reload-settings >/dev/null 2>&1; then
            termux-reload-settings || true
        fi
    elif [[ "$OS_NAME" == "Darwin" ]]; then
        log_info "Installing FiraCode Nerd Font to ~/Library/Fonts..."
        mkdir -p "$HOME/Library/Fonts"
        cp -f "$SRC_DIR/termux/font.ttf" "$HOME/Library/Fonts/FiraCodeNerdFont-Okta.ttf" 2>/dev/null || true
    else
        log_info "Installing FiraCode Nerd Font to ~/.local/share/fonts..."
        mkdir -p "$HOME/.local/share/fonts"
        cp -f "$SRC_DIR/termux/font.ttf" "$HOME/.local/share/fonts/FiraCodeNerdFont-Okta.ttf" 2>/dev/null || true
        if command -v fc-cache >/dev/null 2>&1; then
            fc-cache -f "$HOME/.local/share/fonts" >/dev/null 2>&1 || true
        fi
    fi

    if [[ -d "$BACKUP_DIR" ]]; then
        log_info "Previous configs backed up to: $BACKUP_DIR"
    fi
    log_ok "All dotfiles deployed."
}

set_default_shell() {
    if [[ "$SKIP_CHSH" -eq 1 ]]; then
        log_info "Skipping default shell change (--no-chsh)."
        return 0
    fi
    if ! command -v zsh >/dev/null 2>&1; then
        log_warn "zsh not found; skipping default shell switch."
        return 0
    fi

    local zsh_bin
    zsh_bin="$(command -v zsh)"

    if [[ "$IS_TERMUX" -eq 1 ]]; then
        mkdir -p "$HOME/.termux"
        ln -sf "$zsh_bin" "$HOME/.termux/shell"
        if command -v chsh >/dev/null 2>&1; then
            chsh -s zsh </dev/null 2>/dev/null || true
        fi
        log_ok "Default Termux shell set to zsh ($zsh_bin)."
        return 0
    fi

    if [[ "${SHELL:-}" == "$zsh_bin" ]]; then
        log_ok "Default shell is already zsh ($zsh_bin)."
        return 0
    fi

    if command -v chsh >/dev/null 2>&1; then
        if [[ "$(id -u)" -eq 0 ]]; then
            chsh -s "$zsh_bin" root </dev/null 2>/dev/null && log_ok "Default shell set to $zsh_bin." || log_warn "Could not run chsh automatically; start zsh with: exec zsh"
        else
            chsh -s "$zsh_bin" </dev/null 2>/dev/null && log_ok "Default shell set to $zsh_bin." || log_warn "Non-interactive chsh skipped; run manually: chsh -s $zsh_bin"
        fi
    else
        log_warn "chsh not installed; run 'exec zsh' or set shell in your terminal config."
    fi
}

print_summary() {
    printf "\n${C_PINK}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RST}\n"
    printf "${C_GREEN}  Okta Dotfiles berhasil diinstal!${C_RST}\n"
    printf "${C_PINK}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${C_RST}\n"
    printf "  Repo lokal : %s\n" "$SRC_DIR"
    printf "  Prompt     : okta.zsh-theme (2-line Nerd Font pill)\n"
    printf "  Banner     : startup_banner.py + fastfetch\n"
    printf "  Cheat-sheet: ketik ${C_CYAN}aliases${C_RST} atau ${C_CYAN}buildhelp${C_RST}\n"
    printf "  Sync ulang : ketik ${C_CYAN}syncdot${C_RST}\n"
    printf "\n  Mulai sesi baru sekarang dengan: ${C_YELLOW}exec zsh${C_RST}\n\n"
}

main() {
    parse_args "$@"
    detect_platform
    install_packages
    sync_repo
    install_oh_my_zsh_and_plugins
    deploy_configs
    set_default_shell
    print_summary
}

main "$@"
