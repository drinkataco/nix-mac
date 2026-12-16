# Claude Code only finds .claude/agents and .claude/skills between the working
# directory and the git repo root, unlike CLAUDE.md, which it finds in any parent.
# This walks up from just above the repo root (or $PWD outside a repo) towards
# $HOME and passes each folder that has agents or skills to --add-dir. That way
# a parent folder (e.g. one client's projects) can share agents across all its
# repos. $HOME is skipped because ~/.claude already loads everywhere.
#
# Caveats: --add-dir also grants file access to that folder, and Claude doesn't
# notice changes to agents in added folders mid-session, so restart after edits.
# Remove once https://github.com/anthropics/claude-code/issues/26489 lands.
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
