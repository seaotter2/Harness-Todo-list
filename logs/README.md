# 로그 시스템

하네스 엔지니어링 시스템의 모든 작업 로그를 구조화하여 관리합니다.

## 📂 디렉토리 구조

```
logs/
├── README.md                    # 이 파일
├── verification/                # 검증 로그
│   └── verification-[timestamp].log
├── tasks/                       # 작업별 로그
│   └── [task-name]/
│       ├── dev.log             # 개발 서버 로그
│       ├── test.log            # 테스트 실행 로그
│       ├── build.log           # 빌드 로그
│       └── errors.log          # 에러 로그
├── screenshots/                 # E2E 테스트 스크린샷
│   ├── README.md               # 스크린샷 관리 가이드
│   └── [YYYY-MM-DD]/           # 날짜별 구분
│       └── [test-suite]/       # 테스트 스위트별
│           ├── passed/         # 성공한 테스트
│           └── failed/         # 실패한 테스트
├── git/                        # Git 작업 로그
│   ├── merge-[timestamp].log
│   └── commit-[timestamp].log
└── archive/                    # 아카이브된 오래된 로그
    └── [YYYY-MM]/
```

## 🔍 로그 유형

### 1. 검증 로그 (`verification/`)

**용도:** `scripts/verify-task.sh` 실행 결과

**파일명 형식:** `verification-YYYYMMDD-HHMMSS.log`

**내용:**
- EXEC_PLAN 확인
- 린트 결과
- 타입 체크 결과
- 테스트 결과
- 빌드 결과
- 문서 검증
- Git 상태

**보존 기간:** 30일

**예시:**
```
verification/
├── verification-20240506-143022.log
├── verification-20240506-151234.log
└── verification-20240506-163045.log
```

### 2. 작업 로그 (`tasks/`)

**용도:** 개별 작업의 상세 로그

**디렉토리 구조:** `tasks/[task-name]/`

**로그 파일:**
- `dev.log` - 개발 서버 로그 (npm run dev)
- `test.log` - 테스트 실행 로그 (npm test)
- `build.log` - 빌드 로그 (npm run build)
- `errors.log` - 발생한 에러 모음

**보존 기간:** 작업 완료 후 90일

**예시:**
```
tasks/
├── user-authentication/
│   ├── dev.log
│   ├── test.log
│   ├── build.log
│   └── errors.log
└── fix-login-bug/
    ├── dev.log
    ├── test.log
    └── errors.log
```

### 3. 스크린샷 로그 (`screenshots/`)

**용도:** E2E 테스트 스크린샷

**구조:** 날짜 > 테스트 스위트 > 결과

**보존 기간:**
- 성공: 7일
- 실패: 90일 (분석용)

**예시:**
```
screenshots/
├── 2024-05-06/
│   ├── auth-flow/
│   │   ├── passed/
│   │   │   ├── login-success.png
│   │   │   └── logout-success.png
│   │   └── failed/
│   │       └── password-reset-failure.png
│   └── checkout-flow/
│       └── passed/
│           ├── add-to-cart.png
│           └── payment-complete.png
└── 2024-05-05/
    └── ...
```

### 4. Git 로그 (`git/`)

**용도:** Git 작업 로그

**파일:**
- `merge-[timestamp].log` - 머지 작업
- `commit-[timestamp].log` - 커밋 작업
- `worktree-[timestamp].log` - Worktree 작업

**보존 기간:** 60일

### 5. 아카이브 (`archive/`)

**용도:** 오래된 로그 보관

**구조:** 월별 압축

**보존 기간:** 1년

**예시:**
```
archive/
├── 2024-04/
│   ├── verification.tar.gz
│   ├── tasks.tar.gz
│   └── screenshots.tar.gz
└── 2024-03/
    └── ...
```

## 🔧 로그 관리

### 자동 로그 생성

로그는 각 스크립트 실행 시 자동으로 생성됩니다:

```bash
# 검증 로그
./scripts/verify-task.sh
# → logs/verification/verification-[timestamp].log

# 작업 로그
./scripts/create-exec-plan.sh my-task feature
# → logs/tasks/my-task/ 생성

# E2E 스크린샷
npm run test:e2e
# → logs/screenshots/[date]/[suite]/
```

### 수동 로그 정리

```bash
# 오래된 로그 아카이브 (30일 이상)
./scripts/archive-logs.sh

# 오래된 로그 삭제 (90일 이상)
./scripts/cleanup-logs.sh --older-than 90

# 스크린샷 정리 (성공한 것 중 7일 이상)
./scripts/cleanup-screenshots.sh
```

### 로그 검색

```bash
# 특정 날짜의 검증 로그
ls logs/verification/verification-20240506-*.log

# 특정 작업의 에러 로그
cat logs/tasks/user-auth/errors.log

# 최근 실패한 E2E 테스트 스크린샷
find logs/screenshots -name "failed" -type d -mtime -7
```

## 📊 로그 분석

### 검증 성공률

```bash
# 오늘의 검증 성공률
./scripts/analyze-logs.sh --today --type verification
```

### 테스트 실패 패턴

```bash
# 최근 7일 테스트 실패 분석
./scripts/analyze-logs.sh --days 7 --type test-failures
```

### E2E 스크린샷 리포트

```bash
# E2E 테스트 시각적 리포트
./scripts/generate-screenshot-report.sh
```

## 🗑️ 자동 정리 정책

### 검증 로그
- **30일 이상**: archive/로 이동
- **90일 이상**: 삭제

### 작업 로그
- **작업 완료 후 90일**: archive/로 이동
- **180일 이상**: 삭제

### 스크린샷
- **성공 7일 이상**: 삭제
- **실패 90일 이상**: archive/로 이동
- **180일 이상**: 삭제

### Git 로그
- **60일 이상**: archive/로 이동
- **180일 이상**: 삭제

### 아카이브
- **1년 이상**: 삭제

## 🔐 보안 및 개인정보

로그에는 민감한 정보가 포함될 수 있습니다:

⚠️ **주의사항:**
- API 키, 비밀번호는 로그에 포함되지 않도록 주의
- 스크린샷에 개인정보가 포함되지 않도록 확인
- 로그를 Git에 커밋하지 않음 (.gitignore 설정)

**`.gitignore` 설정:**
```
logs/**/*.log
logs/screenshots/**/*.png
logs/screenshots/**/*.jpg
logs/archive/**
!logs/README.md
!logs/screenshots/README.md
```

## 📈 모니터링

### 로그 크기 모니터링

```bash
# 전체 로그 디렉토리 크기
du -sh logs/

# 각 하위 디렉토리 크기
du -sh logs/*/

# 큰 로그 파일 찾기 (10MB 이상)
find logs -type f -size +10M -exec ls -lh {} \;
```

### 디스크 공간 경고

로그 디렉토리가 1GB를 초과하면 자동 정리를 권장합니다:

```bash
./scripts/cleanup-logs.sh --auto
```

## 🛠️ 문제 해결

### 로그가 생성되지 않음

```bash
# 디렉토리 권한 확인
ls -la logs/

# 디렉토리 재생성
./scripts/setup-logs.sh
```

### 로그 파일이 너무 큼

```bash
# 큰 파일 압축
gzip logs/verification/verification-*.log

# 또는 오래된 로그 정리
./scripts/cleanup-logs.sh --older-than 30
```

### 스크린샷 누락

```bash
# Playwright 설정 확인
cat playwright.config.ts

# 스크린샷 디렉토리 권한 확인
ls -la logs/screenshots/
```

## 📚 관련 문서

- [scripts/README.md](../scripts/README.md) - 스크립트 가이드
- [docs/maintenance/entropy-cleanup.md](../docs/maintenance/entropy-cleanup.md) - 시스템 정리
- [screenshots/README.md](screenshots/README.md) - 스크린샷 상세 가이드

## 🔄 로그 로테이션

로그는 자동으로 로테이션됩니다:

1. **일일**: 검증 로그, Git 로그
2. **주간**: 작업 로그 분석
3. **월간**: 아카이브 생성
4. **연간**: 오래된 아카이브 삭제

로그 로테이션 설정:
```bash
./scripts/setup-log-rotation.sh
```

---

**마지막 업데이트:** 2024-05-06
**관리자:** Harness Engineering System
