# shellcheck shell=bash

# Stop here if the shell is not interactive
[[ $- != *i* ]] && return

#----------------------------------------
# Environment
#----------------------------------------

export PATH="$HOME/.local/bin:$HOME/bin:$HOME/.emacs.d/bin:/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin"
export VISUAL="vim"
export EDITOR="$VISUAL"
export MANPAGER='less --mouse --wheel-lines=3'
export LIBVIRT_DEFAULT_URI='qemu:///system'
export VAGRANT_DEFAULT_PROVIDER=libvirt
export TLCL="$HOME/labs/tlcl/"

# Prevent Ctrl+D from emitting EOF
set -o ignoreeof

#----------------------------------------
# Shell Options
#----------------------------------------

shopt -s autocd cdspell dirspell cdable_vars globstar checkwinsize
shopt -s histappend histverify histreedit

#----------------------------------------
# History
#----------------------------------------

HISTCONTROL=ignoreboth:erasedups
HISTSIZE=100000
HISTFILESIZE=200000
HISTTIMEFORMAT='%F %T '
HISTIGNORE='ls:la:ll:lla:c:clear:exit:tm:v:reset'

# Append each command to the history file immediately, so tmux panes don't overwrite each other
PROMPT_COMMAND='history -a'

#----------------------------------------
# Keybindings
#----------------------------------------

# paste_from_clipboard -- insert Wayland clipboard at the cursor (C-v)
paste_from_clipboard() {
  local clip
  clip=$(wl-paste)
  READLINE_LINE="${READLINE_LINE:0:$READLINE_POINT}$clip${READLINE_LINE:$READLINE_POINT}"
  READLINE_POINT=$((READLINE_POINT + ${#clip}))
}
bind -x '"\C-v": paste_from_clipboard'

# Free C-v (paste above) and C-s (forward history search) from the terminal
stty lnext undef
stty -ixon

#----------------------------------------
# Completion
#----------------------------------------

[[ -f "$HOME/.bash_completion/alacritty" ]] && source "$HOME/.bash_completion/alacritty"
[[ -f /usr/share/bash-completion/completions/git ]] && source /usr/share/bash-completion/completions/git

# Git completion for the dotfiles alias
__git_complete dots __git_main

#----------------------------------------
# Aliases
#----------------------------------------

# Core
alias ls='ls --color=auto'
alias la='ls -a'
alias ll='ls -l'
alias lla='ls -la'
alias grep='grep --color=auto'
alias b='bat'
alias zt='zathura'
alias ipb='ip -br a'
alias ci='cliphist-images'
alias l80='printf "%.0s-" {1..80}; echo'
alias fresh='fd -t f --changed-within 1h ~'

# Clear (plus typo catches)
alias c='clear'
alias clar='clear'
alias cler='clear'
alias clera='clear'

# Navigation
alias cdssh='cd ~/.ssh'
alias rhlab='cd ~/rhcsa-lab/vagrant'

# Systemd / virtualization
alias scs='systemctl status'
alias scd='systemctl daemon-reload'
alias vla='virsh list --all'

# Packages
alias syu='sudo pacman -Syu'

# Dotfiles (bare git repo)
alias dots='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias ds='dots status'

# Passwords
alias rbwl='rbw ls'

# Claude CLI
alias cld='claude'

# Emacs
alias dmr='systemctl restart --user emacs.service'

# Nvim
alias v='nvim'

# Tmux
alias tm='tmux'
alias ts='tmux kill-session'
alias tk='tmux kill-server'
alias scratch='tmux new-session -s scratch'

# Hyprland
alias hy='hyprctl'
alias hc='hyprctl clients'
alias hw='hyprctl activewindow'
alias hm='hyprctl monitors'

# Edit config files
alias bb='nvim ~/.bashrc'
alias vv='nvim ~/.config/nvim/init.lua'
alias aa='nvim ~/.config/alacritty/alacritty.toml'
alias tt='nvim ~/.config/tmux/tmux.conf'
alias hh='nvim ~/.config/hypr/keybinds.lua'
alias chh='nvim ~/.config/cheats/cheats.txt'
alias kk='sudoedit /etc/keyd/default.conf'
alias adv='sudoedit /etc/keyd/adv360.conf'

# Reload configs
alias sb='source ~/.bashrc'
alias st='tmux source-file ~/.config/tmux/tmux.conf'
alias sd='sudo keyd reload'
alias hr='hyprctl reload'

#----------------------------------------
# Functions
#----------------------------------------

# cd -- list directory contents after every cd
cd() { builtin cd "$@" && ls -F --color=auto; }

# ff -- fzf-pick a file and cd into its directory
ff() {
  local file
  file=$(fd --type f --hidden --follow --exclude .git 2>/dev/null | fzf) || return
  cd "$(dirname "$file")" || return
}

# bak -- copy a file to file.BAK, keeping attributes
# Usage: bak FILE
bak() {
  [[ -f "$1" ]] || {
    echo "usage: bak FILE" >&2
    return 1
  }
  cp -a "$1"{,.BAK}
}

# en -- append a timestamped line to notes.org
# Usage: en some note text
en() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %a %H:%M')" "$*" >>"$HOME/org/personal/notes.org"; }

# p / pp -- Claude CLI one-shot prompt / continue last conversation
p() { claude -p "$@"; }
pp() { claude -p -c "$@"; }

# pw -- fzf-pick an rbw entry, copy the password, clear clipboard after 45s
pw() {
  local entry
  entry=$(rbw list | fzf --reverse --height=40%) || return
  rbw get "$entry" | wl-copy --sensitive
  { sleep 45 && wl-copy --clear; } &
  disown
}

# ca -- cheat-add: save a command to the fzf cheatsheet
# Usage: ca            (saves last history command)
#        ca 'cmd ...'  (saves given command)
ca() {
  local cmd desc file=~/.config/cheats/cheats.txt
  if (($#)); then
    cmd="$*"
  else
    cmd=$(fc -ln -1)
    cmd="${cmd#"${cmd%%[![:space:]]*}"}"
  fi
  read -rep "description: " desc || return
  printf '%s ## %s\n' "$cmd" "$desc" >>"$file"
  echo "saved: $cmd ## $desc"
}

# ea -- echo alias: append a new alias to ~/.bashrc and load it now
# Usage: ea 'rbw ls' rbwls
ea() {
  local old=$1 new=$2 file=~/.bashrc
  grep -q "^alias ${new}=" "$file" 2>/dev/null && {
    echo "$new already exists" >&2
    return 1
  }
  printf 'alias %s=%q\n' "$new" "$old" >>"$file"
  # shellcheck disable=SC2139  # expanding now is the point
  alias "$new=$old"
  echo "'$old' is now aliased to '$new'"
}

# ban -- print a centered banner
# Usage: ban MESSAGE
ban() {
  local msg="$*"
  local width=64
  local pad=$(((width - ${#msg}) / 2))
  echo "****************************************************************"
  printf "%${pad}s%s\n" "" "$msg"
  echo "****************************************************************"
}

# hg -- history grep
# Usage: 'hg PATTERN...' or 'hg ssh|scp' or 'git log'
hg() {
  (($#)) || {
    echo "usage: hg PATTERN..." >&2
    return 1
  }
  history | head -n -1 | grep -iE --color=always -- "$*" | less -RFX +G
}
#----------------------------------------
# AWS
#----------------------------------------

# ec2ssh -- look up a running instance's public IP by Name tag and ssh to it
# Usage: ec2ssh aws-04-deb13
ec2ssh() {
  local ip
  ip=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$1" "Name=instance-state-name,Values=running" \
    --query "Reservations[0].Instances[0].PublicIpAddress" --output text)
  [[ -z "$ip" || "$ip" == "None" ]] && {
    echo "no running instance tagged $1" >&2
    return 1
  }
  ssh -o HostName="$ip" "$1"
}

# ec2j -- all instances as JSON: Name, ID, State, IP
ec2j() {
  aws ec2 describe-instances --output json | jq '.Reservations[].Instances[] |
    {Name: ((.Tags[]? | select(.Key=="Name") | .Value) // null),
     ID: .InstanceId, State: .State.Name, IP: .PublicIpAddress}'
}

# ec2ta -- all instances as a table: ID, State, Type, IP
ec2ta() {
  aws ec2 describe-instances \
    --query 'Reservations[].Instances[].[InstanceId,State.Name,InstanceType,PublicIpAddress]' \
    --output table
}

# ec2id -- instance ID and IP by Name tag
# Usage: ec2id aws-04-deb13
ec2id() {
  aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$1" \
    --query 'Reservations[].Instances[].[InstanceId,PublicIpAddress]' \
    --output text
}

#----------------------------------------
# FZF
#----------------------------------------

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude node_modules --exclude .cache'

export FZF_DEFAULT_OPTS='
  --tmux center,90%,50%
  --layout=reverse
  --info=inline
  --style full
  --bind "change:first"
  --bind "ctrl-\\:change-preview-window(bottom,70%|hidden|)"
'

export FZF_CTRL_R_OPTS='--sort --exact'

export FZF_CTRL_T_OPTS="
  --preview 'bat --style=numbers --color=always --line-range :100 {}'
--bind 'focus:transform-preview-label:[[ -n {} ]] && printf \" %s \" {}'
  --bind 'ctrl-e:execute(\$EDITOR {})'
  --bind 'ctrl-d:preview-page-down'
  --bind 'ctrl-u:preview-page-up'
"

export FZF_ALT_C_OPTS="
--preview 'ls -la --color=always {}'
--bind 'focus:transform-preview-label:[[ -n {} ]] && printf \" %s \" {}'
"

[[ -f /usr/share/fzf/key-bindings.bash ]] && source /usr/share/fzf/key-bindings.bash
[[ -f /usr/share/fzf/completion.bash ]] && source /usr/share/fzf/completion.bash

#----------------------------------------
# Prompt
#----------------------------------------

[[ -f /usr/share/git/completion/git-prompt.sh ]] && source /usr/share/git/completion/git-prompt.sh

if [[ $EUID -eq 0 ]]; then
  PS1='\[\e[1;31m\]\w$(__git_ps1 " (%s)") #\[\e[0m\] '
else
  PS1='\[\e[1;33m\]\w$(__git_ps1 " (%s)") $\[\e[0m\] '
fi
