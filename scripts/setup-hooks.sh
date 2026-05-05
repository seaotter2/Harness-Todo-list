#!/bin/bash

# setup-hooks.sh
# Git pre-commit 훅 설치

set -e

# 색상 정의
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}🔧 Git Hooks 설치${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Git 저장소 확인
if [ ! -d .git ]; then
    echo -e "${YELLOW}⚠️  Git 저장소가 아닙니다. Git을 먼저 초기화하세요.${NC}"
    echo "  git init"
    exit 1
fi

# Pre-commit 훅 생성
HOOK_FILE=".git/hooks/pre-commit"

cat > "$HOOK_FILE" << 'EOF'
#!/bin/bash
# 하네스 엔지니어링 시스템 Pre-commit Hook

# pre-commit-check.sh 실행
if [ -f "scripts/pre-commit-check.sh" ]; then
    bash scripts/pre-commit-check.sh
    exit $?
else
    echo "⚠️  scripts/pre-commit-check.sh를 찾을 수 없습니다"
    echo "계속하려면 Enter를 누르세요..."
    read
    exit 0
fi
EOF

# 실행 권한 부여
chmod +x "$HOOK_FILE"

echo -e "${GREEN}✅ Pre-commit 훅 설치 완료: $HOOK_FILE${NC}"
echo ""

# Commit-msg 훅 생성 (Conventional Commits 검증)
COMMIT_MSG_HOOK=".git/hooks/commit-msg"

cat > "$COMMIT_MSG_HOOK" << 'EOF'
#!/bin/bash
# Conventional Commits 형식 검증

COMMIT_MSG_FILE=$1
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

# Conventional Commits 패턴
# type(scope): description
PATTERN="^(feat|fix|docs|style|refactor|test|chore|perf|ci|build|revert)(\(.+\))?: .{1,}"

if ! echo "$COMMIT_MSG" | grep -qE "$PATTERN"; then
    echo "❌ 커밋 메시지가 Conventional Commits 형식이 아닙니다"
    echo ""
    echo "올바른 형식:"
    echo "  type(scope): description"
    echo ""
    echo "type:"
    echo "  - feat: 새로운 기능"
    echo "  - fix: 버그 수정"
    echo "  - docs: 문서 변경"
    echo "  - style: 코드 포맷팅"
    echo "  - refactor: 리팩토링"
    echo "  - test: 테스트 추가/수정"
    echo "  - chore: 빌드/설정 변경"
    echo ""
    echo "예시:"
    echo "  feat(auth): Add user authentication"
    echo "  fix(login): Fix password validation bug"
    echo "  docs(readme): Update installation guide"
    echo ""
    exit 1
fi
EOF

chmod +x "$COMMIT_MSG_HOOK"

echo -e "${GREEN}✅ Commit-msg 훅 설치 완료: $COMMIT_MSG_HOOK${NC}"
echo ""

# Pre-push 훅 생성 (master 직접 푸시 방지)
PRE_PUSH_HOOK=".git/hooks/pre-push"

cat > "$PRE_PUSH_HOOK" << 'EOF'
#!/bin/bash
# Master 직접 푸시 방지

CURRENT_BRANCH=$(git branch --show-current)

if [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "main" ]; then
    echo "⚠️  경고: master/main 브랜치를 직접 푸시하려고 합니다"
    echo ""
    echo "하네스 규칙에 따라 다음을 권장합니다:"
    echo "  1. Feature 브랜치에서 작업"
    echo "  2. scripts/verify-task.sh로 검증"
    echo "  3. scripts/merge-and-cleanup.sh로 머지"
    echo ""
    read -p "계속하시겠습니까? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi
EOF

chmod +x "$PRE_PUSH_HOOK"

echo -e "${GREEN}✅ Pre-push 훅 설치 완료: $PRE_PUSH_HOOK${NC}"
echo ""

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✨ Git Hooks 설치 완료!${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${YELLOW}설치된 훅:${NC}"
echo "  • pre-commit: 코드 품질 검사"
echo "  • commit-msg: 커밋 메시지 형식 검증"
echo "  • pre-push: master 직접 푸시 경고"
echo ""
echo -e "${YELLOW}💡 이제 다음이 자동으로 실행됩니다:${NC}"
echo "  • 커밋 전: 린트, 타입 체크, 테스트"
echo "  • 커밋 시: 메시지 형식 검증"
echo "  • 푸시 전: 브랜치 확인"
echo ""
