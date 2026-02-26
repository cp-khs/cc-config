# ✅ Claude Code 프로파일 시스템 설치 완료

설치 날짜: 2026-02-09

## 📦 설치된 항목

### 1. 프로파일 파일 생성 ✅
- `~/.config/claude/profiles/bedrock.env` - AWS Bedrock 프로파일
- `~/.config/claude/profiles/openrouter.env` - OpenRouter 프로파일
- `~/.config/claude/profiles/plan.env` - Claude Plan 프로파일
- `~/.config/claude/profiles/glm.env` - GLM (z.ai) 프로파일
- `~/.config/claude/profile` → `plan.env` (현재 기본 프로파일)

### 2. 자동 로드 설정 ✅
- `~/.zshenv` 수정: 프로파일 자동 로드 코드 추가

### 3. 관리 도구 추가 ✅
- `~/.zshrc` 수정:
  - `cc-profile` 함수 (프로파일 전환 및 관리)
  - `_cc_switch` 내부 함수 (profiles/*.env 읽어서 적용 + 환경 변수 출력)
  - `cc-bedrock`, `cc-openrouter`, `cc-plan`, `cc-glm` 함수 (임시 전환)

### 4. 문서 생성 ✅
- `~/.config/claude/README.md` - 사용 가이드
- `~/.config/claude/SETUP_COMPLETE.md` - 이 파일

## 🚀 다음 단계

### 1. 쉘 재시작 (필수)

새 설정을 적용하려면 쉘을 재시작하세요:

```bash
exec zsh
```

또는 새 터미널을 여세요.

### 2. 설정 확인

```bash
# 현재 프로파일 확인
cc-profile current

# 환경 변수 확인
echo $CLAUDE_CODE_USE_BEDROCK
echo $ANTHROPIC_MODEL
```

예상 출력:
```
bedrock
1
global.anthropic.claude-opus-4-6-v1
```

### 3. Claude Code 실행

```bash
claude code
```

## 📖 주요 명령어

### 프로파일 관리
```bash
cc-profile list       # 사용 가능한 프로파일 목록
cc-profile current    # 현재 프로파일 이름
cc-profile show       # 현재 프로파일 내용
cc-profile bedrock    # Bedrock으로 전환
cc-profile openrouter # OpenRouter로 전환
cc-profile plan       # Plan으로 전환
```

### 임시 전환 (현재 세션만)
```bash
cc-bedrock    # Bedrock으로 임시 전환
cc-openrouter # OpenRouter로 임시 전환
cc-plan       # Plan으로 임시 전환
cc-glm        # GLM (z.ai)로 임시 전환
```

## 🔧 설정 파일 위치

```
~/.config/claude/
├── profile              # 현재 활성 프로파일 (심볼릭 링크)
├── profiles/
│   ├── bedrock.env     # AWS Bedrock 설정
│   ├── openrouter.env  # OpenRouter 설정
│   ├── plan.env        # Claude Plan 설정
│   └── glm.env         # GLM (z.ai) 설정
├── README.md           # 상세 사용 가이드
└── SETUP_COMPLETE.md   # 이 파일

~/.zshenv               # 프로파일 자동 로드
~/.zshrc                # 관리 함수 및 alias
```

## 💡 사용 시나리오

### 시나리오 1: 일상 작업
```bash
# 기본 프로파일(bedrock)이 자동으로 로드됨
claude code
```

### 시나리오 2: 다른 프로파일로 전환
```bash
# OpenRouter로 영구 전환
cc-profile openrouter
exec zsh
claude code
```

### 시나리오 3: 빠른 테스트
```bash
# 현재 세션에서만 임시로 Plan 사용
claude-plan
claude code
# 터미널 종료하면 원래 프로파일로 복귀
```

### 시나리오 4: 프로젝트별 설정
```bash
# 프로젝트 디렉토리에 .claude/settings.local.json 생성
cd ~/my-project
cat > .claude/settings.local.json << 'EOF'
{
  "env": {
    "CLAUDE_CODE_USE_BEDROCK": "0",
    "ANTHROPIC_MODEL": "anthropic/claude-opus-4.6"
  }
}
EOF

# 이 프로젝트에서는 자동으로 OpenRouter 사용
claude code
```

## 🎯 기본 설정

현재 기본 프로파일: **plan**

변경하려면:
```bash
cc-profile bedrock    # 또는 plan
exec zsh
```

## 📚 더 자세한 정보

`~/.config/claude/README.md` 파일을 참조하세요.

## ✨ 완료!

이제 Claude Code를 다양한 환경에서 유연하게 사용할 수 있습니다.

질문이나 문제가 있으면 `~/.config/claude/README.md`를 확인하세요.
