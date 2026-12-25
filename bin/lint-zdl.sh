#!/usr/bin/env bash
# Lint ZDL and ZFL files with the ZenWave `Lint` plugin, one `jbang zw` run per file.
#
# Usage:
#   lint-zdl.sh [--strict] [--out <dir>] <file.zdl|file.zfl|dir>... [-- <extra Lint options>]
#     --strict   ZDL warnings (data lineage, mixed event binding) also fail the run. ZFL warnings never do: those of
#                the model checker are questions for the person
#     --out      report directory (default: target/zdl-lint)
#     <dir>      expands to its *.zdl and *.zfl files, skipping target/
#     --         everything after is passed to the Lint plugin, e.g. linters=... (it REPLACES the default set)
#   ZFL files need ZenWave SDK 2.12.0 or newer; with an older one they are reported as FAILED.
#   Set ZW_DEPS (e.g. com.acme:zw-linters) to add custom linter jars: jbang zw -d $ZW_DEPS.
#
# Per file: <out>/<name>.json (<name>.zfl.json for a ZFL; the report) and <out>/<name>.stderr.log (deleted when the run exits 0).
# Stdout: one line per file: OK | WARNINGS (n) -> report | FINDINGS -> report | FAILED (exit n) -> stderr log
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
[[ ${#INPUTS[@]} -gt 0 ]] || { echo "usage: lint-zdl.sh [--strict] [--out <dir>] <file.zdl|file.zfl|dir>... [-- <extra Lint options>]" >&2; exit 2; }

FILES=()
for in in "${INPUTS[@]}"; do
  if [[ -d "$in" ]]; then
    while IFS= read -r f; do FILES+=("$f"); done < <(find "$in" -name target -prune -o \( -name '*.zdl' -o -name '*.zfl' \) -type f -print | sort)
  else
    FILES+=("$in")   # a missing path is passed through on purpose: Lint reports it as exit 2
  fi
done
[[ ${#FILES[@]} -gt 0 ]] || { echo "no .zdl or .zfl files found" >&2; exit 2; }

mkdir -p "$OUT"
DEPS=()
[[ -n "${ZW_DEPS:-}" ]] && DEPS=(-d "$ZW_DEPS")

WORST=0
for f in "${FILES[@]}"; do
  name="$(basename "${f%.zdl}")"
  report="$OUT/$name.json"
  errlog="$OUT/$name.stderr.log"
  # The ZFL linters are named so that an SDK without them fails, instead of finding nothing.
  if [[ "$f" == *.zfl ]]; then options=("zflFile=$f" linters=ZflProblems,ZflSystems,ZflModelChecker)
  else options=("zdlFile=$f" "strict=$STRICT"); fi
  jbang zw "${DEPS[@]}" -p Lint "${options[@]}" format=json "${EXTRA[@]}" >"$report" 2>"$errlog"
  code=$?
  # jbang itself exits 1, with no report, when it cannot resolve the SDK: that is a tooling failure, not findings.
  (( code == 1 )) && [[ ! -s "$report" ]] && code=2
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
