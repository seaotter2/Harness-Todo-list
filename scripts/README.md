# Scripts 디렉토리

하네스 엔지니어링 시스템의 규칙을 강제화하는 실행 스크립트들입니다.

## 🚀 빠른 시작

### 초기 설치

```bash
# 시스템 설치 및 초기화
./scripts/install.sh
```

### 새 기능 시작

```bash
# 방법 1: 빠른 시작
./scripts/start-feature.sh user-authentication

# 방법 2: 수동
./scripts/create-exec-plan.sh user-authentication feature
```

### 버그 수정 시작

```bash
# 방법 1: 빠른 시작
./scripts/start-bugfix.sh fix-login-error

# 방법 2: 수동
./scripts/create-exec-plan.sh fix-login-error bugfix
```

## 📜 스크립트 목록

### 1. `install.sh` - 시스템 설치

**용도:** 하네스 시스템 초기 설치 및 설정

**실행:**
```bash
./scripts/install.sh
```

**수행 내용:**
- 디렉토리 구조 검증
- 스크립트 실행 권한 설정
- Git hooks 설치
- 로그 디렉토리 생성
- 환경 검증 (Node.js, npm, Git)

**언제 사용:**
- 처음 시스템을 설정할 때
- 환경을 재설정할 때

---

### 2. `create-exec-plan.sh` - 작업 환경 생성

**용도:** EXEC_PLAN + worktree + 포트 + 로그 디렉토리를 한번에 생성

**실행:**
```bash
./scripts/create-exec-plan.sh <task-name> <task-type>
```

**매개변수:**
- `task-name`: 작업 이름 (예: user-auth, fix-login-bug)
- `task-type`: 작업 유형
  - `feature`: 새로운 기능
  - `bugfix`: 버그 수정
  - `refactor`: 리팩토링
  - `docs`: 문서 작업

**예시:**
```bash
./scripts/create-exec-plan.sh user-authentication feature
./scripts/create-exec-plan.sh fix-session-bug bugfix
./scripts/create-exec-plan.sh cleanup-code refactor
```

**생성되는 것:**
- `docs/exec-plans/active/[task-name]-[date].md` - 실행 계획
- `feature/[task-name]` - Git 브랜치
- `../harness-[task-name]` - Worktree 디렉토리
- `logs/[task-name]/` - 로그 디렉토리
- `.env.local` - 환경 변수 (포트 등)

**다음 단계:**
1. EXEC_PLAN 작성 완료
2. Worktree로 이동: `cd ../harness-[task-name]`
3. AGENTS.md 읽기
4. 작업 시작

---

### 3. `verify-task.sh` - 전체 검증

**용도:** 커밋 전 필수 검증 실행

**실행:**
```bash
./scripts/verify-task.sh
```

**검증 항목:**
1. EXEC_PLAN 존재 확인
2. ESLint 검사
3. TypeScript 타입 체크
4. 단위 테스트 실행
5. 빌드 확인
6. 문서 검증
7. Git 상태 확인

**통과 조건:**
- 모든 검사 통과
- 점수 4/5 이상

**실패 시:**
- 문제 수정 후 재실행
- 통과할 때까지 커밋 금지

**로그:**
- `logs/verification-[timestamp].log`

---

### 4. `pre-commit-check.sh` - 커밋 전 빠른 검증

**용도:** Git pre-commit 훅에서 자동 실행

**실행:**
```bash
# 자동 실행 (Git hook)
# 또는 수동:
./scripts/pre-commit-check.sh
```

**검사 항목:**
- Staged 파일 린트
- 타입 체크
- 테스트 실행
- 금지된 패턴 (console.log, TODO without ticket)
- Master 브랜치 직접 커밋 방지

**차이점:**
- `verify-task.sh`보다 빠름
- Staged 파일만 검사
- 자동으로 실행됨

---

### 5. `merge-and-cleanup.sh` - 머지 및 정리

**용도:** 작업 완료 후 master에 머지하고 정리

**실행:**
```bash
./scripts/merge-and-cleanup.sh
```

**수행 내용:**
1. 검증 실행 여부 확인
2. 커밋되지 않은 변경사항 확인
3. Master 브랜치로 머지
4. EXEC_PLAN을 completed/로 이동
5. 브랜치 삭제 (선택)
6. Worktree 정리 (선택)

**전제 조건:**
- `verify-task.sh` 실행 완료 (1시간 이내)
- 모든 변경사항 커밋됨
- Feature 브랜치에서 실행

**결과:**
- Master에 머지 완료
- EXEC_PLAN 아카이브
- 작업 환경 정리

---

### 6. `start-feature.sh` - 새 기능 빠른 시작

**용도:** 새 기능 개발을 빠르게 시작

**실행:**
```bash
./scripts/start-feature.sh [feature-name]
```

**예시:**
```bash
./scripts/start-feature.sh user-authentication
```

**내부 동작:**
- `create-exec-plan.sh [name] feature` 실행
- 안내 메시지 표시

**편의 기능:**
- 기능명만 입력하면 됨
- 타입(feature)은 자동 설정

---

### 7. `start-bugfix.sh` - 버그 수정 빠른 시작

**용도:** 버그 수정을 빠르게 시작

**실행:**
```bash
./scripts/start-bugfix.sh [bug-name]
```

**예시:**
```bash
./scripts/start-bugfix.sh fix-login-error
```

**추가 기능:**
- 버그 수정용 EXEC_PLAN 섹션 추가
  - 버그 재현
  - 근본 원인 분석
  - 수정 계획
  - 회귀 테스트

**버그 수정 체크리스트:**
1. 재현 테스트 작성 (실패)
2. 근본 원인 파악
3. 수정 구현
4. 재현 테스트 통과
5. 회귀 테스트 통과
6. `failure-cases.md`에 기록

---

### 8. `check-rules.sh` - 규칙 준수 확인

**용도:** CLAUDE.md 규칙 준수 여부 확인

**실행:**
```bash
./scripts/check-rules.sh
```

**확인 항목:**
1. EXEC_PLAN 존재 확인
2. Worktree 사용 확인
3. 테스트 존재 확인
4. 검증 실행 확인
5. 필수 문서 확인

**규칙:**
- ❌ 계획 없이 코드 작성 금지
- ❌ worktree 없이 master 직접 수정 금지
- ❌ 테스트 없이 코드 커밋 금지
- ❌ verify-task.sh 실행 없이 머지 요청 금지
- ❌ 문서 없이 아키텍처 결정 금지

**결과:**
- 위반 사항 표시
- 수정 방법 안내

---

### 9. `setup-hooks.sh` - Git Hooks 설치

**용도:** Git pre-commit, commit-msg, pre-push 훅 설치

**실행:**
```bash
./scripts/setup-hooks.sh
```

**설치되는 훅:**
1. **pre-commit**: 코드 품질 검사
   - 린트, 타입 체크, 테스트
   - `pre-commit-check.sh` 실행

2. **commit-msg**: 커밋 메시지 형식 검증
   - Conventional Commits 형식 강제
   - `type(scope): description`

3. **pre-push**: Master 직접 푸시 경고
   - Master 브랜치 푸시 시 확인 요청

**자동 실행:**
- 커밋 시 자동으로 검증
- 형식 위반 시 커밋 차단

---

### 10. `cleanup-logs.sh` - 로그 정리

**용도:** 오래된 로그 자동 정리

**실행:**
```bash
./scripts/cleanup-logs.sh [옵션]
```

**옵션:**
- `--older-than N`: N일 이상 된 로그 삭제 (기본: 30일)
- `--auto`: 자동 모드 (확인 없이 실행)

**예시:**
```bash
# 90일 이상 된 로그 삭제
./scripts/cleanup-logs.sh --older-than 90

# 자동 모드로 실행
./scripts/cleanup-logs.sh --auto
```

**정리 대상:**
- 검증 로그 (logs/verification/)
- Git 로그 (logs/git/)
- 작업 로그 (logs/tasks/)

**결과:**
- 삭제된 파일 수 표시
- 현재 디스크 사용량 표시

---

### 11. `cleanup-screenshots.sh` - 스크린샷 정리

**용도:** E2E 테스트 스크린샷 정리

**실행:**
```bash
./scripts/cleanup-screenshots.sh
```

**정리 정책:**
- 성공한 테스트 (passed/): 7일 이상 → 삭제
- 실패한 테스트 (failed/): 90일 이상 → 아카이브로 이동
- 빈 디렉토리 자동 삭제

**결과:**
- 삭제/아카이브된 파일 수
- 현재 디스크 사용량

**권장 실행 주기:**
- 주 1회 또는 디스크 공간 부족 시

---

### 12. `archive-logs.sh` - 로그 아카이브

**용도:** 오래된 로그를 압축하여 보관

**실행:**
```bash
./scripts/archive-logs.sh
```

**수행 내용:**
1. 30일 이상 된 로그 수집
2. 로그 유형별로 tar.gz 압축
3. `logs/archive/[YYYY-MM]/` 디렉토리에 저장
4. 원본 파일 삭제

**생성되는 아카이브:**
- `verification-YYYY-MM.tar.gz`
- `git-YYYY-MM.tar.gz`
- `tasks-YYYY-MM.tar.gz`

**복원 방법:**
```bash
tar -xzf logs/archive/2024-05/verification-2024-05.tar.gz -C logs/
```

---

### 13. `analyze-logs.sh` - 로그 분석

**용도:** 로그 분석 및 통계 생성

**실행:**
```bash
./scripts/analyze-logs.sh [옵션]
```

**옵션:**
- `--today`: 오늘의 로그만 분석
- `--days N`: 최근 N일 로그 분석 (기본: 7일)
- `--type TYPE`: 분석 유형 (summary|verification|test-failures)

**분석 유형:**
1. **summary**: 전체 요약 (기본)
   - 로그 파일 수
   - 디스크 사용량

2. **verification**: 검증 성공률 분석
   - 성공/실패 횟수
   - 성공률
   - 최근 실패 로그

3. **test-failures**: 테스트 실패 패턴 분석
   - 빈번한 실패 패턴
   - E2E 테스트 실패 통계

**예시:**
```bash
# 오늘의 검증 성공률
./scripts/analyze-logs.sh --today --type verification

# 최근 7일 테스트 실패 분석
./scripts/analyze-logs.sh --days 7 --type test-failures
```

---

### 14. `analyze-screenshots.sh` - 스크린샷 분석

**용도:** E2E 테스트 스크린샷 분석 및 통계

**실행:**
```bash
./scripts/analyze-screenshots.sh [옵션]
```

**옵션:**
- `--today`: 오늘의 스크린샷만 분석
- `--days N`: 최근 N일 스크린샷 분석 (기본: 7일)
- `--failure-rate`: 실패율 분석
- `--top-failures`: 가장 많이 실패하는 테스트

**분석 내용:**
1. **기본 통계**
   - 전체/성공/실패 스크린샷 수
   - 테스트 스위트별 통계
   - 디스크 사용량

2. **실패율 분석**
   - 전체 실패율
   - 날짜별 실패율

3. **Top 실패 테스트**
   - 가장 많이 실패하는 테스트 스위트
   - 개별 테스트 실패 횟수
   - 최근 실패 스크린샷 목록

**예시:**
```bash
# 오늘 생성된 스크린샷 개수
./scripts/analyze-screenshots.sh --today

# 최근 7일 실패율 분석
./scripts/analyze-screenshots.sh --failure-rate --days 7

# 가장 많이 실패하는 테스트
./scripts/analyze-screenshots.sh --top-failures
```

---

## 🔄 작업 흐름

### 완전한 작업 흐름

```bash
# 1. 새 기능 시작
./scripts/start-feature.sh my-feature

# 2. EXEC_PLAN 작성
vim docs/exec-plans/active/my-feature-2024-01-15.md

# 3. Worktree로 이동
cd ../harness-my-feature

# 4. 문서 읽기
cat AGENTS.md
cat ARCHITECTURE.md

# 5. 개발 + 테스트 작성
# ... 코딩 ...

# 6. 검증 (여러 번 실행 가능)
cd /Users/scarlette/instructor/harness-todo
./scripts/verify-task.sh

# 7. 커밋 (pre-commit 훅 자동 실행)
cd ../harness-my-feature
git add .
git commit -m "feat(auth): Add user authentication"

# 8. 머지 및 정리
cd /Users/scarlette/instructor/harness-todo
./scripts/merge-and-cleanup.sh
```

## 📋 규칙 강제화

이 스크립트들은 다음 규칙을 강제합니다:

### ✅ 필수 규칙

1. **EXEC_PLAN 필수**
   - 모든 작업은 EXEC_PLAN부터 시작
   - `create-exec-plan.sh`로 강제

2. **Worktree 사용**
   - Master 브랜치 직접 수정 금지
   - `check-rules.sh`, `pre-commit-check.sh`로 감지

3. **테스트 필수**
   - 모든 코드에 테스트 작성
   - `pre-commit-check.sh`, `verify-task.sh`로 검증

4. **검증 필수**
   - 커밋 전 전체 검증 실행
   - `verify-task.sh` 로그 확인

5. **문서화 필수**
   - AGENTS.md, ARCHITECTURE.md 필수
   - `check-rules.sh`로 확인

### 🚫 금지 사항

- ❌ 계획 없이 코드 작성
- ❌ Master 직접 수정
- ❌ 테스트 없이 커밋
- ❌ 검증 없이 머지
- ❌ 문서 없이 아키텍처 결정

## 🛠 문제 해결

### 스크립트 실행 권한 오류

```bash
chmod +x scripts/*.sh
```

### Git hooks가 작동하지 않음

```bash
./scripts/setup-hooks.sh
```

### 검증 실패

```bash
# 로그 확인
cat logs/verification-*.log

# 개별 검증
npm run lint
npm run type-check
npm test
npm run build
```

### Worktree 충돌

```bash
# 기존 worktree 제거
git worktree remove ../harness-[task-name] --force

# 또는 디렉토리 삭제
rm -rf ../harness-[task-name]
```

## 📚 추가 정보

- **CLAUDE.md**: AI 에이전트 필수 규칙
- **AGENTS.md**: 에이전트 운영 매뉴얼
- **SYSTEM_OVERVIEW.md**: 시스템 개요
- **ARCHITECTURE.md**: 상세 아키텍처

---

**질문이나 문제가 있으면:**
- `docs/feedback/improvement-log.md`에 기록
- `docs/feedback/failure-cases.md` 확인
