#!/bin/bash

# merge-and-cleanup.sh
# 작업 완료 후 master에 머지하고 정리

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🔀 작업 완료 및 머지${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Git 저장소 확인
if [ ! -d .git ]; then
    echo -e "${RED}❌ Git 저장소가 아닙니다${NC}"
    exit 1
fi

# 현재 브랜치 확인
CURRENT_BRANCH=$(git branch --show-current)

if [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "main" ]; then
    echo -e "${RED}❌ 이미 master/main 브랜치에 있습니다${NC}"
    echo -e "${YELLOW}   → 이 스크립트는 feature/bugfix 브랜치에서 실행해야 합니다${NC}"
    exit 1
fi

echo -e "${YELLOW}현재 브랜치:${NC} $CURRENT_BRANCH"
echo ""

# 1. 검증 실행 여부 확인
echo -e "${BLUE}[1/6] 검증 확인 중...${NC}"

LATEST_VERIFICATION=$(find logs -name "verification-*.log" -type f 2>/dev/null | sort -r | head -1)

if [ -z "$LATEST_VERIFICATION" ]; then
    echo -e "${RED}❌ 검증 로그를 찾을 수 없습니다${NC}"
    echo -e "${YELLOW}   → scripts/verify-task.sh를 먼저 실행하세요${NC}"
    exit 1
fi

# 최근 검증이 1시간 이내인지 확인
if [ "$(uname)" = "Darwin" ]; then
    # macOS
    LOG_TIME=$(stat -f %m "$LATEST_VERIFICATION")
    CURRENT_TIME=$(date +%s)
else
    # Linux
    LOG_TIME=$(stat -c %Y "$LATEST_VERIFICATION")
    CURRENT_TIME=$(date +%s)
fi

TIME_DIFF=$((CURRENT_TIME - LOG_TIME))

if [ $TIME_DIFF -gt 3600 ]; then
    echo -e "${YELLOW}⚠️  마지막 검증이 1시간 이상 지났습니다${NC}"
    echo -e "${YELLOW}   → scripts/verify-task.sh를 다시 실행하는 것을 권장합니다${NC}"
    echo ""
    read -p "계속하시겠습니까? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo -e "${GREEN}✅ 검증 확인 완료${NC}"

# 2. 커밋되지 않은 변경사항 확인
echo -e "${BLUE}[2/6] 변경사항 확인 중...${NC}"

if [ -n "$(git status --porcelain)" ]; then
    echo -e "${YELLOW}⚠️  커밋되지 않은 변경사항이 있습니다:${NC}"
    git status --short
    echo ""
    read -p "모두 커밋하고 계속하시겠습니까? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git add .
        read -p "커밋 메시지를 입력하세요: " COMMIT_MSG
        git commit -m "$COMMIT_MSG"
    else
        exit 1
    fi
fi

echo -e "${GREEN}✅ 변경사항 확인 완료${NC}"

# 3. master 브랜치로 전환 및 머지
echo -e "${BLUE}[3/6] master 브랜치로 머지 중...${NC}"

# master 브랜치 이름 확인 (master 또는 main)
if git show-ref --verify --quiet refs/heads/master; then
    MASTER_BRANCH="master"
elif git show-ref --verify --quiet refs/heads/main; then
    MASTER_BRANCH="main"
else
    echo -e "${RED}❌ master 또는 main 브랜치를 찾을 수 없습니다${NC}"
    exit 1
fi

# master로 전환
git checkout "$MASTER_BRANCH"

# master 업데이트 (리모트가 있는 경우)
if git remote | grep -q origin; then
    echo "리모트에서 최신 변경사항 가져오는 중..."
    git pull origin "$MASTER_BRANCH" || echo "리모트 업데이트 실패 (계속)"
fi

# 머지
echo "브랜치 머지 중: $CURRENT_BRANCH → $MASTER_BRANCH"
if git merge "$CURRENT_BRANCH" --no-ff -m "Merge branch '$CURRENT_BRANCH'"; then
    echo -e "${GREEN}✅ 머지 완료${NC}"
else
    echo -e "${RED}❌ 머지 충돌 발생${NC}"
    echo -e "${YELLOW}   → 충돌을 해결한 후 수동으로 커밋하세요${NC}"
    exit 1
fi

# 4. EXEC_PLAN 이동
echo -e "${BLUE}[4/6] EXEC_PLAN 정리 중...${NC}"

# 브랜치 이름에서 작업명 추출
TASK_NAME=$(echo "$CURRENT_BRANCH" | sed 's/.*\///')
DATE=$(date +%Y-%m-%d)

# 활성 EXEC_PLAN 찾기
ACTIVE_PLAN=$(find docs/exec-plans/active -name "*${TASK_NAME}*.md" 2>/dev/null | head -1)

if [ -n "$ACTIVE_PLAN" ]; then
    PLAN_FILENAME=$(basename "$ACTIVE_PLAN")
    COMPLETED_PLAN="docs/exec-plans/completed/$PLAN_FILENAME"

    # 완료 섹션 추가
    cat >> "$ACTIVE_PLAN" << EOF

---

## 완료 시

### 달성된 것
- [x] 작업 완료 및 머지
- [x] 모든 검증 통과

### 완료 일시
**완료일:** ${DATE}
**머지 브랜치:** ${CURRENT_BRANCH} → ${MASTER_BRANCH}

### 학습 내용
[이 작업에서 배운 것을 기록하세요]

### 품질 지표
- 검증 로그: ${LATEST_VERIFICATION}
- 브랜치: ${CURRENT_BRANCH}
EOF

    # completed로 이동
    mv "$ACTIVE_PLAN" "$COMPLETED_PLAN"
    git add "$COMPLETED_PLAN"
    git commit -m "docs: Complete exec plan for $TASK_NAME" || true

    echo -e "${GREEN}✅ EXEC_PLAN 이동 완료: $COMPLETED_PLAN${NC}"
else
    echo -e "${YELLOW}⚠️  EXEC_PLAN을 찾을 수 없습니다${NC}"
fi

# 5. 브랜치 삭제
echo -e "${BLUE}[5/6] 브랜치 정리 중...${NC}"

read -p "브랜치를 삭제하시겠습니까? ($CURRENT_BRANCH) (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    git branch -d "$CURRENT_BRANCH"
    echo -e "${GREEN}✅ 브랜치 삭제 완료${NC}"
else
    echo -e "${YELLOW}⚠️  브랜치를 유지합니다${NC}"
fi

# 6. Worktree 정리
echo -e "${BLUE}[6/6] Worktree 정리 중...${NC}"

WORKTREE_DIR="../harness-${TASK_NAME}"

if [ -d "$WORKTREE_DIR" ]; then
    read -p "Worktree를 삭제하시겠습니까? ($WORKTREE_DIR) (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git worktree remove "$WORKTREE_DIR" --force || rm -rf "$WORKTREE_DIR"
        echo -e "${GREEN}✅ Worktree 삭제 완료${NC}"
    else
        echo -e "${YELLOW}⚠️  Worktree를 유지합니다${NC}"
    fi
fi

# 완료
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✨ 작업 완료!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}📊 요약:${NC}"
echo -e "  • 브랜치: ${CURRENT_BRANCH} → ${MASTER_BRANCH}"
echo -e "  • EXEC_PLAN: ${COMPLETED_PLAN}"
echo -e "  • 검증 로그: ${LATEST_VERIFICATION}"
echo ""
echo -e "${YELLOW}🎉 다음 단계:${NC}"
echo -e "  1. 리모트에 푸시 (선택): git push origin ${MASTER_BRANCH}"
echo -e "  2. 품질 로그 업데이트: docs/quality/quality-log.md"
echo -e "  3. 다음 작업 시작: scripts/create-exec-plan.sh <task-name> <type>"
echo ""
