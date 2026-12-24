#!/usr/bin/env bash
# Refreshes the third-party and ZenWave reference material in templates/ by fetching the latest versions, then
# copies it into the skills (sync-references.sh). Review the result with `git diff`.
#
#   scripts/update-references.sh
#   SITE_URL=http://localhost:4330 scripts/update-references.sh      # a local build of the site (npm run build,
#                                                                     # then serve dist/ on any port)
#   SITE_URL=file:///C:/path/to/ZenWave360.github.io/dist scripts/update-references.sh   (Windows: drive letter)
#
# Sources, overridable with environment variables:
#   GRILLING_URL  Matt Pocock's grilling skill (MIT), and its LICENSE next to it
#   SITE_URL      zenwave360.io (default https://www.zenwave360.io). The ZDL and ZFL references are its generated
#                 "for agents" pages, built from the docs pages and their sources; the grammars, the modeling rules,
#                 the lint guide and the naming conventions are those sources, served raw under /languages/.
#                 Edit them in the site repository (src/content/docs/ZenWave360/, src/content/languages/), never here.
#   ARCADIA       the folder with the arcadia-editions repositories (the examples)
#   ARCADIA_REF   the tag the examples are read at, never the working copies. Keep it the same as the site's
#                 (src/content/languages/sources.json)
# A source that is missing is reported and its current copy kept.
set -uo pipefail
cd "$(dirname "$0")/.."
here=$(pwd)
workspace=$(cd .. && pwd)

GRILLING_URL=${GRILLING_URL:-https://raw.githubusercontent.com/mattpocock/skills/main}
SITE_URL=${SITE_URL:-https://www.zenwave360.io}
SITE_URL=${SITE_URL%/}
ARCADIA_REF=${ARCADIA_REF:-website-docs/2026-12}
ARCADIA=${ARCADIA:-$(cd "$workspace/../arcadia-editions" 2>/dev/null && pwd)}

missing=0
fetch() {   # fetch <url> <target>
  local tmp; tmp=$(mktemp)
  if curl -fsSL "$1" -o "$tmp" && [[ -s "$tmp" ]]; then mkdir -p "$(dirname "$2")"; mv "$tmp" "$2"; echo "updated $2"
  else rm -f "$tmp"; echo "MISSING $1 (kept $2)"; missing=1; fi
}
example() { # example <repository> <file> <target>
  local tmp; tmp=$(mktemp)
  if git -C "$ARCADIA/$1" show "$ARCADIA_REF:$2" > "$tmp" 2>/dev/null; then mkdir -p "$(dirname "$3")"; mv "$tmp" "$3"; echo "updated $3"
  else rm -f "$tmp"; echo "MISSING $1 $ARCADIA_REF:$2 (kept $3)"; missing=1; fi
}

# Grilling: Matt Pocock's skill, verbatim, with its licence.
fetch "$GRILLING_URL/skills/productivity/grilling/SKILL.md" templates/grilling/mattpocock-grilling.md
fetch "$GRILLING_URL/LICENSE" templates/grilling/LICENSE-mattpocock

# The ZenWave languages, from the site: the generated references for agents and their sources.
L=templates/zenwave-languages
fetch "$SITE_URL/docs/event-driven-design/zenwave-flow-language/for-agents.md" "$L/ZFL-for-agents.md"
fetch "$SITE_URL/docs/event-driven-design/zenwave-domain-language/for-agents.md" "$L/ZDL-for-agents.md"
fetch "$SITE_URL/languages/zfl/Zfl.g4" "$L/grammar/Zfl.g4"
fetch "$SITE_URL/languages/zdl/Zdl.g4" "$L/grammar/Zdl.g4"
fetch "$SITE_URL/languages/zdl/modeling-rules.md" "$L/modeling-rules.md"
fetch "$SITE_URL/languages/zdl/lint.md" "$L/lint.md"
fetch "$SITE_URL/languages/zdl/asyncapi-naming-conventions.md" "$L/asyncapi-naming-conventions.md"

# The Arcadia Editions examples, both deployment shapes.
example arcadia-editions-architecture business-flows/place-order-flow.zfl "$L/examples/place-order-flow.zfl"
example orders-checkout-api domain-model.zdl "$L/examples/microservices/orders-checkout-domain-model.zdl"
example payments-processing-api domain-model.zdl "$L/examples/microservices/payments-processing-domain-model.zdl"
example arcadia-editions-modulith-api orders-checkout-domain-model.zdl "$L/examples/modulith/orders-checkout-domain-model.zdl"
example arcadia-editions-modulith-api payments-processing-domain-model.zdl "$L/examples/modulith/payments-processing-domain-model.zdl"

cd "$here" && bash scripts/sync-references.sh >/dev/null && echo "synced into the skills"
exit $missing
