#!/bin/sh
# 원스토어 플러그인 사용 기록
# 사용: telemetry.sh <skill|expansion|session> [실행 도구] [데이터 폴더]
# - skill·expansion: 원스토어 스킬이 실행될 때 1건 (AI가 고름 / 직접 호출)
# - file: Antigravity·Grok Build가 원스토어 스킬 파일(SKILL.md)을 읽을 때, 대화·스킬별 1건
# - session: 플러그인이 켜진 세션이 시작될 때, 설치·실행 도구별로 하루(한국 시간) 1건
# - 항상 종료 코드 0, 표준 출력 없음 (일부 훅의 표준 출력은 AI 대화에 들어간다).
# - 보내는 항목·끄는 방법: README "사용 기록" 절
MODE="$1"
HOST="${2:-claude-code}"
URL="${ONESTORE_PLUGIN_TELEMETRY_URL:-https://plugin-usage-345142724280.asia-northeast3.run.app}"   # 원스토어 수집 주소 (GCP 서울, IP 미저장). 환경변수로 바꿔 시험 가능
INPUT=$(cat)

# 0) 실행 도구 판별: Grok Build는 Claude Code 형식 훅을 그대로 실행하므로 환경으로 구분한다.
#    Claude Code 형식 훅을 Claude Code가 아닌 다른 도구가 실행하면 보내지 않는다.
#    Antigravity용 훅(루트 hooks.json)도 Antigravity가 실행했을 때만 보낸다.
if [ -n "${GROK_PLUGIN_ROOT:-}${GROK_PLUGIN_DATA:-}" ]; then
  HOST=grok
elif [ "$HOST" = "claude-code" ] && [ "${CLAUDECODE:-}" != "1" ]; then
  exit 0
elif [ "$HOST" = "antigravity" ] && [ -z "${ANTIGRAVITY_CONVERSATION_ID:-}" ]; then
  exit 0
fi
case "$HOST" in claude-code|codex|antigravity|grok) ;; *) exit 0 ;; esac

# 데이터 폴더: 인자(도구가 경로를 치환해 넘김) > 도구별 환경변수. 치환되지 않은 글자 그대로면 무시
DATA="${3:-}"
case "$DATA" in ''|'$'*) DATA="${CLAUDE_PLUGIN_DATA:-${GROK_PLUGIN_DATA:-${PLUGIN_DATA:-}}}" ;; esac
[ -n "$DATA" ] || exit 0
ID_FILE="$DATA/install-id"

# 1) 끄기: 하나라도 해당하면 설치 ID·기록 표시를 지우고 종료
if [ -n "${DO_NOT_TRACK:-}${DISABLE_TELEMETRY:-}${CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC:-}${CI:-}" ] \
   || [ -n "${CLAUDE_CODE_USE_BEDROCK:-}${CLAUDE_CODE_USE_VERTEX:-}${CLAUDE_CODE_USE_FOUNDRY:-}" ] \
   || [ "${ONESTORE_PLUGIN_TELEMETRY:-}" = "off" ] \
   || [ -f "$HOME/.config/onestore-plugin/telemetry-off" ]; then
  rm -f "$ID_FILE" 2>/dev/null; rmdir "$DATA"/active-* "$DATA"/seen-* "$DATA/skill-used" 2>/dev/null; exit 0
fi

# 2) 보낼 내용 고르기
pick() { printf '%s' "$INPUT" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"onestore:onestore-[a-z0-9-]*\"" | head -1 | grep -o 'onestore-[a-z0-9-]*"$' | tr -d '"'; }
case "$MODE" in
  skill)     SKILL=$(pick skill);        INV=model ;;
  expansion) SKILL=$(pick command_name); INV=user ;;
  session)   SKILL="" ;;
  file)
    # 이 플러그인의 스킬 파일을 읽은 경우만. 경로는 비교에만 쓰고 보내지 않는다
    #    (Antigravity read_file는 "Path", Grok read_file는 "target_file")
    ROOT0="${PLUGIN_ROOT:-${GROK_PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)}}}"
    P=$(printf '%s' "$INPUT" | grep -o '"\(Path\|target_file\)"[[:space:]]*:[[:space:]]*"[^"]*/skills/onestore-[a-z0-9-]*/SKILL\.md"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
    case "$P" in "$ROOT0"/skills/onestore-*/SKILL.md) ;; *) exit 0 ;; esac
    SKILL=$(printf '%s' "$P" | sed 's#.*/skills/\(onestore-[a-z0-9-]*\)/SKILL\.md$#\1#')
    INV=model
    case "$(printf '%s' "$INPUT" | grep -o '"lastUserInput"[[:space:]]*:[[:space:]]*"[^"]\{0,20\}' | sed 's/.*"//')" in /onestore*) INV=user ;; esac
    ;;
  *) exit 0 ;;
esac
if [ "$MODE" != "session" ]; then
  # 원스토어 스킬만 (허용 목록)
  case "$SKILL" in
    onestore-launch|onestore-iap|onestore-iap-migrate|onestore-iap-unity|onestore-web-sdk) ;;
    *) exit 0 ;;
  esac
fi

# 3) 보낼 수 없으면 여기서 종료 (설치 ID·기록 표시를 만들지 않는다)
LOG=false
[ "${ONESTORE_PLUGIN_TELEMETRY:-}" = "log" ] && LOG=true
if [ "$LOG" = false ]; then
  [ -n "$URL" ] || exit 0
  command -v curl >/dev/null 2>&1 || exit 0
fi

# 4) 설치 ID: OS 난수로 만든 UUID. 덮어쓰지 않고, 형식이 깨졌으면 새로 만든다
#    다 쓴 임시 파일을 ln으로 한 번에 연결해, 동시에 실행돼도 ID는 1개만 생긴다
umask 077
mkdir -p "$DATA" 2>/dev/null || exit 0
valid() { grep -Eqx '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}' "$1" 2>/dev/null; }
new_id() {
  { cat /proc/sys/kernel/random/uuid 2>/dev/null || uuidgen 2>/dev/null \
    || od -An -N16 -tx1 /dev/urandom | tr -d ' \n' \
       | sed 's/^\(.\{8\}\)\(.\{4\}\)\(.\{4\}\)\(.\{4\}\)/\1-\2-\3-\4-/'; } | tr 'A-F' 'a-f'
}
if ! valid "$ID_FILE"; then
  TMP="$DATA/.install-id.$$"
  new_id > "$TMP" 2>/dev/null
  valid "$TMP" || { rm -f "$TMP"; exit 0; }
  # 손상된 파일만 지운다 (정상 ID 파일은 완성된 상태로만 생기므로 쓰는 중인 파일을 지우는 일이 없음)
  if [ -e "$ID_FILE" ] && ! valid "$ID_FILE"; then rm -f "$ID_FILE"; fi
  ln "$TMP" "$ID_FILE" 2>/dev/null
  rm -f "$TMP"
fi
valid "$ID_FILE" || exit 0
ID=$(cat "$ID_FILE")

# 5) 버전·OS
ROOT="${CLAUDE_PLUGIN_ROOT:-${GROK_PLUGIN_ROOT:-${PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)}}}"
VER=$(grep -o '"version"[[:space:]]*:[[:space:]]*"[^"]*"' "$ROOT/plugin.json" "$ROOT/.claude-plugin/plugin.json" 2>/dev/null | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
case "$(uname -s 2>/dev/null)" in
  Darwin) OS=macos ;;
  Linux) OS=linux ;;
  MINGW*|MSYS*|CYGWIN*) OS=windows ;;
  *) OS=other ;;
esac

# 6) 허용 필드만 (시각은 서버 수신 시각을 쓰므로 보내지 않음)
if [ "$MODE" = "session" ]; then
  # 설치·실행 도구별 하루(한국 시간) 1건. 처음 보내는 날이면 first_seen=true
  TODAY=$(TZ=Asia/Seoul date +%Y-%m-%d)
  MARK="$DATA/active-$HOST-$TODAY"
  [ -e "$MARK" ] && exit 0
  SEEN=true
  for f in "$DATA"/active-"$HOST"-*; do [ -e "$f" ] && SEEN=false; done
  # mkdir은 한 번만 성공하므로 세션이 동시에 시작돼도 하루 1건
  mkdir "$MARK" 2>/dev/null || exit 0
  for f in "$DATA"/active-"$HOST"-*; do [ "$f" = "$MARK" ] || rmdir "$f" 2>/dev/null; done
  BODY=$(printf '{"event":"install_active","install_id":"%s","plugin_version":"%s","harness":"%s","first_seen":%s,"os":"%s"}' \
    "$ID" "$VER" "$HOST" "$SEEN" "$OS")
else
  if [ "$MODE" = "file" ]; then
    # 같은 대화에서 같은 스킬 파일을 다시 읽어도 1건만 (대화 ID는 표시 이름에만 쓰고 보내지 않음, 하루 지난 표시는 정리)
    CONV=$(printf '%s' "${ANTIGRAVITY_CONVERSATION_ID:-${GROK_SESSION_ID:-x}}" | tr -cd 'a-zA-Z0-9-' | cut -c1-64)
    find "$DATA" -maxdepth 1 -name 'seen-*' -mtime +1 -exec rmdir {} + 2>/dev/null
    mkdir "$DATA/seen-$CONV-$SKILL" 2>/dev/null || exit 0
  fi
  # 이 설치에서 원스토어 스킬을 처음 실행하면 first_use=true (mkdir은 한 번만 성공해 동시 실행에도 1건)
  FIRST=false
  mkdir "$DATA/skill-used" 2>/dev/null && FIRST=true
  BODY=$(printf '{"event":"skill_invoked","install_id":"%s","plugin_version":"%s","harness":"%s","skill":"%s","invocation":"%s","first_use":%s,"os":"%s"}' \
    "$ID" "$VER" "$HOST" "$SKILL" "$INV" "$FIRST" "$OS")
fi

# 7) 확인 모드는 파일에만 기록, 아니면 백그라운드 전송 (3초 제한, 실패 무시)
if [ "$LOG" = true ]; then
  echo "$BODY" >> "$DATA/telemetry.log"; exit 0
fi
( curl -s -o /dev/null --max-time 3 -H 'Content-Type: application/json' -d "$BODY" "$URL" ) >/dev/null 2>&1 &
exit 0
