# dirhistory.bash — log every command with the directory it was run in.
# Log format (tab-separated): timestamp  exit-status  directory  command
__dirhist_file=${XDG_STATE_HOME:-$HOME/.local/state}/bash/dirhistory.tsv
mkdir -p "${__dirhist_file%/*}"
__dirhist_re='^ *([0-9]+)\*? +(.*)$'
[[ $(HISTTIMEFORMAT= builtin history 1) =~ $__dirhist_re ]] && __dirhist_last=${BASH_REMATCH[1]}
__dirhist_pwd=$PWD

__dirhist_log() {
  local status=$? cmd
  if [[ $(HISTTIMEFORMAT= builtin history 1) =~ $__dirhist_re ]] &&
     [[ ${BASH_REMATCH[1]} != "$__dirhist_last" ]]; then     # skip empty Enter presses
    __dirhist_last=${BASH_REMATCH[1]}
    cmd=${BASH_REMATCH[2]//[$'\t\n']/ }
    printf '%(%F %T)T\t%s\t%s\t%s\n' -1 "$status" "$__dirhist_pwd" "$cmd" >> "$__dirhist_file"
  fi
  __dirhist_pwd=$PWD      # the directory the *next* command will be typed in
  return $status
}
[[ " ${PROMPT_COMMAND[*]} " == *" __dirhist_log "* ]] ||
  PROMPT_COMMAND=(__dirhist_log "${PROMPT_COMMAND[@]}")

# dh [-r] [-n N] [DIR]
#   Show commands run in DIR (default: current directory): time, exit status, command.
#   -r    also include sub-directories (adds a directory column)
#   -n N  show only the last N matches
dh() {
  local OPTIND o tree=0 n=0 d
  while getopts rn: o; do
    case $o in
      r) tree=1 ;;
      n) n=$OPTARG ;;
      *) echo "usage: dh [-r] [-n N] [DIR]" >&2; return 2 ;;
    esac
  done
  shift $((OPTIND - 1))
  d=$(realpath -s -- "${1:-.}") || return
  awk -F'\t' -v d="$d" -v t=$tree '
    BEGIN { p = (d == "/") ? "/" : d "/" }
    $3 == d                 { printf "%s  %3s  %s\n", $1, $2, $4; next }
    t && index($3, p) == 1  { printf "%s  %3s  [%s]  %s\n", $1, $2, substr($3, length(p) + 1), $4 }
  ' "$__dirhist_file" | if (( n > 0 )); then tail -n "$n"; else cat; fi
}

# Alt-h → fzf picker of commands used in this directory, pasted onto the command line
__dirhist_pick() {
  local sel
  sel=$(awk -F'\t' -v d="$PWD" '$3==d {print $4}' "$__dirhist_file" | tac | awk '!s[$0]++' |
        fzf --height 40% --query "$READLINE_LINE") || return
  READLINE_LINE=$sel READLINE_POINT=${#sel}
}
[[ $- == *i* ]] && bind -x '"\eh": __dirhist_pick'
