export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.opencode/bin:$HOME/.local/bin:$PATH"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" && \
        print -P "%F{33} %F{34}Installation successful.%f%b" || \
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust

ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"

command_not_found_handler() {
 printf "%s%s? idk what is it\n" "$acc" "$0" >&2
    return 127
}

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

zinit ice depth "1"
zinit light romkatv/powerlevel10k
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-completions
zinit light Aloxaf/fzf-tab

zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::command-not-found

autoload -Uz compinit && compinit

zinit cdreplay -q

# History
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

eval "$(fzf --zsh)"
eval "$(zoxide init --cmd cd zsh)"
export PATH="/home/makesomelayouts//.config/herd-lite/bin:$PATH"
export PHP_INI_SCAN_DIR="/home/makesomelayouts/.config/herd-lite/bin:$PHP_INI_SCAN_DIR"
export MANPAGER='nvim +Man!'
export EDITOR=nvim
export VISUAL=nvim
export QT_QPA_PLATFORMTHEME=qt5ct

if [ -f '/home/makesomelayouts/sourcecraft/path.zsh.inc' ]; then source '/home/makesomelayouts/sourcecraft/path.zsh.inc'; fi
if [ -f '/home/makesomelayouts/sourcecraft/completion.zsh.inc' ]; then source '/home/makesomelayouts/sourcecraft/completion.zsh.inc'; fi

export SUDO_PROMPT="root access, password: "

alias music="(elisa > /dev/null 2>&1 &)"
alias cat="bat --theme=base16"
alias 'ls -a'='eza --icons=always --color=always -a'
alias ls='eza --color=always --icons=always'
alias ll='eza --icons=always --color=always -la'
alias c='clear'
alias py='python3'
alias anime='ani-cli'
alias live='live-server'
alias lg='lazygit'
alias ai='opencode'
alias ai2='src code'
alias matrix='unimatrix'
alias volume='cava'
alias lava='lavat'
alias htop='btop'
alias monitor='btop'

bindkey '^[[1;5C' forward-word      # Ctrl + ⬆️
bindkey '^[[1;5D' backward-word     # Ctrl + ⬅️
bindkey '^[[1;3C' forward-word      # Alt + ➡️
bindkey '^[[1;3D' backward-word     # Alt + ⬅️
bindkey '^[[A' beginning-of-line    # ⬆️
bindkey '^[[B' end-of-line          # ⬇️
bindkey '^[[1;5A' beginning-of-line # Ctrl + ⬆️
bindkey '^[[1;5B' end-of-line       # Ctrl + ⬇️

bindkey -v
export KEYTIMEOUT=1
