# 에셋 하네스 — 배경 애셋 생성 대화 프로토콜

다른 에이전트(또는 새 세션)에게 "방탈출 배경에 애셋 하나씩 추가하기" 작업을 맡길 때 그대로 읽히는 운영 문서. 목표는 디자인 톤을 유지한 채, 클린 배경판 위에 애셋 이미지를 하나씩 정확한 좌표·크기로 얹는 것. 이 문서를 시스템 프롬프트 삼아 사용자와 애셋 단위로 대화하며 진행한다.

**1막 UI/톤/엔진은 확정·검증 완료.** 2막·3막도 이 문서 그대로 따라간다. 구조(등각투영, 클린판+레이어 스프라이트, 카드형 모달, 마커+노트 패턴)는 안 바뀜.

> **정정(2026-08-09)**: 이전 버전엔 여기서 "색감(팔레트 값)은 막마다 살짝 바뀔 수 있음"이라고 적혀 있었는데, 이게 2막 배경 톤 이탈(호박색으로 튐)의 원인이 됐음. **팔레트는 막마다 안 바뀐다** — 남색-시안 톤 고정, 바꾸려면 반드시 사용자 승인 먼저. 배경(clean-plate) 생성/재작업 지침은 이제 `asset-harness-backgrounds.md`(1~3막 통합판)가 기준 문서 — 아래 §1 팔레트·§6 배경 관련 부분은 그 문서로 대체됨. 이 문서는 스프라이트(장치/소품) 생성 워크플로 기준으로 계속 유효.

## 0. 지금 상태

- `index.html` 이 실제 엔진. 방 화면은 배경 이미지 1장 + 그 위에 좌표로 배치한 `<img>` 스프라이트들로 구성됨 (`hotspots` 배열).
- 배경은 클린판 위주로 간다: `assets/backgrounds/act1-clean-plate.png` 가 실제 사용 배경. 장치·상자 등은 전부 배경에 안 그리고 별도 스프라이트 레이어로 얹는다 — 애셋 하나 재생성/재배치할 때 배경 전체를 다시 그릴 필요 없게 하기 위함. (`act1-membrane-gate.png`, `*.old.png` 는 구버전 참고용 — 안 씀)
- `type:'decor'` — 상호작용 없는 순수 시각 요소(상자, 배관, 환풍구 등). `solid:false` 주면 통과 가능. **`noteTitle`/`noteText` 를 추가하면 그 즉시 상호작용 가능해짐** — 자동으로 마커(주황 별)와 E-상호작용이 붙는다, 코드 따로 안 건드려도 됨 (§3 참고).
- 원근이 맞지 않는 스프라이트(특히 벽에 붙는 것: 문, 액자 등)는 `widthScale`(가로만 축소, 0~1)과 `skewDeg`(가로선 기울기, 도 단위)로 보정. 둘 다 옵션 필드, 없으면 원본 비율 그대로.
- 충돌 박스는 스프라이트 실제 폭의 60%만 (`FOOTPRINT_WIDTH_FRAC=0.6`, 세로는 기존대로 `FOOTPRINT_DEPTH_FRAC=0.3`, 아래쪽만). 등각 아트는 좌우 여백이 많아서 이렇게 좁혀야 실제 그림이랑 충돌 범위가 맞음.
- `collisionZones` 배열은 지금 비어있음 — 배경에 박제된 구버전 크레이트용 하드코딩 좌표였고 지금 배경엔 안 맞음. 새로 뭘 배경에 직접 그려 넣지 않는 한(원칙적으로 안 함) 계속 비워둔다.

## 1. 디자인 톤 — 절대 벗어나지 말 것

- 레퍼런스: **Quantum Escape II: Second Orbit** (https://quantum-esc2.netlify.app/) — 손그림 픽셀아트 SF 톤.
- 이모지 아이콘 금지 (`handoff-노트.md` 에 이미 실패 사례로 기록됨).
- 팔레트 (`index.html` `:root` 변수, `--bg:#0a0d16 --panel:#141a2b --panel-alt:#1c2540 --line:#2c3a5e --blue:#6fa8ff --blue-dim:#3f5f9e --cyan:#5be3ee --amber:#ffbf5c --green:#57e6a8 --red:#ff6f6f`) — 1막은 이 값 그대로. 2막/3막은 막 컨셉에 맞게 이 변수들 값 자체를 바꿔도 됨(예: 대사 제어반은 초록/앰버 위주, 에너지 코어는 주황/적색 위주 등) — 단, 변수 구조(관제/패널/라인/강조 4~5색 체계)와 명암 대비 수준은 유지. 바꾸기 전에 사용자와 먼저 확인.
- 등각투영(isometric) 원근. 기존 `assets/sprites/devices/*.png` 를 스타일 참조 이미지로 같이 첨부해서 생성 요청하면 톤이 튄다.
- 그림자/광원 방향은 클린 배경판을 기준으로 맞춘다.

## 2. 좌표계 — 정확한 좌표란 무엇인가

뷰포트는 `VIEW_W=1376, VIEW_H=768` 고정 비율(`index.html` CSS `aspect-ratio:1376/768`). 모든 좌표는 이 박스에 대한 **퍼센트**.

각 이미지형 항목은 4개 숫자로 정의됨:

- `imgX`, `imgY` — 스프라이트의 "발밑 기준점" 위치 (%). 정확히는 렌더링된 박스의 가로 중앙, 세로로는 아래에서 8% 지점 (`transform:translate(-50%,-92%)` 때문).
- `imgH` — 뷰포트 높이 대비 스프라이트 렌더 높이 (%). 가로는 이 값과 `naturalW/naturalH` 비율로 자동 계산됨 (`computeSpriteBox()`).
- `naturalW`, `naturalH` — **크롭 완료된 최종 PNG의 실제 픽셀 크기**. 생성 요청 시 지정한 크기가 아니라, 후처리(§5 참고) 후 진짜 크기를 넣어야 함. 이게 틀리면 가로세로 비율이 깨진다.

선택 필드:

- `widthScale` (0~1) — 가로 폭만 이 배율로 줄임. 세로/각도는 그대로. 벽면이 카메라 각도상 정면보다 좁게 보여야 하는 스프라이트(문 등)에 씀.
- `skewDeg` — CSS `skewY()` 각도. 가로선(위/아래 모서리)이 벽 기울기와 안 맞을 때 씀. 양수/음수 방향은 눈으로 보면서 결정(에디터로 실시간 조정 가능, §4).
- `solid:false` — 충돌 없이 통과 가능.
- `noteTitle` / `noteText` — 주면 decor도 상호작용 가능해짐 (마커+E키+노트 모달 자동).

## 3. 데이터 계약 — 애셋 하나 = 이 객체 하나

```js
// 순수 시각 요소, 상호작용 없음
{id:'decor-crate3', type:'decor', naturalW:220, naturalH:180,
  img:'assets/sprites/decor/crate3.png', imgX:64.0, imgY:71.0, imgH:12}

// 통과 가능한 시각 요소 (벽걸이, 바닥 표시 등)
{id:'decor-poster1', type:'decor', naturalW:96, naturalH:140,
  img:'assets/sprites/decor/poster1.png', imgX:18.0, imgY:30.0, imgH:9, solid:false}

// 상호작용 있는 decor — 노트 모달 자동 연결
{id:'decor-crate4', type:'decor', naturalW:900, naturalH:880,
  img:'assets/sprites/decor/crate4.png', imgX:55.0, imgY:80.0, imgH:14,
  noteTitle:'물자 상자', noteText:'"..."'}

// 원근 보정이 필요한 벽면 스프라이트 (문 등)
{id:'gate', type:'gate', w:20, h:14, naturalW:443, naturalH:542,
  img:'assets/sprites/devices/exit-door.png', imgX:92.3, imgY:76.0, imgH:42,
  widthScale:0.9, skewDeg:-5}
```

상호작용이 필요한 장치/게이트(퍼즐 로직까지 얽힌 것)는 기존 `type:'device'` / `type:'gate'` 패턴을 그대로 따른다 — 이건 임의로 추가하지 말고 사용자와 먼저 확인.

## 4. 위치 에디터 — 좌표 눈대중 그만, 직접 잡기

`index.html` 에 내장된 개발용 도구. 눈대중 좌표 계산 대신 브라우저에서 바로 드래그로 잡는다.

- 룸 화면에서 `P` 키 → 편집 모드 토글. 배치 가능한 모든 스프라이트에 점선 테두리 뜨고, 우상단에 실시간 좌표 readout 뜸.
- **스프라이트 드래그** → `imgX/imgY` 이동 (마커·충돌 박스 자동 동기화됨).
- **스프라이트 위에서 휠** → `imgH` 크기 조절.
- **Shift+휠** → `skewDeg` 각도 조절 (`widthScale` 있는 스프라이트에 유효).
- **마커(별) 드래그** → 그 항목만 별도로 `markerX/markerY` 로 위치 오버라이드 (스프라이트는 안 움직임, 상호작용 판정 기준점만 이동).
- **탈출문 옆 EXIT 라벨 드래그** → `signX/signY` 로 라벨 위치만 오버라이드.

값 확정되면 readout에 뜬 숫자 그대로 `hotspots` 배열에 반영. 로컬 서버(`py -m http.server`)로 띄워서 확인하는 게 제일 빠름.

## 5. 폴더 · 명명 규칙

- `assets/backgrounds/` — 배경판 (클린판 위주로 작업)
- `assets/sprites/devices/` — 상호작용 장치 (`device{n}-{name}.png`, `exit-door.png`)
- `assets/sprites/decor/` — 상호작용 없는(또는 노트로 상호작용하는) 소품 (`{name}.png`)
- `assets/sprites/icons/` — 인벤토리/퍼즐용 작은 아이콘 (`mol-*.png`, `org-*.png`)
- `assets/sprites/frames*/` — 플레이어 캐릭터 워크사이클, 건드리지 않음
- `assets/sprites/_raw/` — 나노바나나 원본 결과물, 크롭 전. 재크롭용으로 보관.
- 파일명은 kebab-case, 용도가 이름만 보고 파악되게.

## 6. 애셋 1개당 대화 루프

한 번에 애셋 하나씩만 진행. 여러 개 한꺼번에 생성해서 몰아서 배치하지 않는다 — 좌표/톤 어긋남을 발견했을 때 되돌릴 범위를 작게 유지하기 위함.

1. **제안** — 이름, 용도, 배경에서 대략 어디쯤, 대략적 `imgH` 목표, 참조할 기존 스프라이트(톤/스케일 비교용)를 제시.
2. **확인** — 사용자가 위치/역할/우선순위 오케이 또는 조정.
3. **생성** — 구글 제미나이(나노바나나) 웹 UI를 크롬 자동화로 직접 조작해서 생성. 마젠타(#ff00ff) 단색 배경, 픽셀아트·등각투영 톤 유지, 소품 객체 하나만. **반짝이(sparkle) 아이콘이 코너에 자꾸 끼어드는 고질적 버릇 있음** — 지워달라고 재요청해도 잘 안 지워짐. 이럴 땐 그냥 다운로드 받아서 PowerShell로 그 자리만 마젠타로 덮어써서 수동 제거 (`System.Drawing` 으로 `FillRectangle`). 원본은 `assets/sprites/_raw/{name}-raw.png` 에 저장.
4. **후처리** — `scripts/prep-asset.ps1 -Src <raw경로> -Out assets/sprites/decor/<name>.png` 실행. 마젠타 키잉 + 알파 트림 자동 수행, 최종 `W x H` 출력 — 이 값이 `naturalW`/`naturalH`.
5. **반영** — `hotspots` 배열에 항목 추가 (§3 형식). 노트가 필요하면 `noteTitle`/`noteText` 같이 넣기 — 1막 다른 decor들과 톤(막 붕괴/항상성/로그 스타일) 맞출 것.
6. **배치·검증** — 로컬 서버로 띄우고 §4 에디터로 위치/크기/각도 직접 잡기. 브라우저로 실제 확인 전엔 좌표 확정하지 않는다.
7. **충돌 확인** — solid 필요한 애셋이면 플레이어가 실제로 못 지나가는지 확인, 필요 없으면 `solid:false`.

## 7. 체크리스트

- [ ] 원본이 `_raw/` 에 남아있음 (재생성 없이 재크롭 가능)
- [ ] 코너 반짝이 얼룩 없음 (있으면 수동 제거 후 재크롭)
- [ ] `naturalW/naturalH` 가 최종 PNG 실측값과 일치
- [ ] 톤이 기존 스프라이트들과 나란히 놓고 봐도 안 튐
- [ ] 브라우저에서 배경 미술과 원근/그림자 방향이 맞음 (벽면 스프라이트는 `widthScale`/`skewDeg` 필요한지 확인)
- [ ] 충돌이 필요한 애셋이면 플레이어가 실제로 못 지나가는지 확인, 필요 없으면 `solid:false`
- [ ] 상호작용 있는 decor면 마커(별)+E힌트 정상 위치에 뜨는지 확인 (§4 에디터로)
- [ ] `handoff-노트.md` 에 언급된 실패 원인(비주얼 미검증) 반복하지 않기 — 반드시 눈으로 보고 확정

## 8. 스크립트

- `scripts/prep-asset.ps1 -Src <원본경로> -Out <저장경로>` — 마젠타 키잉 + 알파 트림 + 크기 출력. 단일 이미지용.
- `scripts/chroma-key-and-crop.ps1`, `scripts/crop-sprites.ps1` — 플레이어 시트(그리드) 전용, 건드릴 필요 없음.
