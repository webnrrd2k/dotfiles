# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# path_prepend DIR...
#   Put the DIRs at the front of PATH, in the order given, skipping any that
#   are already in PATH. Keeps nested shells from piling up duplicates.
path_prepend() {
    local i d
    for (( i = $#; i >= 1; i-- )); do
        d=${!i}
        case ":$PATH:" in
            *":$d:"*) ;;
            *) PATH="$d${PATH:+:$PATH}" ;;
        esac
    done
    export PATH
}

# User specific environment
path_prepend "$HOME/.local/bin" "$HOME/bin" "$HOME/.cargo/bin"

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc
. "$HOME/.deno/env"
source "$HOME"/.local/share/bash-completion/completions/deno.bash

if [ "$USER" == "root" ]; then
    # Change background to dark red for root user
    printf "\e]11;#440000\e\\"
elif [ "$USER" == "claudeuser" ]; then
    # Change background to dark blue for specific user
    printf "\e]11;#000044\e\\"
fi

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

case ":$PATH:" in
    *:"$HOME/.juliaup/bin":*)
        ;;

    *)
        export PATH=$HOME/.juliaup/bin${PATH:+:${PATH}}
        ;;
esac

# <<< juliaup initialize <<<

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$("$HOME/miniconda3/bin/conda" 'shell.bash' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
        . "$HOME/miniconda3/etc/profile.d/conda.sh"
    else
        export PATH="$HOME/miniconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

path_prepend "$HOME/.config/emacs/bin"

# Nautilus folder stack from bash
[ -f ~/.local/share/nautilus-folder-stack/fstack.bash ] && . ~/.local/share/nautilus-folder-stack/fstack.bash

# opencode
path_prepend "$HOME/.opencode/bin"
