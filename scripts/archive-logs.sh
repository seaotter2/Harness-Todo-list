#!/bin/bash

# archive-logs.sh
# 오래된 로그를 archive/ 디렉토리로 이동 및 압축

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 기본 설정
ARCHIVE_DAYS=30  # 30일 이상 된 로그를 아카이브

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📦 로그 아카이브 스크립트${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# logs 디렉토리 확인
if [ ! -d "logs" ]; then
    echo -e "${RED}❌ logs/ 디렉토리를 찾을 수 없습니다${NC}"
    exit 1
fi

# 아카이브 디렉토리 생성
ARCHIVE_MONTH=$(date +%Y-%m)
ARCHIVE_BASE="logs/archive/${ARCHIVE_MONTH}"
mkdir -p "$ARCHIVE_BASE"

echo -e "${BLUE}아카이브 정책:${NC}"
echo "  • 대상: ${ARCHIVE_DAYS}일 이상 된 로그"
echo "  • 위치: ${ARCHIVE_BASE}"
echo "  • 형식: tar.gz 압축"
echo ""

# 임시 디렉토리 생성
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

echo -e "${BLUE}아카이브 대상 수집 중...${NC}"

# 검증 로그 아카이브
VERIFICATION_FILES=$(find logs/verification -name "*.log" -type f -mtime +${ARCHIVE_DAYS} 2>/dev/null || true)
VERIFICATION_COUNT=$(echo "$VERIFICATION_FILES" | grep -c "^" || echo "0")

if [ "$VERIFICATION_COUNT" -gt 0 ]; then
    mkdir -p "$TEMP_DIR/verification"
    echo "$VERIFICATION_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            cp "$file" "$TEMP_DIR/verification/"
        fi
    done
    echo "  • 검증 로그: ${VERIFICATION_COUNT}개"
fi

# Git 로그 아카이브
GIT_FILES=$(find logs/git -name "*.log" -type f -mtime +${ARCHIVE_DAYS} 2>/dev/null || true)
GIT_COUNT=$(echo "$GIT_FILES" | grep -c "^" || echo "0")

if [ "$GIT_COUNT" -gt 0 ]; then
    mkdir -p "$TEMP_DIR/git"
    echo "$GIT_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            cp "$file" "$TEMP_DIR/git/"
        fi
    done
    echo "  • Git 로그: ${GIT_COUNT}개"
fi

# 작업 로그 아카이브
TASK_DIRS=$(find logs/tasks -mindepth 1 -maxdepth 1 -type d -mtime +${ARCHIVE_DAYS} 2>/dev/null || true)
TASK_COUNT=$(echo "$TASK_DIRS" | grep -c "^" || echo "0")

if [ "$TASK_COUNT" -gt 0 ]; then
    mkdir -p "$TEMP_DIR/tasks"
    echo "$TASK_DIRS" | while read -r dir; do
        if [ -n "$dir" ]; then
            TASK_NAME=$(basename "$dir")
            cp -r "$dir" "$TEMP_DIR/tasks/$TASK_NAME"
        fi
    done
    echo "  • 작업 로그: ${TASK_COUNT}개 디렉토리"
fi

echo ""

TOTAL=$((VERIFICATION_COUNT + GIT_COUNT + TASK_COUNT))

if [ "$TOTAL" -eq 0 ]; then
    echo -e "${GREEN}✅ 아카이브할 로그가 없습니다${NC}"
    exit 0
fi

# 확인
read -p "계속하시겠습니까? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "취소되었습니다."
    exit 0
fi

echo ""
echo -e "${BLUE}로그 압축 중...${NC}"

# 압축 파일명
VERIFICATION_ARCHIVE="${ARCHIVE_BASE}/verification-${ARCHIVE_MONTH}.tar.gz"
GIT_ARCHIVE="${ARCHIVE_BASE}/git-${ARCHIVE_MONTH}.tar.gz"
TASKS_ARCHIVE="${ARCHIVE_BASE}/tasks-${ARCHIVE_MONTH}.tar.gz"

# 검증 로그 압축
if [ "$VERIFICATION_COUNT" -gt 0 ]; then
    tar -czf "$VERIFICATION_ARCHIVE" -C "$TEMP_DIR" verification
    echo "  ✓ 검증 로그: $VERIFICATION_ARCHIVE"
fi

# Git 로그 압축
if [ "$GIT_COUNT" -gt 0 ]; then
    tar -czf "$GIT_ARCHIVE" -C "$TEMP_DIR" git
    echo "  ✓ Git 로그: $GIT_ARCHIVE"
fi

# 작업 로그 압축
if [ "$TASK_COUNT" -gt 0 ]; then
    tar -czf "$TASKS_ARCHIVE" -C "$TEMP_DIR" tasks
    echo "  ✓ 작업 로그: $TASKS_ARCHIVE"
fi

echo ""
echo -e "${BLUE}원본 파일 삭제 중...${NC}"

# 원본 파일 삭제
if [ "$VERIFICATION_COUNT" -gt 0 ]; then
    echo "$VERIFICATION_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
        fi
    done
    echo "  ✓ 검증 로그 원본 삭제"
fi

if [ "$GIT_COUNT" -gt 0 ]; then
    echo "$GIT_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
        fi
    done
    echo "  ✓ Git 로그 원본 삭제"
fi

if [ "$TASK_COUNT" -gt 0 ]; then
    echo "$TASK_DIRS" | while read -r dir; do
        if [ -n "$dir" ]; then
            rm -rf "$dir"
        fi
    done
    echo "  ✓ 작업 로그 원본 삭제"
fi

echo ""
echo -e "${GREEN}✅ 로그 아카이브 완료!${NC}"
echo ""

# 아카이브 크기 표시
if [ -d "$ARCHIVE_BASE" ]; then
    ARCHIVE_SIZE=$(du -sh "$ARCHIVE_BASE" 2>/dev/null | cut -f1)
    echo -e "${BLUE}아카이브 크기: ${ARCHIVE_SIZE}${NC}"
    echo ""

    echo -e "${YELLOW}아카이브 내용:${NC}"
    ls -lh "$ARCHIVE_BASE"/*.tar.gz 2>/dev/null || true
    echo ""
fi

echo -e "${YELLOW}💡 아카이브 복원 방법:${NC}"
echo "  tar -xzf ${ARCHIVE_BASE}/verification-${ARCHIVE_MONTH}.tar.gz -C logs/"
echo ""
