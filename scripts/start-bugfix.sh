#!/bin/bash

# start-bugfix.sh
# 버그 수정 빠른 시작

set -e

# 색상 정의
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${RED}🐛 버그 수정 시작${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# 버그 이름 입력
if [ -z "$1" ]; then
    read -p "버그 이름을 입력하세요 (예: fix-login-error): " BUG_NAME
else
    BUG_NAME=$1
fi

if [ -z "$BUG_NAME" ]; then
    echo "버그 이름이 필요합니다"
    exit 1
fi

# EXEC_PLAN 및 환경 생성
./scripts/create-exec-plan.sh "$BUG_NAME" "bugfix"

# 생성된 EXEC_PLAN 파일 찾기
DATE=$(date +%Y-%m-%d)
EXEC_PLAN="docs/exec-plans/active/${BUG_NAME}-${DATE}.md"

# EXEC_PLAN에 버그 수정 관련 섹션 추가
if [ -f "$EXEC_PLAN" ]; then
    cat >> "$EXEC_PLAN" << 'EOF'

## 버그 재현

### 증상
[버그가 어떻게 나타나는가?]

### 재현 단계
1. [단계 1]
2. [단계 2]
3. [단계 3]

### 예상 동작
[어떻게 동작해야 하는가?]

### 실제 동작
[실제로 무엇이 일어나는가?]

### 영향 범위
- **심각도:** Critical / High / Medium / Low
- **영향받는 사용자:** [누가 영향을 받는가?]
- **빈도:** Always / Often / Sometimes / Rare

## 근본 원인 분석

### 가설
[버그의 원인에 대한 가설]

### 조사 내용
[무엇을 조사했는가?]

### 근본 원인
[실제 원인은 무엇인가?]

## 수정 계획

### 수정 접근 방식
[어떻게 수정할 것인가?]

### 영향받는 파일
- [파일 1]
- [파일 2]

### 회귀 테스트
- [ ] 버그 재현 테스트 작성 (실패 확인)
- [ ] 버그 수정
- [ ] 재현 테스트 통과 확인
- [ ] 관련 영역 회귀 테스트

EOF
fi

echo ""
echo -e "${GREEN}✨ 버그 수정 환경 준비 완료!${NC}"
echo ""
echo -e "${BLUE}📝 다음 단계:${NC}"
echo "  1. EXEC_PLAN 작성: $EXEC_PLAN"
echo "     → 버그 재현 단계 작성"
echo "     → 근본 원인 분석"
echo "  2. Worktree로 이동: cd ../harness-${BUG_NAME}"
echo "  3. 재현 테스트 작성 (실패하는 테스트)"
echo "  4. 버그 수정"
echo "  5. 테스트 통과 확인"
echo ""
echo -e "${YELLOW}💡 버그 수정 체크리스트:${NC}"
echo "  ✓ 재현 테스트 작성 (실패)"
echo "  ✓ 근본 원인 파악"
echo "  ✓ 수정 구현"
echo "  ✓ 재현 테스트 통과"
echo "  ✓ 회귀 테스트 통과"
echo "  ✓ failure-cases.md에 기록"
echo ""
