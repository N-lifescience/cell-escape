# 에셋 하네스 — 2막(대사·효소) 안티그래비티 인계용

`asset-harness.md`(1막, 검증완료 엔진/워크플로 원본)의 2막 적용판. **일반 규칙(좌표계, 데이터 계약, 위치 에디터, 폴더 규칙, 체크리스트)은 `asset-harness.md` 그대로 따른다 — 여기선 안 반복함.** 이 문서는 2막 전용 차이점 + 현재 상태 + 재작업 지침만 다룸.

## 0. 왜 이 문서가 필요한가

2막 배경/애셋을 안티그래비티(Gemini, `.gemini/antigravity-cli`)에게 먼저 시켰는데, 하네스 없이 진행돼서 결과물이 `asset-harness.md`의 검증된 방식(마젠타 크로마키 + 알파 트림)을 안 따르고 있음. 대신 `scripts/fix-act2-*.ps1`류 스크립트로 배경 폴리곤 좌표를 하드코딩해서 픽셀 단위로 보이드(void) 영역을 사후 페인팅하는 방식으로 땜질함 (`fix-act2-geometry.ps1`, `fix-act2-void-clean.ps1`, `fix-act2-void-only.ps1` — 방 바닥/벽 경계를 직선 방정식으로 하드코딩해서 그 바깥을 어두운 보이드색으로 덮어씀). 이 방식은:

- 재생성/재수정할 때마다 좌표 방정식을 눈대중으로 다시 잡아야 함 (안 튼튼함)
- 화면(모니터) 텍스트 문제도 `fix-screen-text.ps1`로 다른 이미지에서 크롭해 붙이는 식으로 땜질 (나노바나나가 "텍스트 없이" 지시를 무시하는 고질병, 1막에서도 겪음 — `asset-harness.md` §6 참고)

**목표: 이 땜질 스크립트들을 더 안 만들어도 되게, 처음부터 마젠타 단색 배경으로 생성 → `prep-asset.ps1` 크로마키 트림 방식으로 다시 하거나(권장), 최소한 앞으로 만들 애셋은 반드시 이 방식으로.**

## 1. 2막 테마·팔레트 (제안, 사용자 확인 전)

기존 장치명 기준(`device4-reaction-dial`, `device5-enzyme-matcher`, `device6-thermo-ph-console`, `atp-battery1`, `enzyme-tank1`, `hologram-table1`, `metabolic-pipes1`, `plasma-centrifuge1`, `specimen-pod1`) 추론:

- **테마: 효소와 물질대사** (고등 생명과학 단원 순서상 세포소기관 다음 챕터) — 반응속도/최적온도·pH/효소-기질 특이성 소재로 보임.
- **팔레트 제안**: `asset-harness.md` §1에서 이미 "대사 제어반은 초록/앰버 위주"로 제안해뒀음 — `--green:#57e6a8`/`--amber:#ffbf5c` 비중을 1막보다 높이고 `--blue`는 보조로. 구조(관제/패널/라인/강조 4~5색, 명암 대비)는 1막과 동일 유지.
- 팔레트 값 확정은 사용자 승인 필요 (`asset-harness.md` §1 규칙 그대로).

## 2. 현재 재고 (미추적, `index.html` 미연결)

아래 전부 `git status`상 untracked, `index.html`의 `hotspots` 배열(765번째 줄)에 아직 참조 없음 — **그림만 있고 게임엔 안 얹힘.**

| 파일 | 크기(px) | 상태 |
|---|---|---|
| `assets/backgrounds/act2-clean-plate.png` | 1376×768 | 폴리곤 하드코딩 방식으로 보이드 정리됨 (§0 문제) |
| `assets/sprites/decor/atp-battery1.png` | 874×966 | 알파 트림 완료로 보임 |
| `assets/sprites/decor/enzyme-tank1.png` | 877×968 | 〃 |
| `assets/sprites/decor/hologram-table1.png` | 758×951 | 〃 |
| `assets/sprites/decor/metabolic-pipes1.png` | 902×1007 | 〃 |
| `assets/sprites/decor/plasma-centrifuge1.png` | 838×990 | 〃 |
| `assets/sprites/decor/specimen-pod1.png` | 874×998 | 〃 |
| `assets/sprites/devices/act2-exit-door.png` | 849×1009 | 〃 |
| `assets/sprites/devices/device4-reaction-dial.png` | 898×983 | 〃 |
| `assets/sprites/devices/device5-enzyme-matcher.png` | 969×987 | 〃 |
| `assets/sprites/devices/device6-thermo-ph-console.png` | 871×960 | 〃 |

`_raw/` 원본도 이미 `assets/sprites/_raw/{name}-raw.jpg` 규칙으로 저장돼있음 (재생성 없이 재크롭 가능 — `asset-harness.md` §7 체크리스트 항목 충족).

## 3. 안티그래비티에게 줄 작업 지시 (그대로 복붙 가능)

> 아래를 안티그래비티 프롬프트에 그대로 붙여넣을 것.

```
이 저장소(세포 이스케이프 방탈출)의 2막 배경/애셋 작업을 아래 규칙으로 다시 진행해줘.
반드시 asset-harness.md 를 먼저 읽고 그 워크플로를 그대로 따를 것 — 특히:

1. 생성할 때 배경은 항상 단색 마젠타(#ff00ff)로. 방 바닥/벽 경계를 좌표 방정식으로
   하드코딩해서 사후 페인팅하지 말 것 — 그 대신 scripts/prep-asset.ps1 로
   마젠타 크로마키 + 알파 트림 자동 처리한다. (기존 fix-act2-geometry.ps1,
   fix-act2-void-clean.ps1, fix-act2-void-only.ps1 방식 금지 — 이미지 자체를
   마젠타 배경으로 깨끗하게 다시 뽑는 게 목표.)
2. 이미지 안에 텍스트/라벨/글자 절대 금지. 한 번에 안 지켜지면 "이 이미지에서
   텍스트를 전부 지워줘" 라는 별도 후속 수정 요청으로 재시도. 화면(모니터) 콘텐츠도
   글자 없는 순수 그래픽/파형/게이지로만.
3. 코너에 반짝이(sparkle) 아이콘 끼어드는 버릇 있음 — 프롬프트로 지우려 하지 말고,
   나오면 다운로드 후 PowerShell로 그 부분만 마젠타로 덮어쓴 다음 재크롭.
4. 배경은 "클린판" 원칙 — 장치/소품 절대 배경에 같이 안 그림, 전부 별도 레이어
   스프라이트로 분리 생성.
5. 등각투영(isometric), 손그림 픽셀아트 톤, 기존 assets/sprites/devices/*.png
   레퍼런스로 같이 첨부해서 톤 맞추기.
6. 완성한 각 파일은 scripts/prep-asset.ps1 -Src <raw경로> -Out <최종경로> 로
   후처리하고, 원본은 assets/sprites/_raw/{name}-raw.png(또는 jpg) 로 보관.
7. index.html 의 hotspots 배열은 건드리지 말 것 — 좌표 배치는 브라우저 위치
   에디터(P 키)로 사람이 직접 확인하며 잡는 단계이고, 이번 작업 범위 아님.
   에셋 파일 생성/후처리까지만.

2막 테마는 효소·물질대사(반응속도, 최적온도/pH, ATP, 효소-기질 특이성)이고
팔레트는 초록(#57e6a8)/앰버(#ffbf5c) 위주로 1막보다 비중을 높여줘 — 나머지
색상 변수 구조(--bg/--panel/--line 등)는 1막과 동일하게 유지.

이미 있는 재고(act2-clean-plate.png 및 decor/device 10종)를 그대로 쓸지,
위 방식으로 다시 뽑을지는 파일별로 판단해서 진행하고, 뭘 다시 뽑았는지
작업 끝나고 목록으로 알려줘.
```

## 4. 남은 일 (안티그래비티 작업 아님, 나중에 나/사용자가 함)

- 완성 애셋을 `hotspots` 배열에 등록 + 위치 에디터로 좌표 확정 (`asset-harness.md` §4, §6)
- 2막 퍼즐 3개(장치명으로 추론: 반응 다이얼/효소 매처/온도-pH 콘솔) 게임 설계 — 이번 요청 범위 밖, 별도 브레인스토밍 필요
