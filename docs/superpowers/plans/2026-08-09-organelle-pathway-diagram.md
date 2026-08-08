# 소기관 경로 지도 재설계 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 퍼즐2(소기관 경로 지도)를 카드형 아이콘 목록에서, 참고 교과서 도식을 트레이싱한 단일 네온 아웃라인 다이어그램 + 오버레이 클릭존 방식으로 교체한다.

**Architecture:** `index.html` 단일 파일(빌드 없는 정적 HTML/CSS/JS) 안에서: (1) 신규 다이어그램 이미지 1장을 `<img>`로 깔고, (2) 그 위에 `%` 좌표로 배치한 투명 클릭존 + HTML 라벨을 오버레이하고, (3) 클릭 즉시 순서 검증하는 JS로 기존 `renderPath/renderP2Choices/checkSeq`를 교체한다. 방 배경의 "클린판 + `%` hotspot" 패턴을 모달 축소판으로 재사용하는 것과 동일한 사고방식.

**Tech Stack:** Vanilla JS/CSS/HTML, PowerShell(`scripts/prep-asset.ps1`)로 에셋 후처리, 구글 제미나이(나노바나나)를 크롬 자동화로 조작해 이미지 생성. 테스트 러너 없음 — 전부 로컬 `python -m http.server`로 띄워서 브라우저 육안 검증.

## Global Constraints

- 팔레트는 기존 `:root` 변수만 사용: `--bg #0a0d16 --panel #141a2b --panel-alt #1c2540 --line #2c3a5e --blue #6fa8ff --blue-dim #3f5f9e --cyan #5be3ee --amber #ffbf5c --green #57e6a8 --red #ff6f6f`.
- 새 이미지는 마젠타(#ff00ff) 단색 배경, 도형/실루엣만 (텍스트/라벨 없음).
- 정답 경로: 핵 → 리보솜 → 소포체 → 골지체 → 분비소낭 (5단계). 함정: 라이소좀, 손상된 세포소기관(식포/이물질 통합).
- 클릭 검증은 노드 클릭 즉시(확인 버튼 없음) — 틀리면 즉시 초기화+피드백.
- 퍼즐1/퍼즐3, 2막/3막은 이번 범위 아님 — 손대지 않는다.
- 참고 이미지: `ref/[비상교육] 고등_세포와 물질대사_1-2_030p_세포소기관의 유기적 작용.jpg`
- 스펙 원본: `docs/superpowers/specs/2026-08-09-organelle-pathway-diagram-design.md`

---

### Task 1: 다이어그램 에셋 생성

**Files:**
- Create: `assets/sprites/puzzles/organelle-path-diagram.png`
- Create: `assets/sprites/_raw/organelle-path-diagram-raw.png` (나노바나나 원본, 후처리 전)

**Interfaces:**
- Produces: 최종 PNG 파일의 실측 `W x H` 픽셀 크기 (다음 태스크들이 `naturalW`/`naturalH`로 씀). alpha 트림된 투명 배경 PNG.

- [ ] **Step 1: 폴더 준비**

```powershell
New-Item -ItemType Directory -Force -Path 'assets\sprites\puzzles' | Out-Null
```

- [ ] **Step 2: 나노바나나로 생성**

크롬으로 gemini.google.com 열어서 (기존 이 대화 스레드 재사용 가능), `ref/[비상교육]...030p_세포소기관의 유기적 작용.jpg` 를 첨부하고 아래 요청으로 생성:

> "첨부한 세포소기관 도식을, 이 대화에서 만든 방탈출 게임의 네온 아웃라인 픽셀아트 톤(발광 시안/파랑 라인, 어두운 배경)으로 다시 그려줘. 구도와 각 소기관 모양·배치는 최대한 원본 그대로 트레이싱하되(핵, 거친면소포체+리보솜, 매끈면소포체, 골지체, 운반소낭 2개, 세포막, 라이소좀, 손상된 세포소기관/식포), 텍스트/라벨은 절대 넣지 말고 도형만. 배경은 순수 마젠타(#ff00ff) 단색."

결과 다운로드 → `assets/sprites/_raw/organelle-path-diagram-raw.png` 로 저장. 코너에 반짝이(sparkle) 아이콘 끼어들면(자주 생기는 버릇, `asset-harness.md` §6 참고) PowerShell `System.Drawing`으로 그 자리만 마젠타로 덮어써서 제거.

- [ ] **Step 3: 크롭/키잉**

```powershell
powershell -NoProfile -File scripts/prep-asset.ps1 -Src assets/sprites/_raw/organelle-path-diagram-raw.png -Out assets/sprites/puzzles/organelle-path-diagram.png
```

출력되는 `W x H` 값을 기록해둔다 (Task 2에서 씀).

- [ ] **Step 4: 육안 검증**

`assets/sprites/puzzles/organelle-path-diagram.png` 를 열어서 확인:
- 8개 요소(핵/거친면ER+리보솜/매끈면ER/골지체/운반소낭 2개/라이소좀/손상세포소기관 or 식포) 각각 형태로 구분 가능한지
- 텍스트/라벨 없는지 (있으면 Step 2 재요청)
- 톤이 기존 `assets/sprites/devices/*.png` 와 안 튀는지

- [ ] **Step 5: Commit**

```bash
git add assets/sprites/puzzles/organelle-path-diagram.png assets/sprites/_raw/organelle-path-diagram-raw.png
git commit -m "asset: add traced neon-outline organelle pathway diagram"
```

---

### Task 2: 데이터 모델 + CSS 교체

**Files:**
- Modify: `index.html:546-556` (`p2Correct`, `p2All`, `p2Icons` 상수)
- Modify: `index.html:224-238` (`.seq-row`/`.seq-btn`/`.path-row` 등 구CSS 블록)

**Interfaces:**
- Consumes: Task 1의 `organelle-path-diagram.png` 실측 `W x H`.
- Produces: `p2Correct` (문자열 배열, 5개), `p2Nodes` (객체 배열 — `id`, `label`, `x`, `y`, `w`, `h` 필드. `x/y`는 다이어그램 컨테이너 기준 `%`, `w/h`는 클릭존 크기 `%`). 이후 Task 4가 이 배열을 순회해서 오버레이를 만듦.

- [ ] **Step 1: 기존 상수 교체**

`index.html:546-556` 전체를:

```js
/* ============ puzzle 2 ============ */
const p2Correct=["핵","리보솜","소포체","골지체","분비소낭"];
// x/y/w/h는 organelle-path-diagram.png 위에서 %로 잡은 클릭존.
// 실측 좌표는 Task 6에서 브라우저로 보며 확정 — 지금은 참고 이미지 구도를
// 눈대중으로 옮긴 초기값(전체 다이어그램 폭 대비 %).
const p2Nodes=[
  {id:'핵',       x:10, y:22, w:16, h:30},
  {id:'리보솜',   x:16, y:46, w:12, h:14},
  {id:'소포체',   x:30, y:52, w:20, h:24},
  {id:'골지체',   x:52, y:56, w:18, h:20},
  {id:'분비소낭', x:74, y:38, w:8,  h:10},
  {id:'라이소좀', x:60, y:78, w:10, h:12},
  {id:'손상된 세포소기관', x:78, y:78, w:14, h:14}
];
```

- [ ] **Step 2: 구 CSS를 다이어그램 CSS로 교체**

`index.html:224-238` (`.seq-row` 부터 `.seq-answer` 까지) 를 삭제하고 그 자리에:

```css
.p2-diagram-wrap{position:relative;width:100%;margin-bottom:14px;border:1px solid var(--line);
  border-radius:4px;overflow:hidden;background:#0c1120;}
.p2-diagram-wrap img{display:block;width:100%;height:auto;}
.p2-node{position:absolute;cursor:pointer;border:1px solid transparent;border-radius:4px;
  transition:all .15s ease;}
.p2-node:hover{border-color:var(--blue-dim);background:rgba(111,168,255,0.08);}
.p2-node.correct{border-color:var(--green);background:rgba(87,230,168,0.12);
  box-shadow:0 0 10px rgba(87,230,168,0.4);pointer-events:none;}
.p2-node-label{position:absolute;bottom:2px;left:2px;right:2px;font-family:var(--mono);
  font-size:9.5px;color:var(--text-dim);text-align:center;pointer-events:none;
  text-shadow:0 1px 2px rgba(0,0,0,0.8);}
.p2-node.correct .p2-node-label{color:var(--green);}
.p2-progress{font-family:var(--mono);font-size:11px;color:var(--cyan);letter-spacing:0.05em;
  margin-bottom:10px;min-height:16px;}
.p2-particle{position:absolute;width:4px;height:4px;border-radius:50%;background:#eaf6ff;
  box-shadow:0 0 5px rgba(234,246,255,0.9);opacity:0;animation:p2Flow 1.1s ease-out forwards;}
@keyframes p2Flow{0%{opacity:0;transform:scale(0.6);}15%{opacity:1;}100%{opacity:0;transform:scale(1.1);}}
```

- [ ] **Step 3: 문법 확인**

브라우저에서 `index.html` 열어서 콘솔에 JS 에러 없는지 확인 (아직 렌더링 함수는 안 바꿨으므로 퍼즐2 모달은 비어있거나 에러날 수 있음 — 이 단계에서는 "페이지 로드 자체가 깨지지 않는지"만 확인).

- [ ] **Step 4: Commit**

```bash
git add index.html
git commit -m "refactor: replace puzzle2 data model with node-based diagram schema"
```

---

### Task 3: 모달2 마크업 교체

**Files:**
- Modify: `index.html:331-342` (`#modal-2` 블록)
- Modify: `index.html:493` (`openPuzzle()` 의 `if(id===2)` 분기)

**Interfaces:**
- Consumes: Task 2의 `.p2-diagram-wrap`/`.p2-progress` CSS 클래스.
- Produces: `#p2-diagram-wrap` 컨테이너 DOM(빈 상태) — Task 4가 여기에 이미지+노드를 채워 넣음.

- [ ] **Step 1: 모달 마크업 교체**

`index.html:331-342` 전체를:

```html
    <div class="modal-overlay" id="modal-2"><div class="modal">
      <button class="modal-close" onclick="closeModal(2)">✕</button>
      <h3>소기관 경로 지도</h3><div class="modal-sub">PUZZLE 2 · 세포 소기관의 구조와 기능</div>
      <div class="clue-box">분비 단백질이 합성되어 세포 밖으로 나가기까지의 경로를 순서대로 클릭하라. (분해 경로가 섞여 있다)</div>
      <div class="p2-progress" id="p2-progress">경로를 선택하라 →</div>
      <div class="p2-diagram-wrap" id="p2-diagram-wrap"></div>
      <button class="btn ghost" style="padding:8px 16px;font-size:12px;" onclick="resetSeq()">다시 선택</button>
      <div class="feedback" id="p2-feedback"></div>
    </div></div>
```

- [ ] **Step 2: `openPuzzle()` 분기는 그대로 둠**

`index.html:493` 의 `if(id===2){ resetSeq(); }` 는 안 건드림 — Task 4에서 `resetSeq()` 자체를 새 렌더러 호출하도록 재작성하므로 호출부는 그대로 유효.

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "refactor: swap puzzle2 modal markup for diagram container"
```

---

### Task 4: 렌더링 + 클릭 검증 JS

**Files:**
- Modify: `index.html:557-603` (`p2Selected`, `renderPath()`, `renderP2Choices()`, `resetSeq()`, `checkSeq()` 전체 — Task 2에서 이미 지운 `p2Icons` 아래 이어지는 구간)

**Interfaces:**
- Consumes: `p2Correct`, `p2Nodes` (Task 2), `#p2-diagram-wrap`/`#p2-progress`/`#p2-feedback` (Task 3), `setDigit(idx,str)`/`solvedSet`/`checkAllSolved()`/`saveState()`/`refreshHotspots()` (기존 전역 함수 — `index.html` 다른 곳에 이미 정의됨, 시그니처는 `checkP3()`/`checkSeq()` 기존 사용부와 동일).
- Produces: `resetSeq()` (모달 열 때 호출됨, 오버레이 재생성), `spawnP2Particles()` (완료 연출용, 외부에서 호출 안 됨).

- [ ] **Step 1: 기존 4개 함수를 새 구현으로 교체**

`index.html:557` (`let p2Selected=[];`) 부터 `index.html:603` (`checkSeq()` 닫는 `}`) 까지를 통째로:

```js
let p2Step=0; // 다음에 맞춰야 할 p2Correct의 인덱스

function resetSeq(){
  p2Step=0;
  document.getElementById('p2-feedback').textContent="";
  document.getElementById('p2-progress').textContent="경로를 선택하라 →";
  renderP2Diagram();
}

function renderP2Diagram(){
  const wrap=document.getElementById('p2-diagram-wrap');
  wrap.innerHTML="";
  const img=document.createElement('img');
  img.src='assets/sprites/puzzles/organelle-path-diagram.png';
  img.alt='';
  wrap.appendChild(img);
  p2Nodes.forEach(n=>{
    const el=document.createElement('div');
    el.className='p2-node';
    el.style.left=n.x+'%'; el.style.top=n.y+'%';
    el.style.width=n.w+'%'; el.style.height=n.h+'%';
    el.dataset.id=n.id;
    const label=document.createElement('div');
    label.className='p2-node-label';
    label.textContent=n.id;
    el.appendChild(label);
    el.onclick=()=>onP2NodeClick(n.id, el);
    wrap.appendChild(el);
  });
}

function onP2NodeClick(id, el){
  if(p2Step>=p2Correct.length) return; // 이미 완주함
  if(id===p2Correct[p2Step]){
    el.classList.add('correct');
    p2Step++;
    document.getElementById('p2-feedback').textContent="";
    if(p2Step===p2Correct.length){
      document.getElementById('p2-progress').textContent=p2Correct.join(' → ')+' — 완료';
      spawnP2Particles();
      const fb=document.getElementById('p2-feedback');
      fb.innerHTML='<span style="color:var(--green)">✓ 경로가 일치한다. 코드 A 둘째 자리 확보: 4</span>';
      setDigit(1,"4"); solvedSet.add(2); checkAllSolved(); saveState(); refreshHotspots();
    } else {
      document.getElementById('p2-progress').textContent=p2Correct.slice(0,p2Step).join(' → ')+' → ?';
    }
  } else {
    document.getElementById('p2-feedback').innerHTML='<span style="color:var(--red)">경로가 일치하지 않는다. 다시 선택하라.</span>';
    resetSeq();
  }
}

function spawnP2Particles(){
  const wrap=document.getElementById('p2-diagram-wrap');
  p2Nodes.slice(0,5).forEach((n,i)=>{
    setTimeout(()=>{
      const p=document.createElement('div');
      p.className='p2-particle';
      p.style.left=(n.x+n.w/2)+'%'; p.style.top=(n.y+n.h/2)+'%';
      wrap.appendChild(p);
      setTimeout(()=>p.remove(), 1200);
    }, i*180);
  });
}
```

- [ ] **Step 2: 브라우저 확인 — 정상 진행**

로컬 서버로 열고, device2 상호작용 → 퍼즐2 모달 진입 → 핵→리보솜→소포체→골지체→분비소낭 순서로 클릭. 각 클릭마다 `.p2-node.correct` 초록 강조가 남는지, `#p2-progress` 텍스트가 단계별로 늘어나는지 확인. 마지막 클릭 후 파티클 5개가 순차로 반짝이며 사라지는지, `#p2-feedback` 에 초록 완료 문구 뜨는지 확인.

- [ ] **Step 3: 브라우저 확인 — 오답/함정**

모달 재입장 후, 순서를 틀리게 클릭(예: 리보솜 전에 골지체) → 빨간 오답 피드백 뜨고 전체 초기화(`.correct` 클래스 다 없어짐)되는지 확인. 라이소좀/손상된 세포소기관 클릭도 동일하게 즉시 리셋되는지 확인.

- [ ] **Step 4: Commit**

```bash
git add index.html
git commit -m "feat: click-to-validate organelle pathway diagram interaction"
```

---

### Task 5: 힌트 텍스트 갱신

**Files:**
- Modify: `index.html:713` (`hints` 배열의 퍼즐2 힌트 문자열)

**Interfaces:**
- Consumes: 없음 (독립적인 텍스트 수정).

- [ ] **Step 1: 힌트 문구를 핵 포함 5단계로 갱신**

`index.html:713`:

```js
  "소기관 경로 지도: 핵에서 만들어진 정보로 리보솜이 단백질을 합성한다. 리보솜 → 소포체 → 골지체를 거쳐 분비소낭에 담겨 나간다 — 라이소좀 쪽은 분해 경로다.",
```

- [ ] **Step 2: 확인**

퍼즐2 모달에서 힌트(★ 마커) 열어서 새 문구 뜨는지 확인.

- [ ] **Step 3: Commit**

```bash
git add index.html
git commit -m "docs: update puzzle2 hint text for 5-step pathway with nucleus"
```

---

### Task 6: 좌표 실측 튜닝 (최종)

**Files:**
- Modify: `index.html` (`p2Nodes` 의 `x/y/w/h` 값만)

**Interfaces:**
- Consumes: Task 1의 최종 이미지, Task 2의 `p2Nodes` 배열.
- Produces: 실제 도형 위치와 정확히 맞는 클릭존 좌표.

- [ ] **Step 1: 브라우저로 열어 클릭존과 그림 어긋남 확인**

퍼즐2 모달에서 각 `.p2-node` 의 점선/hover 영역(마우스 올려서 확인)이 다이어그램 그림의 실제 도형 위치와 맞는지 하나씩 확인.

- [ ] **Step 2: 어긋난 노드는 `p2Nodes` 의 `x/y/w/h` 를 % 단위로 수정**

브라우저 개발자 도구로 이미지 위 마우스 좌표를 `(offsetX/img.width*100)`, `(offsetY/img.height*100)` 로 환산하거나, 눈대중으로 2~3% 단위 조정 후 새로고침 반복.

- [ ] **Step 3: 전체 플로우 재검증**

정답 순서 클릭 → 완료 연출 → 오답/함정 클릭 → 리셋, 전부 한 번씩 다시 확인.

- [ ] **Step 4: Commit**

```bash
git add index.html
git commit -m "fix: tune puzzle2 diagram click-zone coordinates to match art"
```
