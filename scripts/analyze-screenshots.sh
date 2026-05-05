#!/bin/bash

# analyze-screenshots.sh
# E2E 테스트 스크린샷 분석 및 통계

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# 기본 설정
ANALYSIS_TYPE="summary"
DAYS=7

# 사용법 출력
usage() {
    echo "사용법: $0 [옵션]"
    echo ""
    echo "옵션:"
    echo "  --today              오늘의 스크린샷만 분석"
    echo "  --days N             최근 N일 스크린샷 분석 (기본: 7일)"
    echo "  --failure-rate       실패율 분석"
    echo "  --top-failures       가장 많이 실패하는 테스트"
    echo "  -h, --help           도움말 표시"
    echo ""
    echo "예시:"
    echo "  $0 --today"
    echo "  $0 --failure-rate --days 7"
    echo "  $0 --top-failures"
    exit 0
}

# 파라미터 파싱
while [[ $# -gt 0 ]]; do
    case $1 in
        --today)
            DAYS=0
            shift
            ;;
        --days)
            DAYS="$2"
            shift 2
            ;;
        --failure-rate)
            ANALYSIS_TYPE="failure-rate"
            shift
            ;;
        --top-failures)
            ANALYSIS_TYPE="top-failures"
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
echo -e "${GREEN}📸 스크린샷 분석${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# screenshots 디렉토리 확인
if [ ! -d "logs/screenshots" ]; then
    echo -e "${RED}❌ logs/screenshots/ 디렉토리를 찾을 수 없습니다${NC}"
    exit 1
fi

# 기간 설정
if [ "$DAYS" -eq 0 ]; then
    PERIOD_DESC="오늘"
    FIND_PARAM="-mtime 0"
else
    PERIOD_DESC="최근 ${DAYS}일"
    FIND_PARAM="-mtime -${DAYS}"
fi

echo -e "${BLUE}분석 기간: ${PERIOD_DESC}${NC}"
echo ""

# 전체 요약 분석
analyze_summary() {
    echo -e "${MAGENTA}━━━ 스크린샷 통계 ━━━${NC}"
    echo ""

    # 전체 스크린샷 수
    TOTAL_SCREENSHOTS=$(find logs/screenshots -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')

    # 성공/실패 스크린샷 수
    PASSED_SCREENSHOTS=$(find logs/screenshots -path "*/passed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    FAILED_SCREENSHOTS=$(find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')

    echo -e "${YELLOW}전체 스크린샷:${NC} ${TOTAL_SCREENSHOTS}개"
    echo -e "${GREEN}✅ 성공:${NC} ${PASSED_SCREENSHOTS}개"
    echo -e "${RED}❌ 실패:${NC} ${FAILED_SCREENSHOTS}개"
    echo ""

    # 테스트 스위트별 통계
    echo -e "${MAGENTA}━━━ 테스트 스위트별 통계 ━━━${NC}"
    echo ""

    # 성공 스크린샷을 스위트별로 그룹화
    if [ "$PASSED_SCREENSHOTS" -gt 0 ]; then
        echo -e "${GREEN}✅ 성공한 테스트:${NC}"
        find logs/screenshots -path "*/passed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | \
            xargs -I {} dirname {} | xargs -I {} dirname {} | xargs -I {} basename {} | \
            sort | uniq -c | sort -rn | while read -r count suite; do
            echo -e "  ${suite}: ${count}개"
        done
        echo ""
    fi

    # 실패 스크린샷을 스위트별로 그룹화
    if [ "$FAILED_SCREENSHOTS" -gt 0 ]; then
        echo -e "${RED}❌ 실패한 테스트:${NC}"
        find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | \
            xargs -I {} dirname {} | xargs -I {} dirname {} | xargs -I {} basename {} | \
            sort | uniq -c | sort -rn | while read -r count suite; do
            echo -e "  ${suite}: ${count}개"
        done
        echo ""
    fi

    # 디스크 사용량
    echo -e "${MAGENTA}━━━ 디스크 사용량 ━━━${NC}"
    echo ""
    SCREENSHOTS_SIZE=$(du -sh logs/screenshots/ 2>/dev/null | cut -f1)
    echo -e "${YELLOW}전체 크기:${NC} ${SCREENSHOTS_SIZE}"

    # 날짜별 크기
    if [ -d logs/screenshots ]; then
        find logs/screenshots -mindepth 1 -maxdepth 1 -type d ! -name "README.md" 2>/dev/null | while read -r date_dir; do
            if [ -d "$date_dir" ]; then
                SIZE=$(du -sh "$date_dir" 2>/dev/null | cut -f1)
                DATE=$(basename "$date_dir")
                echo -e "  ${DATE}: ${SIZE}"
            fi
        done
    fi
}

# 실패율 분석
analyze_failure_rate() {
    echo -e "${MAGENTA}━━━ 실패율 분석 (${PERIOD_DESC}) ━━━${NC}"
    echo ""

    # 전체 스크린샷 수
    TOTAL_SCREENSHOTS=$(find logs/screenshots -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    FAILED_SCREENSHOTS=$(find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')

    if [ "$TOTAL_SCREENSHOTS" -eq 0 ]; then
        echo -e "${YELLOW}⚠️  분석할 스크린샷이 없습니다${NC}"
        return
    fi

    # 실패율 계산
    FAILURE_RATE=$(awk "BEGIN {printf \"%.1f\", ($FAILED_SCREENSHOTS / $TOTAL_SCREENSHOTS) * 100}")

    echo -e "${YELLOW}전체 테스트:${NC} ${TOTAL_SCREENSHOTS}개"
    echo -e "${RED}실패 테스트:${NC} ${FAILED_SCREENSHOTS}개"
    echo -e "${YELLOW}실패율:${NC} ${FAILURE_RATE}%"
    echo ""

    # 날짜별 실패율
    echo -e "${MAGENTA}━━━ 날짜별 실패율 ━━━${NC}"
    echo ""

    find logs/screenshots -mindepth 1 -maxdepth 1 -type d ! -name "README.md" $FIND_PARAM 2>/dev/null | sort -r | while read -r date_dir; do
        if [ -d "$date_dir" ]; then
            DATE=$(basename "$date_dir")
            TOTAL=$(find "$date_dir" -name "*.png" -type f 2>/dev/null | wc -l | tr -d ' ')
            FAILED=$(find "$date_dir" -path "*/failed/*" -name "*.png" -type f 2>/dev/null | wc -l | tr -d ' ')

            if [ "$TOTAL" -gt 0 ]; then
                RATE=$(awk "BEGIN {printf \"%.1f\", ($FAILED / $TOTAL) * 100}")
                echo -e "  ${DATE}: ${FAILED}/${TOTAL} (${RATE}%)"
            fi
        fi
    done
}

# 가장 많이 실패하는 테스트
analyze_top_failures() {
    echo -e "${MAGENTA}━━━ 가장 많이 실패하는 테스트 ━━━${NC}"
    echo ""

    FAILED_SCREENSHOTS=$(find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null)

    if [ -z "$FAILED_SCREENSHOTS" ]; then
        echo -e "${GREEN}✅ 실패한 테스트가 없습니다${NC}"
        return
    fi

    # 테스트 스위트별 실패 횟수
    echo -e "${YELLOW}테스트 스위트별 실패 횟수 (Top 10):${NC}"
    echo ""

    echo "$FAILED_SCREENSHOTS" | \
        xargs -I {} dirname {} | xargs -I {} dirname {} | xargs -I {} basename {} | \
        sort | uniq -c | sort -rn | head -10 | while read -r count suite; do
        echo -e "  ${RED}${count}회${NC}: ${suite}"
    done

    echo ""

    # 개별 스크린샷별 실패 (파일명 기준)
    echo -e "${YELLOW}개별 테스트 실패 (Top 10):${NC}"
    echo ""

    echo "$FAILED_SCREENSHOTS" | \
        xargs -I {} basename {} | \
        sed 's/-[0-9]\{6\}.*\.png$//' | \
        sort | uniq -c | sort -rn | head -10 | while read -r count test; do
        echo -e "  ${RED}${count}회${NC}: ${test}"
    done

    echo ""

    # 최근 실패 스크린샷 목록
    echo -e "${MAGENTA}━━━ 최근 실패 스크린샷 ━━━${NC}"
    echo ""

    find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | \
        head -10 | while read -r screenshot; do
        RELATIVE_PATH="${screenshot#logs/screenshots/}"
        SIZE=$(du -h "$screenshot" 2>/dev/null | cut -f1)
        echo -e "  ${YELLOW}${RELATIVE_PATH}${NC} (${SIZE})"
    done
}

# 분석 실행
case $ANALYSIS_TYPE in
    summary)
        analyze_summary
        ;;
    failure-rate)
        analyze_failure_rate
        ;;
    top-failures)
        analyze_top_failures
        ;;
    *)
        echo -e "${RED}❌ 알 수 없는 분석 유형: $ANALYSIS_TYPE${NC}"
        usage
        ;;
esac

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ 분석 완료${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
