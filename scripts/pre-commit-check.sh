#!/bin/bash

# pre-commit-check.sh
# Git pre-commit 훅용 빠른 검증

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}🔍 Pre-commit 검사 실행 중...${NC}"
echo ""

FAILED=0

# 1. 린트 검사 (staged 파일만)
echo "📝 린트 검사..."
STAGED_JS_FILES=$(git diff --cached --name-only --diff-filter=ACM | grep -E '\.(js|jsx|ts|tsx)$' || true)

if [ -n "$STAGED_JS_FILES" ]; then
    if command -v npx &> /dev/null; then
        echo "$STAGED_JS_FILES" | xargs npx eslint || FAILED=$((FAILED + 1))
    fi
fi

# 2. 타입 체크 (간단한 체크)
echo "🔤 타입 체크..."
if command -v npx &> /dev/null && [ -f "tsconfig.json" ]; then
    npx tsc --noEmit || FAILED=$((FAILED + 1))
fi

# 3. 테스트 실행 (변경된 파일 관련)
echo "🧪 테스트 실행..."
if command -v npm &> /dev/null; then
    if ! npm test -- --run 2>/dev/null; then
        echo -e "${RED}❌ 테스트 실패${NC}"
        FAILED=$((FAILED + 1))
    fi
fi

# 4. 금지된 패턴 확인
echo "🚫 금지된 패턴 확인..."

# console.log 확인 (src/ 내에서만)
if echo "$STAGED_JS_FILES" | grep -q "src/"; then
    CONSOLE_LOGS=$(echo "$STAGED_JS_FILES" | xargs grep -n "console\\.log" 2>/dev/null || true)
    if [ -n "$CONSOLE_LOGS" ]; then
        echo -e "${YELLOW}⚠️  console.log가 발견되었습니다:${NC}"
        echo "$CONSOLE_LOGS"
        echo -e "${YELLOW}   → 프로덕션 코드에서 제거하세요${NC}"
    fi
fi

# TODO without ticket 확인
TODOS=$(echo "$STAGED_JS_FILES" | xargs grep -n "TODO" 2>/dev/null | grep -v "TODO:" || true)
if [ -n "$TODOS" ]; then
    echo -e "${YELLOW}⚠️  TODO 주석이 발견되었습니다:${NC}"
    echo "$TODOS"
    echo -e "${YELLOW}   → docs/maintenance/debt-tracker.md에 기록하세요${NC}"
fi

# 5. master 브랜치 직접 커밋 방지
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "main" ]; then
    echo -e "${RED}❌ master/main 브랜치에 직접 커밋할 수 없습니다!${NC}"
    echo -e "${RED}   → worktree를 사용하세요${NC}"
    echo -e "${RED}   → scripts/create-exec-plan.sh를 실행하세요${NC}"
    exit 1
fi

# 결과
echo ""
if [ "$FAILED" -gt 0 ]; then
    echo -e "${RED}❌ Pre-commit 검사 실패 (${FAILED}개 문제)${NC}"
    echo ""
    echo -e "${YELLOW}커밋을 중단합니다. 문제를 수정한 후 다시 시도하세요.${NC}"
    echo ""
    exit 1
else
    echo -e "${GREEN}✅ Pre-commit 검사 통과${NC}"
    echo ""
    exit 0
fi
