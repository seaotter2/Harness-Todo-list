# E2E 테스트 스크린샷

Playwright E2E 테스트 실행 중 캡처된 스크린샷을 관리합니다.

## 📂 디렉토리 구조

```
screenshots/
├── README.md                    # 이 파일
├── [YYYY-MM-DD]/               # 날짜별 구분
│   └── [test-suite]/           # 테스트 스위트명
│       ├── passed/             # 통과한 테스트
│       │   ├── [test-name]-[timestamp].png
│       │   └── [test-name]-[timestamp]-full.png
│       └── failed/             # 실패한 테스트
│           ├── [test-name]-[timestamp].png
│           ├── [test-name]-[timestamp]-full.png
│           └── [test-name]-[timestamp]-diff.png
└── latest/                     # 최근 실행 결과 (심볼릭 링크)
```

## 📸 스크린샷 유형

### 1. 일반 스크린샷 (`[test-name].png`)
- **크기:** 뷰포트 크기
- **용도:** 특정 시점의 화면 상태
- **예시:** `login-page.png`, `dashboard-loaded.png`

### 2. 전체 페이지 스크린샷 (`[test-name]-full.png`)
- **크기:** 전체 페이지 (스크롤 포함)
- **용도:** 전체 페이지 레이아웃 확인
- **예시:** `checkout-page-full.png`

### 3. 비교 스크린샷 (`[test-name]-diff.png`)
- **생성:** 시각적 회귀 테스트 실패 시
- **용도:** 기대값과 실제값의 차이 시각화
- **색상:** 빨간색으로 차이 강조

## 🎯 테스트 스위트별 구조

### Auth Flow (인증 흐름)
```
2024-05-06/
└── auth-flow/
    ├── passed/
    │   ├── login-page-load.png
    │   ├── login-form-fill.png
    │   ├── login-success.png
    │   └── logout-success.png
    └── failed/
        └── password-reset-error.png
            └── password-reset-error-diff.png
```

### Checkout Flow (결제 흐름)
```
2024-05-06/
└── checkout-flow/
    ├── passed/
    │   ├── add-to-cart.png
    │   ├── cart-view.png
    │   ├── shipping-info.png
    │   └── payment-complete.png
    └── failed/
```

### Admin Panel (관리자 패널)
```
2024-05-06/
└── admin-panel/
    ├── passed/
    │   ├── user-management.png
    │   ├── product-list.png
    │   └── analytics-dashboard.png
    └── failed/
```

## 📝 파일명 규칙

### 형식
```
[test-name]-[timestamp].[suffix].png
```

### 구성 요소
- **test-name**: 테스트 케이스 이름 (kebab-case)
- **timestamp**: HHMMSS 형식
- **suffix**:
  - (없음): 일반 스크린샷
  - `full`: 전체 페이지
  - `diff`: 차이 비교
  - `before`: 액션 전
  - `after`: 액션 후

### 예시
```
login-page-143022.png              # 일반
checkout-form-143022-full.png      # 전체 페이지
payment-button-143022-diff.png     # 차이 비교
modal-143022-before.png            # 액션 전
modal-143022-after.png             # 액션 후
```

## 🔧 Playwright 설정

### playwright.config.ts

```typescript
import { defineConfig } from '@playwright/test';

export default defineConfig({
  use: {
    // 스크린샷 설정
    screenshot: {
      mode: 'only-on-failure',  // 실패 시에만
      fullPage: true,            // 전체 페이지
    },

    // 비디오 설정
    video: 'retain-on-failure',  // 실패 시 비디오 보관

    // 트레이스 설정
    trace: 'retain-on-failure',  // 실패 시 트레이스 보관
  },

  // 출력 디렉토리
  outputDir: './logs/screenshots/latest',

  // 리포터 설정
  reporter: [
    ['html', {
      outputFolder: './logs/screenshots/latest/report',
      open: 'never'
    }],
    ['json', {
      outputFile: './logs/screenshots/latest/results.json'
    }],
  ],
});
```

### 테스트 코드에서 스크린샷 캡처

```typescript
import { test, expect } from '@playwright/test';

test('login flow', async ({ page }) => {
  // 페이지 이동
  await page.goto('/login');

  // 1. 로그인 페이지 스크린샷
  await page.screenshot({
    path: `logs/screenshots/${date}/auth-flow/passed/login-page-${time}.png`
  });

  // 폼 입력
  await page.fill('#email', 'user@example.com');
  await page.fill('#password', 'password123');

  // 2. 폼 작성 후 스크린샷
  await page.screenshot({
    path: `logs/screenshots/${date}/auth-flow/passed/login-form-filled-${time}.png`
  });

  // 로그인 버튼 클릭
  await page.click('button[type="submit"]');

  // 3. 로그인 성공 스크린샷
  await expect(page).toHaveURL('/dashboard');
  await page.screenshot({
    path: `logs/screenshots/${date}/auth-flow/passed/login-success-${time}.png`,
    fullPage: true  // 전체 페이지
  });
});
```

## 🎨 시각적 회귀 테스트

### 기본 스크린샷 설정

```typescript
// 첫 실행: 기준 스크린샷 생성
await expect(page).toHaveScreenshot('login-page.png');

// 이후 실행: 기준과 비교
// 차이가 있으면 diff 스크린샷 생성
```

### 설정

```typescript
export default defineConfig({
  expect: {
    toHaveScreenshot: {
      // 픽셀 차이 허용 임계값 (0-1)
      maxDiffPixels: 100,

      // 차이 비율 허용 임계값
      threshold: 0.2,

      // 애니메이션 무시
      animations: 'disabled',

      // 글꼴 렌더링 차이 무시
      stylePath: './test-utils/normalize.css',
    },
  },
});
```

### 기준 스크린샷 위치

```
tests/
└── __screenshots__/
    ├── login-page-chromium.png
    ├── login-page-firefox.png
    └── login-page-webkit.png
```

## 📊 스크린샷 리포트

### HTML 리포트 생성

```bash
# E2E 테스트 실행 후 자동 생성
npm run test:e2e

# 리포트 보기
open logs/screenshots/latest/report/index.html
```

### 리포트 내용
- ✅ 통과한 테스트 목록
- ❌ 실패한 테스트 목록
- 📸 각 단계별 스크린샷
- 📹 실패한 테스트 비디오
- 📜 트레이스 뷰어

## 🗑️ 정리 정책

### 자동 정리

```bash
# 스크린샷 정리 스크립트 실행
./scripts/cleanup-screenshots.sh
```

### 정리 규칙

**성공한 테스트 (`passed/`)**
- 7일 이상: 삭제
- 이유: 성공한 테스트는 참고용으로만 유지

**실패한 테스트 (`failed/`)**
- 90일 이상: archive/로 이동
- 180일 이상: 삭제
- 이유: 버그 분석을 위해 더 오래 보관

**latest/ 디렉토리**
- 매 테스트 실행 시 덮어쓰기
- 가장 최근 실행 결과만 유지

### 수동 정리

```bash
# 7일 이상 된 성공 스크린샷 삭제
find logs/screenshots -path "*/passed/*" -mtime +7 -delete

# 특정 날짜 디렉토리 삭제
rm -rf logs/screenshots/2024-04-01

# 특정 테스트 스위트만 삭제
rm -rf logs/screenshots/*/old-feature-test
```

## 📈 분석 및 모니터링

### 스크린샷 통계

```bash
# 오늘 생성된 스크린샷 개수
./scripts/analyze-screenshots.sh --today

# 실패율 분석
./scripts/analyze-screenshots.sh --failure-rate --days 7

# 가장 많이 실패하는 테스트
./scripts/analyze-screenshots.sh --top-failures
```

### 디스크 사용량

```bash
# 전체 스크린샷 크기
du -sh logs/screenshots/

# 날짜별 크기
du -sh logs/screenshots/*/

# 큰 파일 찾기 (5MB 이상)
find logs/screenshots -type f -size +5M -exec ls -lh {} \;
```

## 🔍 스크린샷 검색

### 날짜로 검색

```bash
# 특정 날짜
ls logs/screenshots/2024-05-06/

# 최근 7일
find logs/screenshots -type d -mtime -7
```

### 테스트 스위트로 검색

```bash
# 모든 auth-flow 스크린샷
find logs/screenshots -name "auth-flow" -type d

# 특정 스위트의 실패
find logs/screenshots -path "*/auth-flow/failed/*"
```

### 실패한 테스트만 검색

```bash
# 모든 실패 스크린샷
find logs/screenshots -path "*/failed/*" -name "*.png"

# 최근 실패 (7일 이내)
find logs/screenshots -path "*/failed/*" -mtime -7 -name "*.png"
```

## 🛠️ 문제 해결

### 스크린샷이 생성되지 않음

```typescript
// Playwright 설정 확인
use: {
  screenshot: 'on',  // 또는 'only-on-failure'
}

// 디렉토리 권한 확인
await page.screenshot({
  path: './logs/screenshots/test.png'
});
```

### 스크린샷이 너무 큼

```typescript
// 품질 조정
await page.screenshot({
  path: 'screenshot.png',
  quality: 80,  // JPEG 품질 (1-100)
  type: 'jpeg'  // PNG 대신 JPEG
});
```

### 시각적 회귀 테스트 실패

```bash
# 기준 스크린샷 업데이트
npx playwright test --update-snapshots

# 또는 특정 테스트만
npx playwright test login.spec.ts --update-snapshots
```

## 📚 관련 문서

- [Playwright Screenshot 문서](https://playwright.dev/docs/screenshots)
- [Playwright 시각적 비교](https://playwright.dev/docs/test-snapshots)
- [../README.md](../README.md) - 로그 시스템 전체 가이드

## 💡 베스트 프랙티스

### 1. 의미 있는 파일명 사용
```typescript
// ❌ 나쁜 예
await page.screenshot({ path: 'screenshot1.png' });

// ✅ 좋은 예
await page.screenshot({ path: 'login-form-validation-error.png' });
```

### 2. 중요한 시점만 캡처
```typescript
// ❌ 너무 많음
await page.screenshot({ path: '1.png' });
await page.click('button');
await page.screenshot({ path: '2.png' });
await page.fill('input', 'text');
await page.screenshot({ path: '3.png' });

// ✅ 적절함
await page.screenshot({ path: 'before-submit.png' });
await page.click('button[type="submit"]');
await page.waitForResponse('/api/login');
await page.screenshot({ path: 'after-submit.png' });
```

### 3. 전체 페이지 vs 일반
```typescript
// 전체 레이아웃 확인이 필요한 경우
await page.screenshot({
  path: 'dashboard-full.png',
  fullPage: true
});

// 특정 영역만 필요한 경우
await page.locator('.modal').screenshot({
  path: 'modal-content.png'
});
```

### 4. 실패 시 자동 캡처 활용
```typescript
// playwright.config.ts에서 설정
screenshot: 'only-on-failure'

// 추가 디버깅 정보 필요 시에만 수동 추가
if (process.env.DEBUG) {
  await page.screenshot({ path: 'debug.png' });
}
```

---

**마지막 업데이트:** 2024-05-06
**관리자:** Harness Engineering System
