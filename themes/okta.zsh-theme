# OKTA Modern 2-Line Pill Theme for Zsh + Nerd Font (Termux, Arch, Linux & macOS)
setopt PROMPT_SUBST

# Auto-detect platform glyph once at theme load
__okta_detect_icon() {
    if [[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *"com.termux"* ]]; then
        printf ''
    elif [[ -f /etc/arch-release ]]; then
        printf '󰣇'
    elif [[ "$(uname -s)" == "Darwin" ]]; then
        printf ''
    else
        printf ''
    fi
}
__OKTA_ICON="$(__okta_detect_icon)"
__OKTA_LABEL="${OKTA_PROMPT_USER:-okta}"

# Track command start time to show duration for commands >= 2s
__okta_preexec() {
    __okta_cmd_start=$EPOCHSECONDS
}

__okta_git_segment() {
    # Fast pure-zsh check: walk up to see if inside a git repo (0ms outside git)
    local dir="$PWD" git_dir=""
    while [[ "$dir" != "/" && -n "$dir" ]]; do
        if [[ -e "$dir/.git" ]]; then
            git_dir="$dir/.git"
            break
        fi
        dir="${dir:h}"
    done
    [[ -z "$git_dir" ]] && return

    local branch="" dirty=""
    branch=$(command git symbolic-ref --short -q HEAD 2>/dev/null || command git rev-parse --short -q HEAD 2>/dev/null)
    [[ -z "$branch" ]] && return

    # Fast dirty indicator (staged/unstaged tracked changes)
    if ! command git diff-index --quiet HEAD -- 2>/dev/null; then
        dirty=" %F{214}●%f"
    fi

    # Soft amber/magenta pill for git branch
    printf '%%F{238}─%%f%%F{236}%%K{236}%%B%%F{177}  %s%s %%b%%k%%F{236}%%f' "$branch" "$dirty"
}

__okta_venv_segment() {
    [[ -z "${VIRTUAL_ENV:-}" ]] && return
    local name="${VIRTUAL_ENV:t}"
    printf '%%F{238}─%%f%%F{236}%%K{236}%%F{114}  %s %%k%%F{236}%%f' "$name"
}

__okta_precmd() {
    local last_status=$?
    local elapsed=""

    if [[ -n "${__okta_cmd_start:-}" ]]; then
        local diff=$(( EPOCHSECONDS - __okta_cmd_start ))
        unset __okta_cmd_start
        if (( diff >= 2 )); then
            elapsed="%F{244}${diff}s %f"
        fi
    fi

    # Add breathing room between commands (skip on very first prompt after banner)
    if [[ -n "${__okta_prompt_ready:-}" ]]; then
        print ""
    else
        __okta_prompt_ready=1
    fi

    local git_seg="$(__okta_git_segment)"
    local venv_seg="$(__okta_venv_segment)"

    # Status indicator on line 2 + right prompt
    local arrow_color status_rprompt
    if (( last_status == 0 )); then
        arrow_color="%F{48}"
        status_rprompt="${elapsed}%F{240}%*%f"
    else
        arrow_color="%F{203}"
        status_rprompt="${elapsed}%B%F{203}✘ ${last_status}%b %F{240}%*%f"
    fi

    # Line 1: ╭─ [ user pill ]─[ path pill ]─[ git pill ]
    local p_user="%F{39}%K{39}%B%F{232} ${__OKTA_ICON} ${__OKTA_LABEL} %b%k%F{39}%f"
    local p_dir="%F{237}%K{237}%B%F{87}  %3~ %b%k%F{237}%f"

    PROMPT="%F{238}╭─%f${p_user}%F{238}─%f${p_dir}${git_seg}${venv_seg}
%F{238}╰─%f%B${arrow_color}❯%b%f "

    RPROMPT="${status_rprompt}"
}

zmodload zsh/datetime 2>/dev/null
autoload -Uz add-zsh-hook
add-zsh-hook preexec __okta_preexec
add-zsh-hook precmd __okta_precmd
