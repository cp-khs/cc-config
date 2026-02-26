# Cursor 환경에서 Claude Code 프로파일 사용하기

## ✅ 설정 완료!

Cursor 터미널에서 Claude Code 프로파일 시스템이 정상적으로 작동합니다.

## 🚀 빠른 시작

### 1. 현재 터미널에서 바로 사용

Cursor 터미널을 새로 열면 자동으로 설정이 로드됩니다.

이미 열려있는 터미널이라면:
```bash
source ~/.zshrc
```

### 2. 프로파일 확인

```bash
# 현재 프로파일 이름
cc-profile current

# 현재 프로파일 내용
cc-profile show

# 사용 가능한 프로파일 목록
cc-profile list

# 환경 변수 확인
echo $CLAUDE_CODE_USE_BEDROCK
echo $ANTHROPIC_MODEL
echo $AWS_REGION
```

### 3. 프로파일 전환

```bash
# OpenRouter로 전환
cc-profile openrouter
source ~/.zshrc

# Plan으로 전환
cc-profile plan
source ~/.zshrc

# Bedrock으로 복귀
cc-profile bedrock
source ~/.zshrc
```

## 📖 주요 명령어

### 프로파일 관리
| 명령어 | 설명 |
|--------|------|
| `cc-profile list` | 사용 가능한 프로파일 목록 |
| `cc-profile current` | 현재 활성 프로파일 이름 |
| `cc-profile show` | 현재 프로파일 내용 표시 |
| `cc-profile bedrock` | Bedrock 프로파일로 전환 |
| `cc-profile openrouter` | OpenRouter 프로파일로 전환 |
| `cc-profile plan` | Plan 프로파일로 전환 |

### 임시 전환 (현재 세션만)
| 명령어 | 설명 |
|--------|------|
| `cc-bedrock` | 현재 세션에서만 Bedrock 사용 |
| `cc-openrouter` | 현재 세션에서만 OpenRouter 사용 |
| `cc-plan` | 현재 세션에서만 Plan 사용 |
| `cc-glm` | 현재 세션에서만 GLM (z.ai) 사용 |

## 🎯 Cursor 환경 특징

### 자동 로드
- Cursor 터미널을 열 때마다 자동으로 프로파일이 로드됩니다
- `~/.zshenv`에서 프로파일을 먼저 로드
- `~/.zshrc`의 Cursor 블록에서 관리 함수 로드

### 빠른 로드
- Cursor 환경에서는 경량 모드로 로드되어 빠릅니다
- 필수 도구만 로드하여 터미널 시작 속도 최적화

### 프로젝트 설정 우선
현재 프로젝트의 `.claude/settings.local.json`이 있으면 우선 적용됩니다:

```json
{
  "env": {
    "CLAUDE_CODE_USE_BEDROCK": "1",
    "ANTHROPIC_MODEL": "global.anthropic.claude-opus-4-6-v1"
  }
}
```

## 💡 실전 예시

### 예시 1: 현재 설정 확인
```bash
$ cc-profile current
bedrock

$ cc-profile show
📄 Current profile: bedrock
---
# AWS Bedrock 프로파일
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1
export ANTHROPIC_MODEL='global.anthropic.claude-opus-4-6-v1'
...
```

### 예시 2: OpenRouter로 전환
```bash
$ cc-profile openrouter
✅ Claude profile switched to: openrouter
🔄 Reload shell to apply: exec zsh

$ source ~/.zshrc

$ cc-profile current
openrouter

$ echo $ANTHROPIC_MODEL
anthropic/claude-opus-4.6
```

### 예시 3: 임시로 Plan 테스트
```bash
$ cc-plan
  export ANTHROPIC_MODEL=opusplan

  unset CLAUDE_CODE_USE_BEDROCK
  unset OPENROUTER_API_KEY
  ...

✅ Switched to: plan (current session only)

$ echo $ANTHROPIC_MODEL
opusplan

# 터미널 닫고 다시 열면 원래 프로파일로 복귀
```

## 🔧 문제 해결

### 명령어가 작동하지 않을 때
```bash
# zshrc 재로드
source ~/.zshrc

# 또는 새 터미널 열기
```

### 환경 변수가 적용되지 않을 때
```bash
# 1. 프로파일 확인
cc-profile show

# 2. 환경 변수 확인
echo $CLAUDE_CODE_USE_BEDROCK
echo $ANTHROPIC_MODEL

# 3. 프로파일 재로드
source ~/.zshenv
source ~/.zshrc
```

### 프로파일 변경이 반영되지 않을 때
```bash
# 프로파일 전환 후 반드시 재로드
cc-profile bedrock
source ~/.zshrc

# 또는 새 터미널 열기
```

## 📁 관련 파일

```
~/.config/claude/
├── profile              # 현재 활성 프로파일 (심볼릭 링크)
├── profiles/
│   ├── bedrock.env     # AWS Bedrock 설정
│   ├── openrouter.env  # OpenRouter 설정
│   ├── plan.env        # Claude Plan 설정
│   └── glm.env         # GLM (z.ai) 설정
├── README.md           # 전체 사용 가이드
├── SETUP_COMPLETE.md   # 설치 완료 요약
└── CURSOR_USAGE.md     # 이 파일 (Cursor 전용)

~/.zshenv               # 프로파일 자동 로드
~/.zshrc                # 관리 함수 (Cursor 블록 포함)
```

## ✨ 팁

1. **새 터미널 열기**: 가장 확실한 방법
2. **source ~/.zshrc**: 빠른 재로드
3. **임시 전환**: 테스트할 때는 함수 사용 (`cc-bedrock`, `cc-openrouter`, `cc-plan`, `cc-glm`)
4. **영구 전환**: 프로덕션에서는 `cc-profile` 명령 사용

---

생성일: 2026-02-09
업데이트: Cursor 환경 지원 추가
