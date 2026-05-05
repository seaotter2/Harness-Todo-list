#!/bin/bash

# install.sh
# 하네스 엔지니어링 시스템 설치 및 초기화

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
NC='\033[0m'

clear

echo -e "${MAGENTA}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║       하네스 엔지니어링 시스템 (Harness Engineering)         ║
║                                                           ║
║         AI 에이전트 자율 작업 환경 설치                      ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
echo ""

echo -e "${BLUE}이 스크립트는 다음을 수행합니다:${NC}"
echo "  1. 디렉토리 구조 검증"
echo "  2. 스크립트 실행 권한 설정"
echo "  3. Git hooks 설치"
echo "  4. 로그 디렉토리 생성"
echo "  5. 환경 검증"
echo ""

read -p "설치를 시작하시겠습니까? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "설치가 취소되었습니다."
    exit 0
fi

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}설치 시작${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 1. 디렉토리 구조 검증
echo -e "${BLUE}[1/5] 디렉토리 구조 검증 중...${NC}"

REQUIRED_DIRS=(
    "docs/principles"
    "docs/workflows"
    "docs/quality"
    "docs/exec-plans/active"
    "docs/exec-plans/completed"
    "docs/exec-plans/archived"
    "docs/references"
    "docs/feedback"
    "docs/maintenance"
    "templates"
    "evaluations"
    "automation"
    "scripts"
    "logs"
)

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ ! -d "$dir" ]; then
        echo "  생성: $dir"
        mkdir -p "$dir"
    fi
done

echo -e "${GREEN}✅ 디렉토리 구조 검증 완료${NC}"
echo ""

# 2. 스크립트 실행 권한 설정
echo -e "${BLUE}[2/5] 스크립트 실행 권한 설정 중...${NC}"

if [ -d "scripts" ]; then
    chmod +x scripts/*.sh 2>/dev/null || true
    echo -e "${GREEN}✅ 스크립트 실행 권한 설정 완료${NC}"
else
    echo -e "${YELLOW}⚠️  scripts/ 디렉토리를 찾을 수 없습니다${NC}"
fi
echo ""

# 3. Git hooks 설치
echo -e "${BLUE}[3/5] Git hooks 설치 중...${NC}"

if [ -d .git ]; then
    if [ -f "scripts/setup-hooks.sh" ]; then
        bash scripts/setup-hooks.sh
    else
        echo -e "${YELLOW}⚠️  setup-hooks.sh를 찾을 수 없습니다${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Git 저장소가 아닙니다. Git hooks 설치를 건너뜁니다.${NC}"
    echo -e "${YELLOW}   나중에 수동으로 실행: scripts/setup-hooks.sh${NC}"
fi
echo ""

# 4. 로그 디렉토리 생성
echo -e "${BLUE}[4/5] 로그 디렉토리 생성 중...${NC}"

mkdir -p logs
cat > logs/README.md << 'EOF'
# 로그 디렉토리

이 디렉토리에는 작업 및 검증 로그가 저장됩니다.

## 로그 유형

- `verification-*.log` - 검증 스크립트 로그
- `[task-name]/` - 작업별 로그 디렉토리
  - `dev.log` - 개발 서버 로그
  - `test.log` - 테스트 로그
  - `build.log` - 빌드 로그

## 정리

로그는 자동으로 정리되지 않습니다. 필요에 따라 수동으로 정리하세요.

오래된 로그 삭제:
```bash
find logs -name "*.log" -mtime +30 -delete
```
EOF

echo -e "${GREEN}✅ 로그 디렉토리 생성 완료${NC}"
echo ""

# 5. 환경 검증
echo -e "${BLUE}[5/5] 환경 검증 중...${NC}"

# Node.js 확인
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✅ Node.js: $NODE_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  Node.js가 설치되지 않았습니다${NC}"
fi

# npm 확인
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✅ npm: $NPM_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  npm이 설치되지 않았습니다${NC}"
fi

# Git 확인
if command -v git &> /dev/null; then
    GIT_VERSION=$(git --version)
    echo -e "${GREEN}✅ Git: $GIT_VERSION${NC}"
else
    echo -e "${YELLOW}⚠️  Git이 설치되지 않았습니다${NC}"
fi

echo ""

# 완료
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✨ 설치 완료!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo -e "${YELLOW}📚 다음 단계:${NC}"
echo ""
echo -e "${BLUE}1. 시스템 이해하기${NC}"
echo "   cat README.md"
echo "   cat AGENTS.md"
echo "   cat SYSTEM_OVERVIEW.md"
echo ""
echo -e "${BLUE}2. 첫 작업 시작${NC}"
echo "   # 새 기능"
echo "   scripts/start-feature.sh my-feature"
echo ""
echo "   # 버그 수정"
echo "   scripts/start-bugfix.sh fix-bug"
echo ""
echo -e "${BLUE}3. 사용 가능한 명령어${NC}"
echo "   scripts/create-exec-plan.sh <name> <type>  # 작업 환경 생성"
echo "   scripts/verify-task.sh                     # 전체 검증"
echo "   scripts/merge-and-cleanup.sh               # 머지 및 정리"
echo "   scripts/check-rules.sh                     # 규칙 준수 확인"
echo ""

echo -e "${YELLOW}💡 팁:${NC}"
echo "   • 모든 작업은 EXEC_PLAN부터 시작합니다"
echo "   • Worktree를 사용하여 master를 보호합니다"
echo "   • 테스트는 필수입니다"
echo "   • 커밋 전 검증을 실행합니다"
echo ""

echo -e "${GREEN}하네스 엔지니어링 시스템을 사용해 주셔서 감사합니다!${NC}"
echo ""
