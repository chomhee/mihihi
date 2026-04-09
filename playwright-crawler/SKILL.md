---
name: playwright-crawler
description: >
  로그인이 필요한 웹사이트(소셜 로그인 포함)를 Playwright로 크롤링해 .md 파일로 저장하는 크롤러를 생성한다.
  다음 상황에서 반드시 이 스킬을 사용해야 한다:
  - 사용자가 로그인 후에만 접근 가능한 페이지를 크롤링하고 싶다고 할 때
  - 브라우저에서 쿠키를 추출했고(cookies.json 등) 이걸 크롤링에 활용하고 싶다고 할 때
  - 카카오/네이버/구글 소셜 로그인이 필요한 사이트를 크롤링하려 할 때
  - React/Next.js 등 JavaScript로 렌더링되는 사이트를 크롤링하고 싶다고 할 때
  - 목록 페이지(무한 스크롤 포함)에서 링크를 수집해 각 상세 페이지를 크롤링하고 싶다고 할 때
  - 웹소설, 유료 콘텐츠, 멤버십 콘텐츠 등 인증이 필요한 콘텐츠를 크롤링하고 싶다고 할 때
  - Playwright를 활용한 자동화 크롤러를 만들고 싶다고 할 때
---

# Playwright 쿠키 기반 크롤러 생성

브라우저에서 추출한 쿠키를 Playwright에 주입해 로그인 상태를 재현하고,
목록 + 상세 구조의 웹사이트를 크롤링해 .md 파일로 저장하는 크롤러를 만든다.

---

## 1단계: 정보 수집

작업 전에 아래 항목을 확인한다. 대화 맥락에서 이미 파악된 것은 다시 묻지 않는다.

| 항목 | 확인 내용 |
|------|-----------|
| **대상 URL** | 크롤링할 사이트와 페이지 URL |
| **페이지 구조** | ① 목록 페이지 → 상세 페이지, ② 상세 페이지만 |
| **cookies.json 위치** | 파일 경로 또는 프로젝트 루트에 두면 된다고 안내 |
| **출력 위치** | 저장할 폴더 (기본: `output/`) |

---

## 2단계: 사이트 구조 분석

WebFetch로 대상 URL을 분석해 아래를 파악한다.

- **렌더링 방식**: 정적 HTML(SSR) vs JS 렌더링(CSR/React/Next.js)
  - `__NEXT_DATA__` 스크립트 태그가 있으면 Next.js SSR → requests로도 충분
  - 없으면 CSR → Playwright 렌더링 필수
- **목록 구조**: 에피소드/포스트 링크의 href 패턴, 무한 스크롤 여부
- **본문 구조**: 본문을 감싸는 태그/클래스 (article, main, [class*="viewer"] 등)
- **URL 패턴**: 목록과 상세 페이지 URL 규칙

분석 결과에 따라 아래 구현 패턴을 선택한다.

---

## 3단계: 5개 파일 생성

아래 구조로 파일을 생성한다.

```
{프로젝트 루트}/
├── crawler/
│   ├── auth.py
│   ├── fetcher.py
│   ├── extractor.py
│   ├── converter.py
│   ├── main.py
│   ├── requirements.txt
│   └── output/
└── cookies.json   ← 사용자가 여기에 위치
```

자세한 구현 패턴은 `references/patterns.md`를 참조한다.

---

## 4단계: 생성 후 안내

파일 생성 후 사용자에게 반드시 아래를 안내한다.

```bash
pip install -r crawler/requirements.txt
playwright install chromium

python crawler/main.py --work [URL]      # 작품/카테고리 전체
python crawler/main.py --episode [URL]   # 단일 페이지
python crawler/main.py --list urls.txt   # URL 목록 파일
```

---

## 주의사항

- `cookies.json`은 `.gitignore`에 추가할 것을 권장한다 (세션 정보 포함)
- 요청 간 `DELAY`(기본 1.5초)를 두어 서버 부하를 줄인다
- 쿠키 만료 시 브라우저에서 재추출이 필요하다
- 소셜 로그인(카카오/네이버 등)은 쿠키 재사용이 가장 안정적인 방법이다
