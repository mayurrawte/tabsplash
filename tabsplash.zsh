#!/bin/zsh
[[ $TERM_PROGRAM == Apple_Terminal ]] || return

TABSPLASH_DIR=${0:A:h}
typeset -gA TABSPLASH_COLORS=(
  red    '🍎 15000,4000,4500'
  orange '🍊 15500,8500,3500'
  amber  '🍋 13500,11500,3000'
  green  '🥝 4000,12000,6000'
  teal   '🧊 3500,11000,12000'
  blue   '🫐 4500,7500,16500'
  purple '🍇 10500,5500,16000'
)
typeset -g TABSPLASH_LAST_REPO= TABSPLASH_EMOJI= TABSPLASH_NAME=

tabsplash() {
  local color=$1 script tty=$TTY pid=$$ t
  # Agents run commands without a terminal, so find the tab through the parent processes.
  while [[ -z $tty && $pid -gt 1 ]]; do
    t=${$(ps -o tty= -p $pid)// /}
    [[ $t == ttys* ]] && tty=/dev/$t
    pid=${$(ps -o ppid= -p $pid)// /}
  done
  if [[ $color == name ]]; then
    TABSPLASH_NAME=${*[2,-1]}
    print -n "\e]1;$TABSPLASH_NAME\a" > $tty
    return
  elif [[ $color == off ]]; then
    script="set current settings of t to default settings"
  elif [[ -n ${TABSPLASH_COLORS[$color]} ]]; then
    script="set background color of t to {${TABSPLASH_COLORS[$color]#* }}
    set normal text color of t to {60000,60000,60000}"
  else
    print "usage: tabsplash ${(kj:|:)TABSPLASH_COLORS}|off  or  tabsplash name [label]"
    return 1
  fi
  osascript - "$tty" <<EOF >/dev/null 2>&1 &!
on run argv
  tell application "Terminal"
    repeat with w in windows
      try
        repeat with t in tabs of w
          if tty of t is item 1 of argv then
            $script
          end if
        end repeat
      end try
    end repeat
  end tell
end run
EOF
}

tabsplash_precmd() {
  local info repo color emoji keys c h=0
  info=(${(f)"$(git rev-parse --show-toplevel --abbrev-ref HEAD 2>/dev/null)"})
  if (( ${#info} < 2 )); then
    if [[ -n $TABSPLASH_LAST_REPO ]]; then
      tabsplash off
      print -n "\e]1;\a"
      TABSPLASH_LAST_REPO=
    fi
    [[ -n $TABSPLASH_NAME ]] && print -n "\e]1;$TABSPLASH_NAME\a"
    return
  fi
  repo=${info[1]:t}

  if [[ $repo != $TABSPLASH_LAST_REPO ]]; then
    color=$(grep -h -m1 "^$repo=" ~/.tabsplash $TABSPLASH_DIR/colors 2>/dev/null | head -1)
    color=${color#*=}
    [[ $color == *' '* ]] && emoji=${color#* }
    color=${color%% *}
    if [[ -z ${TABSPLASH_COLORS[$color]} ]]; then
      for c in ${(s::)repo}; do (( h += #c )); done
      keys=(${(ko)TABSPLASH_COLORS})
      color=${keys[h % ${#keys} + 1]}
    fi
    tabsplash $color
    TABSPLASH_EMOJI=${emoji:-${TABSPLASH_COLORS[$color]%% *}}
    TABSPLASH_LAST_REPO=$repo
  fi
  print -n "\e]1;$TABSPLASH_EMOJI ${TABSPLASH_NAME:-$repo · ${info[2]}}\a"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd tabsplash_precmd
[[ $ZSH_EVAL_CONTEXT == toplevel ]] && tabsplash "$@"
