#!/bin/bash

# verify-task.sh
# 커밋 전 전체 검증 실행 (필수)

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 로그 파일
LOG_FILE="logs/verification-$(date +%Y%m%d-%H%M%S).log"
mkdir -p logs

# 로그 함수
log() {
    echo "$1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}$1${NC}" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}$1${NC}" | tee -a "$LOG_FILE"
}

log_info() {
    echo -e "${BLUE}$1${NC}" | tee -a "$LOG_FILE"
}

log_warning() {
    echo -e "${YELLOW}$1${NC}" | tee -a "$LOG_FILE"
}

# 검증 카운터
TOTAL_CHECKS=0
PASSED_CHECKS=0
FAILED_CHECKS=0

# 검증 시작
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_success "🔍 하네스 작업 검증 시작"
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log ""
log "검증 로그: $LOG_FILE"
log ""

# 1. EXEC_PLAN 존재 확인
log_info "[1/7] EXEC_PLAN 확인 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

ACTIVE_PLANS=$(find docs/exec-plans/active -name "*.md" 2>/dev/null | wc -l)
if [ "$ACTIVE_PLANS" -eq 0 ]; then
    log_error "❌ 활성 EXEC_PLAN이 없습니다"
    log_error "   → scripts/create-exec-plan.sh를 실행하세요"
    FAILED_CHECKS=$((FAILED_CHECKS + 1))
else
    log_success "✅ 활성 EXEC_PLAN 발견: ${ACTIVE_PLANS}개"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
fi

# 2. 린트 검사
log_info "[2/7] ESLint 검사 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

if command -v npm &> /dev/null; then
    if npm run lint 2>&1 | tee -a "$LOG_FILE"; then
        log_success "✅ 린트 통과"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
    else
        log_error "❌ 린트 실패"
        log_error "   → npm run lint를 실행하여 문제를 확인하세요"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
    fi
else
    log_warning "⚠️  npm이 설치되지 않았습니다. 린트 검사를 건너뜁니다."
fi

# 3. 타입 체크
log_info "[3/7] 타입 체크 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

if command -v tsc &> /dev/null || [ -f "node_modules/.bin/tsc" ]; then
    if npm run type-check 2>&1 | tee -a "$LOG_FILE" || npx tsc --noEmit 2>&1 | tee -a "$LOG_FILE"; then
        log_success "✅ 타입 체크 통과"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
    else
        log_error "❌ 타입 체크 실패"
        log_error "   → 타입 오류를 수정하세요"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
    fi
else
    log_warning "⚠️  TypeScript가 설치되지 않았습니다. 타입 체크를 건너뜁니다."
fi

# 4. 단위 테스트
log_info "[4/7] 단위 테스트 실행 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

if command -v npm &> /dev/null; then
    if npm test 2>&1 | tee -a "$LOG_FILE"; then
        log_success "✅ 모든 테스트 통과"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))
    else
        log_error "❌ 테스트 실패"
        log_error "   → 실패한 테스트를 수정하세요"
        log_error "   → 새 기능에 대한 테스트를 작성했는지 확인하세요"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
    fi
else
    log_warning "⚠️  npm이 설치되지 않았습니다. 테스트를 건너뜁니다."
fi

# 5. 빌드 확인
log_info "[5/7] 빌드 확인 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

if command -v npm &> /dev/null; then
    if npm run build 2>&1 | tee -a "$LOG_FILE"; then
        log_success "✅ 빌드 성공"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 빌드 크기 확인
        if [ -d "dist" ]; then
            DIST_SIZE=$(du -sh dist | cut -f1)
            log "   빌드 크기: $DIST_SIZE"
        fi
    else
        log_error "❌ 빌드 실패"
        log_error "   → 빌드 오류를 수정하세요"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
    fi
else
    log_warning "⚠️  npm이 설치되지 않았습니다. 빌드를 건너뜁니다."
fi

# 6. 문서 검증
log_info "[6/7] 문서 검증 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

DOC_ISSUES=0

# README.md 존재 확인
if [ ! -f "README.md" ]; then
    log_warning "⚠️  README.md가 없습니다"
    DOC_ISSUES=$((DOC_ISSUES + 1))
fi

# AGENTS.md 존재 확인
if [ ! -f "AGENTS.md" ]; then
    log_warning "⚠️  AGENTS.md가 없습니다"
    DOC_ISSUES=$((DOC_ISSUES + 1))
fi

# 깨진 링크 확인 (간단한 체크)
if command -v grep &> /dev/null; then
    BROKEN_LINKS=$(grep -r "\[.*\](.*)" docs/ 2>/dev/null | grep -v "http" | grep -v "\.md" | wc -l)
    if [ "$BROKEN_LINKS" -gt 0 ]; then
        log_warning "⚠️  잠재적으로 깨진 링크: ${BROKEN_LINKS}개"
        DOC_ISSUES=$((DOC_ISSUES + 1))
    fi
fi

if [ "$DOC_ISSUES" -eq 0 ]; then
    log_success "✅ 문서 검증 통과"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
else
    log_warning "⚠️  문서 경고: ${DOC_ISSUES}개 (치명적 아님)"
    PASSED_CHECKS=$((PASSED_CHECKS + 1))
fi

# 7. Git 상태 확인
log_info "[7/7] Git 상태 확인 중..."
TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

if [ -d .git ]; then
    CURRENT_BRANCH=$(git branch --show-current)

    if [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "main" ]; then
        log_error "❌ master/main 브랜치에서 직접 작업 중입니다!"
        log_error "   → worktree를 사용하세요"
        log_error "   → scripts/create-exec-plan.sh를 실행하세요"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
    else
        log_success "✅ 브랜치 확인 통과: $CURRENT_BRANCH"
        PASSED_CHECKS=$((PASSED_CHECKS + 1))

        # 커밋되지 않은 변경사항 확인
        if [ -n "$(git status --porcelain)" ]; then
            CHANGED_FILES=$(git status --porcelain | wc -l)
            log "   커밋되지 않은 변경: ${CHANGED_FILES}개 파일"
        fi
    fi
else
    log_warning "⚠️  Git 저장소가 아닙니다"
fi

# 검증 결과 요약
log ""
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log_info "📊 검증 결과"
log_info "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log ""
log "전체 검사: ${TOTAL_CHECKS}개"
log_success "통과: ${PASSED_CHECKS}개"

if [ "$FAILED_CHECKS" -gt 0 ]; then
    log_error "실패: ${FAILED_CHECKS}개"
    log ""
    log_error "❌ 검증 실패!"
    log_error ""
    log_error "다음을 수행하세요:"
    log_error "  1. 위의 실패한 검사를 확인하세요"
    log_error "  2. 모든 문제를 수정하세요"
    log_error "  3. 다시 verify-task.sh를 실행하세요"
    log_error ""
    log_error "⚠️  검증을 통과하지 않으면 커밋하지 마세요!"
    log ""
    exit 1
else
    log ""
    log_success "✅ 모든 검증 통과!"
    log ""
    log_success "다음 단계:"
    log "  1. 변경사항 커밋:"
    log "     git add ."
    log "     git commit -m \"feat(scope): description\""
    log ""
    log "  2. master에 머지:"
    log "     scripts/merge-and-cleanup.sh"
    log ""
fi
