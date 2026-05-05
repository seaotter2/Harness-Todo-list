# CLAUDE.md - AI 에이전트 필수 규칙

> 이 파일은 모든 작업 전에 자동으로 읽힌다.
> 여기에 적힌 규칙은 선택이 아니라 **필수**이다.

## 절대 규칙 : 코드 작업 전 반드시 수행할 것

**기능 개발, 버그 수정, 리팩터링 등 src/ 코드를 변경하는 모든 작업에 적용된다.**

### 1단계 : EXEC_PLAN 생성
```bash
scripts/create-exec-plan.sh <task-name> <type>
```
- 이 스크립트가 EXEC_PLAN + worktree + 포트 + 로그 디렉토리를 한번에 생성한다.
- 생성된 EXEC_PLAN의 목표, 접근법, 단계별 계획, 완료 기준을 채운다.
- **계획 없이 코드를 작성하지 않는다.**

### 2단계 : Worktree에서 구현
- 생성된 worktree 디렉토리로 이동하여 작업한다.
- AGENTS.md -> ARCHITECTURE.md -> 관련 문서 순서로 읽는다.
- **master 브랜치에서 src/ 코드를 직접 수정하지 않는다.**

### 3단계 : 테스트 작성 (필수 - 건너뛸 수 없음)
- 구현한 기능에 대한 **단위 테스트를 반드시 작성**한다.
- 테스트 파일 : 
- 테스트 기준 : 
    - 새 기능 : 정상 동작 + 엣지 케이스 + props 검증
    - 버그 수정 : 재현 테스트(실패->수정->통과)
    - 리팩터링 : 기존 동작 보존 확인
- npm test 가 통과하지 않으면 pre-commit 훅이 커밋을 차단한다.

### 4단계 : 검증 실행 (필수 - 건너뛸 수 없음)
```bash
scripts/verify-task.sh
```
- 커밋 전 이 스크립트를 실행하여 전체 검증:
    - EXEC_PLAN 존재 확인
    - 린트 (eslint)
    - 타입 체크 (tsc)
    - 단위 테스트
    - 빌드
    - 문서 검증
    - Git 상태 확인
- **검증을 통과하지 않으면 커밋하지 않는다.**

### 5단계 : 커밋 -> 머지 -> 완료 처리
```bash
# 커밋 (pre-commit 훅 자동 실행)
git add .
git commit -m "feat(scope): 설명"

# 머지 및 정리
scripts/merge-and-cleanup.sh
```
- 커밋 메세지는 Conventional Commits 형식: `feat(scope): 설명`
- master 머지 후 `scripts/merge-and-cleanup.sh` 실행

---

## 빠른 시작 명령어

### 새 기능
```bash
scripts/start-feature.sh <feature-name>
# 예: scripts/start-feature.sh user-authentication
```

### 버그 수정
```bash
scripts/start-bugfix.sh <bug-name>
# 예: scripts/start-bugfix.sh fix-login-error
```

### 전체 검증
```bash
scripts/verify-task.sh
```

### 규칙 확인
```bash
scripts/check-rules.sh
```

### Git Hooks 설치
```bash
scripts/setup-hooks.sh
```


---

## 금지 사항

다음 행위는 스크립트에 의해 감지되고 차단됩니다:

- ❌ **계획 없이 코드 작성**
  - 감지: `scripts/check-rules.sh`
  - 해결: `scripts/create-exec-plan.sh` 실행

- ❌ **worktree 없이 master 직접 수정**
  - 감지: `scripts/pre-commit-check.sh`, `scripts/check-rules.sh`
  - 해결: worktree 사용 강제

- ❌ **테스트 없이 코드 커밋**
  - 감지: `scripts/pre-commit-check.sh` (Git hook)
  - 차단: 테스트 실패 시 커밋 차단

- ❌ **verify-task.sh 실행 없이 머지 요청**
  - 감지: `scripts/merge-and-cleanup.sh`
  - 요구: 1시간 이내 검증 로그 필수

- ❌ **문서 없이 아키텍처 결정**
  - 감지: `scripts/check-rules.sh`
  - 확인: AGENTS.md, ARCHITECTURE.md 존재 검증

---

## 스크립트 상세 설명

모든 스크립트의 상세한 사용법은 [scripts/README.md](scripts/README.md)를 참조하세요.
