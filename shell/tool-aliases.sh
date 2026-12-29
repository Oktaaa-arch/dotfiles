# ========================================================
# Portable CLI Tool Aliases & Helpers (Termux / Linux / macOS)
# Loaded by ~/.zshrc (edit quickly with: aliases-edit)
# View full cheat-sheet with: aliases  (or: myalias)
# ========================================================

__dl_dir="$HOME/Downloads"
if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
    __dl_dir="/sdcard/Download"
fi

# --- 1. File, Search & Archive ---
command -v eza >/dev/null 2>&1 && alias lt="eza --tree --level=2 --icons" && alias lt3="eza --tree --level=3 --icons"
if command -v bat >/dev/null 2>&1; then
    alias batp="bat"
elif command -v batcat >/dev/null 2>&1; then
    alias batp="batcat"
fi
command -v rg >/dev/null 2>&1 && alias s="rg --smart-case"
if command -v fd >/dev/null 2>&1; then
    alias f="fd"
elif command -v fdfind >/dev/null 2>&1; then
    alias f="fdfind"
fi
command -v ncdu >/dev/null 2>&1 && alias nc="ncdu"
if command -v 7zz >/dev/null 2>&1; then
    alias z7="7zz a"
    alias x7="7zz x"
elif command -v 7z >/dev/null 2>&1; then
    alias z7="7z a"
    alias x7="7z x"
fi
command -v zstd >/dev/null 2>&1 && alias zs="zstd -T0" && alias uzs="zstd -d"

# Yazi wrapper: cd to the last visited directory on exit
y() {
    if ! command -v yazi >/dev/null 2>&1; then
        echo "yazi belum terpasang."
        return 1
    fi
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# --- 2. Terminal, Editor, Git & System ---
alias m="micro"
alias lg="lazygit"
alias tm="tmux"
alias tma="tmux attach || tmux new -s main"
alias tml="tmux ls"
if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
    alias bt="su -c btop"
else
    alias bt="btop"
fi
alias psx="procs"
alias ffetch="fastfetch"
alias h="tldr"
alias md="glow -p"
alias ghr="gh repo"
alias ghpr="gh pr"
alias ghi="gh issue"
alias ghst="gh auth status"
alias cron-edit="crontab -e"
alias cron-ls="crontab -l"

# --- 3. Network, API & Benchmark ---
alias scan="nmap -sV -T4"
alias scanfast="nmap -F -T4"
alias trace="mtr"
alias pingg="gping 1.1.1.1"
alias dns="dig +short"
if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
    alias bw='su -c "$HOME/.cargo/bin/bandwhich"'
else
    alias bw='sudo bandwhich'
fi
alias req="http"
alias j="jq ."
alias bench="hyperfine"
alias loc="tokei"

# --- 4. Media & Downloader ---
alias yt="yt-dlp -f \"bv*+ba/b\" --merge-output-format mp4 -o \"${__dl_dir}/%(title)s.%(ext)s\""
alias ytmp3="yt-dlp -x --audio-format mp3 --audio-quality 0 -o \"${__dl_dir}/%(title)s.%(ext)s\""
alias sp="spotdl download --output \"${__dl_dir}/{artists} - {title}.{output-ext}\""
alias sc="scdl -l"
alias play="mpv"
alias playa="mpv --no-video"
alias ffm="ffmpeg -hide_banner"
alias img="chafa"

# --- 5. Dev & Database ---
alias py="python3"
alias sq="sqlite3"
alias lcli="litecli"
alias mdb="mariadb"
alias mcli="mycli"
[[ -n "${PREFIX:-}" ]] && alias mdb-start='mariadbd-safe --datadir="$PREFIX/var/lib/mysql" &'
alias pd="proot-distro"
alias pdl="proot-distro list"
alias uvi='uv tool install --python "$(which python3)" --python-preference only-system'
alias uvl="uv tool list"

# --- 6. Fun / Flexing ---
alias matrix="cmatrix -b -C cyan"
alias clock="tty-clock -c -C 6 -s"
alias bonsai="cbonsai -l -i"
alias viz="cava"

# --- 7. Alias Reference Cheat-Sheet Viewer ---
aliases() {
    python3 "$HOME/.config/aliases_view.py" "$@"
}
alias myalias="aliases"
if command -v bat >/dev/null 2>&1; then
    alias aliases-raw='bat --paging=never "$HOME/.termux-aliases.md"'
elif command -v batcat >/dev/null 2>&1; then
    alias aliases-raw='batcat --paging=never "$HOME/.termux-aliases.md"'
else
    alias aliases-raw='cat "$HOME/.termux-aliases.md"'
fi
if command -v micro >/dev/null 2>&1; then
    alias aliases-edit='micro "$HOME/.tool-aliases.sh"'
else
    alias aliases-edit='${EDITOR:-nano} "$HOME/.tool-aliases.sh"'
fi

unset __dl_dir
