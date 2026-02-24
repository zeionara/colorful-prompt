parse_git_branch() {
    branch=$(git branch 2> /dev/null | sed -e '/^[^*]/d' -e "s/* \(.*\)/\1/")
    n_modified=$(git diff 2> /dev/null --name-only | wc -l | xargs)
    prefix='~'

    if [ -z $branch ]; then
        echo ''
    else
        echo " $branch $prefix $n_modified "
    fi
}

parse_venv () {
  if [ -z "$VIRTUAL_ENV" ]; then
    echo ' '
  else
    echo " $(dirname $VIRTUAL_ENV | xargs basename) "
  fi
}

preexec () {
  timer=${timer:-$(date +%s%N)}
}

precmd () {
  if [[ -z "$BUFFER" ]] && [[ "$timer_show" ]]; then
      unset timer_show
  fi
  
  if [ -z "$timer" ]; then
    return
  fi

  timer_show=$(($(date +%s%N) - $timer))
  timer_show=$(lua $ZSH_CUSTOM/colorful-prompt/stringify-time.lua $timer_show)
  if [ -z "$ZSH" ]; then
      timer_show=${timer_show::-1}
  else
      timer_show=${timer_show[1,-2]}
  fi
  unset timer
}

if [ -z "$PROMPT_COMMAND" ]; then
  PROMPT_COMMAND="precmd"
else
  PROMPT_COMMAND="$PROMPT_COMMAND; precmd"
fi

export VIRTUAL_ENV_DISABLE_PROMPT=1

export PROMPT="\
%B%F{41}%D{%H:%M:%S}%f\
%F{113}\$(parse_venv)%f\
%F{149}%n@%m%f \
%F{185}%~%f \
%F{221}\$(parse_git_branch)%f\
%F{226}:%f%b "
export RPROMPT="%B%F{221}\$timer_show%f%b"
