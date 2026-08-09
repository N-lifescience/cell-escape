# 에셋 하네스 — 2막(대사·효소) 안티그래비티 인계용

> **배경(clean-plate) 생성/재작업은 이제 `asset-harness-backgrounds.md`(1~3막 통합판)가 기준 문서.** 이 문서의 §0~§3 중 배경 관련 지침(팔레트, 톤 재현 방법, `prep-asset.ps1`을 배경에 쓰라던 지침 등)은 그 문서로 대체됨 — 특히 배경엔 `prep-asset.ps1`(마젠타 크로마키용, 스프라이트 전용)을 쓰지 않는다, 정정됨. 이 문서는 이제 2막 **스프라이트**(decor/device 10종) 재고 현황 + 그 프롬프트 템플릿 용도로만 유지.

`asset-harness.md`(1막, 검증완료 엔진/워크플로 원본)의 2막 적용판. **일반 규칙(좌표계, 데이터 계약, 위치 에디터, 폴더 규칙, 체크리스트)은 `asset-harness.md` 그대로 따른다 — 여기선 안 반복함.** 이 문서는 2막 전용 차이점 + 현재 상태 + 재작업 지침만 다룸.

## 0. 왜 이 문서가 필요한가 (2차 개정 — 실물 비교 결과 반영)

2막 배경/애셋을 안티그래비티(Gemini, `.gemini/antigravity-cli`)에게 먼저 시켰는데, 하네스 없이 진행돼서 결과물이 `asset-harness.md`의 검증된 방식(마젠타 크로마키 + 알파 트림)을 안 따르고 있었음. 1차 개정(§3 프롬프트)을 줬는데도 안 고쳐져서, 실제 파일 4개(`act1-clean-plate.png`, `act1-clean-plate-v2.png`, `act2-clean-plate.png`, `act2-clean-plate-v2.png`)를 직접 열어서 비교함. 확인된 문제 2가지, 둘 다 명확함:

1. **톤이 완전히 다름.** 1막은 차가운 남색-시안 톤(어두운 남색 방, 시안 발광 라인, 파란빛 세포창)인데 2막은 따뜻한 호박색-갈색 톤(주황빛 방, 앰버 라인, 노란빛 세포창)으로 나옴. 방 구조(등각 각도, 바닥 타일 그리드, 창문 프레임, 벽 배관 위치)는 1막이랑 거의 동일하게 잘 재현했음 — **구도는 문제 없고, 색보정만 완전히 어긋남.**
   - 원인 추정: 1차 개정 문서 §1에서 내가 "2막은 초록/앰버 위주로 팔레트를 높여라"라고 제안했었는데, 사용자는 그 제안을 승인한 적 없음. 이 지시가 오히려 톤 이탈을 유발한 것으로 보임 — **이번 개정에서 그 제안을 철회한다.**
2. **모니터 화면에 영어 텍스트가 그대로 그려짐.** "Enzyme Activation Energy Curve", "Lock-and-Key Substrate Binding", "Ea / uncatalyzed / catalyzed / substrate / complex / enzyme" 같은 완전한 문장·라벨이 이미지 안에 박혀 있음. `fix-screen-text.ps1` 같은 크롭-붙이기 땜질을 시도했지만 해결 안 됐고, v2에서도 그대로 남아있음.
3. (부차적) `act1-clean-plate-v2.png`는 원본(`act1-clean-plate.png`)과 구도가 100% 동일한데 우측 하단에 반짝이(sparkle) 아이콘만 새로 생김 — 즉 **1막을 다시 만들 필요가 아예 없었는데 괜히 다시 만들어서 새 결함만 추가한 것.** 1막은 이미 검증 완료 상태이므로 앞으로 절대 재생성 대상이 아님.

또한 `fix-act2-*.ps1` 류(방 바닥/벽 경계를 직선 방정식으로 하드코딩해서 그 바깥을 사후 페인팅)도 여전히 안 좋은 패턴 — 재생성할 때마다 좌표를 눈대중으로 다시 잡아야 해서 안 튼튼함.

**목표(갱신): (1) 2막 배경은 1막과 톤이 구분 안 될 정도로 똑같아야 함 — 이건 "제안"이 아니라 필수 조건. (2) 화면 속 텍스트 완전 제거. (3) 이 두 가지가 확인되기 전까지는 다른 어떤 것도 "완료"로 치지 않는다.**

## 1. 2막 테마·팔레트 (확정 — 1막과 동일, 색상 변경 없음)

기존 장치명 기준(`device4-reaction-dial`, `device5-enzyme-matcher`, `device6-thermo-ph-console`, `atp-battery1`, `enzyme-tank1`, `hologram-table1`, `metabolic-pipes1`, `plasma-centrifuge1`, `specimen-pod1`) 추론:

- **테마: 효소와 물질대사** (고등 생명과학 단원 순서상 세포소기관 다음 챕터) — 반응속도/최적온도·pH/효소-기질 특이성 소재로 보임. 테마는 그대로 유지.
- **팔레트: 1막과 완전히 동일.** 앞선 개정의 "초록/앰버 위주로 비중 상향" 제안은 **철회한다.** `--bg:#0a0d16 --panel:#141a2b --panel-alt:#1c2540 --line:#2c3a5e --blue:#6fa8ff --cyan:#5be3ee` 그대로 — 색상 톤(남색-시안 계열 조명, 차가운 금속 벽)을 1막과 구분 불가능한 수준으로 재현한다. 장치 라벨색 정도의 국소 포인트 컬러(앰버 경고등 등)는 1막에도 이미 있었던 수준으로만 허용, 방 전체 색보정을 바꾸지 않는다.

## 2. 현재 재고 (미추적, `index.html` 미연결)

아래 전부 `git status`상 untracked, `index.html`의 `hotspots` 배열(765번째 줄)에 아직 참조 없음 — **그림만 있고 게임엔 안 얹힘.**

| 파일 | 크기(px) | 상태 |
|---|---|---|
| `assets/backgrounds/act1-clean-plate.png` | — | **검증 완료, 건드리지 말 것.** 재생성 대상 아님. |
| `assets/backgrounds/act1-clean-plate-v2.png` | — | **불필요한 재생성물 — 반짝이 결함만 추가됨. 삭제 대상, 안 씀.** |
| `assets/backgrounds/act2-clean-plate.png` | 1376×768 | 톤 이탈(호박색) + 화면 영어 텍스트 — §0 문제, 재작업 필요 |
| `assets/backgrounds/act2-clean-plate-v2.png` | — | act2-clean-plate.png와 동일한 문제 그대로, 개선 안 됨 — 재작업 필요 |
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

## 3. 안티그래비티에게 줄 작업 지시 (그대로 복붙 가능, 2차 개정)

> 아래를 안티그래비티 프롬프트에 그대로 붙여넣을 것. 이전 지시를 줬는데도 안 지켜졌던 항목(톤, 텍스트)은 맨 위에 다시, 더 단순하게 배치함.

```
지금 2막 배경(act2-clean-plate.png)이 1막(act1-clean-plate.png)이랑 색 톤이
완전히 다르게 나왔다. 이거부터 고쳐야 다음 단계로 못 넘어간다.

절대 규칙 (둘 다 100% 지킬 것, 하나라도 안 지켜지면 실패로 간주하고 재작업):

A. act1-clean-plate.png를 절대 건드리지 마라. 이미 검증 완료된 파일이고,
   재생성 대상이 아니다. (act1-clean-plate-v2.png는 네가 불필요하게 다시 만든
   파일이고 반짝이 결함까지 새로 생겼다 — 이 파일은 삭제하고 다시는 만들지 마라.)

B. act2-clean-plate.png는 반드시 act1-clean-plate.png와 "구분이 안 될 정도로
   똑같은" 색 톤이어야 한다. 지금 나온 버전(act2-clean-plate.png,
   act2-clean-plate-v2.png 둘 다)은 따뜻한 호박색/갈색 톤으로 나왔는데, 이건
   틀렸다 — 1막처럼 차가운 남색-시안 톤이어야 한다. 방법: 새로 그리지 말고
   act1-clean-plate.png 파일 자체를 입력 이미지로 주고 "이 이미지와 똑같은
   조명·색보정·구도를 유지한 채, 왼쪽 벽 모니터 내용물과 창문 너머 세포 내부
   그래픽만 바꿔줘"라고 이미지 편집(image-to-image) 방식으로 요청해라.
   텍스트 프롬프트만으로 색을 재현하려 하지 말고, 반드시 원본 이미지를 입력으로
   줘라. 구도(등각 각도, 바닥 타일, 창문 프레임, 배관 위치)는 지금 나온 버전이
   이미 1막이랑 잘 맞으니 그건 그대로 유지해도 된다 — 색 보정만 고치면 된다.

C. 모니터 화면 안에 글자를 절대 넣지 마라. 지금 나온 버전은 화면에
   "Enzyme Activation Energy Curve", "Lock-and-Key Substrate Binding",
   "Ea", "uncatalyzed", "catalyzed", "substrate", "complex", "enzyme" 같은
   영어 텍스트가 그대로 그려져 있다 — 이거 전부 지워야 한다. 화면 내용은 순수
   그래프 곡선/도형/아이콘만, 알파벳이든 한글이든 글자는 단 한 글자도 없어야
   한다. 라벨은 게임에서 HTML로 따로 얹는다.

이 두 가지(B, C)를 만족하는 act2-clean-plate.png를 새로 만들어서 기존 파일을
덮어써라. act2-clean-plate-v2.png는 지워라(v2라는 이름으로 여러 버전 남기지
말고, act2-clean-plate.png 하나만 최종본으로 유지).

그 다음 나머지 작업은 asset-harness.md 워크플로 그대로:

1. 배경/소품 생성 시 마젠타(#ff00ff) 단색 배경으로 뽑고, scripts/prep-asset.ps1
   로 크로마키+알파 트림 처리한다. 방 바닥/벽 경계를 좌표 방정식으로 하드코딩해서
   사후 페인팅하는 방식(fix-act2-geometry.ps1류)은 다시 쓰지 마라 — 이미지 자체를
   깨끗하게 뽑는 게 목표다.
2. 코너에 반짝이(sparkle) 아이콘 끼어드는 버릇 있음 — 프롬프트로 지우려 하지 말고,
   나오면 다운로드 후 PowerShell로 그 부분만 마젠타로 덮어쓴 다음 재크롭.
3. 배경은 "클린판" 원칙 — 장치/소품 절대 배경에 같이 안 그림, 전부 별도 레이어
   스프라이트로 분리 생성.
4. 완성한 각 파일은 scripts/prep-asset.ps1 -Src <raw경로> -Out <최종경로> 로
   후처리하고, 원본은 assets/sprites/_raw/{name}-raw.png(또는 jpg) 로 보관.
5. index.html 의 hotspots 배열은 건드리지 마라 — 이번 작업 범위는 에셋 파일
   생성/후처리까지만이다.

팔레트는 1막과 완전히 동일하게 유지 (색상 변수 값 변경 없음 — 이전에 "초록/앰버
위주로"라고 했던 지시는 취소한다).

decor/device 10종(atp-battery1, enzyme-tank1, hologram-table1, metabolic-pipes1,
plasma-centrifuge1, specimen-pod1, act2-exit-door, device4-reaction-dial,
device5-enzyme-matcher, device6-thermo-ph-console)은 톤이 배경과 맞으면 그대로
써도 되고, 배경만큼 톤이 튄다면 같이 다시 뽑아라. 뭘 다시 뽑았는지 작업 끝나고
목록으로 알려줘.
```

## 4. 남은 일 (안티그래비티 작업 아님, 나중에 나/사용자가 함)

- 완성 애셋을 `hotspots` 배열에 등록 + 위치 에디터로 좌표 확정 (`asset-harness.md` §4, §6)
- 2막 퍼즐 3개(장치명으로 추론: 반응 다이얼/효소 매처/온도-pH 콘솔) 게임 설계 — 이번 요청 범위 밖, 별도 브레인스토밍 필요
