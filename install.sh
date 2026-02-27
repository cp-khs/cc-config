#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://bitbucket.org/coinplugin/cc-config.git"
INSTALL_DIR="${CC_CONFIG_DIR:-$HOME/.config/cc-config}"
ZSHRC="$HOME/.zshrc"
SOURCE_LINE="source ${INSTALL_DIR}/cc-config.zsh"

# ── 출력 헬퍼 ─────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()    { printf "${GREEN}✅ %s${NC}\n" "$*"; }
warn()  { printf "${YELLOW}⚠️  %s${NC}\n" "$*"; }
die()   { printf "${RED}❌ %s${NC}\n" "$*" >&2; exit 1; }
step()  { printf "\n▶ %s\n" "$*"; }

# ── 사전 확인 ─────────────────────────────────────────────────
printf "\n╔══════════════════════════════════════╗\n"
printf   "║      cc-config 설치                  ║\n"
printf   "╚══════════════════════════════════════╝\n\n"

command -v git >/dev/null 2>&1 || die "git이 설치되어 있지 않습니다."

# ── 0. 구 경로 자동 마이그레이션 ──────────────────────────────
OLD_DEFAULT_DIR="$HOME/.config/claude"
if [[ "$INSTALL_DIR" != "$OLD_DEFAULT_DIR" && -d "${OLD_DEFAULT_DIR}/.git" && ! -e "$INSTALL_DIR" ]]; then
  step "구 경로 마이그레이션: ${OLD_DEFAULT_DIR} → ${INSTALL_DIR}"
  mv "$OLD_DEFAULT_DIR" "$INSTALL_DIR"
  ln -s "$INSTALL_DIR" "$OLD_DEFAULT_DIR"
  ok "마이그레이션 완료 (심볼릭 링크 복구: ${OLD_DEFAULT_DIR} → ${INSTALL_DIR})"
fi

# ── 1. 클론 또는 업데이트 ─────────────────────────────────────
step "저장소 설치: ${INSTALL_DIR}"

if [[ -d "${INSTALL_DIR}/.git" ]]; then
  # Case A: git 저장소 — git pull 업데이트
  warn "이미 설치되어 있습니다. 최신 버전으로 업데이트합니다."
  git -C "$INSTALL_DIR" pull
  ok "업데이트 완료"
elif [[ -f "${INSTALL_DIR}/cc-config.zsh" ]]; then
  # Case B: 배포 모드 (.git 없음, cc-config.zsh 있음) — 임시 clone 후 핵심 파일만 복사
  warn "배포 모드: 핵심 파일만 업데이트합니다 (secrets/profile 보존)."
  TMP_DIR=$(mktemp -d)
  git clone --depth=1 "$REPO_URL" "$TMP_DIR" >/dev/null 2>&1
  cp "$TMP_DIR/cc-config.zsh" "$INSTALL_DIR/cc-config.zsh"
  cp "$TMP_DIR/install.sh"    "$INSTALL_DIR/install.sh"
  cp "$TMP_DIR/README.md"     "$INSTALL_DIR/README.md"
  [[ -f "$TMP_DIR/SETUP_COMPLETE.md" ]] && cp "$TMP_DIR/SETUP_COMPLETE.md" "$INSTALL_DIR/SETUP_COMPLETE.md"
  for f in "$TMP_DIR/profiles/"*.env; do
    [[ -f "$f" ]] && cp "$f" "$INSTALL_DIR/profiles/$(basename "$f")"
  done
  rm -rf "$TMP_DIR"
  ok "배포 모드 업데이트 완료"
elif [[ -d "$INSTALL_DIR" ]]; then
  # Case C: cc-config가 아닌 기존 디렉토리 — 에러
  die "${INSTALL_DIR} 디렉토리가 이미 존재합니다 (cc-config repo 아님).
       다른 경로를 지정하려면:
       CC_CONFIG_DIR=~/my-cc-config bash <(curl -fsSL <설치 URL>)"
else
  # Case D: 신규 — clone
  git clone "$REPO_URL" "$INSTALL_DIR"
  ok "클론 완료: ${INSTALL_DIR}"
fi

# ── 2. zshrc에 source 추가 ────────────────────────────────────
step "~/.zshrc 설정"

if [[ -f "$ZSHRC" ]] && grep -qF "cc-config.zsh" "$ZSHRC"; then
  ok "~/.zshrc: 이미 설정되어 있습니다"
else
  {
    printf "\n# Claude Code 설정 관리\n"
    printf "%s\n" "$SOURCE_LINE"
  } >> "$ZSHRC"
  ok "~/.zshrc에 추가됨: ${SOURCE_LINE}"
fi

# ── 완료 안내 ─────────────────────────────────────────────────
printf "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
ok "설치 완료!"
printf "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n\n"

printf "다음 단계를 순서대로 실행하세요:\n\n"
printf "  1. exec zsh                   # 쉘 재시작\n"
printf "  2. cc-config init glm         # GLM API Key 설정\n"
printf "  3. cc-config init openrouter  # OpenRouter API Key 설정 (선택)\n"
printf "\n"
printf "사용 방법:\n"
printf "  cc-config plan    # Claude Plan으로 전환\n"
printf "  cc-config glm     # GLM으로 전환\n"
printf "  cc-config help    # 전체 명령어 보기\n\n"
