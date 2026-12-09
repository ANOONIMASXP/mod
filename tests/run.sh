#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

split_extract() {
  local src="$1" dir="$2"
  mkdir -p "$dir"
  : > "$dir/domain.bad"
  : > "$dir/white.bad"
  : > "$dir/domain.raw"
  : > "$dir/white.raw"
  awk -v BAD="$dir/domain.bad" -v WBAD="$dir/white.bad" \
      -v AD="$dir/domain.raw" -v WH="$dir/white.raw" \
      -f lib/split-domain.awk "$src"
}

# 正常契约：list 的 domain.txt 混合格式必须被正确拆分
split_extract tests/fixtures/contract-domain.txt "$tmp/ok"
sort -u "$tmp/ok/domain.raw" > "$tmp/ok/domain.clean"
sort -u "$tmp/ok/white.raw" > "$tmp/ok/white.clean"
[ ! -s "$tmp/ok/domain.bad" ] || { echo "FAIL: unexpected domain.bad:" >&2; cat "$tmp/ok/domain.bad" >&2; exit 1; }
[ ! -s "$tmp/ok/white.bad" ] || { echo "FAIL: unexpected white.bad:" >&2; cat "$tmp/ok/white.bad" >&2; exit 1; }
diff -u tests/fixtures/expected.ad.txt "$tmp/ok/domain.clean"
diff -u tests/fixtures/expected.white.txt "$tmp/ok/white.clean"

# 契约破坏：非标准拦截行、非法 @@ 域名都应被识别
split_extract tests/fixtures/bad-domain.txt "$tmp/bad"
[ -s "$tmp/bad/domain.bad" ] || { echo "FAIL: expected a bad block line" >&2; exit 1; }
[ -s "$tmp/bad/white.bad" ] || { echo "FAIL: expected a bad @@ line" >&2; exit 1; }

echo "ok: contract"
echo "all tests passed"
