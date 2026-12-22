#!/usr/bin/env bash
# Build the vault in docs/ as a website with icosahedrite, the engine of the
# MathStruct sites (https://github.com/MathStruct/Icosahedrite). Needs git and Node >= 22.18.
#
#   site/build.sh            # -> site/public/
#   site/build.sh --serve    # live preview on http://localhost:8080/mage-game/, rebuilt as you edit
#
# The engine is cloned into site/.quartz/ (gitignored) and moved to ICOSAHEDRITE_REF on every build.
# To hold the site at a version, set ICOSAHEDRITE_REF to a commit.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTENT="$HERE/../docs"
ICOSAHEDRITE_REF="${ICOSAHEDRITE_REF:-main}"

ENGINE="${ICOSAHEDRITE_DIR:-$HERE/.quartz}"
if [[ -z "${ICOSAHEDRITE_DIR:-}" ]]; then
  [[ -d "$ENGINE/.git" ]] || git clone -q --depth 1 https://github.com/MathStruct/Icosahedrite.git "$ENGINE"
  if git -C "$ENGINE" fetch -q --depth 1 origin "$ICOSAHEDRITE_REF"; then
    git -C "$ENGINE" checkout -q -f --detach FETCH_HEAD
  else
    echo ">> offline: building with site/.quartz as it is ($(git -C "$ENGINE" rev-parse --short HEAD))"
  fi
fi
exec "$ENGINE/mathstruct/site.sh" "$HERE" "$CONTENT" "$@"
