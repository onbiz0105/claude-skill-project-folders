#!/usr/bin/env bash
# Self-check: good names pass, bad names fail, `next` counts up.
set -euo pipefail
pf="$(dirname "$(readlink -f "$0")")/pf.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir "$t"/{101_skill_a,202_web_b-c,301_design_x,401_tool_y,001_doc_z}
PF_ROOT=$t bash "$pf" check >/dev/null || { echo "FAIL: good names rejected"; exit 1; }
for bad in 101_web_a 20_web_a 202_web_A 301_common_a 999_web_a 202_web_a_b; do
  mkdir "$t/$bad"; PF_ROOT=$t bash "$pf" check >/dev/null && { echo "FAIL: accepted $bad"; exit 1; }; rmdir "$t/$bad"
done
[[ $(PF_ROOT=$t bash "$pf" next 2) == 203 ]] || { echo "FAIL: next"; exit 1; }
echo "selftest OK"
