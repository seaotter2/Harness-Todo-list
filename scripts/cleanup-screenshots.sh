#!/bin/bash

# cleanup-screenshots.sh
# E2E 테스트 스크린샷 정리

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 정리 정책
PASSED_RETENTION_DAYS=7
FAILED_RETENTION_DAYS=90

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}📸 스크린샷 정리 스크립트${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# screenshots 디렉토리 확인
if [ ! -d "logs/screenshots" ]; then
    echo -e "${RED}❌ logs/screenshots/ 디렉토리를 찾을 수 없습니다${NC}"
    exit 1
fi

echo -e "${BLUE}정리 정책:${NC}"
echo "  • 성공한 테스트 (passed/): ${PASSED_RETENTION_DAYS}일 이상 → 삭제"
echo "  • 실패한 테스트 (failed/): ${FAILED_RETENTION_DAYS}일 이상 → 아카이브로 이동"
echo ""

# 삭제할 파일 찾기
echo -e "${BLUE}삭제 대상 파일 검색 중...${NC}"

# 성공한 테스트 스크린샷
PASSED_FILES=$(find logs/screenshots -path "*/passed/*" -name "*.png" -type f -mtime +${PASSED_RETENTION_DAYS} 2>/dev/null || true)
PASSED_COUNT=$(echo "$PASSED_FILES" | grep -c "^" || echo "0")

# 실패한 테스트 스크린샷 (아카이브 대상)
FAILED_FILES=$(find logs/screenshots -path "*/failed/*" -name "*.png" -type f -mtime +${FAILED_RETENTION_DAYS} 2>/dev/null || true)
FAILED_COUNT=$(echo "$FAILED_FILES" | grep -c "^" || echo "0")

# 빈 디렉토리
EMPTY_DIRS=$(find logs/screenshots -type d -empty 2>/dev/null || true)
EMPTY_COUNT=$(echo "$EMPTY_DIRS" | grep -c "^" || echo "0")

echo ""
echo -e "${YELLOW}정리 대상 요약:${NC}"
echo "  • 성공 스크린샷 (삭제): ${PASSED_COUNT}개 파일"
echo "  • 실패 스크린샷 (아카이브): ${FAILED_COUNT}개 파일"
echo "  • 빈 디렉토리: ${EMPTY_COUNT}개"
echo ""

TOTAL=$((PASSED_COUNT + FAILED_COUNT + EMPTY_COUNT))

if [ "$TOTAL" -eq 0 ]; then
    echo -e "${GREEN}✅ 정리할 스크린샷이 없습니다${NC}"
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
echo -e "${BLUE}스크린샷 정리 중...${NC}"

# 성공한 테스트 스크린샷 삭제
if [ "$PASSED_COUNT" -gt 0 ]; then
    echo ""
    echo -e "${YELLOW}[1/3] 성공 스크린샷 삭제 중...${NC}"
    echo "$PASSED_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            rm -f "$file"
            echo "  삭제: $file"
        fi
    done
fi

# 실패한 테스트 스크린샷 아카이브
if [ "$FAILED_COUNT" -gt 0 ]; then
    echo ""
    echo -e "${YELLOW}[2/3] 실패 스크린샷 아카이브 중...${NC}"

    # 아카이브 디렉토리 생성
    ARCHIVE_DIR="logs/archive/screenshots/$(date +%Y-%m)"
    mkdir -p "$ARCHIVE_DIR"

    echo "$FAILED_FILES" | while read -r file; do
        if [ -n "$file" ]; then
            # 상대 경로 유지하며 아카이브
            RELATIVE_PATH="${file#logs/screenshots/}"
            TARGET_DIR="$ARCHIVE_DIR/$(dirname "$RELATIVE_PATH")"
            mkdir -p "$TARGET_DIR"
            mv "$file" "$TARGET_DIR/"
            echo "  아카이브: $file → $TARGET_DIR/"
        fi
    done
fi

# 빈 디렉토리 삭제
if [ "$EMPTY_COUNT" -gt 0 ]; then
    echo ""
    echo -e "${YELLOW}[3/3] 빈 디렉토리 삭제 중...${NC}"
    echo "$EMPTY_DIRS" | while read -r dir; do
        if [ -n "$dir" ] && [ "$dir" != "logs/screenshots" ]; then
            rmdir "$dir" 2>/dev/null || true
            echo "  삭제: $dir"
        fi
    done
fi

echo ""
echo -e "${GREEN}✅ 스크린샷 정리 완료!${NC}"
echo ""

# 디스크 사용량 표시
SCREENSHOTS_SIZE=$(du -sh logs/screenshots/ 2>/dev/null | cut -f1)
echo -e "${BLUE}현재 screenshots/ 크기: ${SCREENSHOTS_SIZE}${NC}"

# 아카이브 크기
if [ -d "logs/archive/screenshots" ]; then
    ARCHIVE_SIZE=$(du -sh logs/archive/screenshots/ 2>/dev/null | cut -f1)
    echo -e "${BLUE}아카이브 크기: ${ARCHIVE_SIZE}${NC}"
fi

echo ""
