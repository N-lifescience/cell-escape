# Act 1 decor–quiz–icon–device 시스템 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 1막(막 관문)에 decor(쉬운 퀴즈)→icon→HUD→device(어려운 퍼즐) 게이트 루프를 구현하고, 확정 가짜 퍼즐(P3)을 교체하고, P1의 브루트포스 구멍을 막는다.

**Architecture:** 단일 파일 `index.html` (빌드 스텝 없는 정적 웹앱) 안에 기존 패턴을 그대로 따라 상태(state)·HTML·CSS를 추가한다. 새 하위시스템: (1) `visitedSet`/`actIcons` — localStorage에 영속화되는 두 개의 신규 Set, (2) 공용 퀴즈 모달 `modal-decor-quiz`, (3) device 잠금(`DEVICE_REQUIRES`)과 언락 연출, (4) 퍼즐별 3단계 힌트 버튼(기존 전역 힌트 키오스크 대체), (5) P1 전체 리셋 판정, (6) P3 4항목 분류 판정.

**Tech Stack:** 순수 HTML/CSS/JS(프레임워크 없음), localStorage, no build step.

## Global Constraints

- 이 저장소는 빌드 스텝이 없는 단일 `index.html` 정적 웹앱이다. 새 JS/CSS 파일을 만들지 말고 기존 `<script>`/`<style>` 블록에 추가한다.
- 자동화 테스트 프레임워크가 없다(`package.json` 없음). 각 태스크의 "검증" 단계는 브라우저에서 파일을 직접 열어(`index.html` 더블클릭 또는 로컬 서버) 수동으로 확인하는 절차로 대체한다.
- 좌표 배치(`imgX`/`imgY`/`imgH`)는 이 코드베이스의 기존 관행대로 `P`키로 편집모드를 켜고 브라우저에서 드래그해 우측 상단 readout을 보고 확정한다(1454행 `buildHotspots`, 1700행 `toggleEditMode` 참고). 계획에 적은 좌표는 시작값이며 최종값이 아니다.
- 4막·5막은 없다. 이 계획은 **1막에만** 적용한다. 2막·3막은 별도 계획으로 다룬다.
- 기존 세이브 스키마(`SAVE_KEY = 'cellEscapeSave_v1'`)를 깨지 않는다 — 필드를 추가만 하고 기존 필드명(`digits`,`solved`,`act`)은 유지한다.
- 색상은 기존 CSS 변수(`--amber`,`--green`,`--red`,`--cyan`,`--blue` 등)만 쓴다. 새 팔레트를 만들지 않는다.
- 비UI 로직(정답 판정 등)에 사소하지 않은 분기가 생기면 `console.assert` 기반 자체 점검을 그 옆에 남긴다(ponytail 규칙).
- 이번 계획 범위에서 **제외**한 것(다음 계획에서 다룸): P2 내부 로직 강화(이미 오답시 전체 리셋이라 상대적으로 안전하다고 판단해 보류), 2막·3막 전체.

---

### Task 1: 공통(lore-only) decor 이미지 경로 버그 수정

`git status`로 확인한 사실: `crate-stack1.png`, `server-cabinet.png`, `crate-front1.png`, `vent-fan1.png`, `cable-bundle1.png`, `crate-small1.png`가 `assets/sprites/decor/` 루트에서 `assets/sprites/decor/공통/`로 이동됐다(파일시스템 확인 완료). 그런데 `index.html`의 `act1Hotspots`는 아직 옛 루트 경로를 참조하고 있어 이 6개 이미지가 전부 깨져서 안 보인다. 코드/기획 변경 없이 순수 버그 수정.

**Files:**
- Modify: `index.html` (act1Hotspots 배열, 현재 약 1236–1267행)

**Interfaces:**
- Consumes: 없음
- Produces: 공통 decor 8개 항목(`decor-crate-stack1`, `decor-server-cabinet`, `decor-crate-front1`, `decor-vent-fan1`, `decor-cable-bundle1`, `decor-crate-small1`, `decor-crate-front2`, `decor-crate-front3`)이 정상 렌더링됨. 이후 태스크가 이 항목들을 lore-only(퀴즈 없음) decor로 취급함.

- [ ] **Step 1: 6개 경로를 `공통/` 하위로 수정**

`assets/sprites/decor/crate-front1.png`는 3곳(`decor-crate-front1`, `decor-crate-front2`, `decor-crate-front3`)에서 재사용되므로 `replace_all`로 한 번에 바꾼다. 나머지 5개는 각각 1곳뿐이라 단건 치환.

```
"assets/sprites/decor/crate-front1.png"  → "assets/sprites/decor/공통/crate-front1.png"   (전체 치환, 3곳)
"assets/sprites/decor/crate-stack1.png"  → "assets/sprites/decor/공통/crate-stack1.png"
"assets/sprites/decor/server-cabinet.png"→ "assets/sprites/decor/공통/server-cabinet.png"
"assets/sprites/decor/vent-fan1.png"     → "assets/sprites/decor/공통/vent-fan1.png"
"assets/sprites/decor/cable-bundle1.png" → "assets/sprites/decor/공통/cable-bundle1.png"
"assets/sprites/decor/crate-small1.png"  → "assets/sprites/decor/공통/crate-small1.png"
```

- [ ] **Step 2: 브라우저에서 확인**

`index.html`을 브라우저로 열고 "처음부터"로 1막에 진입. 방 안의 상자·서버 캐비닛·환풍구·케이블 다발이 전부 이미지로 정상 렌더링되는지 눈으로 확인(깨진 이미지 아이콘이 없어야 함).

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "fix: point act1 common decor sprites at moved 공통/ folder"
```

---

### Task 2: 재방문 상태(`visitedSet`) + lore decor/note 재방문 문구

목표: 범용 소품(공통 decor 8개) + `note0`을 처음 열람하면 스파클(주황 마커)이 사라지고, 다시 클릭하면 기존 lore 텍스트 아래에 "이미 살펴본 곳이다. 새로울 건 없다." 문구가 추가된다.

**Files:**
- Modify: `index.html` (state 선언부 ~576행, `saveState`/`loadState` ~488행, `continueGame` ~542행, `openNote` ~1180행, `refreshHotspots` ~1436행, CSS `.marker` 블록 ~93행)

**Interfaces:**
- Consumes: 없음
- Produces: 전역 `visitedSet` (Set<string>), `isGone(h)` 함수 — Task 4·5가 이 함수를 확장해 재사용함.

- [ ] **Step 1: `visitedSet` 선언**

`let codeDigits=[null,null,null];` 바로 아래(574행 부근)에 추가:

```js
let visitedSet = new Set();
```

- [ ] **Step 2: 저장/복원에 포함**

`saveState()` (489행)를 다음으로 교체:

```js
function saveState(){
  localStorage.setItem(SAVE_KEY, JSON.stringify({
    digits: codeDigits, solved: [...solvedSet], visited: [...visitedSet], act: currentAct
  }));
}
```

`continueGame()` (542–552행)의 `save.solved.forEach(id=>solvedSet.add(id));` 다음 줄에 추가:

```js
    (save.visited||[]).forEach(id=>visitedSet.add(id));
```

- [ ] **Step 3: `isGone` 헬퍼 추가**

`isSolved(h)` 함수(1430행) 바로 아래에 추가:

```js
function isGone(h){
  if(h.type==='decor' || h.type==='note') return visitedSet.has(String(h.id));
  return false;
}
```

- [ ] **Step 4: `refreshHotspots`에서 마커 숨김 적용**

`refreshHotspots()` (1436행) 안, `marker.classList.toggle('solved', isSolved(h));` 다음 줄에 추가:

```js
    marker.classList.toggle('gone', isGone(h));
```

- [ ] **Step 5: CSS로 마커 완전히 숨기기**

`.marker.solved::after{...}` 규칙(101–102행) 다음에 추가:

```css
  .marker.gone{display:none;}
```

- [ ] **Step 6: `openNote`에 재방문 문구 추가**

`openNote(h)` (1180–1184행)를 다음으로 교체:

```js
function openNote(h){
  const id = String(h.id);
  const already = visitedSet.has(id);
  document.getElementById('note-title').textContent=h.noteTitle;
  document.getElementById('note-text').textContent=h.noteText + (already ? '\n\n이미 살펴본 곳이다. 새로울 건 없다.' : '');
  if(!already){ visitedSet.add(id); saveState(); refreshHotspots(); }
  openModalBase('note');
}
```

- [ ] **Step 7: 브라우저에서 확인**

1막 진입 후 아무 상자(예: `decor-crate-stack1`)에 다가가 E로 상호작용 → 모달에 원래 lore 텍스트만 뜨는지 확인, 마커가 사라지는지 확인. 모달 닫고 다시 그 자리로 가면 마커가 없어야 하며(스파클 없음), 만약 근처에서 다시 상호작용을 시도해도 텍스트 하단에 "이미 살펴본 곳이다. 새로울 건 없다."가 붙어 나오는지 확인(마커가 사라져도 `nearHotspot` 판정 자체는 `noteTitle` 유무로 계속되므로 여전히 상호작용 가능해야 함 — `findNearHotspot`는 `!h.noteTitle`일 때만 제외하므로 통과). 새로고침 후 "이어하기"로 재진입해도 마커가 계속 사라진 상태인지 확인(영속화 확인).

- [ ] **Step 8: Commit**

```bash
git add index.html
git commit -m "feat: track visited decor/notes and hide sparkle after first read"
```

---

### Task 3: 아이콘 인벤토리 상태 + HUD 트레이

**Files:**
- Modify: `index.html` (CSS `.hud` 블록 ~75행, HTML `.hud` 마크업 ~310행, JS state ~576행, `saveState`/`continueGame`)

**Interfaces:**
- Consumes: 없음
- Produces: `actIcons` (Set<string>), `ACT1_ICONS` (dict), `renderIconTray()`, `grantIcon(key)` — Task 4가 정답 시 `grantIcon`을 호출하고, Task 5가 `grantIcon`을 확장해 언락 연출을 추가함.

- [ ] **Step 1: 아이콘 메타데이터 + 상태 선언**

`let visitedSet = new Set();` (Task 2에서 추가) 다음 줄에 추가:

```js
let actIcons = new Set();
const ACT1_ICONS = {
  cytosol:  {label:'세포질 시료', img:'assets/sprites/decor/cytosol-fluid-tank.png'},
  ribosome: {label:'리보솜 스캔', img:'assets/sprites/decor/ribosome-terminal.png'},
  membrane: {label:'막 센서 값', img:'assets/sprites/decor/cell-membrane-sensor.png'}
};
function renderIconTray(){
  const tray=document.getElementById('icon-tray');
  if(!tray) return;
  tray.innerHTML='';
  actIcons.forEach(key=>{
    const meta = ACT1_ICONS[key];
    if(!meta) return;
    const img=document.createElement('img');
    img.className='icon-slot'; img.src=meta.img; img.title=meta.label; img.alt=meta.label;
    tray.appendChild(img);
  });
}
function grantIcon(key){
  if(actIcons.has(key)) return;
  actIcons.add(key);
  renderIconTray();
  saveState();
}
```

- [ ] **Step 2: HUD에 트레이 DOM 추가**

`.hud` 마크업(309–318행) 안, `.code-progress` 뒤에 형제로 추가:

```html
        <div class="icon-tray" id="icon-tray"></div>
```

- [ ] **Step 3: CSS 추가**

`.code-digit.filled{...}` 규칙(84행) 다음에 추가:

```css
  .icon-tray{display:flex;gap:6px;align-items:center;background:rgba(10,14,28,0.6);border:1px solid var(--line);
    border-radius:4px;padding:5px 8px;min-height:34px;}
  .icon-tray .icon-slot{width:26px;height:26px;border-radius:4px;image-rendering:pixelated;
    filter:drop-shadow(0 0 4px rgba(255,191,92,0.5));animation:iconPop .35s ease;}
  @keyframes iconPop{0%{transform:scale(0.4);opacity:0;}70%{transform:scale(1.15);opacity:1;}100%{transform:scale(1);}}
```

- [ ] **Step 4: 저장/복원에 아이콘 포함**

`saveState()`(Task 2에서 이미 수정됨)을 다시 교체해 `icons` 필드 추가:

```js
function saveState(){
  localStorage.setItem(SAVE_KEY, JSON.stringify({
    digits: codeDigits, solved: [...solvedSet], visited: [...visitedSet], icons: [...actIcons], act: currentAct
  }));
}
```

`continueGame()`의 `(save.visited||[]).forEach(id=>visitedSet.add(id));` 다음 줄에 추가:

```js
    (save.icons||[]).forEach(k=>actIcons.add(k));
    renderIconTray();
```

`switchToAct(n)` (1509행) 안, `codeDigits = [null, null, null];` 다음 줄에 추가(막 전환시 아이콘 리셋 — 8.2절 결정사항 "icon은 막 단위로만 유지"):

```js
  actIcons.clear();
  renderIconTray();
```

- [ ] **Step 5: 브라우저 콘솔로 확인**

브라우저에서 1막 진입 후 개발자 콘솔을 열고 `grantIcon('cytosol')` 실행 → HUD에 세포질 탱크 아이콘이 팝인 애니메이션과 함께 나타나는지 확인. 새로고침 후 "이어하기"로 재진입해도 아이콘이 유지되는지 확인.

- [ ] **Step 6: Commit**

```bash
git add index.html
git commit -m "feat: add per-act icon inventory state and HUD tray"
```

---

### Task 4: 신규 개념 decor 3종 — 퀴즈 모달 + 아이콘 지급

`assets/sprites/decor/cytosol-fluid-tank.png`(621×994), `ribosome-terminal.png`(866×923), `cell-membrane-sensor.png`(914×978)는 이미 파일로 존재하지만 `index.html` 어디에도 아직 참조되지 않는다(확인 완료). 이 태스크에서 세 hotspot을 추가하고 각각을 쉬운 4지선다 퀴즈에 연결한다.

**Files:**
- Modify: `index.html` (act1Hotspots 배열, `tryInteract`, 새 모달 HTML, 새 JS 블록)

**Interfaces:**
- Consumes: `ACT1_ICONS`, `grantIcon(key)`, `isGone(h)`, `visitedSet` (Task 2·3)
- Produces: `DECOR_QUIZZES` (dict, id→quiz data), `openDecorQuiz(h)` — Task 5·6에서 device 게이트가 이 아이콘 키(`cytosol`/`ribosome`/`membrane`)를 그대로 참조함.

- [ ] **Step 1: 퀴즈 데이터 정의**

`ACT1_ICONS` 선언 바로 아래에 추가:

```js
const DECOR_QUIZZES = {
  'decor-cytosol-fluid-tank': {
    icon:'cytosol', title:'세포질 유체 탱크', sub:'QUIZ · 생물체의 구성물질',
    question:'다음 중 탄수화물의 단위체는?',
    options:['아미노산','포도당','뉴클레오타이드','지방산'],
    answer:'포도당',
    resultText:'포도당 단량체가 사슬로 이어지면 다당류가 된다. 탱크 계기판이 초록으로 바뀐다.'
  },
  'decor-ribosome-terminal': {
    icon:'ribosome', title:'리보솜 단백질합성 터미널', sub:'QUIZ · 세포 소기관의 기능',
    question:'리보솜에서 합성되는 물질은?',
    options:['지질','단백질','다당류','DNA'],
    answer:'단백질',
    resultText:'리보솜 표시등이 켜진다 — 번역 공정 스캔 완료.'
  },
  'decor-cell-membrane-sensor': {
    icon:'membrane', title:'세포막 센서', sub:'QUIZ · 세포막의 구조',
    question:'세포막의 기본 골격을 이루며, 친수성 머리와 소수성 꼬리를 가진 분자는?',
    options:['인지질','콜레스테롤','포도당','아미노산'],
    answer:'인지질',
    resultText:'센서가 막 이중층 신호를 포착했다.'
  }
};
```

- [ ] **Step 2: hotspot 3개 추가**

`act1Hotspots` 배열 안, `decor-crate-front3` 항목과 `{id:1, type:'device', ...}` 항목 사이(현재 1267–1268행 경계)에 삽입. `imgX/imgY`는 시작값 — Step 6에서 편집모드로 실측 조정한다:

```js
  {id:'decor-cytosol-fluid-tank', type:'decor', quiz:true, naturalW:621, naturalH:994,
    img:'assets/sprites/decor/cytosol-fluid-tank.png', imgX:15.0, imgY:52.0, imgH:17.0,
    noteTitle:'세포질 유체 탱크'},
  {id:'decor-ribosome-terminal', type:'decor', quiz:true, naturalW:866, naturalH:923,
    img:'assets/sprites/decor/ribosome-terminal.png', imgX:88.0, imgY:48.0, imgH:17.0,
    noteTitle:'리보솜 단백질합성 터미널'},
  {id:'decor-cell-membrane-sensor', type:'decor', quiz:true, naturalW:914, naturalH:978,
    img:'assets/sprites/decor/cell-membrane-sensor.png', imgX:58.0, imgY:88.0, imgH:16.0,
    noteTitle:'세포막 센서'},
```

- [ ] **Step 3: 퀴즈 모달 HTML 추가**

`modal-note` 오버레이(464–468행) 바로 다음에 추가:

```html
    <div class="modal-overlay" id="modal-decor-quiz"><div class="modal" style="max-width:440px;">
      <button class="modal-close" onclick="closeModal('decor-quiz')">✕</button>
      <h3 id="dq-title"></h3><div class="modal-sub" id="dq-sub"></div>
      <div class="clue-box" id="dq-question" style="white-space:pre-line;"></div>
      <div class="choice-grid" id="dq-options" style="grid-template-columns:1fr;"></div>
      <div class="feedback" id="dq-feedback"></div>
    </div></div>
```

- [ ] **Step 4: `openDecorQuiz` 구현**

`openNote(h)` 함수 다음에 추가:

```js
function openDecorQuiz(h){
  const data = DECOR_QUIZZES[h.id];
  const idStr = String(h.id);
  const solved = solvedSet.has(idStr);
  document.getElementById('dq-title').textContent = data.title;
  document.getElementById('dq-sub').textContent = data.sub;
  const qBox = document.getElementById('dq-question');
  const optWrap = document.getElementById('dq-options');
  const fb = document.getElementById('dq-feedback');
  fb.textContent=''; optWrap.innerHTML='';
  if(solved){
    const already = visitedSet.has(idStr);
    qBox.textContent = data.resultText + (already ? '\n\n이미 살펴본 곳이다. 새로울 건 없다.' : '');
    if(!already){ visitedSet.add(idStr); saveState(); }
  } else {
    qBox.textContent = data.question;
    data.options.forEach(opt=>{
      const b=document.createElement('button');
      b.className='choice-btn'; b.textContent=opt;
      b.onclick=()=>{
        if(opt===data.answer){
          solvedSet.add(idStr);
          grantIcon(data.icon);
          fb.innerHTML='<span style="color:var(--green)">✓ '+data.resultText+'</span>';
          optWrap.querySelectorAll('.choice-btn').forEach(x=>x.disabled=true);
          b.classList.add('correct');
          refreshHotspots();
        } else {
          b.classList.add('wrong');
          fb.innerHTML='<span style="color:var(--red)">오답이다. 다시 골라라.</span>';
          setTimeout(()=>b.classList.remove('wrong'), 400);
        }
      };
      optWrap.appendChild(b);
    });
  }
  openModalBase('decor-quiz');
}
```

- [ ] **Step 5: `isGone`과 `tryInteract` 연결**

`isGone(h)` (Task 2)를 교체해 퀴즈 decor는 정답을 맞혀야만 사라지게 한다:

```js
function isGone(h){
  if(h.type==='decor' && h.quiz) return solvedSet.has(String(h.id));
  if(h.type==='decor' || h.type==='note') return visitedSet.has(String(h.id));
  return false;
}
```

`tryInteract()` (1598–1607행)를 교체:

```js
function tryInteract(){
  if(!nearHotspot) return;
  if(nearHotspot.type==='device') openPuzzle(nearHotspot.id);
  else if(nearHotspot.type==='decor' && nearHotspot.quiz) openDecorQuiz(nearHotspot);
  else if(nearHotspot.noteTitle) openNote(nearHotspot);
  else if(nearHotspot.type==='hint') openHint();
  else if(nearHotspot.type==='gate'){
    if(solvedSet.has('gate-ready')) openGate();
    else showToast('아직 통로가 반응하지 않는다 — 세 장치를 모두 정상화해야 한다.');
  }
}
```

(퀴즈 decor도 `noteTitle`을 갖고 있으므로 `type==='decor' && quiz` 분기를 `noteTitle` 분기보다 먼저 검사해야 한다 — 순서 중요.)

- [ ] **Step 6: 배치 좌표를 편집모드로 실측 조정**

브라우저에서 1막 진입 후 `P`키로 편집모드 진입 → 우측 상단 readout에서 세 신규 decor(`decor-cytosol-fluid-tank`, `decor-ribosome-terminal`, `decor-cell-membrane-sensor`)를 찾아 드래그로 옮기며: (a) 기존 device·decor·hint·gate와 겹치지 않는지, (b) 바닥 폴리곤(`ACT1_FLOOR_POLY`) 안에서 플레이어가 실제로 다가갈 수 있는지 확인. 확정되면 readout에 표시된 `imgX`/`imgY`/`imgH` 값을 그대로 Step 2의 코드에 반영한다. `P`키로 편집모드 종료.

- [ ] **Step 7: 전체 동작 확인**

플레이어를 세 decor 각각으로 이동시켜 E로 상호작용 → 퀴즈 모달이 뜨는지, 오답 선택 시 빨간 플래시만 뜨고 재시도 가능한지, 정답 선택 시 HUD에 아이콘이 추가되고 마커가 사라지는지, 재클릭 시 결과 텍스트+재방문 문구가 뜨는지 확인.

- [ ] **Step 8: Commit**

```bash
git add index.html
git commit -m "feat: add act1 concept decor quizzes granting icons"
```

---

### Task 5: device 아이콘 게이트 + 언락 연출

**Files:**
- Modify: `index.html` (`tryInteract`, `refreshHotspots`, `grantIcon`, CSS `.marker`/`.prop-sprite`)

**Interfaces:**
- Consumes: `actIcons`, `ACT1_ICONS`, `grantIcon` (Task 3), `DECOR_QUIZZES` icon 키 (Task 4)
- Produces: `DEVICE_REQUIRES`, `deviceLocked(id)`, `flashDeviceUnlock(iconKey)`

- [ ] **Step 1: 요구 아이콘 매핑 + 자체 점검**

`ACT1_ICONS` 선언 다음(또는 `DECOR_QUIZZES` 다음)에 추가:

```js
const DEVICE_REQUIRES = {1:'cytosol', 2:'ribosome', 3:'membrane'};
function deviceLocked(id){
  const req = DEVICE_REQUIRES[id];
  return !!req && !actIcons.has(req);
}
(function selfCheckDeviceIconMap(){
  const keys = Object.values(DEVICE_REQUIRES);
  console.assert(new Set(keys).size===keys.length, 'DEVICE_REQUIRES 아이콘 매핑에 중복 있음');
  console.assert(keys.every(k=>ACT1_ICONS[k]), 'DEVICE_REQUIRES가 참조하는 아이콘이 ACT1_ICONS에 없음');
})();
```

- [ ] **Step 2: `tryInteract`에 잠금 체크 추가**

`tryInteract()` (Task 4에서 수정됨) 의 `if(nearHotspot.type==='device') openPuzzle(nearHotspot.id);` 줄을 교체:

```js
  if(nearHotspot.type==='device'){
    if(deviceLocked(nearHotspot.id)){
      const req = ACT1_ICONS[DEVICE_REQUIRES[nearHotspot.id]];
      showToast('먼저 ' + (req ? req.label : '관련 단서') + '를(을) 확보하라.');
      return;
    }
    openPuzzle(nearHotspot.id);
  }
```

- [ ] **Step 3: 잠금 마커 스타일**

`refreshHotspots()` 안, `marker.classList.toggle('solved', isSolved(h));` 다음 줄에 추가:

```js
    marker.classList.toggle('locked', h.type==='device' && deviceLocked(h.id));
```

CSS: `.marker.gone{display:none;}` (Task 2) 다음에 추가:

```css
  .marker.locked{opacity:0.32;animation:none;}
```

- [ ] **Step 4: 언락 연출**

`grantIcon(key)` (Task 3)를 교체해 언락 연출 호출을 추가:

```js
function grantIcon(key){
  if(actIcons.has(key)) return;
  actIcons.add(key);
  renderIconTray();
  saveState();
  refreshHotspots();
  flashDeviceUnlock(key);
}
function flashDeviceUnlock(iconKey){
  const devId = Object.keys(DEVICE_REQUIRES).find(k=>DEVICE_REQUIRES[k]===iconKey);
  if(!devId) return;
  const sprite = document.getElementById('prop-'+devId);
  if(!sprite) return;
  sprite.classList.add('unlock-glow');
  setTimeout(()=>sprite.classList.remove('unlock-glow'), 1200);
}
```

CSS 추가(`.prop-sprite.gate-open{...}` 규칙 다음, 106행 부근):

```css
  @keyframes deviceUnlockPulse{
    0%{filter:drop-shadow(0 3px 4px rgba(0,0,0,0.55));}
    40%{filter:drop-shadow(0 3px 4px rgba(0,0,0,0.55)) drop-shadow(0 0 22px rgba(255,191,92,0.95));}
    100%{filter:drop-shadow(0 3px 4px rgba(0,0,0,0.55));}
  }
  .prop-sprite.unlock-glow{animation:deviceUnlockPulse 1.2s ease;}
```

- [ ] **Step 5: 브라우저에서 확인**

새 게임 시작 → device 1(구성물질 분석기)로 가서 E → "먼저 세포질 시료를(을) 확보하라" 토스트가 뜨고 모달이 안 열리는지 확인, 마커가 흐릿한지 확인. `decor-cytosol-fluid-tank` 퀴즈를 풀어 아이콘 획득 → device 1의 마커가 흐릿함에서 정상 밝기로 바뀌고 글로우 펄스가 재생되는지 확인 → 이제 E로 열리는지 확인. 나머지 두 device도 동일하게 확인.

- [ ] **Step 6: Commit**

```bash
git add index.html
git commit -m "feat: gate act1 devices behind required icons with unlock glow"
```

---

### Task 6: 퍼즐별 3단계 점진적 힌트 버튼 (기존 힌트 키오스크 대체)

기존 1막 힌트 키오스크(`{id:'hint', type:'hint', ...}`, E키로 무제한·정답급 힌트 열람)를 제거하고, 각 퍼즐 모달 안에 "힌트 보기" 버튼을 추가한다. 누를 때마다 3단계 힌트를 순환한다. 2막은 아직 옛 방식(`hintsAct2`/`openHint`)을 그대로 쓰므로 그 코드는 건드리지 않는다.

**Files:**
- Modify: `index.html` (act1Hotspots에서 hint 항목 제거, modal-1/2/3 HTML, `openPuzzle`, 새 JS 블록, CSS)

- [ ] **Step 1: 1막 힌트 키오스크 hotspot 제거**

`act1Hotspots` 배열에서 다음 줄을 삭제:

```js
  {id:'hint', type:'hint',   x:37.0, y:20.0, w:6,  h:10, solidW:3, solidH:4, label:'', hideMarker:true},
```

(`hintsAct1`/`openHint`/`nextHint`/`modal-hint`는 2막이 계속 쓰므로 그대로 둔다 — 1막에는 더 이상 이걸 트리거할 hotspot이 없어질 뿐이다.)

- [ ] **Step 2: 힌트 데이터 + 함수**

`DEVICE_REQUIRES` 다음에 추가:

```js
const PUZZLE_HINTS = {
  1: ["단위체가 무엇인지부터 떠올려라 — 포도당은 탄수화물, 아미노산은 단백질의 단위체다.",
      "지질은 소수성이라 물에 잘 안 섞이고, 핵산은 유전정보 저장과 관련 있다.",
      "정답: 단백질=아미노산·펩타이드결합, 탄수화물=포도당, 핵산=뉴클레오타이드, 지질=소수성 막 성분."],
  2: ["핵에서 만들어진 정보로 리보솜이 단백질을 합성한다.",
      "분비되는 단백질은 소포체에서 다듬어져 골지체로 이동한다.",
      "정답 순서: 핵 → 리보솜 → 소포체 → 골지체 → 분비소낭."],
  3: ["막 수송에는 에너지가 필요 없는 방식과 필요한 방식이 있다.",
      "단순확산·촉진확산은 농도 기울기를 따라가는 수동적 이동이라 ATP가 필요 없다.",
      "능동수송(예: 나트륨-칼륨 펌프)만 ATP를 소모해 농도 기울기를 거슬러 이동시킨다."]
};
let puzzleHintIdx = {1:0, 2:0, 3:0};
function openPuzzleHint(id){
  const box = document.getElementById('phint-'+id);
  box.style.display = 'block';
  const stage = puzzleHintIdx[id]||0;
  box.textContent = PUZZLE_HINTS[id][stage];
  document.getElementById('phint-idx-'+id).textContent = (stage+1)+'/'+PUZZLE_HINTS[id].length;
  puzzleHintIdx[id] = (stage+1) % PUZZLE_HINTS[id].length;
}
```

- [ ] **Step 3: `openPuzzle`에서 힌트 상태 리셋**

`openPuzzle(id)` (598–606행) 안에 각 퍼즐 분기 끝에 추가할 공통 처리를 함수 앞부분에 삽입 — 함수 시작 부분을 다음으로 교체:

```js
function openPuzzle(id){
  openModalBase(id);
  if(id>=1 && id<=3){
    puzzleHintIdx[id] = 0;
    const hb = document.getElementById('phint-'+id);
    if(hb) hb.style.display = 'none';
  }
  if(id===1){ p1Selected=null; p1MatchedCount=0; p1MatchedClue=[false,false,false,false]; renderP1(); }
  if(id===2){ resetSeq(); }
  if(id===3){ renderP3(); }
  if(id===4){ renderP4(); }
  if(id===5){ renderP5(); }
  if(id===6){ renderP6(); }
}
```

- [ ] **Step 4: modal-1/2/3에 힌트 UI 추가**

세 모달 각각의 마지막 `<div class="feedback" ...></div>` (또는 progress-note) 다음, `</div></div>` 직전에 추가. modal-1(354행 직전):

```html
      <div class="puzzle-hint-row">
        <button class="btn ghost" style="padding:6px 14px;font-size:11px;" onclick="openPuzzleHint(1)">힌트 보기</button>
        <span class="puzzle-hint-idx" id="phint-idx-1"></span>
      </div>
      <div class="clue-box puzzle-hint-box" id="phint-1" style="display:none;"></div>
```

modal-2(364행 직전, `p2-feedback` 다음)에 동일 패턴으로 `1`을 `2`로 바꿔 추가. modal-3(399행 직전, `p3-feedback` 다음)에 `3`으로 바꿔 추가.

- [ ] **Step 5: CSS**

`.p2-progress{...}` 규칙(231–232행) 다음에 추가:

```css
  .puzzle-hint-row{display:flex;align-items:center;gap:8px;margin-top:10px;}
  .puzzle-hint-idx{font-family:var(--mono);font-size:10.5px;color:var(--text-dim);}
  .puzzle-hint-box{margin-top:8px;}
```

- [ ] **Step 6: 브라우저에서 확인**

1막 방 안에 더 이상 힌트 키오스크가 보이지 않는지 확인(마커 없음). device 1을 열고 "힌트 보기"를 3번 눌러 1→2→3단계 힌트가 순서대로 뜨고 4번째 클릭에 1단계로 순환하는지 확인. 모달을 닫았다 다시 열면 힌트 단계가 1로 리셋되는지 확인. 2막의 기존 힌트 키오스크(E키)는 그대로 동작하는지 확인(회귀 없음).

- [ ] **Step 7: Commit**

```bash
git add index.html
git commit -m "feat: replace act1 hint kiosk with per-puzzle progressive hint button"
```

---

### Task 7: P1 브루트포스 방지 — 오답 시 전체 리셋

현재 P1은 정답을 맞힌 클루가 영구적으로 잠기기 때문에(`p1MatchedClue[i]=true`가 오답 이후에도 유지) 소거법으로 최대 10회 클릭이면 브루트포스된다. 오답 시 전체 진행을 리셋해 매번 4개 전부를 연속으로 맞혀야만 통과하도록 바꾼다(무작위 추측 성공률 1/24로 하락, 부분 정보 누출 차단).

**Files:**
- Modify: `index.html` (`renderP1` 안 답 버튼 `onclick`, 967행 부근)

- [ ] **Step 1: 오답 분기 교체**

`renderP1()` 안 `b.onclick=()=>{ ... }` (626–651행)의 `else` 블록을 교체:

```js
      } else {
        b.classList.add('wrong-flash');
        p1MatchedClue=[false,false,false,false]; p1MatchedCount=0; p1Selected=null;
        document.getElementById('p1-feedback').innerHTML='<span style="color:var(--red)">오답. 네 쌍을 처음부터 다시 맞혀야 한다.</span>';
        setTimeout(()=>{ renderP1(); },500);
      }
```

(기존의 `badBtn`/`badSel`을 이용한 부분 재시도 로직을 제거하고, 전체 리셋으로 대체.)

- [ ] **Step 2: 브라우저에서 확인**

device 1을 열고 2쌍을 정확히 맞힌 뒤 일부러 3번째를 틀리게 선택 → 이미 맞힌 2쌍도 다시 매칭 안 된 상태로 초기화되는지("정답 0 / 4"로 돌아가는지) 확인. 4쌍을 연속으로 정확히 맞히면 여전히 코드 A 첫 자리와 아이콘 게이트가 정상 동작하는지 확인.

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "fix: reset all P1 progress on any wrong match to close brute-force gap"
```

---

### Task 8: P3 재설계 — O/X 이분 추측 제거, 4항목 막수송 분류로 교체

현재 P3는 시뮬레이션을 돌린 뒤 "ATP 필요/불필요" 버튼 하나만 누르면 끝나 50% 확률로 찍어도 통과된다(확정 가짜 퍼즐). 시뮬레이션 시각화는 그대로 두고, 최종 판정만 4가지 구체적 막수송 사례를 모두 올바르게 분류해야 통과하는 방식으로 바꾼다. 항목별로 즉시 정오답을 알려주지 않고(그러면 이분법이라 항목당 최대 2회 시도로 소거됨) 4개를 다 고른 뒤 한 번에 "확정"해서 전부 맞아야만 통과시켜, 정보 누출 없는 2⁴=16가지 조합 추측 공간을 유지한다.

**Files:**
- Modify: `index.html` (modal-3 HTML, `renderP3`, `checkP3`, 관련 state, CSS)

- [ ] **Step 1: 데이터 + 자체 점검**

`p3Atp` 선언(736행) 부분을 교체:

```js
let p3Solved=false, p3Running=false, p3RunGen=0, p3Channel='simple', p3Answers={};
const P3_TRANSPORT_ITEMS = [
  {id:'o2', label:'산소가 인지질 이중층을 그대로 통과해 확산한다.', atp:false},
  {id:'glucose', label:'포도당이 촉진확산 운반체를 통해 이동한다.', atp:false},
  {id:'napump', label:'나트륨-칼륨 펌프가 이온을 농도 기울기 반대 방향으로 이동시킨다.', atp:true},
  {id:'water', label:'물이 삼투에 의해 아쿠아포린(채널)을 통과한다.', atp:false}
];
(function selfCheckP3Answers(){
  const testAnswers = {o2:'no', glucose:'no', napump:'yes', water:'no'};
  const ok = P3_TRANSPORT_ITEMS.every(item => (testAnswers[item.id]==='yes')===item.atp);
  console.assert(ok, 'P3 정답 조합 자체 검증 실패');
})();
```

(`(p3Atp==='no')` 판정을 쓰던 옛 `p3Atp` 변수는 완전히 대체되어 삭제됨.)

- [ ] **Step 2: `renderP3` 교체**

`renderP3()` (875–912행)를 교체:

```js
function renderP3(){
  document.getElementById('p3-feedback').textContent="";
  document.getElementById('p3-observe').textContent="";
  p3Solved=false; p3Running=false; p3RunGen++; p3Channel='simple'; p3Answers={};
  if(osmoRafId){ cancelAnimationFrame(osmoRafId); osmoRafId=null; }
  document.getElementById('osmo-gate-art').classList.remove('solved');
  const unlocked = solvedSet.has(2);
  document.getElementById('osmo-lock-overlay').classList.toggle('hidden', unlocked);
  document.getElementById('p3-clue').textContent = unlocked
    ? '막의 채널 종류를 골라 시뮬레이션을 실행해 관찰한 뒤, 아래 네 이동 방식 각각에 ATP가 필요한지 모두 판정하라.'
    : '농도 데이터 판독 불가 — 소기관 경로 진단(퍼즐 2)을 먼저 완료하라.';
  document.getElementById('osmo-conc-in').textContent = unlocked ? '용질 3%' : '?';
  document.getElementById('osmo-conc-out').textContent = unlocked ? '용질 9%' : '?';
  initOsmoParticles();
  drawOsmoParticles();
  updateOsmoLevels();
  const runBtn=document.getElementById('osmo-run-btn');
  runBtn.disabled=!unlocked; runBtn.textContent="시뮬레이션 실행";
  document.querySelectorAll('.channel-opt').forEach(btn=>{
    btn.disabled=!unlocked;
    btn.classList.toggle('selected', btn.dataset.channel==='simple');
    btn.onclick=()=>{
      if(p3Running||p3Solved) return;
      p3Channel=btn.dataset.channel;
      document.querySelectorAll('.channel-opt').forEach(b=>b.classList.toggle('selected', b===btn));
      drawOsmoParticles();
    };
  });
  renderP3TransportRow();
  document.getElementById('p3-confirm-btn').disabled=!unlocked;
}
function renderP3TransportRow(){
  const wrap=document.getElementById('p3-transport-wrap'); wrap.innerHTML='';
  P3_TRANSPORT_ITEMS.forEach(item=>{
    const row=document.createElement('div'); row.className='p3-transport-row';
    const label=document.createElement('span'); label.className='p3-transport-label'; label.textContent=item.label;
    const sw=document.createElement('div'); sw.className='atp-switch';
    ['yes','no'].forEach(v=>{
      const b=document.createElement('button');
      b.className='atp-opt'+(p3Answers[item.id]===v?' selected':'');
      b.textContent = v==='yes' ? '필요' : '불필요';
      b.disabled = p3Solved;
      b.onclick=()=>{ p3Answers[item.id]=v; renderP3TransportRow(); };
      sw.appendChild(b);
    });
    row.appendChild(label); row.appendChild(sw);
    wrap.appendChild(row);
  });
}
```

- [ ] **Step 3: `checkP3` 교체**

`checkP3()` (947–962행)를 교체:

```js
function checkP3(){
  if(p3Solved) return;
  const fb=document.getElementById('p3-feedback');
  if(Object.keys(p3Answers).length < P3_TRANSPORT_ITEMS.length){
    fb.innerHTML='<span style="color:var(--text-dim)">네 항목 모두 판정한 뒤 확정하라.</span>';
    return;
  }
  const allCorrect = P3_TRANSPORT_ITEMS.every(item => (p3Answers[item.id]==='yes')===item.atp);
  if(allCorrect){
    p3Solved=true;
    document.getElementById('osmo-gate-art').classList.add('solved');
    fb.innerHTML='<span style="color:var(--green)">✓ 능동수송만 ATP를 소모한다. 코드 A 셋째 자리 확보: 2</span>';
    setDigit(2,"2"); solvedSet.add(3); checkAllSolved(); saveState(); refreshHotspots();
    document.getElementById('p3-confirm-btn').disabled=true;
    document.querySelectorAll('.channel-opt').forEach(b=>b.disabled=true);
    document.getElementById('osmo-run-btn').disabled=true;
    renderP3TransportRow();
  } else {
    fb.innerHTML='<span style="color:var(--red)">오답이 섞여 있다. 다시 판정하라.</span>';
  }
}
```

- [ ] **Step 4: modal-3 HTML 수정**

`.atp-switch-row` 블록(391–397행) 전체를 교체:

```html
      <div class="clue-box" style="margin-top:10px;">아래 네 가지 이동 방식 각각에 ATP가 필요한지 모두 판정한 뒤 확정하라.</div>
      <div id="p3-transport-wrap"></div>
      <div class="osmo-run-row">
        <button class="btn ghost" id="p3-confirm-btn" onclick="checkP3()">확정</button>
      </div>
```

- [ ] **Step 5: CSS 추가**

`.atp-opt.selected{...}` 규칙(217행) 다음에 추가:

```css
  .p3-transport-row{display:flex;align-items:center;justify-content:space-between;gap:10px;margin-bottom:8px;}
  .p3-transport-label{font-size:12.5px;color:var(--text);flex:1;line-height:1.4;}
```

- [ ] **Step 6: 브라우저에서 확인**

P2를 먼저 풀어 P3 잠금 해제 → device 3 진입 → 네 항목 중 일부만 판정한 채 "확정" 누르면 "네 항목 모두 판정하라" 안내만 뜨고 통과 안 되는지 확인. 하나라도 틀리게 전부 판정하고 확정 → "오답이 섞여 있다" 만 뜨고 어떤 항목이 틀렸는지는 알려주지 않는지(정보 누출 없음) 확인 — 이전 선택 상태는 유지되어 이어서 고칠 수 있어야 함. 나트륨-칼륨 펌프만 "필요", 나머지 셋은 "불필요"로 정확히 맞추면 통과되고 코드 A 셋째 자리·아이콘 게이트가 정상 동작하는지 확인.

- [ ] **Step 7: Commit**

```bash
git add index.html
git commit -m "fix: replace P3 50/50 O/X guess with 4-item transport classification"
```

---

### Task 9: 1막 전체 통합 수동 QA

코드 변경 없음 — Task 1~8이 합쳐진 상태에서 1막 전체 플레이스루를 처음부터 끝까지 진행해 회귀가 없는지 확인한다.

- [ ] **Step 1: 새 게임으로 전체 플레이스루**

`localStorage.clear()` 후 새로고침 → "처음부터" → 내레이션 스킵 → 1막 진입.

체크리스트:
1. 공통 decor(상자류 등) 8개 이미지가 전부 정상 렌더링된다(Task 1).
2. 공통 decor 하나를 열람하면 마커가 사라지고, 재방문 시 문구가 붙는다(Task 2).
3. HUD에 빈 아이콘 트레이가 보인다(Task 3).
4. 세 device(1,2,3) 모두 아이콘 없이는 잠겨 있고 토스트가 뜬다(Task 5).
5. 세 신규 decor 퀴즈(세포질/리보솜/막센서)를 순서 무관하게 풀어 아이콘 3개를 모두 획득 — 오답 시 재시도 가능하고, 정답 시 아이콘이 HUD에 추가되며 대응 device가 글로우와 함께 잠금 해제된다(Task 4, 5).
6. P1을 풀다가 일부러 틀려서 전체 리셋되는 것을 확인한 뒤 끝까지 정답을 맞혀 코드 A 첫 자리를 얻는다(Task 7).
7. P2를 순서대로 클릭해 코드 A 둘째 자리를 얻는다.
8. P3에서 힌트 버튼으로 3단계 힌트를 확인하고, 4항목 분류로 코드 A 셋째 자리를 얻는다(Task 6, 8).
9. 코드 A 세 자리가 모두 채워지면 탈출문이 반응하고 게이트를 통과해 2막 내레이션으로 넘어간다(회귀 없음 확인).
10. 중간에 새로고침 후 "이어하기"로 복귀해도 아이콘·방문 기록·코드가 전부 유지된다.

- [ ] **Step 2: 발견된 문제 기록**

문제 발견 시 해당 태스크로 돌아가 수정하고 다시 Step 1을 반복한다. 이 태스크 자체는 커밋할 코드 변경이 없다(문제 수정 커밋은 해당 태스크 번호로 별도 커밋).
