# ========================================================
# Termux Tool Aliases & Helpers
# Loaded by ~/.zshrc (edit quickly with: aliases-edit)
# View full cheat-sheet with: aliases  (or: myalias)
# ========================================================

# --- 1. File, Search & Archive ---
alias lt="eza --tree --level=2 --icons"
alias lt3="eza --tree --level=3 --icons"
alias batp="bat"
alias s="rg --smart-case"
alias f="fd"
alias nc="ncdu"
alias z7="7zz a"
alias x7="7zz x"
alias zs="zstd -T0"
alias uzs="zstd -d"

# Yazi wrapper: cd to the last visited directory on exit
y() {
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
alias bt="su -c btop"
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
alias bw='su -c "$HOME/.cargo/bin/bandwhich"'
alias req="http"
alias j="jq ."
alias bench="hyperfine"
alias loc="tokei"

# --- 4. Media & Downloader ---
alias yt='yt-dlp -f "bv*+ba/b" --merge-output-format mp4 -o "/sdcard/Download/%(title)s.%(ext)s"'
alias ytmp3='yt-dlp -x --audio-format mp3 --audio-quality 0 -o "/sdcard/Download/%(title)s.%(ext)s"'
alias sp='spotdl download --output "/sdcard/Download/{artists} - {title}.{output-ext}"'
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
alias mdb-start='mariadbd-safe --datadir="$PREFIX/var/lib/mysql" &'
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
    local file="$HOME/.termux-aliases.md"
    if command -v glow >/dev/null 2>&1; then
        glow -p "$file"
    elif command -v bat >/dev/null 2>&1; then
        bat "$file"
    else
        command cat "$file"
    fi
}
alias myalias="aliases"
alias aliases-raw='bat --paging=never "$HOME/.termux-aliases.md"'
alias aliases-edit='micro "$HOME/.tool-aliases.sh"'
