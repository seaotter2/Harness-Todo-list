#!/bin/bash

# create-exec-plan.sh
# EXEC_PLAN + worktree + 포트 + 로그 디렉토리를 한번에 생성

set -e  # 에러 발생 시 즉시 중단

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 사용법 출력
usage() {
    echo -e "${BLUE}사용법:${NC}"
    echo "  $0 <task-name> <task-type>"
    echo ""
    echo -e "${BLUE}예시:${NC}"
    echo "  $0 user-auth feature"
    echo "  $0 fix-login-bug bugfix"
    echo "  $0 refactor-api refactor"
    echo ""
    echo -e "${BLUE}task-type:${NC}"
    echo "  - feature  : 새로운 기능"
    echo "  - bugfix   : 버그 수정"
    echo "  - refactor : 리팩토링"
    echo "  - docs     : 문서 작업"
    exit 1
}

# 인자 확인
if [ $# -lt 2 ]; then
    echo -e "${RED}❌ 에러: 필수 인자가 부족합니다${NC}"
    usage
fi

TASK_NAME=$1
TASK_TYPE=$2
DATE=$(date +%Y-%m-%d)
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BRANCH_NAME="${TASK_TYPE}/${TASK_NAME}"

# 유효한 task-type 확인
case $TASK_TYPE in
    feature|bugfix|refactor|docs)
        ;;
    *)
        echo -e "${RED}❌ 에러: 유효하지 않은 task-type: $TASK_TYPE${NC}"
        usage
        ;;
esac

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📋 하네스 작업 환경 생성${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}작업명:${NC} $TASK_NAME"
echo -e "${YELLOW}타입:${NC} $TASK_TYPE"
echo -e "${YELLOW}브랜치:${NC} $BRANCH_NAME"
echo ""

# 1. EXEC_PLAN 생성
echo -e "${BLUE}[1/5] EXEC_PLAN 생성 중...${NC}"

EXEC_PLAN_DIR="docs/exec-plans/active"
EXEC_PLAN_FILE="${EXEC_PLAN_DIR}/${TASK_NAME}-${DATE}.md"

mkdir -p "$EXEC_PLAN_DIR"

cat > "$EXEC_PLAN_FILE" << EOF
# 실행 계획: ${TASK_NAME}

**날짜:** ${DATE}
**작성자:** AI Agent
**상태:** active
**타입:** ${TASK_TYPE}
**브랜치:** ${BRANCH_NAME}

## 개요

### 목표
[이 작업으로 달성하려는 것을 작성하세요]

- [ ] 주요 목표 1
- [ ] 주요 목표 2
- [ ] 주요 목표 3

### 맥락
**문제:** [이 작업이 해결하는 문제]

**동기:** [왜 지금 이것을 하는가]

**영향:** [누가 이것으로 이익을 얻는가]

### 성공 기준
1. [측정 가능한 기준 1]
2. [측정 가능한 기준 2]
3. [측정 가능한 기준 3]

## 계획

### 접근 방식
**선택한 접근 방식:** [접근 방식 설명]

**근거:** [왜 이 접근 방식을 선택했는가]

### 작업 분해

#### 1단계: 설계 및 계획
- [ ] 요구사항 분석
- [ ] 아키텍처 설계
- [ ] 테스트 전략 수립

#### 2단계: 구현
- [ ] 핵심 기능 구현
- [ ] 에러 처리 추가
- [ ] 엣지 케이스 처리

#### 3단계: 테스트 (필수)
- [ ] 단위 테스트 작성
- [ ] 통합 테스트 작성
- [ ] 엣지 케이스 테스트

#### 4단계: 검증
- [ ] 린트 통과
- [ ] 타입 체크 통과
- [ ] 빌드 성공
- [ ] 전체 테스트 통과

#### 5단계: 문서화
- [ ] 코드 주석 추가
- [ ] API 문서 업데이트
- [ ] README 업데이트

## 위험 및 완화

### 파악된 위험
[예상되는 위험을 나열하세요]

### 가정
[작업하면서 만드는 가정들]

### 제약
[작업 제약사항]

## 품질 보증

### 테스트 전략
- **단위 테스트:** [무엇을 테스트할 것인가]
- **통합 테스트:** [무엇을 테스트할 것인가]
- **E2E 테스트:** [필요시]

### 품질 체크리스트
- [ ] 모든 코드가 린트되고 포맷됨
- [ ] 모든 코드가 타입 체크됨
- [ ] 모든 테스트 통과
- [ ] 문서가 업데이트됨
- [ ] 회귀 없음
- [ ] 성능이 허용 가능함

## 실행 로그

### ${TIMESTAMP}
**수행한 작업:**
- 작업 환경 생성 완료

**다음 단계:**
- 요구사항 분석 및 설계

---

**워크트리:** ${BRANCH_NAME}
**포트:** [할당 예정]
**로그:** logs/${TASK_NAME}/
EOF

echo -e "${GREEN}✅ EXEC_PLAN 생성 완료: ${EXEC_PLAN_FILE}${NC}"

# 2. Git 브랜치 생성
echo -e "${BLUE}[2/5] Git 브랜치 생성 중...${NC}"

# Git 저장소 확인
if [ ! -d .git ]; then
    echo -e "${YELLOW}⚠️  Git 저장소가 아닙니다. Git 초기화를 건너뜁니다.${NC}"
else
    # 현재 브랜치 확인
    CURRENT_BRANCH=$(git branch --show-current)

    # master/main 브랜치가 아니면 경고
    if [ "$CURRENT_BRANCH" != "master" ] && [ "$CURRENT_BRANCH" != "main" ]; then
        echo -e "${YELLOW}⚠️  현재 브랜치가 master/main이 아닙니다: $CURRENT_BRANCH${NC}"
        echo -e "${YELLOW}   계속하려면 Enter를 누르세요...${NC}"
        read
    fi

    # 브랜치가 이미 존재하는지 확인
    if git show-ref --verify --quiet "refs/heads/${BRANCH_NAME}"; then
        echo -e "${YELLOW}⚠️  브랜치가 이미 존재합니다: ${BRANCH_NAME}${NC}"
    else
        git branch "${BRANCH_NAME}"
        echo -e "${GREEN}✅ 브랜치 생성 완료: ${BRANCH_NAME}${NC}"
    fi
fi

# 3. Worktree 생성
echo -e "${BLUE}[3/5] Worktree 생성 중...${NC}"

WORKTREE_DIR="../harness-${TASK_NAME}"

if [ -d "$WORKTREE_DIR" ]; then
    echo -e "${YELLOW}⚠️  Worktree 디렉토리가 이미 존재합니다: ${WORKTREE_DIR}${NC}"
else
    if [ -d .git ]; then
        git worktree add "$WORKTREE_DIR" "${BRANCH_NAME}"
        echo -e "${GREEN}✅ Worktree 생성 완료: ${WORKTREE_DIR}${NC}"
    else
        mkdir -p "$WORKTREE_DIR"
        echo -e "${YELLOW}⚠️  Git worktree를 사용할 수 없습니다. 디렉토리만 생성했습니다.${NC}"
    fi
fi

# 4. 로그 디렉토리 생성
echo -e "${BLUE}[4/5] 로그 디렉토리 생성 중...${NC}"

LOG_DIR="logs/${TASK_NAME}"
mkdir -p "$LOG_DIR"

cat > "${LOG_DIR}/README.md" << EOF
# ${TASK_NAME} 작업 로그

**시작일:** ${DATE}
**브랜치:** ${BRANCH_NAME}
**EXEC_PLAN:** [${EXEC_PLAN_FILE}](../../${EXEC_PLAN_FILE})

## 로그 파일

- \`dev.log\` - 개발 서버 로그
- \`test.log\` - 테스트 실행 로그
- \`build.log\` - 빌드 로그
- \`verification.log\` - 검증 스크립트 로그

## 진행 상황

[작업하면서 주요 진행 사항을 기록하세요]

### ${TIMESTAMP}
- 작업 환경 생성 완료
EOF

echo -e "${GREEN}✅ 로그 디렉토리 생성 완료: ${LOG_DIR}${NC}"

# 5. 포트 할당 (8000-9000 범위에서 사용 가능한 포트 찾기)
echo -e "${BLUE}[5/5] 개발 서버 포트 할당 중...${NC}"

PORT=8000
while lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; do
    PORT=$((PORT + 1))
    if [ $PORT -gt 9000 ]; then
        echo -e "${RED}❌ 사용 가능한 포트를 찾을 수 없습니다 (8000-9000)${NC}"
        PORT="수동할당필요"
        break
    fi
done

if [ "$PORT" != "수동할당필요" ]; then
    echo -e "${GREEN}✅ 포트 할당 완료: ${PORT}${NC}"
else
    echo -e "${YELLOW}⚠️  포트를 수동으로 할당해야 합니다${NC}"
fi

# EXEC_PLAN에 포트 정보 추가
sed -i '' "s/\*\*포트:\*\* \[할당 예정\]/\*\*포트:\*\* ${PORT}/" "$EXEC_PLAN_FILE"

# 환경 변수 파일 생성
cat > "${WORKTREE_DIR}/.env.local" << EOF
# ${TASK_NAME} 작업 환경 변수
VITE_PORT=${PORT}
VITE_TASK_NAME=${TASK_NAME}
VITE_TASK_TYPE=${TASK_TYPE}
EOF

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✨ 작업 환경 생성 완료!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}📋 생성된 리소스:${NC}"
echo -e "  • EXEC_PLAN: ${EXEC_PLAN_FILE}"
echo -e "  • 브랜치: ${BRANCH_NAME}"
echo -e "  • Worktree: ${WORKTREE_DIR}"
echo -e "  • 로그: ${LOG_DIR}"
echo -e "  • 포트: ${PORT}"
echo ""
echo -e "${YELLOW}🚀 다음 단계:${NC}"
echo -e "  1. EXEC_PLAN 작성 완료: ${EXEC_PLAN_FILE}"
echo -e "  2. Worktree로 이동: cd ${WORKTREE_DIR}"
echo -e "  3. 문서 읽기: cat AGENTS.md"
echo -e "  4. 작업 시작!"
echo ""
echo -e "${RED}⚠️  중요: master 브랜치에서 직접 코드를 수정하지 마세요!${NC}"
echo ""
