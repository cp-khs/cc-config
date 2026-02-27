# Claude Code 설정 관리 플러그인
# 설치: ~/.zshrc 에 아래 한 줄 추가
#   source ~/.config/cc-config/cc-config.zsh

# 이 스크립트가 위치한 디렉토리 자동 감지 (zsh/bash 공통)
if [[ -n "${ZSH_VERSION:-}" ]]; then
  _CC_DIR="${${(%):-%x}:A:h}"
elif [[ -n "${BASH_VERSION:-}" ]]; then
  _CC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

# ── 메인 명령어 ───────────────────────────────────────────────

cc-config() {
  local cmd="${1:-}"
  shift 2>/dev/null

  case "$cmd" in
    plan|bedrock)
      _cc_apply "$cmd"
      ;;
    glm)
      _cc_apply_with_secret glm
      ;;
    openrouter)
      _cc_apply_with_secret openrouter
      ;;
    init)
      _cc_init "$@"
      ;;
    set)
      _cc_set_default "$@"
      ;;
    list|ls)
      _cc_list
      ;;
    current)
      _cc_current
      ;;
    show)
      _cc_show
      ;;
    *)
      _cc_usage
      ;;
  esac
}

# ── 프로파일 적용 ─────────────────────────────────────────────

_cc_apply() {
  local profile="$1"
  local extra_vars="${2:-}"  # 추가로 출력할 vars 파일 (secrets 등)
  local env_file="${_CC_DIR}/profiles/${profile}.env"
  if [[ ! -f "$env_file" ]]; then
    echo "❌ Profile not found: $profile"
    echo "   Available: $(ls "${_CC_DIR}/profiles/"*.env 2>/dev/null | xargs -I{} basename {} .env | tr '\n' ' ')"
    return 1
  fi
  source "$env_file" || return 1
  _cc_print_vars "$env_file"
  [[ -n "$extra_vars" ]] && _cc_print_vars "$extra_vars"
  echo "✅ Switched to: ${profile} (current session only)"
}

_cc_apply_with_secret() {
  local profile="$1"
  local secret_file="${_CC_DIR}/secrets/${profile}.secret"
  if [[ ! -f "$secret_file" ]]; then
    echo "❌ ${profile} API key not configured."
    echo "   Run: cc-config init ${profile}"
    return 1
  fi
  source "$secret_file"
  _cc_apply "$profile" "$secret_file"
}

_cc_print_vars() {
  local env_file="$1"
  local line var_name var_val
  while IFS= read -r line; do
    var_name="${line#export }"
    var_name="${var_name%%=*}"
    if [[ -n "${ZSH_VERSION:-}" ]]; then
      var_val="${(P)var_name}"
    else
      var_val="${!var_name}"
    fi
    if [[ -z "$var_val" ]]; then
      echo "  export ${var_name}=(empty)"
    elif [[ ${#var_val} -gt 20 ]]; then
      echo "  export ${var_name}=${var_val:0:10}...(masked)"
    else
      echo "  export ${var_name}=${var_val}"
    fi
  done < <(grep -E '^export ' "$env_file")
  echo ""
  while IFS= read -r line; do
    local unset_vars="${line#unset }"
    for var_name in $unset_vars; do
      echo "  unset ${var_name}"
    done
  done < <(grep -E '^unset ' "$env_file")
  echo ""
}

# ── 초기 설정 ─────────────────────────────────────────────────

_cc_init() {
  case "${1:-}" in
    glm)
      _cc_save_secret glm ANTHROPIC_AUTH_TOKEN "GLM API Key"
      ;;
    openrouter)
      _cc_save_secret openrouter OPENROUTER_API_KEY "OpenRouter API Key"
      ;;
    *)
      echo "Usage: cc-config init {glm|openrouter}"
      ;;
  esac
}

_cc_save_secret() {
  local profile="$1"
  local var_name="$2"
  local label="$3"
  local secret_dir="${_CC_DIR}/secrets"
  local secret_file="${secret_dir}/${profile}.secret"
  mkdir -p "$secret_dir"
  echo -n "${label} 입력: "
  read -rs api_key
  echo
  if [[ -z "$api_key" ]]; then
    echo "❌ API Key가 입력되지 않았습니다."
    return 1
  fi
  echo "export ${var_name}=\"${api_key}\"" > "$secret_file"
  chmod 600 "$secret_file"
  echo "✅ ${label} 저장됨: ${secret_file}"
}

# ── 기본 프로파일 변경 ────────────────────────────────────────

_cc_set_default() {
  local profile="${1:-}"
  local env_file="${_CC_DIR}/profiles/${profile}.env"
  if [[ -z "$profile" || ! -f "$env_file" ]]; then
    echo "❌ Profile not found: ${profile:-<없음>}"
    _cc_list
    return 1
  fi
  ln -sf "$env_file" "${_CC_DIR}/profile"
  echo "✅ Default profile set to: ${profile}"
  echo "🔄 Reload shell to apply: exec zsh"
}

# ── 조회 ──────────────────────────────────────────────────────

_cc_list() {
  echo "📋 Available profiles:"
  for f in "${_CC_DIR}/profiles/"*.env; do
    echo "  - $(basename "$f" .env)"
  done
  echo ""
  if [[ -L "${_CC_DIR}/profile" ]]; then
    echo "✨ Default: $(_cc_current)"
  else
    echo "⚠️  No default profile set"
  fi
}

_cc_current() {
  local link="${_CC_DIR}/profile"
  if [[ -L "$link" ]]; then
    basename "$(readlink "$link")" .env
  else
    echo "No default profile set"
  fi
}

_cc_show() {
  local link="${_CC_DIR}/profile"
  if [[ -L "$link" ]]; then
    echo "📄 Default profile: $(_cc_current)"
    echo "---"
    cat "$link"
  else
    echo "⚠️  No default profile set"
  fi
}

# ── 도움말 ────────────────────────────────────────────────────

_cc_usage() {
  echo "Usage: cc-config <command>"
  echo ""
  echo "  plan              Switch to Claude Plan (current session)"
  echo "  glm               Switch to GLM/z.ai (current session)"
  echo "  bedrock           Switch to AWS Bedrock (current session)"
  echo "  openrouter        Switch to OpenRouter (current session)"
  echo "  init glm          Configure GLM API key"
  echo "  init openrouter   Configure OpenRouter API key"
  echo "  set <profile>     Set default profile (requires exec zsh)"
  echo "  list              List available profiles"
  echo "  current           Show default profile name"
  echo "  show              Show default profile content"
}
