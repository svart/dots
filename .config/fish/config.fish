starship init fish | source

alias gst="git status"
alias gd="git diff"
alias ls="lsd"
alias ll="lsd -l"
alias vim="nvim"
alias task="pkms task"

alias hr 'history --merge'  # read and merge history from disk

#delete word by Alt-Backspace
bind \e\x7f backward-kill-word

function vterm_printf;
    if begin; [  -n "$TMUX" ]  ; and  string match -q -r "screen|tmux" "$TERM"; end
        # tell tmux to pass the escape sequences through
        printf "\ePtmux;\e\e]%s\007\e\\" "$argv"
    else if string match -q -- "screen*" "$TERM"
        # GNU screen (screen, screen-256color, screen-256color-bce)
        printf "\eP\e]%s\007\e\\" "$argv"
    else
        printf "\e]%s\e\\" "$argv"
    end
end

function vterm_prompt_end;
    vterm_printf '51;A'(whoami)'@'"$hostname"':'(pwd)
end

functions --copy fish_prompt vterm_old_fish_prompt

function fish_prompt --description 'Write out the prompt; do not replace this. Instead, put this at end of your file.'
    # Remove the trailing newline from the original prompt. This is done
    # using the string builtin from fish, but to make sure any escape codes
    # are correctly interpreted, use %b for printf.
    printf "%b" (string join "\n" (vterm_old_fish_prompt))
    vterm_prompt_end
end

function fish_title
    echo "$hostname"
    echo ":"
    prompt_pwd
end

set fish_greeting ""

set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -gx MANROFFOPT -c
set -gx FZF_DEFAULT_OPTS '--preview="bat --color=always --style=numbers --line-range=:500 {}"'

# Default autosuggestion color is brblack, which the terminal palette renders teal-ish
set -g fish_color_autosuggestion 888888
# Default params are cyan, which the terminal palette renders greenish
# Backup color 5f87ff, 5f7fc4
set -g fish_color_param 5f87ff
set -g fish_color_valid_path 5f87ff --underline

fish_add_path --global /home/svart/.opencode/bin
fish_add_path --global "$HOME/work/ohos-toolchain/command-line-tools/sdk/default/openharmony/toolchains"

direnv hook fish | source
