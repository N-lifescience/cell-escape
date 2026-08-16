# 에셋 하네스 — 3막(에너지 코어) 퍼즐·퀴즈·엔진 연결

`asset-harness-act3-sprites.md`는 3막 스프라이트(장치 3개, 게이트, decor 6개) 생성/후처리를 이미 완료 상태로 다룬다(체크리스트 전부 `[x]`). **이 문서가 다루는 건 그 다음 단계** — 스프라이트는 있지만 `index.html`에 아직 연결 안 된 3막을 실제로 플레이 가능하게 만드는 작업(퍼즐 로직 P7-P9, decor 퀴즈 3개, 엔진 등록)이다.

## 0. 지금 상태

- `세포와_물질대사_방탈출_기획안.md` §5, §8.5/§8.6에 3막 설계 원안과 리뉴얼 원칙이 있음 — 아래 §2에서 그대로 옮겨왔으니 다시 찾아볼 필요는 없음.
- `index.html`에 3막 엔진 등록이 **비어있음**. 1막/2막과 비교하면 이만큼 빠져있다:
  - `ACT_HOTSPOTS_MAP = { 1: act1Hotspots, 2: act2Hotspots }` — `3: act3Hotspots` 없음. `act3Hotspots` 배열 자체가 없음.
  - `ACT_BG`, `ACT_SPAWN`, `ACT_CODE_LABEL` (모두 약 L2420-2429) — 3번 키 없음.
  - `ACT_WALKABLE_GRID` (약 L2324) — 1/2막처럼 `ACT3_PAINTED_GRID` 손으로 그려서 추가해야 함(§3 참고, 처음엔 전부 0으로 시작해서 에디터로 칠하면 됨).
  - `NARRATION_MAP`(L790)에 `narrationLinesAct3`가 없음 — 없어도 `|| []`로 안 터지긴 하는데, 1/2막처럼 도입부 내레이션 4~5줄 채우는 게 자연스러움.
  - `currentHints()`(L2067)가 `hintsAct2`를 **하드코딩으로 반환** — 3막에 힌트 키오스크(`type:'hint'` hotspot)를 그대로 쓸 거면 이 함수를 `ACT_HINTS[currentAct]` 같은 맵 조회로 바꿔야 함(안 고치면 3막에서도 2막 힌트가 뜸 — 실제 버그이니 반드시 고칠 것).
  - `implementedActs()`(L807, `Object.keys(ACT_HOTSPOTS_MAP)`)가 허브 화면에서 막 잠금/해금 표시 기준 — `ACT_HOTSPOTS_MAP`에 3을 등록하는 순간 허브에 3막이 자동으로 열림.
- **주의**: 이 문서의 실행자가 코드(`index.html`)를 직접 고치는 시점에는, 같은 파일을 사용자나 다른 세션도 동시에 손대고 있을 수 있다. 작업 시작 전에 `index.html`을 새로 읽고, 끝나면 노드 문법체크(§5)까지 반드시 돌릴 것.

## 1. 엔진 패턴 — 2막에서 확립된 것 그대로 따를 것

퍼즐 로직을 새로 설계하지 말고, 2막 P4/P5/P6이 이미 정립한 패턴을 그대로 재사용한다. 상세 구현은 `index.html`에서 검색해서 참고:

- **판정 상태**: `solvedSet.add(id)` + `setDigit(slot, "숫자")` + `checkAllSolved()` + `saveState()` + `refreshHotspots()` — 퍼즐 하나 풀릴 때마다 이 5개 호출이 세트로 따라다님 (`runP4()`, `checkP6()` 등 참고).
- **모달**: `modal-N` id로 `<div class="modal-overlay">` 하나씩, `openModalBase(n)`/`closeModal(n)`으로 열고 닫음. `openPuzzle(id)`(약 L1082-1087, `if(id===N){ renderPN(); }` 분기 나열)에 새 퍼즐 렌더 함수 연결.
- **⚠️ 가장 중요한 제약 (기획안 §8.5/§8.6)**: 슬라이더/게이지류는 **실시간 라이브 피드백을 노출하면 안 됨** — 조작하는 동안 정답과의 거리를 보여주면 시행착오만으로 풀려서 퍼즐이 무의미해진다. P4(활성화에너지)는 "스테퍼로 값만 조정 → 실행 버튼을 눌러야 그 순간 값으로 판정+시각화"로 이 문제를 풀었고, P6(온도-pH)은 "그래프에 눈금을 넣어서 값을 눈으로 읽어 계산 없이 유추 가능하게 하되, 조작 중엔 그래프가 안 바뀌고 실행 버튼을 눌러야 결과가 나오는" 방식으로 풀었다. 3막 퍼즐도 반드시 이 원칙을 지킬 것 — "조작하면 실시간으로 얼마나 가까운지 보여주는" 형태는 전부 반려 대상.
- **피드백 문구**: 정답/오답 각각 색으로 구분(`var(--green)`/`var(--red)`), 오답일 땐 가능하면 방향성 있는 힌트(예: "너무 높다"/"너무 낮다")를 주되 정답 자체는 알려주지 말 것 — P6이 이 문제로 한 번 반려된 적 있음(§8.5 문제의식과 같은 맥락).
- **decor 퀴즈**: `DECOR_QUIZZES`(약 L906) 오브젝트에 `{icon, title, sub, question, options, answer, resultText}` 형식으로 추가, `act3Hotspots`의 해당 decor 항목에 `quiz:true` 붙이면 자동 연결됨(코드 추가 불필요, `openDecorQuiz()`가 id로 조회함). 보상 아이콘은 `ICON_REGISTRY`(L898)에 새 키 추가.
- **교육과정 정확성 필수**: 퀴즈는 2022 개정 고등 생명과학 교과서 용어를 정확히 써야 함. 예: 온도 변화로 인한 효소 활성 저하를 "억제"라고 쓰면 안 됨(그 단어는 저해제 전용) — 이런 식으로 유사 개념과 혼동되는 단어 선택을 특히 조심할 것. 확신 없는 용어는 임의로 쓰지 말고 사용자에게 확인.
- **SDD 워크플로**: 2막 퍼즐도 바로 코드부터 안 쓰고 `docs/superpowers/specs/2026-08-09-act2-puzzles-design.md`(설계 확정) → `docs/superpowers/plans/2026-08-09-act2-puzzles.md`(구현 계획) → 구현 순으로 진행했고, P4는 나중에 `docs/superpowers/specs/2026-08-10-act2-p4-activation-energy-redesign-design.md`로 한 번 더 리뉴얼됐다. 3막도 같은 순서 권장: 먼저 `docs/superpowers/specs/`에 3막 퍼즐 설계 문서를 쓰고, **구체적인 조작 방식(스테퍼냐 드래그냐 그래프냐 등 §2 각 퍼즐의 정확한 인터랙션)은 사용자 승인을 받은 뒤에 구현으로 넘어갈 것** — §2는 교육과정 내용과 기획 의도만 정리한 것이지 최종 인터랙션 스펙이 아니다.

## 2. 이번 막 퍼즐 3개 — 기획 원안 (`기획안` §5 그대로)

| 코드 | 개념 | 판정 방식(원안, 구체 인터랙션은 미확정) | 코드 자릿수 |
|---|---|---|---|
| P7 (`device7-respiration-conveyor`) | 세포호흡 단계: 해당과정→피루브산 산화→TCA회로→산화적 인산화 | 컨베이어 벨트 형태로 각 단계의 반응물/생성물(NADH, FADH₂, CO₂, ATP)을 순서대로 배치 | 각 단계 생성 ATP 총합(이론값 약 32)이 코드 숫자 |
| P8 (`device8-fermentation-valve`) | 발효(젖산발효/알코올발효)와 무산소 호흡 비교 | 산소 없는 상황 제시 → 근육세포/효모 각각 어떤 발효가 일어나는지, 생성물이 무엇인지 매칭 | 생성물(젖산 vs 에탄올+CO₂) 매칭 정답 시 다음 자리 확보 |
| P9 (`device9-photosynthesis-console`) | 광합성(명반응, 캘빈회로) | 엽록체 구조도에서 명반응 장소(틸라코이드)와 캘빈회로 장소(스트로마) 구분, 산소 발생 위치·CO₂ 고정 위치 표시 | 두 반응의 장소를 정확히 표시해야 코드 C 마지막 자릿수 |

교차 연결 아이디어(기획안 원문, 여유 있으면): P7에서 나온 CO₂가 P9의 "원료 투입"으로 다시 쓰이는 연출 — 필수는 아님, 사용자와 상의 후 결정.

## 3. decor 퀴즈 3개 — 초안 (그대로 써도 되고, 교육과정 재확인 후 조정해도 됨)

`asset-harness-act3-sprites.md` §2의 decor 6종 중 3개에 연결. 나머지 3개(`atp-synthase-pod`, `co2-scrubber`, `chloroplast-chamber`는 P9와 겹치니 제외 등)는 2막 패턴처럼 노트(`noteTitle`/`noteText`)만 있는 순수 lore로 남겨도 됨.

```js
'decor-nadh-battery': {
  icon:'electronChain', title:'전자전달 배터리 랙 진단', sub:'QUIZ · 세포호흡과 전자전달계',
  question:'세포호흡의 전자전달계에서 최종 전자 수용체는 무엇인가?',
  options:['산소','이산화탄소','물','포도당'],
  answer:'산소',
  resultText:'전자를 최종적으로 받은 산소는 물이 된다. 배터리 랙 전압이 정상화된다.'
},
'decor-fermentation-tank': {
  icon:'fermentation', title:'무산소 발효 탱크 진단', sub:'QUIZ · 발효의 종류',
  question:'산소가 부족할 때 근육세포에서 일어나는 발효는?',
  options:['젖산 발효','알코올 발효','아세트산 발효','질산 발효'],
  answer:'젖산 발효',
  resultText:'근육세포는 젖산을, 효모는 에탄올과 이산화탄소를 만든다. 탱크 압력이 정상화된다.'
},
'decor-chloroplast-chamber': {
  icon:'thylakoid', title:'엽록체 챔버 진단', sub:'QUIZ · 광합성의 장소',
  question:'광합성 명반응이 일어나는 장소는?',
  options:['틸라코이드','스트로마','미토콘드리아 기질','세포질'],
  answer:'틸라코이드',
  resultText:'틸라코이드에서 물이 분해되며 산소가 발생한다. 캘빈회로는 스트로마에서 일어난다.'
}
```

## 4. 안티그래비티에게 줄 작업 지시 (템플릿)

```
이 저장소(세포 이스케이프 방탈출) 3막 퍼즐·퀴즈·엔진 연결 작업을 진행해줘.
반드시 asset-harness-act3-puzzles-quizzes.md 를 먼저 읽고(§0의 "지금 빠져있는 것"
목록, §1의 엔진 패턴·설계 제약, §2 퍼즐 원안, §3 퀴즈 초안) 그대로 따를 것.
asset-harness-act3-sprites.md 는 스프라이트가 이미 완성돼 있다는 참고용으로만 읽으면 됨
(그 문서의 생성 작업 자체는 이미 끝났음, 다시 생성하지 마라).

1. 먼저 docs/superpowers/specs/ 에 3막 퍼즐 3개(P7/P8/P9)의 구체적 인터랙션
   설계 문서를 쓰고, 사용자 승인을 받은 뒤에 구현으로 넘어갈 것 — §1의
   "라이브 피드백 금지" 제약을 반드시 지키는 구체안으로 설계할 것. 2막 P4/P6
   설계 문서(docs/superpowers/specs/2026-08-09-act2-puzzles-design.md,
   2026-08-10-act2-p4-activation-energy-redesign-design.md)를 형식 참고.
2. 승인된 설계대로 index.html 에 구현: act3Hotspots 배열, ACT_BG/ACT_SPAWN/
   ACT_CODE_LABEL/ACT_HOTSPOTS_MAP 에 3번 항목 추가, ACT3_PAINTED_GRID(처음엔
   전부 "0"으로 채워서 등록 — 실제 모양은 브라우저에서 P키→G키 에디터로
   그려야 하니 사용자에게 안내), narrationLinesAct3 작성 + NARRATION_MAP 등록,
   currentHints()를 act별 맵 조회로 고쳐서 3막도 자기 힌트를 보게 수정.
3. §3 decor 퀴즈 3개를 DECOR_QUIZZES/ICON_REGISTRY 에 추가하고 act3Hotspots
   해당 decor에 quiz:true 붙이기. 문항 정확성이 의심되면 §3 문항을 그대로
   쓰지 말고 사용자에게 재확인.
4. 완료 후 node -e 문법체크 스크립트(README나 최근 커밋 참고)로 <script>
   전체가 파싱되는지 확인하고, 로컬 서버로 띄워서 허브→3막 진입→각 장치
   상호작용까지 브라우저로 직접 확인.
5. 좌표(imgX/imgY/markerX/markerY 등)는 눈대중으로 확정하지 말고 반드시
   브라우저 P키 에디터로 잡을 것 — 이 저장소 전체 원칙.

작업 끝나고 뭘 구현했는지, 어떤 설계 결정을 사용자 승인 없이 임의로 내렸는지
(있다면) 목록으로 알려줘.
```

## 5. 검증

- `node -e` 로 `<script>` 블록 전체를 `new Function()`에 넣어 문법 에러 확인 (이 저장소에서 계속 써온 방법, 별도 테스트 스위트 없음).
- 로컬 서버(`python3 -m http.server`)로 띄워서: 허브에서 3막 진입 가능한지 → 룸 진입 시 배경/스폰 위치 정상인지 → 장치 3개 상호작용되는지 → decor 퀴즈 3개 정상 작동(정답 시 아이콘 획득)하는지 → 퍼즐 3개 다 풀면 코드 C 완성되는지 → 게이트 열리는지 전부 눈으로 확인.

## 6. 완료 체크리스트

- [ ] `docs/superpowers/specs/`에 3막 퍼즐 설계 문서 작성 + 사용자 승인
- [ ] 퍼즐 3개 모두 "조작 중 실시간 피드백 노출" 없음 (§1 제약 확인)
- [ ] `act3Hotspots`, `ACT_BG[3]`, `ACT_SPAWN[3]`, `ACT_CODE_LABEL[3]`, `ACT_HOTSPOTS_MAP[3]` 전부 등록
- [ ] `ACT3_PAINTED_GRID` 등록 + 브라우저 에디터로 실제 걸어다니며 확인
- [ ] `narrationLinesAct3` 작성 + `NARRATION_MAP[3]` 등록
- [ ] `currentHints()`가 act별로 올바른 힌트를 반환하도록 수정
- [ ] decor 퀴즈 3개 연결, 교육과정 용어 정확성 재확인
- [ ] 노드 문법체크 통과
- [ ] 브라우저로 3막 전체 플레이스루 확인 (허브 진입→탈출까지)
