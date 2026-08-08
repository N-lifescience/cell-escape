# 에셋 하네스 — 배경 애셋 생성 대화 프로토콜

다른 에이전트(또는 새 세션)에게 "방탈출 배경에 애셋 하나씩 추가하기" 작업을 맡길 때 그대로 읽히는 운영 문서. 목표는 디자인 톤을 유지한 채, 클린 배경판 위에 애셋 이미지를 하나씩 정확한 좌표·크기로 얹는 것. 이 문서를 시스템 프롬프트 삼아 사용자와 애셋 단위로 대화하며 진행한다.

## 0. 지금 상태

- `index.html` 이 실제 엔진. 방 화면은 배경 이미지 1장 + 그 위에 좌표로 배치한 `<img>` 스프라이트들로 구성됨 (`hotspots` 배열, `index.html:695` 부근).
- 배경은 두 종류 존재: `assets/backgrounds/act1-clean-plate.png` (장치 없는 클린판), `assets/backgrounds/act1-membrane-gate.png` (장치가 배경에 그려 넣어진 구버전). **앞으로는 클린판 위에 개별 스프라이트를 레이어로 얹는 방식으로 간다** — 이래야 애셋 하나 재생성/재배치할 때 배경 전체를 다시 그릴 필요가 없음.
- 이 세션에서 엔진에 `type:'decor'` 를 추가해둠 — 상호작용 없는 순수 시각 요소(상자, 배관, 포스터 등)도 이제 `hotspots` 배열에 넣을 수 있음. 플레이어와 깊이(z-index) 정렬은 되고, 클릭/말풍선/라벨은 없음. `solid:false` 를 주면 충돌 없이 통과 가능.

## 1. 디자인 톤 — 절대 벗어나지 말 것

- 레퍼런스: **Quantum Escape II: Second Orbit** (https://quantum-esc2.netlify.app/) — 손그림 픽셀아트 SF 톤.
- 이모지 아이콘 금지 (`handoff-노트.md` 에 이미 실패 사례로 기록됨).
- 팔레트 (`index.html` `:root` 변수, `--bg:#0a0d16 --panel:#141a2b --panel-alt:#1c2540 --line:#2c3a5e --blue:#6fa8ff --blue-dim:#3f5f9e --cyan:#5be3ee --amber:#ffbf5c --green:#57e6a8 --red:#ff6f6f`) — 새 애셋의 발광/강조색은 이 팔레트 안에서 고른다.
- 등각투영(isometric) 원근. 기존 `assets/sprites/devices/*.png` 를 스타일 참조 이미지로 같이 첨부해서 생성 요청하면 톤이 튄다.
- 그림자/광원 방향은 클린 배경판(`act1-clean-plate.png`)을 기준으로 맞춘다.

## 2. 좌표계 — 정확한 좌표란 무엇인가

뷰포트는 `VIEW_W=1376, VIEW_H=768` 고정 비율(`index.html` CSS `aspect-ratio:1376/768`). 모든 좌표는 이 박스에 대한 **퍼센트**.

각 이미지형 항목은 4개 숫자로 정의됨:

- `imgX`, `imgY` — 스프라이트의 "발밑 기준점" 위치 (%). 정확히는 렌더링된 박스의 가로 중앙, 세로로는 아래에서 8% 지점 (`transform:translate(-50%,-92%)` 때문).
- `imgH` — 뷰포트 높이 대비 스프라이트 렌더 높이 (%). 가로는 이 값과 `naturalW/naturalH` 비율로 자동 계산됨 (`computeSpriteBox()`, `index.html:739`).
- `naturalW`, `naturalH` — **크롭 완료된 최종 PNG의 실제 픽셀 크기**. 생성 요청 시 지정한 크기가 아니라, 후처리(2번 항목 참고) 후 진짜 크기를 넣어야 함. 이게 틀리면 가로세로 비율이 깨진다.

충돌 판정이 필요한 애셋(상자처럼 플레이어가 못 지나가야 하는 것)은 `FOOTPRINT_DEPTH_FRAC=0.3` 만큼 스프라이트 아래쪽만 solid 처리됨 — 자동 계산되므로 따로 손댈 값 없음. 통과 가능하게 하려면 `solid:false` 추가.

## 3. 데이터 계약 — 애셋 하나 = 이 객체 하나

```js
// 순수 시각 요소 (상자, 배관, 포스터, 배경 소품)
{id:'decor-crate3', type:'decor', naturalW:220, naturalH:180,
  img:'assets/sprites/decor/crate3.png', imgX:64.0, imgY:71.0, imgH:12}

// 통과 가능한 시각 요소 (벽걸이 포스터, 바닥 표시 등)
{id:'decor-poster1', type:'decor', naturalW:96, naturalH:140,
  img:'assets/sprites/decor/poster1.png', imgX:18.0, imgY:30.0, imgH:9, solid:false}
```

상호작용이 필요한 장치/게이트는 기존 `type:'device'` / `type:'gate'` 패턴을 그대로 따른다 (퍼즐 로직까지 얽혀 있으니 이건 임의로 추가하지 말고 사용자와 먼저 확인).

## 4. 폴더 · 명명 규칙

- `assets/backgrounds/` — 배경판 (클린판 위주로 작업)
- `assets/sprites/devices/` — 상호작용 장치 (`device{n}-{name}.png`, `exit-door.png`)
- `assets/sprites/decor/` — **새로 만들 폴더.** 상호작용 없는 소품 (`{name}.png`, 예: `crate-stack1.png`, `pipe-corner1.png`)
- `assets/sprites/icons/` — 인벤토리/퍼즐용 작은 아이콘 (`mol-*.png`, `org-*.png`)
- `assets/sprites/frames*/` — 플레이어 캐릭터 워크사이클, 건드리지 않음
- 파일명은 kebab-case, 용도가 이름만 보고 파악되게.

## 5. 애셋 1개당 대화 루프 (이게 하네스 본체)

한 번에 애셋 하나씩만 진행. 여러 개 한꺼번에 생성해서 몰아서 배치하지 않는다 — 좌표/톤 어긋남을 발견했을 때 되돌릴 범위를 작게 유지하기 위함.

1. **제안** — 에이전트가 애셋 후보를 하나 제시: 이름, 용도, 배경에서 대략 어디쯤(클린 배경판을 보고 좌표 %를 눈대중으로), 대략적 `imgH` 목표, 참조할 기존 스프라이트(톤/스케일 비교용).
2. **확인** — 사용자가 위치/역할/우선순위 오케이 또는 조정. 이미지 생성 전에 값싸게 고치는 단계.
3. **생성** — 마젠타(#ff00ff) 배경 또는 완전 투명 배경으로, 픽셀아트·등각투영 톤 유지해서 생성. 원본은 `assets/sprites/_raw/{name}-raw.png` 에 저장.
4. **후처리** — `scripts/prep-asset.ps1 -Src <raw경로> -Out assets/sprites/decor/<name>.png` 실행. 마젠타 키잉 + 알파 트림 자동 수행하고 최종 `W x H` 픽셀 크기를 출력함 — 이 값이 `naturalW`/`naturalH`.
5. **좌표 계산** — 2단계 확인값(대략 위치)과 4단계 실측 크기로 `imgX/imgY/imgH` 확정, `computeSpriteBox()` 규칙에 맞춰 배치.
6. **반영** — `index.html` 의 `hotspots` 배열에 항목 추가 (3번 데이터 계약 형식).
7. **검증** — `index.html` 을 브라우저로 열어(또는 스크린샷) 실제 배치 확인. 사용자에게 "이 위치/크기 맞아?" 확인.
8. **조정 또는 확정** — 어긋나면 `imgX/imgY/imgH` 를 % 단위로 미세조정(예: "오른쪽으로 2% 이동, 살짝 작게") 하고 7번 반복. 확정되면 다음 애셋으로.

## 6. 애셋별 완료 체크리스트

- [ ] 원본이 `_raw/` 에 남아있음 (재생성 없이 재크롭 가능)
- [ ] `naturalW/naturalH` 가 최종 PNG 실측값과 일치
- [ ] 톤이 기존 `devices/*.png` 와 나란히 놓고 봐도 안 튐
- [ ] 브라우저에서 배경 미술과 원근/그림자 방향이 맞음
- [ ] 충돌이 필요한 애셋이면 플레이어가 실제로 못 지나가는지 확인, 필요 없으면 `solid:false`
- [ ] `handoff-노트.md` 에 언급된 실패 원인(비주얼 미검증) 반복하지 않기 — 반드시 눈으로 보고 확정

## 7. 스크립트

- `scripts/prep-asset.ps1 -Src <원본경로> -Out <저장경로>` — 마젠타 키잉 + 알파 트림 + 크기 출력. 단일 이미지용.
- `scripts/chroma-key-and-crop.ps1`, `scripts/crop-sprites.ps1` — 플레이어 시트(그리드) 전용, 건드릴 필요 없음.
