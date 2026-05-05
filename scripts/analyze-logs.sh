#!/bin/bash

# analyze-logs.sh
# 로그 분석 및 통계 생성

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
    echo "  --today              오늘의 로그만 분석"
    echo "  --days N             최근 N일 로그 분석 (기본: 7일)"
    echo "  --type TYPE          분석 유형 (summary|verification|test-failures)"
    echo "  -h, --help           도움말 표시"
    echo ""
    echo "분석 유형:"
    echo "  summary              전체 요약 (기본)"
    echo "  verification         검증 성공률 분석"
    echo "  test-failures        테스트 실패 패턴 분석"
    echo ""
    echo "예시:"
    echo "  $0 --today"
    echo "  $0 --days 7 --type verification"
    echo "  $0 --type test-failures"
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
        --type)
            ANALYSIS_TYPE="$2"
            shift 2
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
echo -e "${GREEN}📊 로그 분석${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# logs 디렉토리 확인
if [ ! -d "logs" ]; then
    echo -e "${RED}❌ logs/ 디렉토리를 찾을 수 없습니다${NC}"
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
echo -e "${BLUE}분석 유형: ${ANALYSIS_TYPE}${NC}"
echo ""

# 전체 요약 분석
analyze_summary() {
    echo -e "${MAGENTA}━━━ 전체 요약 ━━━${NC}"
    echo ""

    # 검증 로그 수
    VERIFICATION_COUNT=$(find logs/verification -name "*.log" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    echo -e "${YELLOW}검증 로그:${NC} ${VERIFICATION_COUNT}개"

    # Git 로그 수
    GIT_COUNT=$(find logs/git -name "*.log" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    echo -e "${YELLOW}Git 로그:${NC} ${GIT_COUNT}개"

    # 작업 로그 디렉토리 수
    TASK_COUNT=$(find logs/tasks -mindepth 1 -maxdepth 1 -type d $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    echo -e "${YELLOW}작업 로그:${NC} ${TASK_COUNT}개"

    # 스크린샷 수
    SCREENSHOT_COUNT=$(find logs/screenshots -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')
    echo -e "${YELLOW}스크린샷:${NC} ${SCREENSHOT_COUNT}개"

    echo ""

    # 디스크 사용량
    echo -e "${MAGENTA}━━━ 디스크 사용량 ━━━${NC}"
    echo ""
    du -sh logs/*/ 2>/dev/null | while read -r size dir; do
        DIR_NAME=$(basename "$dir")
        echo -e "  ${YELLOW}${DIR_NAME}:${NC} ${size}"
    done

    echo ""
    TOTAL_SIZE=$(du -sh logs/ 2>/dev/null | cut -f1)
    echo -e "${YELLOW}전체 크기:${NC} ${TOTAL_SIZE}"
}

# 검증 로그 분석
analyze_verification() {
    echo -e "${MAGENTA}━━━ 검증 성공률 분석 ━━━${NC}"
    echo ""

    VERIFICATION_LOGS=$(find logs/verification -name "*.log" -type f $FIND_PARAM 2>/dev/null)
    TOTAL_VERIFICATIONS=$(echo "$VERIFICATION_LOGS" | grep -c "^" || echo "0")

    if [ "$TOTAL_VERIFICATIONS" -eq 0 ]; then
        echo -e "${YELLOW}⚠️  분석할 검증 로그가 없습니다${NC}"
        return
    fi

    echo -e "${YELLOW}전체 검증 횟수:${NC} ${TOTAL_VERIFICATIONS}"
    echo ""

    # 성공/실패 카운트
    SUCCESS_COUNT=0
    FAILURE_COUNT=0

    echo "$VERIFICATION_LOGS" | while read -r log; do
        if [ -n "$log" ] && [ -f "$log" ]; then
            if grep -q "✅.*검증 완료" "$log" 2>/dev/null; then
                echo "1" >> /tmp/verify_success_$$.txt
            elif grep -q "❌" "$log" 2>/dev/null; then
                echo "1" >> /tmp/verify_failure_$$.txt
            fi
        fi
    done

    if [ -f /tmp/verify_success_$$.txt ]; then
        SUCCESS_COUNT=$(wc -l < /tmp/verify_success_$$.txt | tr -d ' ')
        rm /tmp/verify_success_$$.txt
    fi

    if [ -f /tmp/verify_failure_$$.txt ]; then
        FAILURE_COUNT=$(wc -l < /tmp/verify_failure_$$.txt | tr -d ' ')
        rm /tmp/verify_failure_$$.txt
    fi

    # 성공률 계산
    if [ "$TOTAL_VERIFICATIONS" -gt 0 ]; then
        SUCCESS_RATE=$(awk "BEGIN {printf \"%.1f\", ($SUCCESS_COUNT / $TOTAL_VERIFICATIONS) * 100}")
    else
        SUCCESS_RATE="0.0"
    fi

    echo -e "${GREEN}✅ 성공:${NC} ${SUCCESS_COUNT}회"
    echo -e "${RED}❌ 실패:${NC} ${FAILURE_COUNT}회"
    echo -e "${YELLOW}성공률:${NC} ${SUCCESS_RATE}%"
    echo ""

    # 최근 실패 로그
    if [ "$FAILURE_COUNT" -gt 0 ]; then
        echo -e "${MAGENTA}━━━ 최근 실패 로그 ━━━${NC}"
        echo ""
        echo "$VERIFICATION_LOGS" | while read -r log; do
            if [ -n "$log" ] && [ -f "$log" ]; then
                if grep -q "❌" "$log" 2>/dev/null; then
                    LOG_NAME=$(basename "$log")
                    echo -e "${YELLOW}파일:${NC} $LOG_NAME"
                    grep "❌" "$log" | head -5 | sed 's/^/  /'
                    echo ""
                fi
            fi
        done
    fi
}

# 테스트 실패 패턴 분석
analyze_test_failures() {
    echo -e "${MAGENTA}━━━ 테스트 실패 패턴 분석 ━━━${NC}"
    echo ""

    TASK_LOGS=$(find logs/tasks -name "test.log" -type f $FIND_PARAM 2>/dev/null)
    TOTAL_TASK_LOGS=$(echo "$TASK_LOGS" | grep -c "^" || echo "0")

    if [ "$TOTAL_TASK_LOGS" -eq 0 ]; then
        echo -e "${YELLOW}⚠️  분석할 테스트 로그가 없습니다${NC}"
        return
    fi

    echo -e "${YELLOW}테스트 로그 수:${NC} ${TOTAL_TASK_LOGS}"
    echo ""

    # 실패 패턴 추출
    echo -e "${MAGENTA}━━━ 빈번한 실패 패턴 ━━━${NC}"
    echo ""

    TEMP_FAILURES=$(mktemp)

    echo "$TASK_LOGS" | while read -r log; do
        if [ -n "$log" ] && [ -f "$log" ]; then
            grep -i "error\|fail\|✗" "$log" 2>/dev/null | head -20 >> "$TEMP_FAILURES" || true
        fi
    done

    if [ -s "$TEMP_FAILURES" ]; then
        # 빈도수로 정렬
        sort "$TEMP_FAILURES" | uniq -c | sort -rn | head -10 | while read -r count pattern; do
            echo -e "  ${YELLOW}${count}회:${NC} ${pattern}"
        done
    else
        echo -e "${GREEN}✅ 테스트 실패가 없습니다${NC}"
    fi

    rm -f "$TEMP_FAILURES"
    echo ""

    # 스크린샷 실패 분석
    FAILED_SCREENSHOTS=$(find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | wc -l | tr -d ' ')

    if [ "$FAILED_SCREENSHOTS" -gt 0 ]; then
        echo -e "${MAGENTA}━━━ E2E 테스트 실패 ━━━${NC}"
        echo ""
        echo -e "${RED}실패한 스크린샷:${NC} ${FAILED_SCREENSHOTS}개"
        echo ""

        # 실패한 테스트 스위트
        echo -e "${YELLOW}실패한 테스트 스위트:${NC}"
        find logs/screenshots -path "*/failed/*" -name "*.png" -type f $FIND_PARAM 2>/dev/null | \
            xargs -I {} dirname {} | xargs -I {} dirname {} | xargs -I {} basename {} | \
            sort | uniq -c | sort -rn | while read -r count suite; do
            echo -e "  ${suite}: ${count}건"
        done
        echo ""
    fi
}

# 분석 실행
case $ANALYSIS_TYPE in
    summary)
        analyze_summary
        ;;
    verification)
        analyze_verification
        ;;
    test-failures)
        analyze_test_failures
        ;;
    *)
        echo -e "${RED}❌ 알 수 없는 분석 유형: $ANALYSIS_TYPE${NC}"
        usage
        ;;
esac

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ 분석 완료${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
