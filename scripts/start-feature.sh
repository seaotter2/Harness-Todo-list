#!/bin/bash

# start-feature.sh
# 새 기능 개발 빠른 시작

set -e

# 색상 정의
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🚀 새 기능 개발 시작${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 기능명 입력
if [ -z "$1" ]; then
    read -p "기능 이름을 입력하세요 (예: user-authentication): " FEATURE_NAME
else
    FEATURE_NAME=$1
fi

if [ -z "$FEATURE_NAME" ]; then
    echo "기능 이름이 필요합니다"
    exit 1
fi

# EXEC_PLAN 및 환경 생성
./scripts/create-exec-plan.sh "$FEATURE_NAME" "feature"

# 생성된 EXEC_PLAN 파일 찾기
DATE=$(date +%Y-%m-%d)
EXEC_PLAN="docs/exec-plans/active/${FEATURE_NAME}-${DATE}.md"

echo ""
echo -e "${GREEN}✨ 기능 개발 환경 준비 완료!${NC}"
echo ""
echo -e "${BLUE}📝 다음 단계:${NC}"
echo "  1. EXEC_PLAN 작성: $EXEC_PLAN"
echo "  2. Worktree로 이동: cd ../harness-${FEATURE_NAME}"
echo "  3. AGENTS.md 읽기"
echo "  4. 개발 시작!"
echo ""
echo -e "${BLUE}💡 기억하세요:${NC}"
echo "  • 테스트를 먼저 작성하세요 (TDD)"
echo "  • 작은 커밋을 자주 하세요"
echo "  • 커밋 전 scripts/verify-task.sh 실행"
echo ""
