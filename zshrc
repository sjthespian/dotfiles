# Read zsh aliases and functions
[[ -f ~/.zsh_functions ]] && . ~/.zsh_functions
[[ -f ~/.zsh_aliases ]] && . ~/.zsh_aliases

# Add user bin and /usr/local to beginning of path
prepend PATH /usr/local/sbin:/usr/local/bin
prepend PATH ~/.local/bin
prepend PATH $HOME/bin
export PATH

# Done unless this is an interactive shell
INTERACTIVE=
if [[ -o login || -o interactive ]]; then
  INTERACTIVE=1
fi
[ -z "$INTERACTIVE" ] && return

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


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

## If zinit installed use that, otherwise omz
##   install with `brew install zinit`
##        or `bash -c "$(curl --fail --show-error --silent --location https://raw.githubusercontent.com/zdharma-continuum/zinit/HEAD/scripts/install.sh)"`
#if [ -e  $(brew --prefix)/opt/zinit/zinit.zsh ]; then
#  source $(brew --prefix)/opt/zinit/zinit.zsh
#else
#  # Path to your oh-my-zsh installation.
#  export ZSH="$HOME/.oh-my-zsh"
#fi

# Set name of the theme to load --- or random
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="agnoster"
# Only setup Powerlevel10K if starship not available
if (( ! $+commands[starship] )); then
    echo "NOTE: starship not installed!"
    echo -e "\tinstall with \"brew install starship\" or \"curl -sS https://starship.rs/install.sh | sudo sh\""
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

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
# Use zinit if it exists, otherwise omz
if typeset -f zinit > /dev/null; then
    zinit light-mode for \
      zdharma-continuum/zinit-annex-as-monitor \
      zdharma-continuum/zinit-annex-bin-gem-node \
      zdharma-continuum/zinit-annex-patch-dl \
      zdharma-continuum/zinit-annex-rust

    zinit snippet OMZL::git.zsh          # Git aliases and functions
    zinit snippet OMZL::directories.zsh  # .. / ... / take (mkdir + cd)
    zinit snippet OMZL::theme-and-appearance.zsh  # Terminal title, ls colors
    zinit snippet OMZL::async_prompt.zsh # Non-blocking git status in prompt

    zinit snippet OMZP::battery
    zinit snippet OMZP::emacs
    zinit snippet OMZP::gcloud
    zinit snippet OMZP::git
    #zinit snippet OMZP::github	        # depricated
    zinit snippet OMZP::gh
    zinit snippet OMZP::gpg-agent
    zinit snippet OMZP::iterm2
    zinit snippet OMZP::rsync
    zinit snippet OMZP::sudo
    zinit snippet OMZP::tmux
    zinit snippet OMZP::zsh-autosuggestions
else
  plugins=(battery emacs gcloud git github gpg-agent iterm2 rsync sudo tmux zsh-autosuggestions)
fi

# Only install plugins if the software exists
if (( $+commands[ansible] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::ansible
  else
    plugins+=(ansible)
  fi
fi
if (( $+commands[brew] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::brew
  else
    plugins+=(brew)
  fi
fi
if (( $+commands[docker] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::docker
    zinit snippet OMZP::docker-compose
  else
    plugins+=(docker docker-compose)
  fi
fi
# Use official auto-completion for vault
# This only needs to be run once, it adds the two lines at the end
#if (( $+commands[vault] )); then
#  vault -autocomplete-install
#fi
#if (( $+commands[knife] )); then
#  if typeset -f zinit > /dev/null; then
#    zinit snippet OMZP::knife
#    zinit snippet OMZP::kitchen
#  else
#    plugins+=(knife kitchen)
#  fi
#fi
if (( $+commands[kubectl] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::helm
  else
    plugins+=(kubectl helm)
  fi
fi
if (( $+commands[microk8s] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::microk8s
  else
    plugins+=(microk8s)
    alias kubectl="microk8s.kubectl"
  fi
fi
if (( $+commands[aws] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::aws
  else
    plugins+=(aws)
  fi
fi
if (( $+commands[terraform] )); then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::terraform
  else
    plugins+=(terraform)
  fi
fi
if grep 'ID=ubuntu' /etc/os-release > /dev/null 2>&1; then
  if typeset -f zinit > /dev/null; then
    zinit snippet OMZP::systemd
    zinit snippet OMZP::ubuntu
  else
    plugins+=(systemd ubuntu)
  fi
fi
#if [ -d ~/.pyenv ]; then
#  ZSH_PYENV_QUIET=true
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

if typeset -f zinit > /dev/null; then
  :
else
  # NOTE: zsh-syntax-hilighting must be the last plugin
  plugins+=(zsh-syntax-highlighting)
  . $ZSH/oh-my-zsh.sh
fi

if (( $+commands[vault] )); then
  # Added by vault -autocomplete-install
  autoload -U +X bashcompinit && bashcompinit
  complete -o nospace -C /usr/local/bin/vault vault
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

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh" || true

# To customize prompt, run `p10k configure` or edit ~/.zshrc.d/99-p10k.zsh.
[[ ! -f ~/.zshrc.d/99-p10k.zsh ]] || source ~/.zshrc.d/99-p10k.zsh

export PATH="$PATH:$HOME/.local/bin"

# Set up starship if available
if (( $+commands[starship] )); then
    # To use, "brew install starship" or "curl -sS https://starship.rs/install.sh | sh"
    # set up .config/starship.toml if not already there: "starship preset catppuccin-powerline -o ~/.config/starship.toml"
    # Add a "nerd font": https://www.nerdfonts.com/
    eval "$(starship init zsh)"
fi
