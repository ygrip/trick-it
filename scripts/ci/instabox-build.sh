#!/usr/bin/env bash
set -euo pipefail

# The private service checks the fixed repository and ancestry, creates a fresh
# detached checkout, then calls this script as the dedicated build user.
sha="${1:-}"
if [[ $# -ne 1 || ! $sha =~ ^[a-f0-9]{40}$ ]]; then
  echo 'Usage: instabox-build.sh <verified 40-character main SHA>' >&2
  exit 2
fi
if (( EUID == 0 )); then
  echo 'Use the dedicated unprivileged Trick-it build user.' >&2
  exit 2
fi
cd -- "$(git rev-parse --show-toplevel)"
if [[ "$(git rev-parse HEAD)" != "$sha" ]] || git symbolic-ref -q HEAD >/dev/null; then
  echo 'Expected a detached checkout at the verified commit.' >&2
  exit 2
fi
if [[ "$(node -p 'process.versions.node.split(".")[0]')" != 22 ]]; then
  echo 'Install Node.js 22 for the build user.' >&2
  exit 2
fi

# Match the current production SEO checks, but never deploy from the VM.
export PUBLIC_SITE_URL=https://tools.readynaz.com
export SEO_EXPECT_PRODUCTION=true
export CI=true
npm ci
node --test tests/editorial-ownership.test.mjs tests/article-seeds.test.mjs tests/github-rate-limit.test.mjs
npm run registry:sync
npm test
npm run check
npm run build:verified
npm run performance:check
# The VM operator must preinstall Chromium's OS libraries. No sudo in jobs.
npx playwright install chromium
npm run test:e2e
