# Gridmap (그리드맵)

건축가가 그리드(격자)를 기점 삼아 건물을 그리듯, 건축물을 기점 삼아 여행을 그리는 지도.

건축을 공부하거나 건축 여행을 좋아하는 사람들이 함께 채우는 건축 여행 지도입니다.

- 지도에서 건축물 보기, 유형·지역·검색으로 고르기
- 건축물 추가(지도에서 찍기 또는 구글 지도 링크 붙여넣기), 사진 올리기, 별점 후기
- 가고 싶어요 · 답사 코스 만들기 → 구글 지도 경로로 열기

## 파일

- `index.html` : 사이트 전체
- `land-50m.json` : 지도 윤곽 데이터 (Natural Earth, world-atlas)
- `setup.sql` : 무료 저장소(Supabase) 처음 설정용

## 함께 쓰는 저장소(Supabase) 연결

1. supabase.com 에서 무료 프로젝트를 만든다.
2. 왼쪽 메뉴 **SQL Editor**에 `setup.sql` 내용을 통째로 붙여 넣고 **Run**.
3. **Project Settings → API**(또는 API Keys)에서 Project URL과 publishable(또는 anon) 키를 복사한다.
4. `index.html`의 `const SUPA={url:'',key:''};` 에 두 값을 넣는다.

연결 전에는 예시 건축물 보기만 됩니다.

## 구글 로그인

`setup-login.sql`을 SQL Editor에서 실행하면 로그인한 사람만 올릴 수 있고, 내가 올린 것만 고치고 지울 수 있습니다. 관리자로 등록된 사람은 모든 글을 고치고 지울 수 있습니다. 관리자 등록 방법은 파일 맨 아래에 있습니다.

## 주소 만들기 (GitHub Pages)

Settings → Pages → Branch `main` / `(root)` → Save. 무료 계정은 저장소가 공개(Public)여야 합니다.

## 구글 지도

`index.html`의 `GKEY`에 Google Maps JavaScript API 키가 들어 있습니다. 키는 Google Cloud 콘솔에서 `https://parktaeson.github.io/*` 주소와 Maps JavaScript API로만 쓸 수 있게 제한해 두세요. 키에 문제가 있으면 자동으로 기본 그림 지도로 바뀝니다.
