#!/bin/bash

# cleanup-logs.sh
# 오래된 로그 자동 정리

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 기본 설정
DEFAULT_DAYS=30
AUTO_MODE=false

# 사용법 출력
usage() {
    echo "사용법: $0 [옵션]"
    echo ""
    echo "옵션:"
    echo "  --older-than N    N일 이상 된 로그 삭제 (기본: 30일)"
    echo "  --auto            자동 모드 (확인 없이 실행)"
    echo "  -h, --help        도움말 표시"
    echo ""
    echo "예시:"
    echo "  $0 --older-than 90"
    echo "  $0 --auto"
    exit 0
}

# 파라미터 파싱
DAYS=$DEFAULT_DAYS

while [[ $# -gt 0 ]]; do
    case $1 in
        --older-than)
            DAYS="$2"
            shift 2
            ;;
        --auto)
            AUTO_MODE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo -e "${RED}❌ 알 수 없는 옵션: $1${NC}"
            usage
            ;;
    esac
done

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🗑️  로그 정리 스크립트${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# logs 디렉토리 확인
if [ ! -d "logs" ]; then
    echo -e "${RED}❌ logs/ 디렉토리를 찾을 수 없습니다${NC}"
    exit 1
fi

echo -e "${BLUE}정리 정책:${NC}"
echo "  • 검증 로그: ${DAYS}일 이상 → 삭제"
echo "  • 작업 로그: ${DAYS}일 이상 → 삭제"
echo "  • Git 로그: ${DAYS}일 이상 → 삭제"
echo ""

# 삭제할 파일 찾기
echo -e "${BLUE}삭제 대상 파일 검색 중...${NC}"

# 검증 로그
VERIFICATION_FILES=$(find logs/verification -name "*.log" -type f -mtime +${DAYS} 2>/dev/null || true)
VERIFICATION_COUNT=$(echo "$VERIFICATION_FILES" | grep -c "^" || echo "0")

# Git 로그
GIT_FILES=$(find logs/git -name "*.log" -type f -mtime +${DAYS} 2>/dev/null || true)
GIT_COUNT=$(echo "$GIT_FILES" | grep -c "^" || echo "0")

# 작업 로그 디렉토리
TASK_DIRS=$(find logs/tasks -mindepth 1 -maxdepth 1 -type d -mtime +${DAYS} 2>/dev/null || true)
TASK_COUNT=$(echo "$TASK_DIRS" | grep -c "^" || echo "0")

echo ""
echo -e "${YELLOW}삭제 대상 요약:${NC}"
echo "  • 검증 로그: ${VERIFICATION_COUNT}개 파일"
echo "  • Git 로그: ${GIT_COUNT}개 파일"
echo "  • 작업 로그: ${TASK_COUNT}개 디렉토리"
echo ""

TOTAL=$((VERIFICATION_COUNT + GIT_COUNT + TASK_COUNT))

if [ "$TOTAL" -eq 0 ]; then
    echo -e "${GREEN}✅ 삭제할 로그가 없습니다${NC}"
    exit 0
fi

# 확인 (AUTO_MODE가 아닌 경우)
if [ "$AUTO_MODE" = false ]; then
    read -p "계속하시겠습니까? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "취소되었습니다."
        exit 0
    fi
fi

echo ""
echo -e "${BLUE}로그 삭제 중...${NC}"

# 검증 로그 삭제
if [ "$VERIFICATION_COUNT" -gt 0 ]; then
    echo "$VERIFICATION_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
            echo "  삭제: $file"
        fi
    done
fi

# Git 로그 삭제
if [ "$GIT_COUNT" -gt 0 ]; then
    echo "$GIT_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
            echo "  삭제: $file"
        fi
    done
fi

# 작업 로그 디렉토리 삭제
if [ "$TASK_COUNT" -gt 0 ]; then
    echo "$TASK_DIRS" | while read -r dir; do
        if [ -n "$dir" ]; then
            rm -rf "$dir"
            echo "  삭제: $dir"
        fi
    done
fi

echo ""
echo -e "${GREEN}✅ 로그 정리 완료!${NC}"
echo ""

# 디스크 사용량 표시
LOGS_SIZE=$(du -sh logs/ 2>/dev/null | cut -f1)
echo -e "${BLUE}현재 logs/ 크기: ${LOGS_SIZE}${NC}"
echo ""
