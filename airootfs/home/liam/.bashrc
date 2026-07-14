[[ $- != *i* ]] && return

alias ls='ls --color=auto'
PS1='[\[\e[38;2;45;212;191m\]\u@\h\[\e[0m\] \W]\$ '

mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Documents/Survival"

fastfetch 2>/dev/null
