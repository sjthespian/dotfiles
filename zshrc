# Uncomment this and the last line in the file to profile zsh startup
#zmodload zsh/zprof

# Read zsh aliases and functions
[[ -f ~/.zsh_functions ]] && . ~/.zsh_functions
[[ -f ~/.zsh_aliases ]] && . ~/.zsh_aliases

# Add user bin and /usr/local to beginning of path
prepend PATH /usr/local/sbin:/usr/local/bin
prepend PATH ~/.local/bin
prepend PATH $HOME/bin
export PATH

# Force emacs bindings
bindkey -e

# Done unless this is an interactive shell
INTERACTIVE=
if [[ -o login || -o interactive ]]; then
  INTERACTIVE=1
fi
[ -z "$INTERACTIVE" ] && return

# Load additional bash init files
_load_zshrc_d

# Install and init zinit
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
### End of Zinit's installer chunk

# Set name of the theme to load --- or random
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="agnoster"
# Only setup Powerlevel10K if starship not available
if (( ! $+commands[starship] )); then
    #echo "NOTE: starship not installed!"
    #echo -e "\tinstall with \"brew install starship\" or \"curl -sS https://starship.rs/install.sh | sudo sh\""
    # PowerLevel10K setup - https://github.com/romkatv/powerlevel10k
    if [ -e $ZSH_CUSTOM/themes/powerlevel10k ]; then
      ZSH_THEME="powerlevel10k/powerlevel10k"
      POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
    fi
fi

# Set list of themes to pick from when loading at random
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# Caution: this setting can cause issues with multiline prompts (zsh 5.7.1 and newer seem to work)
# See https://github.com/ohmyzsh/ohmyzsh/issues/5765
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
HIST_STAMPS="yyyy-mm-dd"

# Set '-CC' option for iTerm2 tmux integration
#ZSH_TMUX_ITERM2=true

# Use zinit to load plugins
zinit wait lucid for \
  zdharma-continuum/zinit-annex-as-monitor \
  zdharma-continuum/zinit-annex-bin-gem-node \
  zdharma-continuum/zinit-annex-patch-dl \
  zdharma-continuum/zinit-annex-rust \
  zsh-users/zsh-history-substring-search \
  zsh-users/zsh-completions \
  OMZL::git.zsh \
  OMZL::directories.zsh \
  OMZL::theme-and-appearance.zsh \
  OMZL::async_prompt.zsh \
  OMZL::history.zsh \
  OMZP::battery \
  OMZP::gcloud \
  OMZP::git \
  OMZP::gh \
  OMZP::gpg-agent \
  OMZP::iterm2 \
  OMZP::rsync \
  OMZP::sudo \
  OMZP::zsh-autosuggestions

  # Make sure we clone the other tmux files
  zinit ice atclone"curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/plugins/tmux/{tmux.extra.conf,tmux.only.conf} -O" atpull"%atclone"
  zinit snippet OMZP::tmux 

# Only install plugins if the software exists
if (( $+commands[ansible] )); then
  zinit wait lucid for \
    OMZP::ansible
fi
if (( $+commands[brew] )); then
  zinit wait lucid for \
    OMZP::brew
fi
if (( $+commands[docker] )); then
  zinit wait lucid for \
    OMZP::docker \
    OMZP::docker-compose
fi
# Use official auto-completion for vault
# This only needs to be run once, it adds the two lines at the end
#if (( $+commands[vault] )); then
#  vault -autocomplete-install
#fi
## Disable knife and kitchen, plugins cannot be loaded
#if (( $+commands[knife] )); then
#  zinit snippet OMZP::knife
#  zinit snippet OMZP::kitchen
#fi
if (( $+commands[kubectl] )); then
  zinit wait lucid for \
    OMZP::helm
fi
if (( $+commands[microk8s] )); then
  zinit wait lucid for \
    OMZP::microk8s
fi
if (( $+commands[aws] )); then
  zinit wait lucid for \
    OMZP::aws
fi
if (( $+commands[terraform] )); then
  zinit wait lucid for \
    OMZP::terraform
fi
if (( $+commands[emacs] )); then
  # Install emacsclient, it isn't in the OMZP::emacs plugin
  zinit ice wait lucid \
    atclone"curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/refs/heads/master/plugins/emacs/emacsclient.sh -o emacsclient.sh && chmod +x emacsclient.sh" \
    atpull"%atclone"
  zinit snippet OMZP::emacs
fi
if grep 'ID=ubuntu' /etc/os-release > /dev/null 2>&1; then
  zinit wait lucid for \
    OMZP::systemd \
    OMZP::ubuntu
fi
#if [ -d ~/.pyenv ]; then
#  ZSH_PYENV_QUIET=true
#  zinit wait lucid for \
#    OMZP::pyenv \
#  plugins+=(pyenv)
#fi

# User configuration

# Bash-like navigation
autoload -U select-word-style
select-word-style bash

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# If set and it exists, add system type specific path
[[ -n "$CONFIG_GUESS" && -d "$HOME/bin/$CONFIG_GUESS" ]] && prepend PATH $HOME/bin/$CONFIG_GUESS

export PATH

if (( $+commands[vault] )); then
  # Added by vault -autocomplete-install
  autoload -U +X bashcompinit && bashcompinit
  complete -o nospace -C $commands[vault] vault
fi

# Use HomeBrew ruby if available
if [[ -f /usr/local/opt/ruby/bin/ruby ]]; then
  prepend PATH /usr/local/opt/ruby/bin:/usr/local/lib/ruby/gems/3.0.0/bin
fi

# Enable history per window
unsetopt inc_append_history
unsetopt share_history

# Fix annoying omyzsh binding
bindkey '\el' down-case-word

# iterm2 shell integration
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh" || true

export PATH="$PATH:$HOME/.local/bin"

# Set up starship if available
if (( $+commands[starship] )); then
    # To use, "brew install starship" or "curl -sS https://starship.rs/install.sh | sh"
    # set up .config/starship.toml if not already there: "starship preset catppuccin-powerline -o ~/.config/starship.toml"
    # Add a "nerd font": https://www.nerdfonts.com/
    eval "$(starship init zsh)"
fi

# Install fzf
if ! (( $+commands[fzf] )); then
  zinit ice from"gh-r" as"program" atclone"./fzf --zsh > init.zsh" atpull"%atclone" src"init.zsh"
  zinit light junegunn/fzf
fi

## Load these after everything else as per the docs
# Someday I might install fzf everywhere....
if (( $+commands[fzf] )); then
  umask 022
  autoload -Uz compinit
  compinit

  # fzf-tab for better tab completion
  zinit light Aloxaf/fzf-tab
  zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
fi
# Fast syntax highlighting and autosuggestions
zinit wait lucid light-mode depth=1 for \
  atinit'zicompinit; zicdreplay' \
    zdharma-continuum/fast-syntax-highlighting \
  zdharma-continuum/history-search-multi-word \
  atload'bindkey "^[[A" history-substring-search-up; \
         bindkey "^[[B" history-substring-search-down;
         bindkey -M emacs '^P' history-substring-search-up; \
         bindkey -M emacs '^N' history-substring-search-down' \
    zsh-users/zsh-history-substring-search \
  zsh-users/zsh-autosuggestions
## END load last

# Uncomment this and the first line in the file to profile zsh startup
#zprof
