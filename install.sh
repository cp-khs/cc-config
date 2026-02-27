#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/cp-khs/cc-config.git"
INSTALL_DIR="${CC_CONFIG_DIR:-$HOME/.config/cc-config}"
SOURCE_LINE="source ${INSTALL_DIR}/cc-config.sh"

# ── 출력 헬퍼 ─────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()    { printf "${GREEN}✅ %s${NC}\n" "$*"; }
warn()  { printf "${YELLOW}⚠️  %s${NC}\n" "$*"; }
die()   { printf "${RED}❌ %s${NC}\n" "$*" >&2; exit 1; }
step()  { printf "\n▶ %s\n" "$*"; }

printf "\n╔══════════════════════════════════════╗\n"
printf   "║      cc-config 설치                  ║\n"
printf   "╚══════════════════════════════════════╝\n\n"

command -v git >/dev/null 2>&1 || die "git이 설치되어 있지 않습니다."

# ── 0. 구 경로 자동 마이그레이션 ──────────────────────────────
OLD_DEFAULT_DIR="$HOME/.config/claude"
if [[ "$INSTALL_DIR" != "$OLD_DEFAULT_DIR" && -f "${OLD_DEFAULT_DIR}/cc-config.sh" && ! -e "$INSTALL_DIR" ]]; then
  step "구 경로 마이그레이션: ${OLD_DEFAULT_DIR} → ${INSTALL_DIR}"
  mv "$OLD_DEFAULT_DIR" "$INSTALL_DIR"
  ok "마이그레이션 완료"
fi

# ── 1. 설치 또는 업데이트 ─────────────────────────────────────
if [[ -d "$INSTALL_DIR" && ! -f "${INSTALL_DIR}/cc-config.sh" ]]; then
  die "${INSTALL_DIR} 디렉토리가 이미 존재합니다 (cc-config 설치 아님).
       다른 경로를 지정하려면:
       CC_CONFIG_DIR=~/my-cc-config bash <(curl -fsSL https://raw.githubusercontent.com/cp-khs/cc-config/master/install.sh)"
fi

if [[ -f "${INSTALL_DIR}/cc-config.sh" ]]; then
  step "업데이트: ${INSTALL_DIR}"
  warn "이미 설치되어 있습니다. 최신 버전으로 업데이트합니다."
else
  step "신규 설치: ${INSTALL_DIR}"
  mkdir -p "${INSTALL_DIR}/profiles"
fi

TMP_DIR=$(mktemp -d)
git clone --depth=1 "$REPO_URL" "$TMP_DIR" >/dev/null 2>&1
cp "$TMP_DIR/cc-config.sh" "$INSTALL_DIR/cc-config.sh"
cp "$TMP_DIR/install.sh"    "$INSTALL_DIR/install.sh"
cp "$TMP_DIR/README.md"     "$INSTALL_DIR/README.md"
for f in "$TMP_DIR/profiles/"*.env; do
  [[ -f "$f" ]] && cp "$f" "$INSTALL_DIR/profiles/$(basename "$f")"
done
rm -rf "$TMP_DIR"
ok "파일 복사 완료 (secrets/profile 보존)"

# ── 2. rc 파일에 source 추가 ──────────────────────────────────
step "쉘 설정"

case "$SHELL" in
  */zsh)  RC_FILE="$HOME/.zshrc" ;;
  */bash) RC_FILE="$HOME/.bashrc" ;;
  *)
    warn "지원하지 않는 쉘: $SHELL"
    printf "수동으로 추가하세요:\n  %s\n\n" "$SOURCE_LINE"
    RC_FILE=""
    ;;
esac

if [[ -n "$RC_FILE" ]]; then
  if grep -qF "cc-config.sh" "$RC_FILE" 2>/dev/null; then
    ok "${RC_FILE}: 이미 설정되어 있습니다"
  else
    {
      printf "\n# Claude Code 설정 관리\n"
      printf "%s\n" "$SOURCE_LINE"
    } >> "$RC_FILE"
    ok "${RC_FILE}에 추가됨"
  fi
fi

# ── 완료 안내 ─────────────────────────────────────────────────
printf "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
ok "완료!"
printf "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n\n"

printf "다음 단계를 순서대로 실행하세요:\n\n"
printf "  1. exec \$SHELL                 # 쉘 재시작\n"
printf "  2. cc-config init glm         # GLM API Key 설정\n"
printf "  3. cc-config init openrouter  # OpenRouter API Key 설정 (선택)\n"
printf "\n"
printf "사용 방법:\n"
printf "  cc-config plan    # Claude Plan으로 전환\n"
printf "  cc-config glm     # GLM으로 전환\n"
printf "  cc-config help    # 전체 명령어 보기\n\n"
