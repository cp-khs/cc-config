# Claude Code 프로파일 관리 시스템

Claude Code를 다양한 환경(Bedrock, OpenRouter, Plan)에서 유연하게 사용하기 위한 프로파일 시스템입니다.

## 📁 디렉토리 구조

```
~/.config/claude/
├── profile -> profiles/plan.env     # 현재 활성 프로파일 (심볼릭 링크)
├── profiles/
│   ├── bedrock.env                  # AWS Bedrock 프로파일
│   ├── openrouter.env               # OpenRouter 프로파일
│   ├── plan.env                     # Claude Plan 프로파일
│   └── glm.env                      # GLM (z.ai) 프로파일
└── README.md                        # 이 파일
```

## 🎯 프로파일 종류

### 1. Bedrock (기본)
- AWS Bedrock을 통한 Claude 사용
- 가장 안정적이고 빠른 응답
- AWS 계정 필요

### 2. OpenRouter (BYOK; Bring Your Own Key 사용)
- OpenRouter를 통한 Claude 사용
- 다양한 모델 선택 가능
- OpenRouter API 키 필요

### 3. Plan
- Claude 공식 Plan 사용
- 로그인 기반 인증
- 별도 API 키 불필요

### 4. GLM (z.ai)
- z.ai API를 통한 Claude 호환 엔드포인트 사용
- GLM-5 모델 사용
- z.ai AUTH_TOKEN 필요

## 🚀 사용 방법

### 1. 프로파일 전환 (영구 적용)

```bash
# Bedrock으로 전환
$ cc-profile bedrock
✅ Claude profile switched to: bedrock
🔄 Reload shell to apply: exec zsh

# 쉘 재시작으로 적용
$ exec zsh

# 또는 새 터미널 열기
```

### 2. 현재 프로파일 확인

```bash
# 프로파일 이름만 표시
$ cc-profile current
bedrock

# 프로파일 내용까지 표시
$ cc-profile show
📄 Current profile: bedrock
---
# AWS Bedrock 프로파일
...

# 사용 가능한 프로파일 목록
$ cc-profile list
📋 Available profiles:
  - bedrock
  - openrouter
  - plan

✨ Current: bedrock
```

### 3. 임시 전환 (현재 세션만)

빠르게 테스트할 때 사용. 실행 시 적용된 환경 변수 목록도 함께 출력됩니다:

```bash
$ cc-plan
  export ANTHROPIC_MODEL=opusplan

  unset CLAUDE_CODE_USE_BEDROCK
  unset OPENROUTER_API_KEY
  ...

✅ Switched to: plan (current session only)
```

```bash
cc-bedrock    # Bedrock으로 임시 전환
cc-openrouter # OpenRouter로 임시 전환
cc-plan       # Plan으로 임시 전환
cc-glm        # GLM (z.ai)로 임시 전환

# 터미널 종료하면 원래 프로파일로 복귀
```

## 🔧 프로파일 우선순위

```
임시 함수 (최우선)
    ↓
프로젝트 설정 (.claude/settings.local.json)
    ↓
기본 프로파일 (~/.config/claude/profile)
```

## 📝 프로파일 수정

프로파일 파일을 직접 수정할 수 있습니다:

```bash
# Bedrock 프로파일 수정
$ vi ~/.config/claude/profiles/bedrock.env

# 수정 후 쉘 재시작
$ exec zsh
```

## 🎨 프로젝트별 설정

특정 프로젝트에서 다른 설정을 사용하려면 `.claude/settings.local.json` 파일 생성:

```json
{
  "env": {
    "CLAUDE_CODE_USE_BEDROCK": "1",
    "ANTHROPIC_MODEL": "global.anthropic.claude-opus-4-6-v1"
  }
}
```

프로젝트 설정이 기본 프로파일보다 우선 적용됩니다.

## 🔍 문제 해결

### 환경 변수가 적용되지 않을 때

```bash
# 1. 현재 프로파일 확인
$ cc-profile show

# 2. 쉘 재시작
$ exec zsh

# 3. 환경 변수 확인
$ echo $CLAUDE_CODE_USE_BEDROCK
$ echo $ANTHROPIC_MODEL
```

### 프로파일이 로드되지 않을 때

`~/.zshenv` 파일에 다음 내용이 있는지 확인:

```bash
if [[ -f ~/.config/claude/profile ]]; then
  source ~/.config/claude/profile
fi
```

## 📚 관련 파일

- `~/.zshenv` - 프로파일 자동 로드 설정
- `~/.zshrc` - 프로파일 전환 함수 및 alias
- `~/.config/claude/profile` - 현재 활성 프로파일 (심볼릭 링크)
- `~/.config/claude/profiles/*.env` - 프로파일 파일들

## 💡 팁

1. **일상 작업**: 기본 프로파일(bedrock) 사용
2. **프로젝트별**: `.claude/settings.local.json`으로 관리
3. **빠른 테스트**: `cc-bedrock`, `cc-openrouter`, `cc-plan`, `cc-glm` 함수 사용
4. **영구 전환**: `cc-profile` 명령어 사용

---

생성일: 2026-02-09
