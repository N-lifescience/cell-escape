# 홈(허브) 화면 도입 — 막 자유 진입 + 키 수집 엔딩 구조

## 배경

지금까지는 `title → act1-intro → 내레이션 → 룸 → 게이트 → act2-intro → 내레이션 → 룸 → 게이트 → 엔딩` 강제 순차 흐름(`confirmGate()`, index.html:1588 내 `currentAct===1` 분기가 다음 막으로 자동 체이닝). 1/2/3막을 순서 상관없이 자유롭게 드나들 수 있는 홈 화면으로 바꾸고, 각 막 게이트 클리어 = "키" 획득, 구현된 막 전부 키 모으면 홈에서 탈출(엔딩) 가능하게 재구성한다. 개발 단계라 1막 장치 잠금(데코 퀴즈로 아이콘 모아야 열리는 방식)도 이번에 해제한다.

## 확정된 방향 (사용자 승인)

1. **막 내부 흐름 불변.** 장치 3개 → 코드 3자리 → 게이트, 기존 `switchToAct()`/퍼즐 로직 그대로. 게이트 클리어 시 다음 막으로 자동 연결 대신 `actKeys.add(currentAct)` 후 홈 화면(`screen-hub`)으로 페이드 복귀.
2. **탈출 조건은 동적.** `actKeys.size === Object.keys(ACT_HOTSPOTS_MAP).length` (지금 2 — 1·2막만 구현됨). 3막 붙이면 코드 수정 없이 자동 3키 요구로 바뀜. 조건 충족 전엔 홈의 탈출 버튼 비활성.
3. **3막은 스텁.** `ACT_HOTSPOTS_MAP`에 3이 없으므로 홈 카드에서 자동으로 "준비중" 처리(하드코딩 안 함, 맵에 없으면 비활성).
4. **`deviceLocked()`(index.html:752) 무조건 `false`.** 데코 퀴즈·아이콘 트레이 데이터는 유지(보상용), 장치 잠금 조건만 제거.
5. **`continueGame()` 단순화.** 저장된 키만 복원하고 항상 홈으로 복귀 — 막 중간 지점(퍼즐 진행 중 상태) 복원은 포기. 세이브 스키마가 막 하나분 digits/solvedSet만 갖고 있어 다중 막 동시 진행 상태를 못 담기도 함.
6. **재입장 시 재풀이 필요.** 이미 키 받은 막을 홈에서 다시 들어가면 `switchToAct()`가 codeDigits/solvedSet(`gate-ready`)을 초기화하므로 퍼즐을 다시 풀어야 게이트를 다시 볼 수 있음 — 기존에도 있던 동작, 이번 범위에서 안 고침(추후 폴리싱 과제로 남김).
7. **엔딩 화면 문구 전면 개정.** 특정 막(2막) 전용 카피("대사 제어 구역 통과", "CODE B")를 범용 완료 문구로 교체 — 아래 §초안 참고.
8. **아트는 범위 밖.** `asset-harness-hub-ending.md`에 정리된 `assets/backgrounds/hub-bg.png`/`ending-bg.png` 경로만 코드에서 참조해두고, 실제 파일은 안티그래비티로 별도 생성(act3-intro.png 선례와 동일 패턴 — 경로 먼저 박아두고 파일은 나중).

## 데이터 구조 변경

- `actKeys = new Set()` 신설(기존 `actIcons`와 별개). `saveState()`에 `keys:[...actKeys]` 추가, `loadState()`/`continueGame()`에서 복원.
- `ACT_INTRO`(index.html:604)는 기존 유지, 허브 카드가 아트/카피 재사용.
- `NARRATION_MAP = {1: narrationLinesAct1, 2: narrationLinesAct2}`로 `pendingActSwitch` 하드코딩 체이닝 대체.
- `ACT_HOTSPOTS_MAP`(index.html:1928) 키 목록을 "구현된 막" 판정 기준으로 그대로 재사용 — 새 상수 안 만듦.

## 화면/함수 변경

- `screen-hub` 신설(HTML): 막 카드 3개(구현 여부에 따라 활성/비활성) + 탈출 버튼(조건 충족 시만 활성). CSS는 `screen-act-intro`/`act-intro-bg` 패턴 재사용(같은 이중 감쇠 배경 처리), `hub-bg.png` 참조.
- `renderHub()`: 카드 활성 상태(`ACT_HOTSPOTS_MAP`에 존재 여부), 키 획득 뱃지(`actKeys.has(n)`), 탈출 버튼 활성 여부 매 진입 시 갱신.
- 카드 클릭 → `showActIntro(n, ()=>{ currentNarration=NARRATION_MAP[n]; narrIdx=0; pendingActSwitch=n; showNarration(); goToFaded('screen-narration'); })` — 기존 `nextNarration()`의 `switchToAct(pendingActSwitch)` 호출 로직 그대로 재사용.
- `confirmGate()` 재작성: 막 번호 분기 제거, `actKeys.add(currentAct); saveState(); closeModal('gate'); goToFaded('screen-hub'); renderHub();` 로 통일.
- `newGame()`: act1 인트로 직행 대신 `goToFaded('screen-hub')`로 시작 지점 변경.
- `continueGame()`: `(save.keys||[]).forEach(k=>actKeys.add(Number(k)))` 복원 후 `goTo('screen-hub'); renderHub();`.
- `screen-ending` 진입은 홈의 탈출 버튼 클릭 시 직접 `goToFaded('screen-ending')` (내레이션 안 거침). 텍스트는 획득한 키 개수/막 요약으로 갱신.

## 엔딩 카피 초안

- eyebrow: `ALL SECTORS STABLE`
- title: `항상성 회복`
- sub: `세포 X-7의 모든 제어 구역이 정상화되었다.\n호메오의 마지막 기록이 저장된다.` (또는 확보한 막 수에 맞춰 "N개 구역" 형태로 동적 삽입 — 구현 시 결정)
- 본문: "…이걸로 끝이라 생각했나. 아니, 이제 시작이다. 표본 X-7은 안정됐지만, 네가 여기 있었다는 기록은 남는다. …수고했다." (톤: 기존 호메오 캐릭터 — 건조하지만 은근한 인정, 확정 아님 — 구현하면서 실제 화면에 띄워보고 다듬기)

## 범위 밖 (이번에 안 함)

- 3막 실제 룸/퍼즐 구현
- 막 재입장 시 이미 푼 퍼즐 스킵(자동 재게이트)
- 허브/엔딩 배경 아트 실제 생성(안티그래비티 별도 작업)
