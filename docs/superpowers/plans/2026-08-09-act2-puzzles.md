# 2막 퍼즐 3종 + 멀티액트 엔진 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `index.html`(단일 파일 정적 게임)에 2막(효소·물질대사) 룸과 퍼즐 3개(반응 다이얼/효소 매처/온도-pH 콘솔)를 추가하고, 1막 게이트 통과 시 2막으로 실제로 넘어가는 멀티액트 엔진을 구현한다.

**Architecture:** 기존 엔진(단일 `hotspots`/`codeDigits`/`FLOOR_POLY` 전역 + `openPuzzle(id)` 디스패처 + `solvedSet` + `saveState`)을 act 단위로 스위칭 가능하게 최소 확장한다. `hotspots`/`FLOOR_POLY`/`codeDigits` 등은 그대로 전역 변수로 남기되(기존 함수 전부가 이 이름을 직접 참조하므로), `switchToAct(n)` 함수가 이 전역들을 act2용 데이터로 교체 + 배경/스폰/HUD를 갱신한다. 화면(`#screen-room`, 모달 구조)은 act마다 새로 안 만들고 그대로 재사용 — 배경 이미지와 `hotspots` 내용물만 바뀐다. 3개 퍼즐은 각각 새 모달(`modal-4/5/6`)에 독립 렌더 함수(`renderP4/5/6`)로 구현, `openPuzzle()` 디스패처에 한 줄씩 추가.

**Tech Stack:** 순수 HTML/CSS/vanilla JS, 빌드 없음, 테스트 프레임워크 없음. 검증은 전부 `py -m http.server`로 로컬 서빙 후 브라우저(크롬)로 직접 확인 — 자동화 테스트 대신 각 태스크마다 구체적인 수동/콘솔 검증 절차를 명시한다.

## Global Constraints

- 파일은 오직 `index.html` 하나만 수정한다(자산 파일 경로는 이미 존재하는 `assets/backgrounds/act2-clean-plate.png`, `assets/sprites/decor/*.png`, `assets/sprites/devices/device{4,5,6}-*.png`, `assets/sprites/devices/act2-exit-door.png`를 그대로 참조 — 새로 만들지 않는다).
- `:root` CSS 변수(팔레트 값 자체)는 이번 계획에서 안 바꾼다 — 기존 토큰(`--green`, `--amber`, `--cyan`, `--red`, `--blue`, `--blue-dim`, `--text-dim`, `--line`, `--panel-alt`)만 그대로 사용.
- 기존 함수/전역 이름을 리네이밍할 때는 그 이름을 참조하는 모든 곳을 같은 태스크 안에서 함께 고친다(부분 리네이밍으로 인한 `ReferenceError` 금지).
- 퍼즐 정답 판정 로직은 전부 클릭/입력 즉시 반응(버튼 하나 눌러야 결과 나오는 것 최소화) — 단, 퍼즐4는 스펙상 "실행" 버튼으로 애니메이션 판정하는 게 의도된 디자인이므로 예외.
- 각 퍼즐 클리어 시 반드시: 자릿수 `setDigit(i, "값")` → `solvedSet.add(장치id)` → `checkAllSolved()` → `saveState()` → `refreshHotspots()` 순서로 호출한다(기존 퍼즐1/2/3과 동일 패턴, 순서가 바뀌면 안 됨 — `checkAllSolved()`는 `setDigit` 이후에 호출돼야 그 시점의 `codeDigits`를 정확히 본다).
- 이번 계획 범위 밖: 팔레트 색상 값 변경, `hotspots` 좌표의 최종 확정(태스크 7에서 브라우저로 잡되 정밀도는 추후에도 조정 가능), 3막.

---

### Task 1: 멀티액트 데이터 코어 (act 전환 인프라)

**Files:**
- Modify: `index.html` (HUD 라벨 span, `codeDigits`/`saveState`/`continueGame`, `hotspots`→`act1Hotspots` 리네이밍 + `act2Hotspots` 빈 스텁, `FLOOR_POLY`→`ACT1_FLOOR_POLY` 리네이밍 + `ACT2_FLOOR_POLY` 추가, `buildHotspots()` 멱등성 수정, 신규 `switchToAct(n)`)

**Interfaces:**
- Produces: `let currentAct = 1;` (다른 모든 태스크가 참조), `function switchToAct(actNum)` (Task 2가 게이트 통과 시 호출), `let act2Hotspots` (Task 6가 실제 내용으로 채움).
- Consumes: 없음 (기반 태스크).

- [ ] **Step 1: HUD 코드 라벨에 id 부여**

`index.html` 289번째 줄 근처:
```html
        <div class="code-progress">
          <span style="margin-right:4px;">코드 A</span>
```
를
```html
        <div class="code-progress">
          <span id="code-label" style="margin-right:4px;">코드 A</span>
```
로 바꾼다.

- [ ] **Step 2: `codeDigits`를 재할당 가능하게, `saveState`/`continueGame`에 act 필드 추가**

399~410번째 줄 근처 `saveState`/`loadState`를:
```js
function saveState(){
  localStorage.setItem(SAVE_KEY, JSON.stringify({
    digits: codeDigits, solved: [...solvedSet], act: currentAct
  }));
}
```
로 바꾼다(`act: currentAct` 추가). `loadState`/`clearState`는 그대로 둔다.

466번째 줄 근처:
```js
const codeDigits=[null,null,null];
```
를
```js
let codeDigits=[null,null,null];
let currentAct = 1;
```
로 바꾼다(`const`→`let`, `currentAct` 신규 선언).

436~444번째 줄 근처 `continueGame`을:
```js
function continueGame(){
  const save = loadState();
  if(save){
    if((save.act||1) === 2) switchToAct(2);
    save.digits.forEach((d,i)=>{ if(d!==null) setDigit(i, d, true); });
    save.solved.forEach(id=>solvedSet.add(id));
    checkAllSolved();
  }
  goTo('screen-room');
}
```
로 바꾼다.

- [ ] **Step 3: `hotspots` → `act1Hotspots` 리네이밍 + `act2Hotspots` 빈 스텁**

765번째 줄 근처:
```js
const hotspots = [
```
를
```js
const act1Hotspots = [
```
로 바꾼다(배열 내용물은 그대로, 선언 키워드만 변경). 이 배열이 끝나는 지점(811번째 줄 근처 `];` 바로 뒤, `collisionZones` 선언 앞)에 다음을 추가한다:

```js
// 2막(효소·물질대사) 룸 hotspot 데이터. 태스크 6에서 실제 장치/소품/게이트로 채운다.
// 지금은 switchToAct(2)를 독립적으로 테스트할 수 있도록 빈 배열로 둔다.
let act2Hotspots = [];

let hotspots = act1Hotspots;
```

**주의**: 이 파일 안에서 `hotspots`를 참조하는 기존 코드(`initHotspotGeometry`, `refreshHotspots`, `buildHotspots`, `syncDepthOrder`, `collidesHotspot`, `findNearHotspot`, 에디터의 드래그/휠 핸들러들)는 전부 전역 `hotspots`를 그대로 참조하므로 **수정하지 않는다** — `let hotspots`로 재할당 가능해졌을 뿐, 참조 코드는 그대로 동작한다.

- [ ] **Step 4: `FLOOR_POLY` → `ACT1_FLOOR_POLY` 리네이밍 + `ACT2_FLOOR_POLY` 추가**

878~884번째 줄 근처:
```js
const FLOOR_POLY = [
  {x:42.5, y:34.0}, // back corner (where walls meet floor)
  {x:100.0, y:59.0}, // right corner
  {x:100.0, y:88.0}, // extended along the right wall so the door area (now cleared) is reachable
  {x:52.5, y:99.0}, // front corner (nearest camera)
  {x:0.0,  y:59.0}  // left corner
];
```
를
```js
const ACT1_FLOOR_POLY = [
  {x:42.5, y:34.0}, // back corner (where walls meet floor)
  {x:100.0, y:59.0}, // right corner
  {x:100.0, y:88.0}, // extended along the right wall so the door area (now cleared) is reachable
  {x:52.5, y:99.0}, // front corner (nearest camera)
  {x:0.0,  y:59.0}  // left corner
];
// 2막 배경(act2-clean-plate.png)의 바닥 경계 근사치. scripts/fix-act2-void-clean.ps1에
// 하드코딩된 방 경계 방정식(px 기준)을 %로 환산한 값 — 실측 아님, 태스크 7에서
// 브라우저로 실제 걸어보며 보정한다. back-right 코너({x:100,y:20.0})는 원본 스크립트에
// 대응 데이터가 없어 눈대중 추정치.
const ACT2_FLOOR_POLY = [
  {x:31.3, y:0.0},
  {x:100.0, y:20.0},
  {x:100.0, y:82.0},
  {x:50.0, y:100.0},
  {x:0.0,  y:71.6},
  {x:0.0,  y:36.5}
];
let FLOOR_POLY = ACT1_FLOOR_POLY;
```
로 바꾼다.

- [ ] **Step 5: `buildHotspots()` 멱등성 수정 (act 전환 시 재호출 가능하게)**

933~973번째 줄 근처 `buildHotspots()` 시작부:
```js
function buildHotspots(){
  const viewport = document.getElementById('room-viewport');
  hotspots.forEach(h=>{
```
를
```js
function buildHotspots(){
  const viewport = document.getElementById('room-viewport');
  viewport.querySelectorAll('.hotspot, .prop-sprite, .exit-sign').forEach(el=>el.remove());
  hotspots.forEach(h=>{
```
로 바꾼다(한 줄 추가 — act 전환 시 이전 act의 마커/스프라이트/EXIT 표지판을 지우고 새로 그림).

- [ ] **Step 6: `switchToAct(n)` 추가**

`buildHotspots()` 함수 정의 바로 뒤(972~973번째 줄 근처, `refreshHotspots();\n}` 다음)에 추가:

```js
const ACT_BG = {
  1: 'assets/backgrounds/act1-clean-plate.png',
  2: 'assets/backgrounds/act2-clean-plate.png'
};
const ACT_SPAWN = {
  1: {x:55, y:78},
  2: {x:50, y:80} // 태스크 7에서 실제 걸어보고 조정
};
const ACT_FLOOR_POLY_MAP = { 1: ACT1_FLOOR_POLY, 2: ACT2_FLOOR_POLY };
const ACT_HOTSPOTS_MAP = { 1: act1Hotspots, 2: act2Hotspots };
const ACT_CODE_LABEL = { 1: '코드 A', 2: '코드 B' };

function switchToAct(n){
  currentAct = n;
  hotspots = ACT_HOTSPOTS_MAP[n];
  FLOOR_POLY = ACT_FLOOR_POLY_MAP[n];
  initHotspotGeometry();
  document.getElementById('room-viewport').style.backgroundImage = `url('${ACT_BG[n]}')`;
  player.x = ACT_SPAWN[n].x;
  player.y = ACT_SPAWN[n].y;
  codeDigits = [null, null, null];
  for(let i=0; i<3; i++){
    const el = document.getElementById('digit-'+i);
    el.textContent = '_';
    el.classList.remove('filled');
  }
  document.getElementById('code-label').textContent = ACT_CODE_LABEL[n];
  solvedSet.delete('gate-ready');
  buildHotspots();
  saveState();
}
```

- [ ] **Step 7: 로컬 서버로 회귀 확인 + 콘솔로 act 전환 확인**

`py -m http.server` 실행 후 브라우저로 `http://localhost:8000/`(포트는 실제 뜬 값) 접속.

1. "처음부터" → 나레이션 넘기기 → 방 화면 진입. 기존 1막이 그대로 동작하는지 확인(플레이어 이동, 장치 3개 마커, 상호작용) — **회귀 없어야 함**.
2. 브라우저 콘솔에서 `switchToAct(2)` 실행. 확인 항목:
   - 배경이 `act2-clean-plate.png`로 바뀜
   - 코드 HUD가 `_ _ _`로 리셋되고 라벨이 "코드 B"로 바뀜
   - 플레이어가 새 스폰 위치로 이동, 방향키로 계속 움직여지고 화면 밖으로 안 나감(바닥 폴리곤 안에서 클램프됨 — `ACT2_FLOOR_POLY`가 대략적이라 완벽하지 않아도 됨, 태스크 7에서 보정)
   - 장치/소품 마커는 아직 없음(빈 `act2Hotspots`라 정상)
3. 콘솔에서 `switchToAct(1)` 실행 — 1막 배경/HUD("코드 A")/장치 마커가 정확히 원래대로 복원되는지 확인.
4. `localStorage.getItem('cellEscapeSave_v1')`로 저장 데이터에 `"act":1`(또는 2) 필드가 포함되는지 확인.

- [ ] **Step 8: 커밋**

```bash
git add index.html
git commit -m "feat: add multi-act switching infra (hotspots/floor-poly/code-hud per act)"
```

---

### Task 2: 게이트 통과 → 2막 나레이션 → 2막 룸 전환 플로우

**Files:**
- Modify: `index.html` (`narrationLines`, `showNarration`/`nextNarration`, `confirmGate`, 타이틀/엔딩 화면 문구)

**Interfaces:**
- Consumes: `switchToAct(n)`, `currentAct` (Task 1).
- Produces: 실제 플레이로 도달 가능한 1막→2막 전환(콘솔 없이).

- [ ] **Step 1: 나레이션 배열을 act별로 분리 + 재생 로직 일반화**

418~427번째 줄 근처:
```js
const narrationLines = [
  "경고. 표본 세포 X-7 항상성 지수 임계치 이하로 하강.\n삼투압 불안정, 물질대사 속도 저하, ATP 생산량 부족.",
  "…나는 호메오. 이 세포의 관리 체계다.\n너는 초소형화 사고로 이 안에 들어왔다. 계획된 방문이 아니었겠지.",
  "이동 방법은 방향키 또는 WASD. 장치 앞에 서면 상호작용 표시가 뜬다.\nE, 또는 Space. …이런 것까지 녹음해 둔 게 우습군. 그래도 해 두겠다.",
  "탈출로는 하나. 세포막의 통로뿐이다.\n하지만 그 전에, 이 구역의 세 장치를 정상화해야 한다.",
  "구성물질, 소기관의 경로, 그리고 물질의 이동 원리.\n네가 이 셋을 증명하면, 통로가 반응할 것이다."
];
let narrIdx=0;
function showNarration(){ document.getElementById('narration-text').textContent = narrationLines[narrIdx]; }
function nextNarration(){ narrIdx++; if(narrIdx>=narrationLines.length){ goTo('screen-room'); return; } showNarration(); }
```
를
```js
const narrationLinesAct1 = [
  "경고. 표본 세포 X-7 항상성 지수 임계치 이하로 하강.\n삼투압 불안정, 물질대사 속도 저하, ATP 생산량 부족.",
  "…나는 호메오. 이 세포의 관리 체계다.\n너는 초소형화 사고로 이 안에 들어왔다. 계획된 방문이 아니었겠지.",
  "이동 방법은 방향키 또는 WASD. 장치 앞에 서면 상호작용 표시가 뜬다.\nE, 또는 Space. …이런 것까지 녹음해 둔 게 우습군. 그래도 해 두겠다.",
  "탈출로는 하나. 세포막의 통로뿐이다.\n하지만 그 전에, 이 구역의 세 장치를 정상화해야 한다.",
  "구성물질, 소기관의 경로, 그리고 물질의 이동 원리.\n네가 이 셋을 증명하면, 통로가 반응할 것이다."
];
const narrationLinesAct2 = [
  "…물질대사 속도 저하 지속. 반응 촉매 실효, 효소 특이성 오류, 항상성 붕괴 확인.",
  "이 구역은 대사 제어 구역이다. 다음 통로는 물질대사가 정상화돼야 열린다.",
  "정상화할 장치는 셋. 반응 속도, 효소의 특이성, 그리고 온도와 pH.",
  "증명해라. 대사가 되살아나면, 다음 통로가 열린다."
];
let currentNarration = narrationLinesAct1;
let pendingActSwitch = null;
let narrIdx=0;
function showNarration(){ document.getElementById('narration-text').textContent = currentNarration[narrIdx]; }
function nextNarration(){
  narrIdx++;
  if(narrIdx>=currentNarration.length){
    if(pendingActSwitch){ switchToAct(pendingActSwitch); pendingActSwitch=null; }
    goTo('screen-room');
    return;
  }
  showNarration();
}
```

- [ ] **Step 2: `newGame()`이 `currentNarration`을 명시적으로 act1로 초기화**

430~435번째 줄 근처:
```js
function newGame(){
  clearState();
  narrIdx = 0;
  showNarration();
  goTo('screen-narration');
}
```
를
```js
function newGame(){
  clearState();
  currentNarration = narrationLinesAct1;
  narrIdx = 0;
  showNarration();
  goTo('screen-narration');
}
```
로 바꾼다.

- [ ] **Step 3: `confirmGate()` act 분기**

743~748번째 줄 근처:
```js
function confirmGate(){
  closeModal('gate');
  clearState();
  document.getElementById('ending-code').textContent="CODE A · "+codeDigits.join(" · ");
  goTo('screen-ending');
}
```
를
```js
function confirmGate(){
  closeModal('gate');
  if(currentAct===1){
    currentNarration = narrationLinesAct2;
    narrIdx = 0;
    pendingActSwitch = 2;
    showNarration();
    goTo('screen-narration');
  } else {
    clearState();
    document.getElementById('ending-code').textContent="CODE B · "+codeDigits.join(" · ");
    goTo('screen-ending');
  }
}
```
로 바꾼다.

- [ ] **Step 4: 타이틀/엔딩 화면 문구를 act 중립적으로 수정**

257번째 줄 근처:
```html
      <p class="title-sub">항상성 붕괴 — 1막 · 막 관문</p>
```
를
```html
      <p class="title-sub">항상성 붕괴</p>
```
로 바꾼다.

318번째 줄 근처 엔딩 화면 본문:
```html
      <p class="title-sub" style="max-width:420px;line-height:1.7;">항상성이 부분적으로 복원되었다. 세포외유출 경로가 열리며 다음 구역 —
        <span style="color:var(--blue)">대사 제어반</span> — 으로 연결된다.</p>
```
를
```html
      <p class="title-sub" style="max-width:420px;line-height:1.7;">물질대사가 정상화되며 항상성이 회복되었다.<br>이 구역 너머는 아직 기록되지 않았다.</p>
```
로 바꾼다.

- [ ] **Step 5: 브라우저로 전체 플로우 확인**

`py -m http.server`로 서빙, 브라우저 접속 → "처음부터" → 나레이션 5줄 넘기기 → 방 진입. 콘솔에서 1막 3장치를 강제로 클리어:
```js
setDigit(0,"7"); setDigit(1,"4"); setDigit(2,"2");
solvedSet.add(1); solvedSet.add(2); solvedSet.add(3);
checkAllSolved(); saveState(); refreshHotspots();
```
탈출문으로 걸어가 `E`로 상호작용 → 게이트 코드 모달 뜨는지 확인 → "게이트 해제" 클릭 → **나레이션 화면으로 돌아가며 2막 대사 4줄이 나오는지 확인** → 마지막 줄 넘기면 방 화면이 2막 배경(`act2-clean-plate.png`)으로 바뀌고 HUD가 "코드 B / _ _ _"로 리셋되는지 확인.

- [ ] **Step 6: 커밋**

```bash
git add index.html
git commit -m "feat: wire act1 gate completion into act2 narration and room transition"
```

---

### Task 3: 퍼즐4 — 반응 다이얼 (활성화 에너지·촉매작용)

**Files:**
- Modify: `index.html` (CSS 추가, `modal-4` HTML 추가, JS `renderP4`/`runP4` 등 추가, `openPuzzle()`에 id===4 분기 추가)

**Interfaces:**
- Consumes: `setDigit`, `solvedSet`, `checkAllSolved`, `saveState`, `refreshHotspots` (기존 전역 함수, 변경 없음).
- Produces: `renderP4()` (Task 6가 device4 hotspot 클릭 시 `openPuzzle(4)`로 간접 호출).

- [ ] **Step 1: CSS 추가**

`.p2-progress{...}` 규칙 다음(237번째 줄 근처, `.p2-particle` 앞) 아무 곳에 추가:
```css
  .p4-energy-wrap{margin-bottom:12px;}
  .p4-barrier{position:relative;height:64px;border:1px solid var(--line);border-radius:4px 4px 0 0;
    background:#0c1120;display:flex;align-items:flex-end;justify-content:center;overflow:hidden;}
  .p4-barrier-fill{width:36%;background:linear-gradient(180deg,var(--amber),var(--red));transition:height .3s ease;}
  .p4-track{position:relative;height:34px;border:1px solid var(--line);border-top:none;border-radius:0 0 4px 4px;
    background:#0c1120;display:flex;align-items:center;justify-content:space-between;padding:0 10px;}
  .p4-track-label{font-family:var(--mono);font-size:10px;color:var(--text-dim);}
  .p4-particle{position:absolute;left:12%;top:50%;width:10px;height:10px;margin-top:-5px;border-radius:50%;
    background:var(--cyan);box-shadow:0 0 8px rgba(91,227,238,0.85);}
  .p4-particle.moving{transition:left 1.4s ease-in-out;}
  .p4-row{display:flex;align-items:center;gap:10px;margin-bottom:10px;}
  .p4-row-label{font-family:var(--mono);font-size:11px;color:var(--text-dim);width:44px;flex:none;}
  .p4-row input[type=range]{flex:1;}
  .p4-conc-readout{font-family:var(--mono);font-size:12px;color:var(--cyan);width:28px;text-align:right;}
  .choice-btn.selected{border-color:var(--blue);background:#141d33;box-shadow:0 0 0 1px var(--blue) inset;}
```

- [ ] **Step 2: `modal-4` HTML 추가**

`modal-3`의 `</div></div>` 닫는 태그(373번째 줄 근처) 바로 뒤, `modal-note` 앞에 추가:
```html
    <div class="modal-overlay" id="modal-4"><div class="modal">
      <button class="modal-close" onclick="closeModal(4)">✕</button>
      <h3>반응 다이얼</h3><div class="modal-sub">PUZZLE 4 · 활성화 에너지와 촉매작용</div>
      <div class="clue-box">촉매는 활성화 에너지 장벽을 낮춰 반응속도를 높인다. 알맞은 촉매와 농도를 골라 반응물이 언덕을 넘게 하라.</div>
      <div class="p4-energy-wrap">
        <div class="p4-barrier"><div class="p4-barrier-fill" id="p4-barrier-fill"></div></div>
        <div class="p4-track">
          <span class="p4-track-label">반응물</span>
          <div class="p4-particle" id="p4-particle"></div>
          <span class="p4-track-label">생성물</span>
        </div>
      </div>
      <div class="p4-row">
        <span class="p4-row-label">촉매</span>
        <div class="choice-grid" id="p4-catalyst-grid" style="grid-template-columns:1fr 1fr 1fr;flex:1;"></div>
      </div>
      <div class="p4-row">
        <span class="p4-row-label">농도</span>
        <input type="range" id="p4-conc-slider" min="0" max="100" value="50">
        <span class="p4-conc-readout" id="p4-conc-readout">50</span>
      </div>
      <div class="osmo-run-row">
        <button class="btn ghost" id="p4-run-btn" onclick="runP4()">실행</button>
        <div class="feedback" id="p4-observe"></div>
      </div>
      <div class="feedback" id="p4-feedback"></div>
    </div></div>
```

- [ ] **Step 3: JS 로직 추가**

`/* ============ puzzle 3 ============ */` 블록이 끝나는 지점(721번째 줄 근처, `checkP3()` 함수 닫는 `}` 다음) 바로 뒤에 추가:
```js
/* ============ puzzle 4 ============ */
const P4_CATALYSTS = [
  {id:'none', label:'무촉매'},
  {id:'wrong', label:'무기 촉매(부적합)'},
  {id:'correct', label:'효소(정답)'}
];
const P4_CONC_MIN=40, P4_CONC_MAX=70, P4_DENATURE=90;
let p4Catalyst=null, p4Conc=50, p4Solved=false, p4Running=false;
function p4BarrierHeightPx(){
  if(p4Catalyst==='correct'){
    if(p4Conc>=P4_DENATURE) return 56;
    if(p4Conc>=P4_CONC_MIN && p4Conc<=P4_CONC_MAX) return 8+48*0.15;
    return 8+48*0.55;
  }
  if(p4Catalyst==='wrong') return 8+48*0.75;
  return 8+48*1.0;
}
function drawP4Barrier(){
  document.getElementById('p4-barrier-fill').style.height = p4BarrierHeightPx()+'px';
}
function renderP4(){
  p4Catalyst=null; p4Conc=50; p4Solved=false; p4Running=false;
  document.getElementById('p4-feedback').textContent='';
  document.getElementById('p4-observe').textContent='';
  document.getElementById('p4-conc-slider').value=50;
  document.getElementById('p4-conc-readout').textContent='50';
  document.getElementById('p4-conc-slider').disabled=false;
  const grid=document.getElementById('p4-catalyst-grid'); grid.innerHTML='';
  P4_CATALYSTS.forEach(c=>{
    const b=document.createElement('button');
    b.className='choice-btn'; b.textContent=c.label;
    b.onclick=()=>{ p4Catalyst=c.id; renderP4CatalystUI(); drawP4Barrier(); };
    grid.appendChild(b);
  });
  const particle=document.getElementById('p4-particle');
  particle.className='p4-particle'; particle.style.left='12%';
  document.getElementById('p4-run-btn').disabled=false;
  drawP4Barrier();
}
function renderP4CatalystUI(){
  document.querySelectorAll('#p4-catalyst-grid .choice-btn').forEach((b,i)=>{
    b.classList.toggle('selected', P4_CATALYSTS[i].id===p4Catalyst);
  });
}
function runP4(){
  if(p4Running || p4Solved) return;
  if(!p4Catalyst){
    document.getElementById('p4-feedback').innerHTML='<span style="color:var(--text-dim)">촉매를 먼저 선택하라.</span>';
    return;
  }
  p4Running=true;
  document.getElementById('p4-run-btn').disabled=true;
  document.getElementById('p4-observe').textContent='';
  const particle=document.getElementById('p4-particle');
  const denatured = p4Catalyst==='correct' && p4Conc>=P4_DENATURE;
  const success = p4Catalyst==='correct' && p4Conc>=P4_CONC_MIN && p4Conc<=P4_CONC_MAX;
  particle.classList.add('moving');
  if(denatured){
    document.getElementById('p4-observe').innerHTML='<span style="color:var(--red)">효소가 변성되었다 — 촉매 기능 상실.</span>';
    particle.style.left='45%';
    setTimeout(()=>{
      particle.classList.remove('moving'); particle.style.left='12%';
      p4Running=false; document.getElementById('p4-run-btn').disabled=false;
    }, 1400);
    return;
  }
  particle.style.left = success ? '84%' : '45%';
  setTimeout(()=>{
    particle.classList.remove('moving');
    p4Running=false;
    if(success){
      p4Solved=true;
      document.getElementById('p4-observe').innerHTML='<span style="color:var(--green)">반응물이 활성화 에너지 장벽을 넘었다.</span>';
      document.getElementById('p4-feedback').innerHTML='<span style="color:var(--green)">✓ 촉매작용 정상화. 코드 B 첫째 자리 확보: 3</span>';
      setDigit(0,"3"); solvedSet.add(4); checkAllSolved(); saveState(); refreshHotspots();
      document.getElementById('p4-run-btn').disabled=true;
      document.getElementById('p4-conc-slider').disabled=true;
    } else {
      document.getElementById('p4-observe').innerHTML='<span style="color:var(--red)">반응물이 언덕을 넘지 못하고 되돌아갔다.</span>';
      particle.classList.add('moving');
      particle.style.left='12%';
      setTimeout(()=>particle.classList.remove('moving'), 500);
      document.getElementById('p4-run-btn').disabled=false;
    }
  }, 1400);
  document.getElementById('p4-conc-slider').oninput=(e)=>{
    p4Conc = +e.target.value;
    document.getElementById('p4-conc-readout').textContent = p4Conc;
    drawP4Barrier();
  };
}
```

**주의**: `p4-conc-slider`의 `oninput` 바인딩이 `runP4()` 안쪽에 있으면 최초 렌더 시점엔 슬라이더가 아직 안 움직여도 되지만, 매 `renderP4()` 호출마다도 새로 바인딩돼야 값이 반영된다 — `renderP4()` 끝부분에도 동일한 `oninput` 바인딩 한 줄을 추가한다:
```js
  document.getElementById('p4-conc-slider').oninput=(e)=>{
    p4Conc = +e.target.value;
    document.getElementById('p4-conc-readout').textContent = p4Conc;
    drawP4Barrier();
  };
```
(위 `renderP4()` 함수 본문, `drawP4Barrier();` 호출 직전에 추가.)

- [ ] **Step 4: `openPuzzle()`에 분기 추가**

489~494번째 줄 근처:
```js
function openPuzzle(id){
  openModalBase(id);
  if(id===1){ p1Selected=null; p1MatchedCount=0; p1MatchedClue=[false,false,false,false]; renderP1(); }
  if(id===2){ resetSeq(); }
  if(id===3){ renderP3(); }
}
```
를
```js
function openPuzzle(id){
  openModalBase(id);
  if(id===1){ p1Selected=null; p1MatchedCount=0; p1MatchedClue=[false,false,false,false]; renderP1(); }
  if(id===2){ resetSeq(); }
  if(id===3){ renderP3(); }
  if(id===4){ renderP4(); }
}
```
로 바꾼다.

- [ ] **Step 5: 브라우저 콘솔로 독립 검증**

`py -m http.server`로 서빙, 아무 화면에서나(방 화면 진입 후) 콘솔에서 `openPuzzle(4)` 실행 — device4 hotspot이 아직 방에 없어도 모달은 뜬다(모달은 room hotspot과 독립적으로 열 수 있음).
1. 무촉매로 "실행" → 파티클이 살짝만 움직이다 되돌아오는지, "언덕을 넘지 못하고" 메시지 뜨는지 확인.
2. 정답 효소 + 농도 50(기본값, 40~70 구간) → "실행" → 파티클이 오른쪽 끝까지 이동, "코드 B 첫째 자리 확보: 3" 메시지 뜨고 `codeDigits[0]==='3'`인지 콘솔에서 확인.
3. 다시 `openPuzzle(4)` 호출해 리셋되는지, 정답 효소+농도 95(변성 구간)로 "실행" 시 "변성" 경고가 뜨는지 확인.

- [ ] **Step 6: 커밋**

```bash
git add index.html
git commit -m "feat: implement puzzle4 reaction dial (activation energy / catalyst)"
```

---

### Task 4: 퍼즐5 — 효소 매처 (효소-기질 특이성)

**Files:**
- Modify: `index.html` (CSS 추가, `modal-5` HTML 추가, JS `renderP5` 등 추가, `openPuzzle()`에 id===5 분기 추가)

**Interfaces:**
- Consumes: `setDigit`, `solvedSet`, `checkAllSolved`, `saveState`, `refreshHotspots`.
- Produces: `renderP5()`.

- [ ] **Step 1: CSS 추가**

Task 3에서 추가한 `.p4-*` CSS 블록 바로 뒤에 추가:
```css
  .p5-shape{display:inline-block;width:28px;height:28px;background:var(--blue);flex:none;vertical-align:middle;}
  .p5-shape-outline{background:transparent;border:2px solid var(--blue-dim);width:24px;height:24px;}
  .match-card.matched .p5-shape-outline{border-color:var(--green);}
  .match-card.selected .p5-shape-outline{border-color:var(--cyan);}
```

- [ ] **Step 2: `modal-5` HTML 추가**

`modal-4`의 `</div></div>` 바로 뒤에 추가:
```html
    <div class="modal-overlay" id="modal-5"><div class="modal">
      <button class="modal-close" onclick="closeModal(5)">✕</button>
      <h3>효소 매처</h3><div class="modal-sub">PUZZLE 5 · 효소-기질 특이성</div>
      <div class="clue-box">활성부위를 클릭한 뒤, 모양이 정확히 맞는 기질을 선택하라 — 자물쇠-열쇠 모델처럼 하나의 기질만 들어맞는다.</div>
      <div class="match-clues" id="p5-sites"></div>
      <div class="match-answers" id="p5-substrates"></div>
      <div class="feedback" id="p5-feedback"></div>
      <div class="progress-note" id="p5-progress"></div>
    </div></div>
```

- [ ] **Step 3: JS 로직 추가**

Task 3에서 추가한 `/* ============ puzzle 4 ============ */` 블록 바로 뒤에 추가:
```js
/* ============ puzzle 5 ============ */
const p5Sites=[
  {id:'site-a', shape:'tri'},
  {id:'site-b', shape:'notch'},
  {id:'site-c', shape:'hex'}
];
const p5Substrates=[
  {id:'sub-1', shape:'tri'},
  {id:'sub-2', shape:'notch'},
  {id:'sub-3', shape:'hex'},
  {id:'sub-4', shape:'tri-mirror'},
  {id:'sub-5', shape:'square'}
];
const P5_SHAPE_CLIP={
  tri:'polygon(50% 0%,100% 100%,0% 100%)',
  'tri-mirror':'polygon(50% 100%,100% 0%,0% 0%)',
  notch:'polygon(0% 0%,100% 0%,100% 60%,60% 60%,60% 100%,40% 100%,40% 60%,0% 60%)',
  hex:'polygon(25% 0%,75% 0%,100% 50%,75% 100%,25% 100%,0% 50%)',
  square:'polygon(0% 0%,100% 0%,100% 100%,0% 100%)'
};
let p5Selected=null, p5Matched={};
function renderP5(){
  p5Selected=null; p5Matched={};
  document.getElementById('p5-feedback').textContent='';
  renderP5Sites(); renderP5Substrates();
  document.getElementById('p5-progress').textContent='0 / '+p5Sites.length;
}
function renderP5Sites(){
  const wrap=document.getElementById('p5-sites'); wrap.innerHTML='';
  p5Sites.forEach(s=>{
    const matched = p5Matched[s.id];
    const b=document.createElement('button');
    b.className='match-card'+(matched?' matched':'')+(p5Selected===s.id?' selected':'');
    b.disabled=!!matched;
    b.innerHTML=`<span class="p5-shape p5-shape-outline" style="clip-path:${P5_SHAPE_CLIP[s.shape]}"></span>`;
    b.onclick=()=>{ p5Selected=s.id; renderP5Sites(); };
    wrap.appendChild(b);
  });
}
function renderP5Substrates(){
  const wrap=document.getElementById('p5-substrates'); wrap.innerHTML='';
  const usedSubs = new Set(Object.values(p5Matched));
  p5Substrates.forEach(sub=>{
    const b=document.createElement('button');
    b.className='match-chip'+(usedSubs.has(sub.id)?' used':'');
    b.disabled=usedSubs.has(sub.id);
    b.innerHTML=`<span class="p5-shape" style="clip-path:${P5_SHAPE_CLIP[sub.shape]}"></span>`;
    b.onclick=()=>{
      if(!p5Selected){
        document.getElementById('p5-feedback').innerHTML='<span style="color:var(--text-dim)">먼저 활성부위를 선택하라.</span>';
        return;
      }
      const site=p5Sites.find(s=>s.id===p5Selected);
      if(sub.shape===site.shape){
        p5Matched[p5Selected]=sub.id;
        p5Selected=null;
        document.getElementById('p5-feedback').innerHTML='<span style="color:var(--green)">결합 성공.</span>';
        renderP5Sites(); renderP5Substrates();
        document.getElementById('p5-progress').textContent=Object.keys(p5Matched).length+' / '+p5Sites.length;
        if(Object.keys(p5Matched).length===p5Sites.length){
          document.getElementById('p5-feedback').innerHTML='<span style="color:var(--green)">✓ 효소-기질 특이성 증명. 코드 B 둘째 자리 확보: 5</span>';
          setDigit(1,"5"); solvedSet.add(5); checkAllSolved(); saveState(); refreshHotspots();
        }
      } else {
        b.classList.add('wrong-flash');
        document.getElementById('p5-feedback').innerHTML='<span style="color:var(--red)">모양이 맞지 않는다.</span>';
        setTimeout(()=>b.classList.remove('wrong-flash'), 400);
      }
    };
    wrap.appendChild(b);
  });
}
```

- [ ] **Step 4: `openPuzzle()`에 분기 추가**

Task 3이 추가한 `if(id===4){ renderP4(); }` 다음 줄에 추가:
```js
  if(id===5){ renderP5(); }
```

- [ ] **Step 5: 브라우저 콘솔로 독립 검증**

콘솔에서 `openPuzzle(5)` 실행.
1. 활성부위 하나 안 고르고 기질 클릭 → "먼저 활성부위를 선택하라" 메시지 확인.
2. `site-a`(삼각형) 선택 후 `sub-4`(거울상 삼각형, 오답) 클릭 → 빨간 흔들림 + "모양이 맞지 않는다" 확인, 매칭 상태 변화 없음(재시도 가능) 확인.
3. `site-a` → `sub-1`(정답) 클릭 → 결합 성공, 카드가 `matched` 표시로 바뀌는지 확인.
4. 나머지 두 쌍도 정답으로 맞춰 3/3 완료 → "코드 B 둘째 자리 확보: 5" 메시지 + `codeDigits[1]==='5'` 확인.

- [ ] **Step 6: 커밋**

```bash
git add index.html
git commit -m "feat: implement puzzle5 enzyme matcher (substrate specificity)"
```

---

### Task 5: 퍼즐6 — 온도-pH 콘솔 (최적 온도·pH)

**Files:**
- Modify: `index.html` (CSS 추가, `modal-6` HTML 추가, JS `renderP6` 등 추가, `openPuzzle()`에 id===6 분기 추가)

**Interfaces:**
- Consumes: `setDigit`, `solvedSet`, `checkAllSolved`, `saveState`, `refreshHotspots`.
- Produces: `renderP6()`.

- [ ] **Step 1: CSS 추가**

Task 4에서 추가한 `.p5-*` CSS 블록 바로 뒤에 추가:
```css
  .p6-row{display:flex;align-items:center;gap:10px;margin-bottom:10px;}
  .p6-row-label{font-family:var(--mono);font-size:11px;color:var(--text-dim);width:70px;flex:none;}
  .p6-row input[type=range]{flex:1;}
  .p6-readout{font-family:var(--mono);font-size:12px;color:var(--cyan);width:36px;text-align:right;}
  .p6-gauge-wrap{display:flex;align-items:center;gap:10px;margin-bottom:10px;}
  .p6-gauge{flex:1;height:14px;border:1px solid var(--line);border-radius:7px;overflow:hidden;background:#0c1120;}
  .p6-gauge-fill{height:100%;width:0%;background:linear-gradient(90deg,var(--red),var(--amber),var(--green));transition:width .15s ease;}
  .p6-gauge-label{font-family:var(--mono);font-size:11px;color:var(--text-dim);width:88px;text-align:right;flex:none;}
```

- [ ] **Step 2: `modal-6` HTML 추가**

`modal-5`의 `</div></div>` 바로 뒤에 추가:
```html
    <div class="modal-overlay" id="modal-6"><div class="modal">
      <button class="modal-close" onclick="closeModal(6)">✕</button>
      <h3>온도-pH 콘솔</h3><div class="modal-sub">PUZZLE 6 · 최적 온도와 pH</div>
      <div class="clue-box">효소 활성은 온도·pH에 따라 종 모양 곡선을 그린다. 두 슬라이더를 조절해 활성도를 최대로 끌어올린 뒤 확정하라.</div>
      <div class="p6-row">
        <span class="p6-row-label">온도 (℃)</span>
        <input type="range" id="p6-temp-slider" min="0" max="100" value="20">
        <span class="p6-readout" id="p6-temp-readout">20</span>
      </div>
      <div class="p6-row">
        <span class="p6-row-label">pH</span>
        <input type="range" id="p6-ph-slider" min="0" max="140" value="70">
        <span class="p6-readout" id="p6-ph-readout">7.0</span>
      </div>
      <div class="p6-gauge-wrap">
        <div class="p6-gauge"><div class="p6-gauge-fill" id="p6-gauge-fill"></div></div>
        <span class="p6-gauge-label" id="p6-gauge-label">활성도 0%</span>
      </div>
      <div class="feedback" id="p6-warn"></div>
      <div class="osmo-run-row">
        <button class="btn ghost" id="p6-confirm-btn" onclick="checkP6()" disabled>확정</button>
        <div class="feedback" id="p6-feedback"></div>
      </div>
    </div></div>
```

- [ ] **Step 3: JS 로직 추가**

Task 4에서 추가한 `/* ============ puzzle 5 ============ */` 블록 바로 뒤에 추가:
```js
/* ============ puzzle 6 ============ */
const P6_OPT_TEMP=37, P6_TEMP_TOL=8;
const P6_OPT_PH=7.4, P6_PH_TOL=1.2;
const P6_THRESHOLD=90;
let p6Temp=20, p6Ph=7.0, p6Solved=false;
function bellCurve(value, optimal, tolerance){ const d=(value-optimal)/tolerance; return Math.exp(-(d*d)); }
function p6Activity(){ return bellCurve(p6Temp,P6_OPT_TEMP,P6_TEMP_TOL)*bellCurve(p6Ph,P6_OPT_PH,P6_PH_TOL)*100; }
function renderP6(){
  p6Temp=20; p6Ph=7.0; p6Solved=false;
  document.getElementById('p6-temp-slider').value=20;
  document.getElementById('p6-ph-slider').value=70;
  document.getElementById('p6-temp-slider').disabled=false;
  document.getElementById('p6-ph-slider').disabled=false;
  document.getElementById('p6-temp-readout').textContent='20';
  document.getElementById('p6-ph-readout').textContent='7.0';
  document.getElementById('p6-feedback').textContent='';
  document.getElementById('p6-confirm-btn').disabled=true;
  document.getElementById('p6-temp-slider').oninput=(e)=>{
    p6Temp=+e.target.value;
    document.getElementById('p6-temp-readout').textContent=p6Temp;
    updateP6Gauge();
  };
  document.getElementById('p6-ph-slider').oninput=(e)=>{
    p6Ph=(+e.target.value)/10;
    document.getElementById('p6-ph-readout').textContent=p6Ph.toFixed(1);
    updateP6Gauge();
  };
  updateP6Gauge();
}
function updateP6Gauge(){
  const act = p6Activity();
  document.getElementById('p6-gauge-fill').style.width = Math.min(100,act)+'%';
  document.getElementById('p6-gauge-label').textContent = '활성도 '+Math.round(act)+'%';
  const extreme = p6Temp>=90 || p6Ph<=1 || p6Ph>=13;
  document.getElementById('p6-warn').innerHTML = extreme ? '<span style="color:var(--red)">경고: 극단적 조건 — 효소 변성.</span>' : '';
  document.getElementById('p6-confirm-btn').disabled = !(act>=P6_THRESHOLD) || p6Solved;
}
function checkP6(){
  if(p6Solved) return;
  const act=p6Activity();
  if(act>=P6_THRESHOLD){
    p6Solved=true;
    document.getElementById('p6-feedback').innerHTML='<span style="color:var(--green)">✓ 최적 온도·pH 도달. 코드 B 셋째 자리 확보: 8</span>';
    setDigit(2,"8"); solvedSet.add(6); checkAllSolved(); saveState(); refreshHotspots();
    document.getElementById('p6-confirm-btn').disabled=true;
    document.getElementById('p6-temp-slider').disabled=true;
    document.getElementById('p6-ph-slider').disabled=true;
  }
}
```

- [ ] **Step 4: `openPuzzle()`에 분기 추가**

Task 4가 추가한 `if(id===5){ renderP5(); }` 다음 줄에 추가:
```js
  if(id===6){ renderP6(); }
```

- [ ] **Step 5: 브라우저 콘솔로 독립 검증**

콘솔에서 `openPuzzle(6)` 실행.
1. 기본값(온도20, pH7.0)에서 게이지가 낮고 "확정" 버튼이 비활성 상태인지 확인.
2. 온도 슬라이더를 37 근처, pH 슬라이더를 74(=7.4) 근처로 조절 → 게이지가 90% 이상 올라가고 "확정" 버튼이 활성화되는지 확인.
3. 온도를 95 이상으로 올리면 "경고: 극단적 조건 — 효소 변성" 텍스트와 게이지 급락 확인.
4. 최적값으로 되돌린 뒤 "확정" 클릭 → "코드 B 셋째 자리 확보: 8" + `codeDigits[2]==='8'` 확인, 슬라이더 비활성화 확인.

- [ ] **Step 6: 커밋**

```bash
git add index.html
git commit -m "feat: implement puzzle6 temperature-pH console (enzyme activity optimum)"
```

---

### Task 6: 2막 hotspots 데이터 + 힌트 분리 + 노트 텍스트

**Files:**
- Modify: `index.html` (`act2Hotspots` 실제 내용 채우기, `hints`→`hintsAct1`/`hintsAct2` 분리 + `currentHints()`)

**Interfaces:**
- Consumes: `act2Hotspots`(Task 1의 빈 배열), `currentAct`(Task 1), `openPuzzle(4/5/6)` 존재(Task 3/4/5).
- Produces: 방 화면에서 실제로 장치를 걸어가 상호작용하면 퍼즐이 열리는 완전한 2막 룸.

- [ ] **Step 1: `act2Hotspots` 실제 내용으로 교체**

Task 1이 추가한:
```js
let act2Hotspots = [];
```
를 아래로 교체한다(좌표는 러프한 초안 — 태스크 7에서 브라우저로 확정):
```js
let act2Hotspots = [
  {id:'decor-atp-battery1', type:'decor', naturalW:874, naturalH:966,
    img:'assets/sprites/decor/atp-battery1.png', imgX:15.0, imgY:78.0, imgH:18,
    noteTitle:'ATP 축전지',
    noteText:'"에너지 축전 지수 41%. 방출 밸브 일부 고착 — 대사 회로가 정상화돼야 재충전 가능하다."'},
  {id:'decor-enzyme-tank1', type:'decor', naturalW:877, naturalH:968,
    img:'assets/sprites/decor/enzyme-tank1.png', imgX:85.0, imgY:50.0, imgH:22,
    noteTitle:'효소 배양조',
    noteText:'"효소 배양액 순환 정지. 촉매 활성 로그: \'기질과 만나지 못한 채 침전 중.\'"'},
  {id:'decor-hologram-table1', type:'decor', naturalW:758, naturalH:951,
    img:'assets/sprites/decor/hologram-table1.png', imgX:50.0, imgY:35.0, imgH:16,
    noteTitle:'홀로그램 분석대',
    noteText:'"입체 투영 중단. 마지막 스캔: 활성부위 형상 3종, 미확정."'},
  {id:'decor-metabolic-pipes1', type:'decor', naturalW:902, naturalH:1007,
    img:'assets/sprites/decor/metabolic-pipes1.png', imgX:60.0, imgY:95.0, imgH:10, solid:false,
    noteTitle:'대사 배관',
    noteText:'"물질 이동 배관 압력 저하. 반응 부산물 역류 흔적."'},
  {id:'decor-plasma-centrifuge1', type:'decor', naturalW:838, naturalH:990,
    img:'assets/sprites/decor/plasma-centrifuge1.png', imgX:20.0, imgY:60.0, imgH:20,
    noteTitle:'혈장 원심분리기',
    noteText:'"분리 공정 87% 지점에서 정지. 촉매 없이는 나머지 13%가 진행되지 않는다."'},
  {id:'decor-specimen-pod1', type:'decor', naturalW:874, naturalH:998,
    img:'assets/sprites/decor/specimen-pod1.png', imgX:78.0, imgY:90.0, imgH:16,
    noteTitle:'표본 보존 포드',
    noteText:'"내부 온도 4℃ 고정 — 효소 활성 억제 목적. 정상 가동 시 자동 해제 예정."'},
  {id:4, type:'device', w:9, h:8, naturalW:898, naturalH:983,
    label:'반응 다이얼', img:'assets/sprites/devices/device4-reaction-dial.png', imgX:45.0, imgY:55.0, imgH:20},
  {id:5, type:'device', w:9, h:8, naturalW:969, naturalH:987,
    label:'효소 매처', img:'assets/sprites/devices/device5-enzyme-matcher.png', imgX:70.0, imgY:68.0, imgH:24},
  {id:6, type:'device', w:9, h:8, naturalW:871, naturalH:960,
    label:'온도-pH 콘솔', img:'assets/sprites/devices/device6-thermo-ph-console.png', imgX:30.0, imgY:72.0, imgH:20},
  {id:'hint', type:'hint', x:65.0, y:25.0, w:6, h:10, solidW:3, solidH:4, label:'', hideMarker:true},
  {id:'gate', type:'gate', w:20, h:14, naturalW:849, naturalH:1009,
    label:'탈출문', img:'assets/sprites/devices/act2-exit-door.png', imgX:90.0, imgY:74.0, imgH:40, widthScale:0.9, skewDeg:-5,
    signX:89.0, signY:54.0}
];
```

- [ ] **Step 2: `hints`를 act별로 분리**

729~737번째 줄 근처:
```js
const hints=[
  "구성물질 분석기: 네 물질의 '단위체'가 무엇인지부터 떠올려라. 포도당은 탄수화물의 단위체다.",
  "소기관 경로 지도: 핵에서 만들어진 정보로 리보솜이 단백질을 합성한다. 리보솜 → 소포체 → 골지체를 거쳐 분비소낭에 담겨 나간다 — 라이소좀 쪽은 분해 경로다.",
  "삼투압 게이트: 물은 '용질 농도가 낮은 곳 → 높은 곳'으로 이동한다."
];
let hintIdx=0;
function openHint(){ hintIdx=0; document.getElementById('hint-total').textContent=hints.length; renderHint(); openModalBase('hint'); }
function renderHint(){ document.getElementById('hint-idx').textContent=hintIdx+1; document.getElementById('hint-text').textContent=hints[hintIdx]; }
function nextHint(){ hintIdx=(hintIdx+1)%hints.length; renderHint(); }
```
를
```js
const hintsAct1=[
  "구성물질 분석기: 네 물질의 '단위체'가 무엇인지부터 떠올려라. 포도당은 탄수화물의 단위체다.",
  "소기관 경로 지도: 핵에서 만들어진 정보로 리보솜이 단백질을 합성한다. 리보솜 → 소포체 → 골지체를 거쳐 분비소낭에 담겨 나간다 — 라이소좀 쪽은 분해 경로다.",
  "삼투압 게이트: 물은 '용질 농도가 낮은 곳 → 높은 곳'으로 이동한다."
];
const hintsAct2=[
  "반응 다이얼: 무촉매로는 언덕을 못 넘는다. 정답 효소를 고르고 농도를 40~70 사이로 맞춰라. 너무 높으면 변성된다.",
  "효소 매처: 활성부위 모양과 정확히 일치하는 기질만 결합된다. 비슷해 보이는 모양(거울상 등)은 함정이다.",
  "온도-pH 콘솔: 효소 활성은 최적 온도·pH 근처에서만 높다. 극단값은 변성을 일으킨다. 게이지 90% 이상에서 확정하라."
];
function currentHints(){ return currentAct===2 ? hintsAct2 : hintsAct1; }
let hintIdx=0;
function openHint(){ hintIdx=0; document.getElementById('hint-total').textContent=currentHints().length; renderHint(); openModalBase('hint'); }
function renderHint(){ document.getElementById('hint-idx').textContent=hintIdx+1; document.getElementById('hint-text').textContent=currentHints()[hintIdx]; }
function nextHint(){ hintIdx=(hintIdx+1)%currentHints().length; renderHint(); }
```
로 바꾼다.

- [ ] **Step 3: 브라우저로 종단 확인**

`py -m http.server`로 서빙, 콘솔에서 `switchToAct(2)` 실행(1막 클리어 절차 생략하고 바로 2막 확인). 확인 항목:
1. 배경 위에 소품 6개 + 장치 3개 + 게이트 마커가 뜨는지(좌표가 어색해도 이 단계에선 OK — 태스크 7에서 조정).
2. 장치 하나에 걸어가서(안 되면 `player.x`/`player.y`를 콘솔에서 강제로 근처 좌표로 옮겨서라도) `E` 눌러 해당 퍼즐 모달이 뜨는지 확인.
3. 힌트 마커(`type:'hint'`)에 접근해 `E` → 2막 힌트 3개가 도는지(`hint-total`이 "3"인지) 확인. `switchToAct(1)` 후 힌트를 다시 열면 1막 힌트 3개로 돌아오는지 확인.
4. 소품 노트가 각각 다른 텍스트로 뜨는지 확인.

- [ ] **Step 4: 커밋**

```bash
git add index.html
git commit -m "feat: populate act2 hotspots (devices/decor/gate) and split hints per act"
```

---

### Task 7: 좌표 실측 튜닝 + 전체 플레이스루 검증

**Files:**
- Modify: `index.html` (Task 6의 `act2Hotspots` 좌표값, `ACT_SPAWN[2]`, `ACT2_FLOOR_POLY` 조정만 — 로직 변경 없음)

**Interfaces:**
- Consumes: 이 계획의 모든 이전 태스크 결과물.
- Produces: 실제로 처음부터 끝까지(1막 → 2막 → 엔딩) 플레이 가능한 완성 상태.

이 태스크는 브라우저(`mcp__claude-in-chrome__*` 도구 또는 사용자 확인)로 실제 화면을 보면서 진행한다. 좌표를 눈대중으로 정하지 말 것 — 반드시 화면으로 확인.

- [ ] **Step 1: 2막 배경 위 좌표 튜닝**

`py -m http.server`로 서빙, 브라우저 접속, 콘솔에서 `switchToAct(2)` 실행 후 `P` 키로 위치 에디터 진입. `asset-harness.md` §4 절차 그대로:
- 장치 3개(반응 다이얼/효소 매처/온도-pH 콘솔), 소품 6개, 게이트를 드래그/휠로 배경의 실제 대사 제어반 그림 위 알맞은 자리에 배치.
- 우상단 readout에 뜨는 `imgX/imgY/imgH` 값을 `act2Hotspots` 배열에 그대로 반영.
- 게이트는 벽면 부착물이므로 `widthScale`/`skewDeg`을 Shift+휠로 조정해 원근이 맞는지 확인.

- [ ] **Step 2: 바닥 폴리곤(`ACT2_FLOOR_POLY`) 및 스폰(`ACT_SPAWN[2]`) 보정**

편집 모드를 끄고 방향키로 2막 방 구석구석을 걸어본다. 벽/보이드 쪽으로 나가지는지, 반대로 실제 걸을 수 있는 바닥인데 막히는 곳은 없는지 확인하며 `ACT2_FLOOR_POLY`의 좌표를 조정한다(Task 1에서 근사치로 넣어둔 6개 점을 실측값으로 교체). 스폰 지점(`ACT_SPAWN[2]`)이 장치와 안 겹치고 바닥 폴리곤 안에 있는지 확인, 필요시 조정.

- [ ] **Step 3: 충돌/마커/노트 확인**

`asset-harness.md` §7 체크리스트 그대로 각 장치/소품에 적용: 마커(별)가 정확한 위치에 뜨는지, `E` 힌트가 NaN 없이 뜨는지, solid 필요한 소품이 실제로 못 지나가는지(`metabolic-pipes1`은 `solid:false`라 통과 가능해야 함 — 벽면 배관이므로), 노트 모달이 각기 다른 텍스트로 뜨는지.

- [ ] **Step 4: 전체 플레이스루 (처음부터 엔딩까지)**

"처음부터" → 나레이션 5줄 → 1막 룸에서 퍼즐1/2/3 실제로 풀기(콘솔 단축 없이) → 탈출문 상호작용 → 게이트 코드 확인 → "게이트 해제" → 2막 나레이션 4줄 → 2막 룸에서 퍼즐4/5/6 실제로 풀기 → 탈출문 상호작용 → 게이트 코드(코드 B) 확인 → "게이트 해제" → 엔딩 화면 도달까지 끊김 없이 확인. 새로고침 후 "이어하기"로 2막 중간 상태가 정확히 복원되는지도 확인(예: 퍼즐4만 푼 상태에서 새로고침).

- [ ] **Step 5: 커밋**

```bash
git add index.html
git commit -m "fix: tune act2 hotspot coordinates, floor polygon, and spawn point"
```
