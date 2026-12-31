#!/usr/bin/env bash
# Installs zenwave-sdd into a project, or upgrades it: the skills for each agent, the orchestrator, implementer and
# reviewer agents, the ZDL and board checkers, and the templates the project does not have yet. Run it from the
# folder to install into (a project, or a subproject of a monorepo; a git repo is optional):
#
#   bash <zenwave-sdd>/install.sh [--agents claude,codex,grok]
#
# What it owns, and replaces on every run: the zenwave-sdd skills in each agent's skills folder, the three agents in
# .claude/agents, .zenwave/bin, and the section between the zenwave-sdd markers of AGENTS.md.
# What it creates only when missing: docs/project.md, docs/scope.md, docs/backlog.md, .zenwave/routing.md,
# CLAUDE.md, AGENTS.md.
# In a git repo it offers to commit the installed files; review them with `git status` and `git diff`.
set -euo pipefail

SRC=$(cd "$(dirname "$0")" && pwd)
agents=claude,codex,grok
while (( $# )); do
  case $1 in
    --agents) agents=$2; shift 2 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown argument $1" >&2; exit 1 ;;
  esac
done

# Installs in the current folder (a project, or a subproject of a monorepo), git repo or not.
if git rev-parse --show-toplevel >/dev/null 2>&1; then in_repo=1; else in_repo=0; fi
# Any uncommitted change (staged or not) in the places this script writes: then the commit offer is skipped, so it
# can never sweep up the user's own edits.
managed=(.claude/skills .agents/skills .grok/skills .claude/agents .zenwave docs/project.md docs/scope.md docs/backlog.md CLAUDE.md AGENTS.md .gitignore)
predirty=0
if (( in_repo )) && [[ -n "$(git status --porcelain -- "${managed[@]}")" ]]; then predirty=1; fi
[[ "$SRC" != "$(pwd)" ]] || { echo "run it from your project, not from zenwave-sdd" >&2; exit 1; }
version=$(git -C "$SRC" describe --tags --always --dirty 2>/dev/null || echo unknown)

done_list=()
touched=()   # exact paths this run installs, removes or edits: the only ones the commit offer stages
track() { touched+=("$@"); }
note() { done_list+=("$*"); }

# replace_dir <source> <target>: the target becomes an exact copy (only for folders zenwave-sdd owns).
replace_dir() { rm -rf -- "$2"; mkdir -p "$(dirname "$2")"; cp -R "$1" "$2"; track "$2"; }

# Skills, into each agent's folder (copies: symlinks are unreliable on Windows).
for agent in ${agents//,/ }; do
  case $agent in
    claude) dir=.claude/skills ;;
    codex)  dir=.agents/skills ;;
    grok)   dir=.grok/skills ;;
    *) echo "unknown agent $agent (claude, codex, grok)" >&2; exit 1 ;;
  esac
  for skill in "$SRC"/skills/*/; do
    name=$(basename "$skill")
    replace_dir "$skill" "$dir/$name"
  done
  note "skills → $dir"
done

# Retired skills of earlier versions.
for dir in .claude/skills .agents/skills .grok/skills; do
  for old in zenwave-fill-gaps zenwave-gap-report zfl-to-zdl zenwave-tasks-from-generated; do
    [[ -d "$dir/$old" ]] && { rm -rf -- "${dir:?}/$old"; track "$dir/$old"; note "removed retired $dir/$old"; }
  done
done

# The orchestrator, implementer and reviewer (Claude Code reads .claude/agents).
if [[ ",$agents," == *",claude,"* ]]; then
  mkdir -p .claude/agents
  cp "$SRC"/agents/*.md .claude/agents/
  for f in "$SRC"/agents/*.md; do track ".claude/agents/$(basename "$f")"; done
  note "agents → .claude/agents (orchestrator, implementer, reviewer)"
fi

# The checkers, and the engine of earlier versions (zw-afk), which is gone.
mkdir -p .zenwave/bin
cp "$SRC/bin/lint-zdl.sh" .zenwave/bin/lint-zdl.sh && chmod +x .zenwave/bin/lint-zdl.sh
cp "$SRC/bin/check-board.sh" .zenwave/bin/check-board.sh && chmod +x .zenwave/bin/check-board.sh
track .zenwave/bin/lint-zdl.sh .zenwave/bin/check-board.sh
note "checkers → .zenwave/bin (lint-zdl.sh, check-board.sh)"
for old in .zenwave/bin/zw-afk .zenwave/lib/zw-afk; do
  [[ -e "$old" ]] && { rm -rf -- "$old"; track "$old"; note "removed the retired $old"; }
done

# Templates, only when missing.
copy_new() { [[ -e "$2" ]] && return; mkdir -p "$(dirname "$2")"; cp "$1" "$2"; track "$2"; note "created $2: fill it in"; }
copy_new "$SRC/templates/project.md" docs/project.md
awk '{ sub(/\r$/, "") } NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit }
     /^spec[[:space:]]*:/ { found = 1; exit } END { exit !found }' docs/project.md || note "docs/project.md has no spec block: add it at the top, from $SRC/templates/project.md, and remove the rows of its table that repeat it"
copy_new "$SRC/templates/scope.md" docs/scope.md
copy_new "$SRC/templates/backlog.md" docs/backlog.md
copy_new "$SRC/templates/routing.md" .zenwave/routing.md
[[ -d docs/proposals ]] && note "docs/proposals/P-<nn> is now docs/questions/Q-<nn>: move the files, and rename the ids in docs/tasks.md, when no AFK run is in progress"
[[ -e .zenwave/afk.conf ]] && note "obsolete: .zenwave/afk.conf is replaced by .zenwave/routing.md; delete it when you have moved your choices over"
[[ -e CLAUDE.md ]] || { printf '@AGENTS.md\n' > CLAUDE.md; track CLAUDE.md; note "created CLAUDE.md"; }

# AGENTS.md: the zenwave-sdd section between markers, replaced on upgrade; the rest is the project's.
begin='<!-- zenwave-sdd: managed by install.sh, edit outside these markers -->'
end='<!-- /zenwave-sdd -->'
section=$(printf '%s\n%s\n%s\n' "$begin" "$(cat "$SRC/templates/AGENTS.md")" "$end")
if [[ ! -e AGENTS.md ]]; then
  printf '# Agent instructions\n\n%s\n' "$section" > AGENTS.md; note "created AGENTS.md"
elif grep -qF "$begin" AGENTS.md; then
  SECTION="$section" awk -v b="$begin" -v e="$end" '
    $0 == b { print ENVIRON["SECTION"]; skip = 1; next }
    $0 == e { skip = 0; next }
    !skip { print }' AGENTS.md > AGENTS.md.tmp && mv AGENTS.md.tmp AGENTS.md
  note "updated the zenwave-sdd section of AGENTS.md"
else
  printf '\n%s\n' "$section" >> AGENTS.md; note "added the zenwave-sdd section to AGENTS.md"
fi

# The orchestrator's clones are never committed. Of its handoff, the ledger (log.md, quota.md), the prompts, the
# reports and the regeneration reference patches are committed: they are the record of the AFK run. Logs and raw
# worker output (logs/, *.json, *.err) are not.
touch .gitignore
[[ -s .gitignore && -n "$(tail -c 1 .gitignore)" ]] && printf '\n' >> .gitignore
# Earlier versions ignored the whole handoff with this line; it also defeats the exceptions below, so it goes.
if grep -qxF '.zenwave/handoff/' .gitignore; then
  { grep -vxF '.zenwave/handoff/' .gitignore || true; } > .gitignore.tmp   # grep exits 1 when no other line is left
  mv .gitignore.tmp .gitignore
  note "stopped ignoring the whole .zenwave/handoff/ (ledger, prompts and reports are now committed)"
fi
for ignored in .zenwave/work/ '.zenwave/handoff/*/*' '!.zenwave/handoff/*/log.md' '!.zenwave/handoff/*/quota.md' \
               '!.zenwave/handoff/*/prompts/' '!.zenwave/handoff/*/reports/' '!.zenwave/handoff/*/regen-reference-*.patch'; do
  grep -qxF "$ignored" .gitignore || { printf '%s\n' "$ignored" >> .gitignore; note "gitignore: $ignored"; }
done

echo "$version" > .zenwave/zenwave-sdd.version
track AGENTS.md .gitignore .zenwave/zenwave-sdd.version

# .zenwave/routing.md and .zenwave/bin are meant to be committed; warn when the project's own rules ignore them.
if (( in_repo )); then
  for kept in .zenwave/routing.md .zenwave/bin/lint-zdl.sh; do
    git check-ignore -q "$kept" && note "WARNING: $kept is ignored by .gitignore; un-ignore .zenwave/ (e.g. add !.zenwave) so it is committed"
  done
fi

echo "zenwave-sdd $version installed in $(pwd)"
printf '  - %s\n' "${done_list[@]}"
cat <<'EOF'

Next: fill in docs/project.md and look at .zenwave/routing.md.
Then follow the README of zenwave-sdd from "The HITL loop".
EOF

# Offer to commit what this run installed: only in a git repo, only the paths it touched, and only when those paths
# had no uncommitted changes before the run. Nothing is staged until the user says yes.
if (( in_repo )) && [[ -t 0 ]]; then
  if (( predirty )); then
    echo "uncommitted changes existed in the installed locations before this run: not offering a commit; review with git status"
  else
    commit_paths=()
    for p in "${touched[@]}"; do
      if [[ -e $p ]] && git check-ignore -q "$p"; then continue; fi
      if [[ -e $p ]] || git ls-files --error-unmatch -- "$p" >/dev/null 2>&1; then commit_paths+=("$p"); fi
    done
    if (( ${#commit_paths[@]} == 0 )) || [[ -z "$(git status --porcelain -- "${commit_paths[@]}")" ]]; then
      echo "nothing changed: already up to date"
    else
      git status --short -- "${commit_paths[@]}"
      read -r -p "Commit these installed files? [y/N] " answer
      if [[ $answer == [yY]* ]]; then
        git add -A -- "${commit_paths[@]}"
        git commit -m "chore: install zenwave-sdd $version" -- "${commit_paths[@]}"
      fi
    fi
  fi
fi
