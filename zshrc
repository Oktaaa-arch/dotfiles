# Path to Oh My Zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Performance & Paste fixes for Termux
DISABLE_AUTO_UPDATE="true"
DISABLE_UPDATE_PROMPT="true"
DISABLE_MAGIC_FUNCTIONS="true"
ZSH_DISABLE_COMPFIX="true"

# Modern 2-line pill theme (FiraCode Nerd Font + fast git detection)
ZSH_THEME="okta"

# Keep Oh My Zsh core plugins minimal for fast startup
plugins=(git)

# Cache completion dump (rebuild at most once every 24h)
ZSH_COMPDUMP="$ZSH/cache/.zcompdump-${HOST}-${ZSH_VERSION}"

source "$ZSH/oh-my-zsh.sh"

# PATH & Environment
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.npm-global/bin:$HOME/bin:$PREFIX/bin:$PATH"
export npm_config_prefix="$HOME/.npm-global"
export PIP_REQUIRE_VIRTUALENV=false
export EDITOR="nano"
export VISUAL="nano"

# History settings (required for zsh-autosuggestions)
HISTSIZE=10000
SAVEHIST=10000
HISTFILE="$HOME/.zsh_history"
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# Navigation aliases
alias ..='cd ..'
alias ...='cd ../..'
alias home='cd "$HOME"'
alias root='cd "$PREFIX/../.."'
alias download='cd "$HOME/storage/downloads" 2>/dev/null || cd "$HOME/storage/shared/Download"'

# Listing aliases (ls, ll, cat defined at bottom of ~/.zshrc)
if command -v eza >/dev/null 2>&1; then
    alias l='eza -la --icons'
    alias la='eza -a --icons'
else
    alias la='ls -A --color=auto'
    alias l='ls -CF --color=auto'
fi

# Package management aliases
alias repo='termux-change-repo'
alias update='pkg update && pkg upgrade -y'
alias i='pkg install -y'
alias r='pkg uninstall -y'
alias search='pkg search'
alias clean='pkg clean'
alias c='clear'
alias q='exit'
alias zshrc='nano "$HOME/.zshrc"'
alias banner='BANNER_SHELL="zsh" python3 "$HOME/.config/fastfetch/startup_banner.py" --animate'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias gl='git log --oneline --decorate -20'
alias gcl='git clone'
alias gd='git diff'

# SSH aliases
alias ssh-start='sshd'
alias ssh-stop='pkill sshd'
alias ssh-status="pgrep -x sshd >/dev/null && echo 'SSH server is running' || echo 'SSH server is not running'"

# Helper functions
backup() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: backup <file_or_directory>"
        return 1
    fi
    local stamp
    stamp="$(date +%Y%m%d%H%M%S)"
    cp -a -- "$1" "${1}_backup_${stamp}"
    echo "Backup created: ${1}_backup_${stamp}"
}

extract() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: extract <archive_file>"
        return 1
    fi
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo "$file is not a valid file"
        return 1
    fi
    case "$file" in
        *.tar.bz2|*.tbz2) tar xjf "$file" ;;
        *.tar.gz|*.tgz)   tar xzf "$file" ;;
        *.tar.xz)         tar xJf "$file" ;;
        *.tar)            tar xf "$file" ;;
        *.zip)            unzip "$file" ;;
        *.rar)            command -v unrar >/dev/null && unrar x "$file" || echo "Install unrar first." ;;
        *.7z)             command -v 7z >/dev/null && 7z x "$file" || echo "Install p7zip first." ;;
        *) echo "Cannot extract $file - unknown format"; return 1 ;;
    esac
}

pkg-search() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: pkg-search <package_name>"
        return 1
    fi
    pkg search "$1"
}

mkcd() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: mkcd <directory_name>"
        return 1
    fi
    mkdir -p -- "$1" && cd -- "$1"
}

# Load AI & Android development environments
[[ -f "$HOME/.ai-env" ]] && source "$HOME/.ai-env"
[[ -f "$HOME/.android-env" ]] && source "$HOME/.android-env"
[[ -f "$HOME/.build-aliases.sh" ]] && source "$HOME/.build-aliases.sh"
[[ -f "$HOME/.tool-aliases.sh" ]] && source "$HOME/.tool-aliases.sh"

# Colors from bcat (lightweight, no animation/banner)
[[ -f "$HOME/.bcat/ls_colors.sh" ]] && source "$HOME/.bcat/ls_colors.sh"

# fzf configuration (fd backend + bat/eza mobile-friendly preview + neon colors)
if command -v fzf >/dev/null 2>&1; then
    if command -v fd >/dev/null 2>&1; then
        export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude node_modules'
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules'
    fi

    export FZF_DEFAULT_OPTS="--height 65% --layout=reverse --border=rounded --info=inline --prompt='❯ ' --pointer='▶' --marker='✓' \
--color=bg+:#1f2937,fg+:#ffffff,hl:#39bae6,hl+:#f29718,info:#c2d94c,prompt:#ff7733,pointer:#4cbf99,marker:#ff5f87,spinner:#4cbf99,border:#39bae6,header:#c084fc"

    if command -v bat >/dev/null 2>&1; then
        export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:80 {} 2>/dev/null || ls -la {}' --preview-window=down:45%:wrap"
    fi
    if command -v eza >/dev/null 2>&1; then
        export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}' --preview-window=down:45%:wrap"
    fi

    [[ -f "$PREFIX/share/fzf/key-bindings.zsh" ]] && source "$PREFIX/share/fzf/key-bindings.zsh"
    [[ -f "$PREFIX/share/fzf/completion.zsh" ]] && source "$PREFIX/share/fzf/completion.zsh"

    # Quick fzf helpers
    ff() {
        local file
        file=$(fzf --preview 'bat --color=always --style=numbers --line-range=:80 {} 2>/dev/null || ls -la {}' --preview-window=down:45%:wrap) || return
        [[ -n "$file" ]] && ${EDITOR:-nano} "$file"
    }
    fcd() {
        local dir
        dir=$(eval "${FZF_ALT_C_COMMAND:-find . -maxdepth 4 -type d}" 2>/dev/null | fzf --preview 'eza --tree --level=2 --color=always --icons=always {} 2>/dev/null' --preview-window=down:45%:wrap) || return
        [[ -n "$dir" ]] && cd "$dir"
    }
fi

# zoxide configuration (smart cd: z <folder> & zi interactive fzf jump, cached for fast startup)
if command -v zoxide >/dev/null 2>&1; then
    export _ZO_FZF_OPTS="$FZF_DEFAULT_OPTS --preview 'eza --tree --level=2 --color=always --icons=always {2..} 2>/dev/null' --preview-window=down:45%:wrap"
    _zoxide_cache="$HOME/.cache/zoxide_init.zsh"
    if [[ ! -f "$_zoxide_cache" || "$PREFIX/bin/zoxide" -nt "$_zoxide_cache" ]]; then
        mkdir -p "$HOME/.cache"
        zoxide init zsh > "$_zoxide_cache"
    fi
    source "$_zoxide_cache"
    unset _zoxide_cache
fi

# Zsh Autosuggestions (tuned for speed & smooth pasting on Termux)
ZSH_AUTOSUGGEST_STRATEGY=(history)
ZSH_AUTOSUGGEST_USE_ASYNC=1
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=244'
if [[ -f "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
    bindkey '^ ' autosuggest-accept
fi

# Zsh Syntax Highlighting (must be sourced last)
if [[ -f "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Animated Logo + Fastfetch startup banner (runs once per interactive terminal session)
if [[ -t 1 && -z "${__BANNER_SHOWN:-}" && -f "$HOME/.config/fastfetch/startup_banner.py" ]]; then
    __BANNER_SHOWN=1
    BANNER_SHELL="zsh" python3 "$HOME/.config/fastfetch/startup_banner.py"
fi

# Modern CLI aliases
alias ls="eza --icons"
alias ll="eza -la --icons --git"
alias cat="bat --paging=never"
alias reload="source ~/.zshrc"
alias dl="aria2c -x 16 -s 16"
alias serve="miniserve --upload-files /sdcard/Download"
alias df="duf"

# Quick kernel, SELinux & root modules check
kcheck() {
    printf '\033[1;36m=== Kernel ===\033[0m\n'
    uname -r
    printf '\n\033[1;33m=== SELinux ===\033[0m\n'
    su -c getenforce 2>/dev/null || echo "Unavailable (root/su required)"
    printf '\n\033[1;35m=== /data/adb/modules ===\033[0m\n'
    su -c 'ls /data/adb/modules' 2>/dev/null || echo "Unavailable (root/su required or directory missing)"
}

# Download audio MP3 (best quality) to /sdcard/Music
dlmp3() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: dlmp3 <url> [extra_yt_dlp_args...]"
        return 1
    fi
    yt-dlp -x --audio-format mp3 --audio-quality 0 -o "/sdcard/Music/%(title)s.%(ext)s" "$@"
}

# Download video MP4 (<=1080p) to /sdcard/Download
dlmp4() {
    if [[ -z "${1:-}" ]]; then
        echo "Usage: dlmp4 <url> [extra_yt_dlp_args...]"
        return 1
    fi
    yt-dlp -f "bestvideo[height<=1080]+bestaudio/best[height<=1080]" --merge-output-format mp4 -o "/sdcard/Download/%(title)s.%(ext)s" "$@"
}

# Backup Termux dotfiles into ~/dotfiles, commit changes, and auto-push if origin remote exists
syncdot() {
    (
        set -e
        local d="$HOME/dotfiles"
        mkdir -p "$d/termux" "$d/themes" "$d/fastfetch"
        [[ -f "$HOME/.zshrc" ]] && cp "$HOME/.zshrc" "$d/zshrc"
        [[ -f "$HOME/.tool-aliases.sh" ]] && cp "$HOME/.tool-aliases.sh" "$d/tool-aliases.sh"
        [[ -f "$HOME/.build-aliases.sh" ]] && cp "$HOME/.build-aliases.sh" "$d/build-aliases.sh"
        [[ -f "$HOME/.termux-aliases.md" ]] && cp "$HOME/.termux-aliases.md" "$d/termux-aliases.md"
        [[ -f "$HOME/.termux/termux.properties" ]] && cp "$HOME/.termux/termux.properties" "$d/termux/termux.properties"
        [[ -f "$HOME/.oh-my-zsh/custom/themes/okta.zsh-theme" ]] && cp "$HOME/.oh-my-zsh/custom/themes/okta.zsh-theme" "$d/themes/okta.zsh-theme"
        [[ -f "$HOME/.config/fastfetch/config.jsonc" ]] && cp "$HOME/.config/fastfetch/config.jsonc" "$d/fastfetch/config.jsonc"
        [[ -f "$HOME/.config/fastfetch/logo.txt" ]] && cp "$HOME/.config/fastfetch/logo.txt" "$d/fastfetch/logo.txt"
        [[ -f "$HOME/.config/fastfetch/startup_banner.py" ]] && cp "$HOME/.config/fastfetch/startup_banner.py" "$d/fastfetch/startup_banner.py"

        cd "$d"
        [[ -d .git ]] || git init
        git add -A
        if git diff --cached --quiet; then
            echo "Dotfiles sudah up-to-date!"
            return 0
        fi
        git commit -m "update dotfiles $(date +%Y-%m-%d_%H:%M)"
        if git remote get-url origin >/dev/null 2>&1; then
            git push && echo "Dotfiles berhasil di-push ke origin!"
        else
            echo "Dotfiles siap di-push!"
        fi
    )
}
