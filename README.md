# 할일 관리 앱 (Todo App)

macOS 디자인 스타일의 아름답고 간단한 할일 관리 웹 애플리케이션

> 하네스 엔지니어링 시스템 데모 프로젝트

## ✨ 기능

- ✅ 할일 추가, 완료, 삭제
- 💾 LocalStorage를 통한 데이터 영속성
- 🎨 macOS Big Sur/Monterey 디자인 시스템
- 📱 반응형 디자인
- ⚡ 빠른 성능 (Vite)
- 🔍 필터 기능 (전체/진행중/완료)
- 🧹 완료된 항목 일괄 삭제

## 🛠️ 기술 스택

- **프레임워크:** React 18 + TypeScript
- **빌드 툴:** Vite 5
- **스타일링:** Tailwind CSS 3
- **상태 관리:** React Hooks
- **테스트:** Vitest + React Testing Library
- **린트:** ESLint + TypeScript

## 📦 설치 및 실행

### 요구사항

- Node.js 18+
- npm 9+

### 개발 서버 실행

\`\`\`bash
# 의존성 설치
npm install

# 개발 서버 시작 (포트 8000)
npm run dev

# 브라우저에서 http://localhost:8000 접속
\`\`\`

### 프로덕션 빌드

\`\`\`bash
# 빌드
npm run build

# 빌드 결과 미리보기
npm run preview
\`\`\`

### 테스트

\`\`\`bash
# 테스트 실행
npm test

# 테스트 UI
npm run test:ui

# 커버리지 리포트
npm run test:coverage
\`\`\`

### 코드 품질 검사

\`\`\`bash
# ESLint
npm run lint

# TypeScript 타입 체크
npm run type-check
\`\`\`

## 📁 프로젝트 구조

\`\`\`
src/
├── components/          # React 컴포넌트
│   ├── TodoApp.tsx     # 메인 앱 컴포넌트
│   ├── TodoList.tsx    # 할일 목록
│   ├── TodoItem.tsx    # 개별 할일 아이템
│   └── TodoInput.tsx   # 할일 입력 폼
├── hooks/              # 커스텀 훅
│   └── useTodos.ts     # 할일 관리 로직
├── types/              # TypeScript 타입
│   └── todo.ts
├── utils/              # 유틸리티 함수
│   └── storage.ts      # LocalStorage 헬퍼
├── styles/             # 글로벌 스타일
│   └── index.css
├── test/               # 테스트 설정
│   └── setup.ts
├── App.tsx
└── main.tsx
\`\`\`

## 🎨 디자인 시스템

### macOS 디자인 특징

- **컬러:** 밝은 배경, 블루 액센트 (#007AFF)
- **타이포그래피:** SF Pro Display/Text 폰트 스타일
- **모서리:** 둥근 모서리 (10px, 14px)
- **그림자:** 부드러운 그림자 효과
- **애니메이션:** 부드러운 전환 효과

## 📝 하네스 시스템 규칙 준수

이 프로젝트는 하네스 엔지니어링 시스템을 따라 개발되었습니다:

1. ✅ **EXEC_PLAN 작성** - \`docs/exec-plans/active/todo-app-2026-05-06.md\`
2. ✅ **Worktree 사용** - \`../harness-todo-app\`
3. ✅ **포트 할당** - 8000
4. ✅ **로그 디렉토리** - \`logs/todo-app/\`
5. ✅ **품질 검증**
   - TypeScript strict 모드 ✓
   - ESLint zero warnings ✓
   - 빌드 성공 ✓

## 🚀 배포

\`\`\`bash
# 빌드
npm run build

# dist/ 디렉토리를 정적 호스팅 서비스에 배포
# - Vercel
# - Netlify
# - GitHub Pages
\`\`\`

## 📄 라이선스

MIT

## 👤 개발자

Harness Engineering System - AI 에이전트 협업 프로젝트

---

**하네스 시스템 문서:**
- [AGENTS.md](../AGENTS.md) - AI 에이전트 가이드
- [EXEC_PLAN](../docs/exec-plans/active/todo-app-2026-05-06.md) - 실행 계획
- [ARCHITECTURE.md](../ARCHITECTURE.md) - 시스템 아키텍처
