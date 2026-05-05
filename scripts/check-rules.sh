#!/bin/bash

# check-rules.sh
# CLAUDE.md 규칙 준수 여부 확인

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📋 하네스 규칙 준수 확인${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

VIOLATIONS=0

# 1. EXEC_PLAN 확인
echo -e "${BLUE}[1/5] EXEC_PLAN 확인...${NC}"

if [ ! -d "docs/exec-plans/active" ] || [ -z "$(ls -A docs/exec-plans/active 2>/dev/null)" ]; then
    echo -e "${RED}❌ 활성 EXEC_PLAN이 없습니다${NC}"
    echo -e "${YELLOW}   → 규칙: 계획 없이 코드 작성 금지${NC}"
    echo -e "${YELLOW}   → 실행: scripts/create-exec-plan.sh <task-name> <type>${NC}"
    VIOLATIONS=$((VIOLATIONS + 1))
else
    ACTIVE_PLANS=$(ls -1 docs/exec-plans/active | wc -l)
    echo -e "${GREEN}✅ 활성 EXEC_PLAN 존재: ${ACTIVE_PLANS}개${NC}"
fi

# 2. Worktree 사용 확인
echo -e "${BLUE}[2/5] Worktree 사용 확인...${NC}"

if [ -d .git ]; then
    CURRENT_BRANCH=$(git branch --show-current)

    if [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "main" ]; then
        # src/ 디렉토리에 변경사항이 있는지 확인
        if git diff --name-only | grep -q "^src/"; then
            echo -e "${RED}❌ master 브랜치에서 src/ 코드 직접 수정 중${NC}"
            echo -e "${YELLOW}   → 규칙: worktree 없이 master 직접 수정 금지${NC}"
            echo -e "${YELLOW}   → 실행: scripts/create-exec-plan.sh로 worktree 생성${NC}"
            VIOLATIONS=$((VIOLATIONS + 1))
        else
            echo -e "${GREEN}✅ src/ 직접 수정 없음${NC}"
        fi
    else
        echo -e "${GREEN}✅ Feature 브랜치에서 작업 중: ${CURRENT_BRANCH}${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  Git 저장소가 아닙니다${NC}"
fi

# 3. 테스트 존재 확인
echo -e "${BLUE}[3/5] 테스트 확인...${NC}"

if [ -d "src" ]; then
    # 최근 수정된 src 파일 찾기
    if [ -d .git ]; then
        MODIFIED_SRC=$(git diff --name-only HEAD~1 2>/dev/null | grep "^src/.*\.\(ts\|tsx\|js\|jsx\)$" || true)

        if [ -n "$MODIFIED_SRC" ]; then
            echo "최근 수정된 파일:"
            echo "$MODIFIED_SRC" | head -5

            # 테스트 파일 존재 확인
            HAS_TEST=0
            for file in $MODIFIED_SRC; do
                # 테스트 파일 패턴
                TEST_FILE1="${file%.*}.test.${file##*.}"
                TEST_FILE2="${file%.*}.spec.${file##*.}"
                TEST_DIR=$(dirname "$file")/__tests__/$(basename "${file%.*}").test.${file##*.}

                if [ -f "$TEST_FILE1" ] || [ -f "$TEST_FILE2" ] || [ -f "$TEST_DIR" ]; then
                    HAS_TEST=1
                    break
                fi
            done

            if [ $HAS_TEST -eq 0 ]; then
                echo -e "${RED}❌ 수정된 파일에 대한 테스트가 없습니다${NC}"
                echo -e "${YELLOW}   → 규칙: 테스트 없이 코드 커밋 금지${NC}"
                echo -e "${YELLOW}   → 작성: 단위 테스트를 추가하세요${NC}"
                VIOLATIONS=$((VIOLATIONS + 1))
            else
                echo -e "${GREEN}✅ 테스트 파일 존재${NC}"
            fi
        else
            echo -e "${GREEN}✅ src/ 수정 없음${NC}"
        fi
    fi
else
    echo -e "${YELLOW}⚠️  src/ 디렉토리 없음${NC}"
fi

# 4. 검증 실행 확인
echo -e "${BLUE}[4/5] 검증 실행 확인...${NC}"

if [ -f "logs/verification-"*".log" ]; then
    LATEST_LOG=$(ls -t logs/verification-*.log 2>/dev/null | head -1)

    if [ -n "$LATEST_LOG" ]; then
        # 마지막 검증 시간 확인 (1시간 이내)
        if [ "$(uname)" = "Darwin" ]; then
            LOG_TIME=$(stat -f %m "$LATEST_LOG")
        else
            LOG_TIME=$(stat -c %Y "$LATEST_LOG")
        fi

        CURRENT_TIME=$(date +%s)
        TIME_DIFF=$((CURRENT_TIME - LOG_TIME))

        if [ $TIME_DIFF -gt 3600 ]; then
            echo -e "${YELLOW}⚠️  마지막 검증이 1시간 이상 지났습니다${NC}"
            echo -e "${YELLOW}   → 규칙: verify-task.sh 실행 없이 머지 요청 금지${NC}"
            echo -e "${YELLOW}   → 실행: scripts/verify-task.sh${NC}"
        else
            echo -e "${GREEN}✅ 최근 검증 완료 ($(date -r $LOG_TIME '+%Y-%m-%d %H:%M'))${NC}"
        fi
    fi
else
    echo -e "${YELLOW}⚠️  검증 로그 없음${NC}"
    echo -e "${YELLOW}   → 권장: scripts/verify-task.sh 실행${NC}"
fi

# 5. 문서 확인
echo -e "${BLUE}[5/5] 필수 문서 확인...${NC}"

MISSING_DOCS=0

if [ ! -f "AGENTS.md" ]; then
    echo -e "${RED}❌ AGENTS.md 없음${NC}"
    MISSING_DOCS=$((MISSING_DOCS + 1))
fi

if [ ! -f "ARCHITECTURE.md" ]; then
    echo -e "${RED}❌ ARCHITECTURE.md 없음${NC}"
    MISSING_DOCS=$((MISSING_DOCS + 1))
fi

if [ ! -f "docs/principles/core-beliefs.md" ]; then
    echo -e "${RED}❌ docs/principles/core-beliefs.md 없음${NC}"
    MISSING_DOCS=$((MISSING_DOCS + 1))
fi

if [ $MISSING_DOCS -eq 0 ]; then
    echo -e "${GREEN}✅ 필수 문서 모두 존재${NC}"
else
    echo -e "${YELLOW}⚠️  누락된 문서: ${MISSING_DOCS}개${NC}"
fi

# 결과 요약
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📊 규칙 준수 결과${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

if [ $VIOLATIONS -eq 0 ]; then
    echo -e "${GREEN}✅ 모든 규칙을 준수하고 있습니다!${NC}"
    echo ""
    exit 0
else
    echo -e "${RED}❌ ${VIOLATIONS}개의 규칙 위반${NC}"
    echo ""
    echo -e "${YELLOW}위반된 규칙을 수정하세요:${NC}"
    echo "  1. EXEC_PLAN 생성: scripts/create-exec-plan.sh"
    echo "  2. Worktree 사용: master 직접 수정 금지"
    echo "  3. 테스트 작성: 모든 코드에 테스트 필수"
    echo "  4. 검증 실행: scripts/verify-task.sh"
    echo ""
    exit 1
fi
