#!/usr/bin/env bash
# Checks the format and the graph of a task board (docs/tasks.md): the header, slices, task lines and fields, unique
# ids, blockers that exist, no task blocked by a task of a later slice, and no cycles. Then the coverage of the iteration
# it names: every outcome of its use cases is in a slice, and every guarantee of its contract is proved by exactly one.
#
#   check-board.sh [board]
#     no board   the one of `iterations` in the spec block of docs/project.md, or docs/tasks.md
#
# Exit code: 0 valid (warnings are printed and do not fail), 1 errors. The format is in templates/board-format.md.
set -u

# A name of the `iterations` group of the spec block, on its own line or inside { }. Nothing when the block does not have it.
of_block() {
  [[ -f docs/project.md ]] || return 0
  awk -v key="$1" '{ sub(/\r$/, "") } NR == 1 { if ($0 != "---") exit; next } $0 == "---" || $0 == "..." { exit }
    { sub(/^[ \t]*#.*/, ""); sub(/[ \t]#.*/, "") }
    match($0, "(^|[ \t{,])" key ":[ \t]*") {
      value = substr($0, RSTART + RLENGTH); if ($0 ~ /\{/) sub(/[,}].*/, "", value)
      gsub(/^["\047 \t]+|["\047 \t]+$/, "", value); if (value != "") { print value; exit }
    }' docs/project.md
}
BOARD=${1:-$(of_block board)}; BOARD=${BOARD:-docs/tasks.md}
case "$BOARD" in http://*|https://*) echo "the board is $BOARD: this check needs a file" >&2; exit 2 ;; esac
CONTRACT=$(of_block contract); CONTRACT=${CONTRACT:-verification-contract.md}
[[ -f "$BOARD" ]] || { echo "no board at $BOARD" >&2; exit 2; }

errors=$(awk '
  { sub(/\r$/, "") }
  function err(m) { print "line " NR ": " m; bad = 1 }
  NR == 1 && !/^# .+: tasks$/ { err("the first line must be \"# <iteration>: tasks\"") }
  /^iteration:/ { iteration = 1 } /^branch:/ { branch = 1 }
  /^## / { if ($0 !~ /^## S[0-9]+ .+/) err("a slice heading is \"## S<n> <name>\""); else { ns++; slice[$2] = ns; cur = $2; hasreview[cur] = 0 } next }
  /^review:/ { if (cur == "") err("review: outside a slice"); else if ($0 !~ /^review: \[[ \/x!]\]/) err("review: [ ] | [/] | [x] | [!]"); hasreview[cur] = 1; next }
  /^- \[/ {
    if ($0 !~ /^- \[[ \/\\x!]\] T-[0-9]+ (mechanical|bounded|advanced) (AFK|HITL) [^ ]/) { err("a task is \"- [ ] T-<nn> <mechanical|bounded|advanced> <AFK|HITL> <title>\""); next }
    if (cur == "") err("a task outside a slice")
    id = substr($0, 7); sub(/ .*/, "", id)
    if (id in sliceof) { err(id " is repeated"); task = ""; next }
    sliceof[id] = cur; order[++nt] = id; split(substr($0, 7), f, " "); type[id] = f[3]; task = id; next
  }
  /^      [a-z ]+:/ {
    if (task == "") { err("a field outside a task"); next }
    line = $0; sub(/^ +/, "", line); key = line; sub(/:.*/, "", key)
    if (key !~ /^(model|test data|tests|adr|blocked by|blocked|fixes|done)$/) err("unknown field \"" key "\"")
    if (key == "model") model[task] = 1
    if (key == "blocked by") { v = line; sub(/^blocked by: */, "", v); deps[task] = v }
    next
  }
  /^[^ <]/ && !/^(path|outcomes|proves|iteration|baseline|branch):/ && !/^#/ && !/^-->/ { task = "" }
  /^$/ { task = "" }
  END {
    if (!iteration) err("no iteration: line"); if (!branch) err("no branch: line")
    if (ns == 0) err("no slices")
    for (s in hasreview) if (!hasreview[s]) print "slice " s ": no review: line"
    for (i = 1; i <= nt; i++) {
      t = order[i]
      if (type[t] == "AFK" && !model[t] && sliceof[t] != "S0") print t ": an AFK task without model: lines (warning)"
      n = split(deps[t], d, /[ ,]+/)
      for (j = 1; j <= n; j++) {
        if (d[j] !~ /^T-/) continue
        if (!(d[j] in sliceof)) { print t ": blocked by " d[j] ", which does not exist"; bad = 1; continue }
        if (slice[sliceof[d[j]]] > slice[sliceof[t]]) { print t ": blocked by " d[j] " of a later slice"; bad = 1 }
        edge[t, ++ne[t]] = d[j]
      }
    }
    left = nt
    do { changed = 0
      for (i = 1; i <= nt; i++) { t = order[i]; if (gone[t]) continue; ok = 1
        for (j = 1; j <= ne[t]; j++) if (!gone[edge[t, j]]) ok = 0
        if (ok) { gone[t] = 1; left--; changed = 1 } }
    } while (changed)
    if (left > 0) { for (i = 1; i <= nt; i++) if (!gone[order[i]]) c = c " " order[i]; print "a cycle among:" c; bad = 1 }
    exit bad
  }' "$BOARD")
rc=$?
[[ -n "$errors" ]] && echo "$errors"

# Coverage. The iteration file is relative to the root of the repository, where this runs.
iteration=$(sed -n 's/\r$//; s/^iteration: *//p' "$BOARD" | head -1)
gap() { echo "$*"; rc=1; }
has() { [[ $'\n'"$1"$'\n' == *$'\n'"$2"$'\n'* ]]; }   # a line in a list, without a process: they are slow on Windows
list() { sed -n "s/\r\$//; s/^$1: *//p" "$BOARD" | tr ',' '\n' | sed 's/^ *//; s/ *$//' | grep -v '^$'; }
if [[ -n "$iteration" && ! -f "$iteration" ]]; then gap "iteration: $iteration does not exist"
elif [[ -n "$iteration" ]]; then
  dir=$(dirname "$iteration"); wanted=""
  # One "- [title](path) outcomes 1, 2" per use case; without "outcomes", all of them.
  while IFS=$'\t' read -r file only; do
    [[ -f "$dir/$file" ]] || { gap "$iteration: $file does not exist"; continue; }
    name=${file##*/}; name=${name%.md}
    count=$(awk '/^- \*\*Outcomes:/ { o = 1; next } /^- \*\*/ || /^#/ { o = 0 } o && /^  - / { n++ } END { print n + 0 }' "$dir/$file")
    (( count > 0 )) || gap "$file: no outcomes"
    [[ -n "$only" ]] || for (( n = 1; n <= count; n++ )); do only+=" $n"; done
    for n in ${only//,/ }; do
      if (( n >= 1 && n <= count )); then wanted+="$name.$n"$'\n'; else gap "$iteration: $name has no outcome $n"; fi
    done
  done < <(sed -n 's/\r$//; /^## Use cases/,/^## [^U]/s/^- \[[^]]*\](\([^)#]*\)[^)]*) *\(outcomes *\([0-9, ]*\)\)\{0,1\}.*$/\1\t\3/p' "$iteration")
  [[ -n "$wanted" ]] || gap "$iteration: no use cases"
  have=$(list outcomes | sort -u)
  while read -r o; do [[ -z "$o" ]] || has "$have" "$o" || gap "outcome $o: in no slice"; done <<< "$wanted"
  while read -r o; do [[ -z "$o" ]] || has "$wanted" "$o" || gap "outcomes: $o is not in the iteration"; done <<< "$have"
  if [[ -f "$dir/$CONTRACT" ]]; then
    guarantees=$(sed -n 's/^## \(G[0-9][0-9]*\) .*/\1/p' "$dir/$CONTRACT")
    proved=$(list proves)
    for g in $guarantees; do
      n=$(grep -cxF -- "$g" <<< "$proved")
      (( n == 1 )) || gap "guarantee $g: proved by $n slices, it must be one"
    done
    for g in $(sort -u <<< "$proved"); do has "$guarantees" "$g" || gap "proves: $g is not in the contract"; done
  else echo "$dir/$CONTRACT: no verification contract (warning)"
  fi
fi
(( rc == 0 )) && echo "board OK: $(grep -c '^- \[' "$BOARD") tasks in $(grep -c '^## S' "$BOARD") slices"
exit $rc
