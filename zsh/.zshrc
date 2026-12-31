# To enable profiling of zsh startup. Make sure to also uncomment the last line too
# zmodload zsh/zprof
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

for file in ~/.{aliases,exports,zsh/.antidote/antidote.zsh,functions,extra}; do
		[ -r "$file" ] && [ -f "$file" ] && source "$file";

done;
unset file;

if type brew &>/dev/null
then
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
fi
#
# Load Git Completion by appending function lookup
fpath=($HOME/.zsh $fpath)
fpath+=~/.zfunc

# Add asdf completions
fpath=(${ASDF_DATA_DIR:-$HOME/.asdf}/completions $fpath)

# Autocomplete
autoload -Uz compinit
autoload -Uz bashcompinit
if [[ -z $HOME/.cache/zsh/zcompdump-$ZSH_VERSION ]]; then
    compinit -d "$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
else
    compinit -C;
fi;

bashcompinit

autoload -Uz promptinit

# Set history autocomplete
# history setup
autoload -Uz history-search-end
HISTFILE=$HOME/.zhistory
SAVEHIST=1000
HISTSIZE=999
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
setopt share_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_verify
bindkey '^[[A' history-substring-search-up
bindkey '^[OA' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[OB' history-substring-search-down
# Bind keys for Vim mode
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

bindkey -v

# Detect which `ls` flavor is in use
if ls --color > /dev/null 2>&1; then # GNU `ls`
    colorflag="--color"
else # OS X `ls`
    colorflag="-G"
fi

# Always use color output for `ls`
alias ls="command ls ${colorflag}"

# IP addresses
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias localip="ipconfig getifaddr en0"
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

# Forces TMUX into 256 color mode
alias ll="ls -la"

# Add k8s Completion
if (( $+commands[kubectl] )); then
    source <(kubectl completion zsh)
fi

# Add .local/bin to PATH
# Add kubectl Krew to path
export PATH="$HOME/.local/bin:${KREW_ROOT:-$HOME/.krew}/bin:$PATH"


# Don't close shell when hitting CTRL D
set -o ignoreeof

# NVM
# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion


# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
# __conda_setup="$('/Users/gallor/miniconda3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
# if [ $? -eq 0 ]; then
#     eval "$__conda_setup"
# else
#     if [ -f "/Users/gallor/miniconda3/etc/profile.d/conda.sh" ]; then
#         . "/Users/gallor/miniconda3/etc/profile.d/conda.sh"
#     else
#         export PATH="/Users/gallor/miniconda3/bin:$PATH"
#     fi
# fi
# unset __conda_setup
# <<< conda initialize <<<

# Fzf
[ -f ${HOME}/.fzf.zsh ] && source ~/.fzf.zsh
[ -f ${ZDOTDIR:-$FZF_PATH}/shell/completion.zsh ] && source ${ZDOTDIR:-$FZF_PATH}/shell/completion.zsh
[ -f ${ZDOTDIR:-$FZF_PATH}/shell/key-bindings.zsh ] && source ${ZDOTDIR:-$FZF_PATH}/shell/key-bindings.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ${ZDOTDIR:-$HOME}/.p10k.zsh ]] || source ${ZDOTDIR:-$HOME}/.p10k.zsh


# . /home/gallor/.cli_completions/ws-complete.zsh

if [ -d "$HOME/mambaforge" ]; then
    # >>> conda initialize >>>
    # !! Contents within this block are managed by 'conda init' !!
    __conda_setup="$('$HOME/mambaforge/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        if [ -f "$HOME/mambaforge/etc/profile.d/conda.sh" ]; then
            . "$HOME/mambaforge/etc/profile.d/conda.sh"
        else
            export PATH="$HOME/mambaforge/bin:$PATH"
        fi
    fi
    unset __conda_setup

    if [ -f "$HOME/mambaforge/etc/profile.d/mamba.sh" ]; then
        . "$HOME/mambaforge/etc/profile.d/mamba.sh"
    fi
elif [ -d "$HOME/micromamba" ]; then
    # >>> mamba initialize >>>
    # !! Contents within this block are managed by 'mamba shell init' !!
    export MAMBA_EXE="$HOME/.local/bin/micromamba";
    export MAMBA_ROOT_PREFIX="$HOME/micromamba";
    __mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__mamba_setup"
    else
        alias micromamba="$MAMBA_EXE"  # Fallback on help from micromamba activate
    fi
    alias mic="$MAMBA_EXE"
    unset __mamba_setup
fi


antidote load
# Auto complete while typing
zstyle '*:compinit' arguments -D -i -u -C -w
# Case insensitive directory completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
# Git completion
zstyle ':completion:*:*:git:*' script ~/.git-completion.bash, fzf-search-display true
zstyle ':completion:*:*:git:*' fzf-search-display true
# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enable group support
# NOTE: don't use escape sequences here, fzf-tab will ignore them
zstyle ':completion:*:descriptions' format '[%d]'
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# Cache completion
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/.zcompcache"
# Fzf-tab enabled for everything
zstyle ':completion:*' fzf-search-display true
zstyle ':completion:*' group-name ''
# preview directory's content with eza when completing cd

zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
# custom fzf flags
# NOTE: fzf-tab does not follow FZF_DEFAULT_OPTS by default
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
# To make fzf-tab follow FZF_DEFAULT_OPTS.
# NOTE: This may lead to unexpected behavior since some flags break this plugin. See Aloxaf/fzf-tab#455.
zstyle ':fzf-tab:*' use-fzf-default-opts yes
# switch group using `<` and `>`
zstyle ':fzf-tab:*' switch-group '<' '>'
# pop up menu
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
zstyle ':fzf-tab:*' popup-min-size 75 15

lazyload nvm -- "source ~/.nvm/nvm.sh"


# Claude Code: clean up the per-pane tmux status/notification temp files on exit.
# update-tmux.sh writes /tmp/claude-{status,tools,ctx-hist}-$TMUX_PANE; remove
# them when claude exits so a stale label/sparkline doesn't linger in this pane.
# Only define the wrapper when claude is actually installed, so the shell is
# unaffected on machines without it.
if (( $+commands[claude] )); then
  claude() {
    command claude "$@"
    local ret=$?
    if [[ -n "$TMUX_PANE" ]]; then
      rm -f "/tmp/claude-status-${TMUX_PANE}" \
            "/tmp/claude-tools-${TMUX_PANE}" \
            "/tmp/claude-ctx-hist-${TMUX_PANE}"
      tmux set-option -uw @claude_state 2>/dev/null
      tmux set-option -uw @claude_type 2>/dev/null
    fi
    return $ret
  }
fi


# Use this in conjunction with the top profiling line
# zprof

# Unload Zephyr trash utility
unfunction trash 2>/dev/null

# bun completions
[ -s "/home/gallor/.bun/_bun" ] && source "/home/gallor/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export ASDF_DATA_DIR="$HOME/.asdf"
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$BUN_INSTALL/bin:$PATH"
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/gallor/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions
export PATH=/opt/homebrew/opt/trash-cli/bin:$PATH
