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
typeset -gA TABSPLASH_WORDS=(
  fix 🐛 bug 🐛 error 🐛 errors 🐛 crash 🐛
  test 🧪 tests 🧪
  deploy 🚀 release 🚀 ship 🚀
  docs 📝 doc 📝 readme 📝 write 📝
  review 👀 investigate 🔍 debug 🔍 find 🔍
  security 🔒 auth 🔒 sso 🔒 secret 🔒 secrets 🔒
  refactor ♻️ cleanup ♻️ clean ♻️
  add ✨ feature ✨ build ✨ new ✨
  perf ⚡ slow ⚡ speed ⚡
  migrate 🚚 migration 🚚 upgrade 🚚
  ui 🎨 design 🎨 css 🎨
)
typeset -gA TABSPLASH_STATES=(working ⏳ waiting 🙋 done ✅)

tabsplash() {
  local cmd=$1 tty=$TTY pid=$$ t dir=~/.cache/tabsplash script word emoji icon info repo name color keys c h=0
  # Agents and hooks run without a terminal, so find the tab through the parent processes.
  while [[ -z $tty && $pid -gt 1 ]]; do
    t=${$(ps -o tty= -p $pid)// /}
    [[ $t == ttys* ]] && tty=/dev/$t
    pid=${$(ps -o ppid= -p $pid)// /}
  done
  [[ -n $tty ]] || return 0
  mkdir -p $dir

  case $cmd in
    name)
      shift
      if [[ $1 == --auto ]]; then
        shift
        for word in ${(L)=*}; do
          emoji=${TABSPLASH_WORDS[${word//[^a-z]/}]}
          [[ -n $emoji ]] && break
        done
      fi
      if [[ -n $* ]]; then
        print -r -- "${emoji:+$emoji }$*" > $dir/${tty:t}.name
      else
        rm -f $dir/${tty:t}.name
      fi
      ;;
    working|waiting|done) print $cmd > $dir/${tty:t}.state ;;
    idle) rm -f $dir/${tty:t}.state ;;
    session-start)
      rm -f $dir/${tty:t}.state
      print "This terminal tab is labelled by tabsplash. When you start a new task, label it by running:"
      print "  $(whence -p tabsplash >/dev/null && print tabsplash || print $TABSPLASH_DIR/tabsplash.zsh) name --auto \"<task in 3-4 words>\""
      print "Run it again when the task changes. It only changes the tab title."
      ;;
    show) ;;
    off) script="set current settings of t to default settings" ;;
    *)
      if [[ -z ${TABSPLASH_COLORS[$cmd]} ]]; then
        print "usage: tabsplash ${(kj:|:)TABSPLASH_COLORS}|off"
        print "       tabsplash name [--auto] [label]"
        print "       tabsplash working|waiting|done|idle"
        return 1
      fi
      script="set background color of t to {${TABSPLASH_COLORS[$cmd]#* }}
      set normal text color of t to {60000,60000,60000}"
      ;;
  esac

  if [[ -n $script ]]; then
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
  fi

  [[ -f $dir/${tty:t}.name ]] && name=$(<$dir/${tty:t}.name)
  [[ -f $dir/${tty:t}.state ]] && icon=${TABSPLASH_STATES[$(<$dir/${tty:t}.state)]}
  info=(${(f)"$(git rev-parse --show-toplevel --abbrev-ref HEAD 2>/dev/null)"})
  if (( ${#info} == 2 )); then
    repo=${info[1]:t}
    if [[ -z $icon ]]; then
      keys=(${(f)"$(grep -h -m1 "^$repo=" ~/.tabsplash $TABSPLASH_DIR/colors 2>/dev/null)"})
      color=${keys[1]#*=}
      [[ $color == *' '* ]] && icon=${color#* }
      color=${color%% *}
      if [[ -z $icon && -z ${TABSPLASH_COLORS[$color]} ]]; then
        for c in ${(s::)repo}; do (( h += #c )); done
        keys=(${(ko)TABSPLASH_COLORS})
        color=${keys[h % ${#keys} + 1]}
      fi
      icon=${icon:-${TABSPLASH_COLORS[$color]%% *}}
    fi
    print -n "\e]1;$icon $repo · ${name:-${info[2]}}\a" > $tty
  elif [[ -n $name || -n $icon ]]; then
    print -n "\e]1;${icon:+$icon }$name\a" > $tty
  else
    print -n "\e]1;\a" > $tty
  fi
}

tabsplash_precmd() {
  tabsplash idle
}

if [[ $ZSH_EVAL_CONTEXT == toplevel ]]; then
  tabsplash "$@"
else
  rm -f ~/.cache/tabsplash/${TTY:t}.{name,state}
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd tabsplash_precmd
fi
