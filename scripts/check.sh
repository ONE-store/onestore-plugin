#!/usr/bin/env bash
# 배포 전 점검. 저장소 루트 어디에서 실행해도 된다.
#   scripts/check.sh            기본 점검 (1~4)
#   scripts/check.sh --public   공개 저장소용. 공개 금지 문자열 검사(5)를 더한다.
# 필요한 것: bash, python3, grep, claude(4번)
set -u
cd "$(dirname "$0")/.." || exit 1

PUBLIC=0
[ "${1:-}" = "--public" ] && PUBLIC=1

FAIL=0
pass() { echo "통과  $1"; }
fail() { echo "실패  $1"; [ -n "${2:-}" ] && echo "$2" | sed 's/^/      /'; FAIL=1; }

# 지원 환경: Claude Code, Codex
#   .claude-plugin/plugin.json  Claude Code·Codex 공통 매니페스트 (mcpServers 포함)
#   plugin.json, mcp.json        표준 형식. Codex는 있으면 이 두 파일을 우선해서 읽는다
MANIFESTS=".claude-plugin/plugin.json plugin.json"

# 1. 매니페스트 2곳의 name·version·description 일치
OUT=$(python3 - $MANIFESTS <<'PY' 2>&1
import json, sys
rows, bad = [], False
for p in sys.argv[1:]:
    try:
        d = json.load(open(p, encoding="utf-8"))
    except Exception as e:
        print(f"{p}: 읽기 실패 ({e})"); bad = True; continue
    rows.append((p, d.get("name"), d.get("version"), d.get("description")))
for i, key in ((1, "name"), (2, "version"), (3, "description")):
    vals = {r[i] for r in rows}
    if len(vals) != 1 or None in vals:
        bad = True
        for r in rows:
            print(f"{key} {r[0]}: {r[i]}")
sys.exit(1 if bad else 0)
PY
)
if [ $? -eq 0 ]; then pass "1. 매니페스트 2곳 name·version·description 일치"; else fail "1. 매니페스트 2곳 name·version·description 일치" "$OUT"; fi

# 2. MCP 서버 이름·주소 일치 (매니페스트 안 mcpServers, mcp.json, 있으면 .mcp.json)
OUT=$(python3 - <<'PY' 2>&1
import json, os, sys
srcs, bad = {}, False
def load(p, inline=False):
    d = json.load(open(p, encoding="utf-8"))
    return {k: v.get("url") for k, v in d.get("mcpServers", {}).items()}
try:
    srcs[".claude-plugin/plugin.json (mcpServers)"] = load(".claude-plugin/plugin.json")
except Exception as e:
    print(f".claude-plugin/plugin.json: 읽기 실패 ({e})"); bad = True
for p in ("mcp.json", ".mcp.json"):
    if os.path.exists(p):
        try: srcs[p] = load(p)
        except Exception as e: print(f"{p}: 읽기 실패 ({e})"); bad = True
if not all(srcs.values()) or len({json.dumps(m, sort_keys=True) for m in srcs.values()}) > 1:
    bad = True
    for p, m in srcs.items(): print(f"{p}: {m}")
sys.exit(1 if bad else 0)
PY
)
if [ $? -eq 0 ]; then pass "2. MCP 서버 이름·주소 일치"; else fail "2. MCP 서버 이름·주소 일치" "$OUT"; fi

# 3. CHANGELOG.md가 있으면 현재 version 섹션이 있어야 한다
VERSION=$(python3 -c 'import json;print(json.load(open(".claude-plugin/plugin.json",encoding="utf-8")).get("version",""))' 2>/dev/null)
if [ ! -f CHANGELOG.md ]; then
  pass "3. CHANGELOG 현재 버전 섹션 (CHANGELOG.md 없음, 건너뜀)"
elif [ -n "$VERSION" ] && grep -qxE "##[[:space:]]+${VERSION//./\\.}[[:space:]]*" CHANGELOG.md; then
  pass "3. CHANGELOG 현재 버전 섹션 (## $VERSION)"
else
  fail "3. CHANGELOG 현재 버전 섹션" "매니페스트 version은 ${VERSION:-(읽기 실패)}인데 CHANGELOG.md에 '## ${VERSION}' 섹션이 없습니다."
fi

# 4. claude plugin validate
if ! command -v claude >/dev/null 2>&1; then
  fail "4. claude plugin validate" "claude 명령을 찾을 수 없습니다."
else
  OUT=$(claude plugin validate . 2>&1)
  if [ $? -eq 0 ]; then pass "4. claude plugin validate"; else fail "4. claude plugin validate" "$OUT"; fi
fi

# 5. 공개 금지 문자열 (--public일 때만)
if [ $PUBLIC -eq 1 ]; then
  OUT=$(grep -rnIE 'qa-mcp-console|wiki\.onestorecorp|jira\.onestorecorp|bitbucket\.onestorecorp|gmail\.com|초안|내부 검토' \
        --exclude-dir=.git --exclude=check.sh . | cut -c1-200)
  if [ -z "$OUT" ]; then pass "5. 공개 금지 문자열 없음"; else fail "5. 공개 금지 문자열 없음" "$OUT"; fi
else
  echo "생략  5. 공개 금지 문자열 (--public일 때만 검사)"
fi

echo
if [ $FAIL -eq 0 ]; then echo "결과: 모두 통과"; else echo "결과: 실패 항목 있음"; exit 1; fi
