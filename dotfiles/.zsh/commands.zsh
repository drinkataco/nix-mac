claude() {
  local dir=${$(git rev-parse --show-toplevel 2>/dev/null):-$PWD}
  local -a extra
  dir=${dir:h}
  while [[ $dir == $HOME/* ]]; do
    [[ -d $dir/.claude/agents || -d $dir/.claude/skills ]] && extra+=(--add-dir "$dir")
    dir=${dir:h}
  done
  command claude "${extra[@]}" "$@"
}
