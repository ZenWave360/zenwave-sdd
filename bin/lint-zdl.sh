#!/usr/bin/env bash
# Lint ZDL, ZFL and event model files with the ZenWave `Lint` plugin: those of the project in one `jbang zw` run, or one
# run per file.
#
# Usage:
#   lint-zdl.sh [--strict] [--out <dir>] [-- <extra Lint options>]
#   lint-zdl.sh [--strict] [--out <dir>] <file.zdl|file.zfl|event model|dir>... [-- <extra Lint options>]
#     no files   every file of the `spec` block at the top of docs/project.md, also those of other repositories, each
#                from the first place of `from` that has it. The report names the files used. Needs ZenWave SDK 2.13.0
#     --strict   ZDL warnings (data lineage, mixed event binding) also fail the run. Those of a ZFL or an event
#                model never do: they are questions for the person
#     --out      report directory (default: target/zdl-lint)
#     <dir>      expands to its *.zdl and *.zfl files and its event models, skipping target/
#     --         everything after is passed to the Lint plugin, e.g. linters=... (it REPLACES the default set)
#   An event model is a *.md, *.mmd or *.mermaid with an `eventmodeling` diagram, or a *.em.yaml or *.em.yml. It is checked
#   against the ZDL and ZFL files under the working folder, or those of `-- zdlFiles=<dirs> zflFiles=<dirs>`.
#   ZFL files and event models need ZenWave SDK 2.12.0 or newer; with an older one they are reported as FAILED.
#   Set ZW_DEPS (e.g. com.acme:zw-linters) to add custom linter jars: jbang zw -d $ZW_DEPS.
#
# The project: <out>/project.json. Per file: <out>/<name>.json (with the extension for any other than a ZDL: <name>.zfl.json; the report) and <out>/<name>.stderr.log (deleted when the run exits 0).
# Stdout: one line per file, or one for the project: OK | WARNINGS (n) -> report | FINDINGS -> report | FAILED (exit n) -> stderr log
# Exit code: 2 if any run returned >= 2 (tooling failure), else 1 if any returned 1, else 0.
set -uo pipefail

STRICT=false
OUT="target/zdl-lint"
INPUTS=()
EXTRA=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict) STRICT=true; shift ;;
    --out) OUT="${2:?--out needs a directory}"; shift 2 ;;
    --) shift; EXTRA=("$@"); break ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) INPUTS+=("$1"); shift ;;
  esac
done

# Without files, those of the project: its docs/project.md has a `spec` key in the front matter.
PROJECT="docs/project.md"
if [[ ${#INPUTS[@]} -eq 0 ]]; then
  if ! awk '{ sub(/\r$/, "") } NR == 1 && $0 != "---" { exit } NR > 1 && $0 == "---" { exit }
            /^spec[[:space:]]*:/ { found = 1; exit } END { exit !found }' "$PROJECT" 2>/dev/null; then
    echo "no files given, and no spec block at the top of $PROJECT" >&2
    echo "usage: lint-zdl.sh [--strict] [--out <dir>] [<file.zdl|file.zfl|event model|dir>...] [-- <extra Lint options>]" >&2
    exit 2
  fi
fi

# Other Markdown files and Mermaid diagrams are not models: in a folder, only those with an `eventmodeling` diagram count.
is_model() { case "$1" in *.md|*.mmd|*.mermaid) grep -qE '^[[:space:]>]*eventmodeling' "$1" ;; *) true ;; esac; }

FILES=()
for in in ${INPUTS[@]+"${INPUTS[@]}"}; do
  if [[ -d "$in" ]]; then
    while IFS= read -r f; do is_model "$f" && FILES+=("$f"); done < <(find "$in" \( -name target -o -name node_modules \) -prune -o \
      \( -name '*.zdl' -o -name '*.zfl' -o -name '*.em.yaml' -o -name '*.em.yml' -o -name '*.md' -o -name '*.mmd' -o -name '*.mermaid' \) \
      -type f -print | sort)
  else
    FILES+=("$in")   # a missing path is passed through on purpose: Lint reports it as exit 2
  fi
done
[[ ${#INPUTS[@]} -gt 0 ]] || FILES=("$PROJECT")
[[ ${#FILES[@]} -gt 0 ]] || { echo "no ZDL, ZFL or event model files found" >&2; exit 2; }

mkdir -p "$OUT"
DEPS=()
[[ -n "${ZW_DEPS:-}" ]] && DEPS=(-d "$ZW_DEPS")

WORST=0
for f in "${FILES[@]}"; do
  name="$(basename "${f%.zdl}")"
  report="$OUT/$name.json"
  errlog="$OUT/$name.stderr.log"
  # The linters of a ZFL and of an event model are named so that an SDK without them fails, instead of finding nothing.
  project=false
  [[ ${#INPUTS[@]} -eq 0 ]] && { project=true; report="$OUT/project.json"; errlog="$OUT/project.stderr.log"; }
  case "$f" in
    "$PROJECT") if $project; then options=("projectFile=$f"); else options=("eventModelFile=$f" linters=EventModel); fi ;;
    *.zfl) options=("zflFile=$f" linters=ZflProblems,ZflSystems,ZflModelChecker) ;;
    *.em.yaml|*.em.yml|*.md|*.mmd|*.mermaid) options=("eventModelFile=$f" linters=EventModel) ;;
    *) options=("zdlFile=$f" "strict=$STRICT") ;;
  esac
  jbang zw "${DEPS[@]}" -p Lint "${options[@]}" format=json "${EXTRA[@]}" >"$report" 2>"$errlog"
  code=$?
  # jbang itself exits 1, with no report, when it cannot resolve the SDK: that is a tooling failure, not findings.
  (( code == 1 )) && [[ ! -s "$report" ]] && code=2
  if $project && (( code < 2 )); then
    # An SDK older than 2.13.0 ignores projectFile and reports nothing wrong, with no `project` in the report.
    if ! grep -q '"project" : ' "$report"; then
      echo "the files of $PROJECT were not checked: it needs ZenWave SDK 2.13.0 or newer" >>"$errlog"; code=2
    # The strict of the plugin would also fail on the warnings of flows and event models: only those of a ZDL count.
    elif $STRICT && (( code == 0 )) && awk -F'"' '$2 == "severity" { s = tolower($4) }
           $2 == "ruleId" && s == "warning" && $4 ~ /^zdl\./ { n = 1 } END { exit !n }' "$report"; then
      code=1
    fi
  fi
  case $code in
    0) warnings=$(sed -n 's/.*"warnings" : \([0-9]*\).*/\1/p' "$report" | head -1)
       if (( ${warnings:-0} > 0 )); then echo "$f: WARNINGS ($warnings) -> $report"; else echo "$f: OK"; fi
       rm -f "$errlog" ;;
    1) echo "$f: FINDINGS -> $report" ;;
    *) echo "$f: FAILED (exit $code) -> $errlog" ;;
  esac
  if (( code >= 2 )); then WORST=2; elif (( code == 1 && WORST < 2 )); then WORST=1; fi
done
exit $WORST
