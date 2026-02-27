#!/usr/bin/env bash
# deploy.sh — 개발 디렉토리 → 설치 디렉토리 동기화
# 사용: bash ~/ai_works/cc-config/deploy.sh
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${CC_CONFIG_DIR:-$HOME/.config/cc-config}"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
ok()   { printf "${GREEN}✅ %s${NC}\n" "$*"; }
warn() { printf "${YELLOW}⚠️  %s${NC}\n" "$*"; }
die()  { printf "${RED}❌ %s${NC}\n" "$*" >&2; exit 1; }
step() { printf "\n▶ %s\n" "$*"; }

printf "\n╔══════════════════════════════════════╗\n"
printf   "║      cc-config 배포                  ║\n"
printf   "╚══════════════════════════════════════╝\n\n"
printf "  src:  %s\n" "$SRC_DIR"
printf "  dest: %s\n\n" "$INSTALL_DIR"

[[ -d "$INSTALL_DIR" ]] || die "설치 디렉토리가 없습니다: ${INSTALL_DIR}"
[[ -f "${INSTALL_DIR}/cc-config.zsh" ]] || die "${INSTALL_DIR}는 cc-config 설치 디렉토리가 아닙니다."
[[ -d "${INSTALL_DIR}/.git" ]] && warn "설치 디렉토리에 .git이 존재합니다. git pull 사용을 권장합니다."

step "핵심 파일 복사 (secrets/profile 보존)"
cp "$SRC_DIR/cc-config.zsh" "$INSTALL_DIR/cc-config.zsh"
cp "$SRC_DIR/install.sh"    "$INSTALL_DIR/install.sh"
cp "$SRC_DIR/README.md"     "$INSTALL_DIR/README.md"
[[ -f "$SRC_DIR/SETUP_COMPLETE.md" ]] && cp "$SRC_DIR/SETUP_COMPLETE.md" "$INSTALL_DIR/SETUP_COMPLETE.md"
ok "cc-config.zsh, install.sh, README.md 복사 완료"

step "profiles/*.env 동기화"
for f in "$SRC_DIR/profiles/"*.env; do
  [[ -f "$f" ]] && cp "$f" "$INSTALL_DIR/profiles/$(basename "$f")" && ok "  $(basename "$f")"
done

printf "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
ok "배포 완료!"
printf "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n\n"
printf "  exec zsh   # 변경 적용을 위해 쉘 재시작\n\n"
