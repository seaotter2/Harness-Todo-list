# 하네스 엔지니어링 시스템

> AI 에이전트가 높은 자율성으로 소프트웨어 개발 작업을 수행하고, 구조화된 피드백 루프와 축적된 지식을 통해 지속적으로 개선하는 완전한 운영 환경

## 개요

이것은 OpenAI의 "Harness Engineering" 철학에 기반한 AI 에이전트 작업 시스템입니다. 단순한 프롬프트 모음이 아니라, AI가 다음을 수행할 수 있는 완전한 운영 인프라입니다:

✅ 최소한의 사람 개입으로 복잡한 작업 수행
✅ 품질 기준에 따라 자체 검토
✅ 학습 내용을 축적하고 실수에서 배우기
✅ 시간이 지남에 따라 출력물 품질 향상
✅ 문서, 프로세스, 지식을 체계적으로 관리

## 빠른 시작

### AI 에이전트용

1. **[AGENTS.md](AGENTS.md)** 읽기 - 여기서 시작하세요
2. **[docs/principles/core-beliefs.md](docs/principles/core-beliefs.md)** - 기본 철학 이해
3. **[docs/principles/operating-principles.md](docs/principles/operating-principles.md)** - 일상 규칙 배우기
4. **[docs/workflows/index.md](docs/workflows/index.md)** - 사용 가능한 워크플로우 탐색
5. 첫 번째 작업 시작!

### 사람용

1. **[SYSTEM_OVERVIEW.md](SYSTEM_OVERVIEW.md)** 읽기 - 시스템 이해
2. **[ARCHITECTURE.md](ARCHITECTURE.md)** - 상세한 설계 검토
3. **`docs/quality/`** 탐색 - 품질 기준 검토
4. **`templates/`** 커스터마이즈 - 필요에 맞게 조정
5. 첫 번째 작업 브리핑하고 시스템 관찰

## 핵심 철학

### 1. 사람은 지시하고, AI는 실행한다

**사람:**
- 목표와 우선순위 설정
- 품질 기준 정의
- 전략적 결정
- 피드백 제공
- 시스템 개선 방향 결정

**AI 에이전트:**
- 맥락 수집
- 실행 계획 작성
- 솔루션 구현
- 자체 검토
- 결과 문서화
- 지속적 개선

### 2. AI가 읽을 수 없으면 존재하지 않는 것

모든 중요한 지식은 문서화됩니다:
- ✅ 원칙과 기준
- ✅ 워크플로우와 프로세스
- ✅ 도메인 지식
- ✅ 과거 작업과 학습
- ❌ 채팅 기록에 의존 안 함
- ❌ 사람의 기억에 의존 안 함

### 3. 품질은 검증 가능해야 하며, 가정되어서는 안 됨

- 🔧 자동화된 도구 (린터, 테스트, 타입 체커)
- 📋 구조화된 체크리스트
- 📊 점수 평가표 (1-5 척도)
- ✅ 명확한 수락 기준
- 📈 품질 지표 추적

### 4. 피드백 루프가 개선을 촉진함

모든 작업은 시스템을 개선합니다:
```
작업 → 실행 → 검토 → 테스트 → 문서화 → 학습 → 다음 작업 개선
```

### 5. 엔트로피는 관리되어야 함

정기적인 유지보수로 시스템 건강 유지:
- 📅 주간: 계획 정리, 피드백 통합
- 📅 격주: 문서 가드닝
- 📅 월간: 품질 분석, 부채 검토
- 📅 분기별: 아키텍처 및 원칙 검토

## 시스템 구조

```
하네스-엔지니어링-시스템/
├── AGENTS.md                    # AI 에이전트 진입점
├── SYSTEM_OVERVIEW.md           # 시스템 개요
├── ARCHITECTURE.md              # 상세한 아키텍처
├── README.md                    # 이 파일
│
├── docs/
│   ├── principles/              # 핵심 운영 철학
│   │   ├── core-beliefs.md
│   │   ├── operating-principles.md
│   │   └── decision-rules.md
│   │
│   ├── workflows/               # 역할별 프로세스 가이드
│   │   ├── index.md
│   │   ├── builder-workflow.md
│   │   ├── researcher-workflow.md
│   │   ├── reviewer-workflow.md
│   │   ├── documenter-workflow.md
│   │   ├── maintainer-workflow.md
│   │   └── planner-workflow.md
│   │
│   ├── quality/                 # 품질 보증 시스템
│   │   ├── quality-standards.md
│   │   ├── review-checklists.md
│   │   ├── scoring-rubrics.md
│   │   └── quality-log.md
│   │
│   ├── exec-plans/              # 실행 계획
│   │   ├── plan-template.md
│   │   ├── active/              # 진행 중인 계획
│   │   ├── completed/           # 완료된 계획
│   │   └── archived/            # 오래된 계획
│   │
│   ├── references/              # 도메인 지식
│   │   ├── glossary.md
│   │   ├── examples.md
│   │   ├── domain-knowledge.md
│   │   ├── patterns.md
│   │   └── anti-patterns.md
│   │
│   ├── feedback/                # 학습과 개선
│   │   ├── user-feedback.md
│   │   ├── failure-cases.md
│   │   └── improvement-log.md
│   │
│   └── maintenance/             # 시스템 유지보수
│       ├── entropy-cleanup.md
│       ├── debt-tracker.md
│       └── doc-gardening.md
│
├── templates/                   # 재사용 가능한 템플릿
│   ├── task-brief-template.md
│   ├── review-template.md
│   ├── report-template.md
│   └── retrospective-template.md
│
├── evaluations/                 # 테스트 및 검증
│   ├── eval-plan.md
│   ├── test-cases.md
│   ├── acceptance-criteria.md
│   └── regression-checklist.md
│
└── automation/                  # 자동화 및 루틴
    ├── recurring-routines.md
    ├── agent-prompts.md
    └── escalation-rules.md
```

## 작동 방식

### 일반적인 작업 흐름

```
1. 브리핑 📝
   ↓
   사람이 templates/task-brief-template.md로 작업 브리핑

2. 계획 📋
   ↓
   AI가 맥락을 읽고 docs/exec-plans/active/에 실행 계획 작성

3. 실행 🔨
   ↓
   AI가 워크플로우를 따라 산출물 생성

4. 검토 ✅
   ↓
   AI가 체크리스트와 평가표로 자체 검토

5. 테스트 🧪
   ↓
   자동화된 테스트 + 수동 검증

6. 문서화 📚
   ↓
   관련 문서 업데이트, 학습 기록

7. 인도 🚀
   ↓
   사람에게 결과 제시, 피드백 수집

8. 개선 📈
   ↓
   학습을 시스템에 통합
```

## 에이전트 역할

이 시스템은 특수화된 에이전트 역할을 정의합니다:

| 역할 | 담당 | 워크플로우 |
|------|------|-----------|
| **빌더** | 코드, 설정, 기술 산출물 작성 | [builder-workflow.md](docs/workflows/builder-workflow.md) |
| **연구자** | 정보 수집, 분석, 권장사항 | [researcher-workflow.md](docs/workflows/researcher-workflow.md) |
| **검토자** | 품질 검사, 문제 발견 | [reviewer-workflow.md](docs/workflows/reviewer-workflow.md) |
| **문서 작성자** | 문서 작성 및 유지 | [documenter-workflow.md](docs/workflows/documenter-workflow.md) |
| **관리자** | 리팩토링, 부채 감소, 정리 | [maintainer-workflow.md](docs/workflows/maintainer-workflow.md) |
| **계획자** | 솔루션 설계, 계획 작성 | [planner-workflow.md](docs/workflows/planner-workflow.md) |

## 품질 시스템

3계층 품질 보증:

### 계층 1: 자동화 🤖
- 린터 (ESLint, Ruff, etc.)
- 타입 체커 (TypeScript, mypy)
- 포매터 (Prettier, Black)
- 단위 및 통합 테스트
- 보안 스캐너

### 계층 2: 구조화된 검토 📋
- [검토 체크리스트](docs/quality/review-checklists.md)
- [점수 평가표](docs/quality/scoring-rubrics.md) (1-5 척도)
- [품질 기준](docs/quality/quality-standards.md)

### 계층 3: 사람 감독 👤
- 전략적 결정 승인
- 아키텍처 검토
- 최종 품질 승인

**규칙: 4/5 점수 이상만 "완료"입니다.**

## 사용 예시

### 예시 1: 새 기능 추가

```bash
# 1. 사람이 작업 브리핑
"사용자 인증 기능을 추가해 주세요.
이메일/비밀번호 로그인, JWT 토큰, 비밀번호 재설정 포함."

# 2. AI가 계획 작성
→ docs/exec-plans/active/add-user-auth-2024-01-15.md

# 3. AI가 구현
→ 코드 작성
→ 테스트 작성
→ 문서 작성

# 4. AI가 자체 검토
→ 체크리스트 실행
→ 점수 매기기 (4.2/5)
→ 문제 수정

# 5. 인도
→ 사람 검토
→ 피드백 통합
→ 계획을 completed/로 이동
```

### 예시 2: 버그 수정

```bash
# 1. 버그 보고
"로그인 후 사용자 세션이 무작위로 만료됩니다."

# 2. 연구자 에이전트가 조사
→ 로그 검토
→ 코드 분석
→ 근본 원인 파악

# 3. 빌더 에이전트가 수정
→ 버그 수정
→ 회귀 테스트 추가

# 4. 검토자 에이전트가 검증
→ 수정 확인
→ 회귀 없음

# 5. 문서화
→ failure-cases.md 업데이트
→ 방지 조치 추가
```

## 성공 지표

이 시스템은 다음과 같을 때 성공합니다:

| 지표 | 목표 | 추적 위치 |
|------|------|----------|
| AI 자율성 | 80%+ 작업이 사람 개입 없이 완료 | 작업 로그 |
| 품질 점수 | 평균 4+/5 | quality-log.md |
| 작업 속도 | 3개월 동안 20%+ 감소 | 실행 계획 |
| 반복 문제 | 50%+ 감소 | failure-cases.md |
| 품질 추세 | 월별 상승 | quality-log.md |

## 커스터마이징

이 시스템을 귀하의 필요에 맞게 조정하세요:

### 1. 품질 기준 설정
- `docs/quality/quality-standards.md` 편집
- 프로젝트별 요구사항 추가
- 점수 임계값 조정

### 2. 워크플로우 추가
- 역할별 워크플로우 복사
- 팀 프로세스에 맞게 조정
- `docs/workflows/index.md`에 추가

### 3. 도메인 지식 추가
- `docs/references/domain-knowledge.md` 채우기
- 예시와 패턴 추가
- 용어집 구축

### 4. 템플릿 커스터마이즈
- `templates/`의 템플릿 조정
- 팀 규칙에 맞게 수정
- 새 템플릿 추가

## 유지보수

시스템 건강을 유지하기 위해:

### 주간
- [ ] 활성 계획 검토
- [ ] 피드백 통합
- [ ] 부채 항목 추가

### 격주
- [ ] 문서 가드닝
- [ ] 참고 자료 정리

### 월간
- [ ] 품질 지표 분석
- [ ] 부채 우선순위 지정
- [ ] 워크플로우 효율성 검토

### 분기별
- [ ] 아키텍처 검토
- [ ] 원칙 진화
- [ ] 종합 품질 감사

자세한 내용은 [docs/maintenance/entropy-cleanup.md](docs/maintenance/entropy-cleanup.md)를 참조하세요.

## 문제 해결

### AI가 품질 검사를 계속 실패함
→ 기준이 너무 높은지 확인
→ quality-standards.md 검토
→ 명확한 예시 제공

### 작업이 너무 오래 걸림
→ 더 작은 작업으로 분해
→ 워크플로우 간소화
→ 범위 줄이기

### 같은 실수 반복
→ failure-cases.md 확인
→ 워크플로우에 체크 추가
→ 체크리스트 업데이트

### 문서가 오래됨
→ entropy-cleanup.md 따르기
→ 정기 검토 예약
→ 관리자 에이전트 할당

## 기여하기

시스템을 개선하려면:

1. `docs/feedback/improvement-log.md`에 제안 기록
2. 변경 구현
3. 영향받은 문서 업데이트
4. 영향 측정
5. 학습 공유

## 라이선스 및 크레딧

이 시스템은 다음에 영감을 받았습니다:
- OpenAI의 "Harness Engineering: Using Codex in an agent-first world"
- Claude Code 모범 사례
- 소프트웨어 엔지니어링 원칙

## 지원

- 📖 문서: 이 저장소의 `docs/`
- 💡 아이디어: `docs/feedback/improvement-log.md`
- 🐛 문제: `docs/feedback/failure-cases.md`
- ❓ 질문: `docs/references/glossary.md`

---

**시작 준비되셨나요?**

1. **AI 에이전트:** [AGENTS.md](AGENTS.md)로 시작
2. **사람:** [SYSTEM_OVERVIEW.md](SYSTEM_OVERVIEW.md)로 시작

**행복한 하네싱을!** 🚀
