# 삼투압 게이트 시뮬레이션 전환 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 퍼즐3(삼투압 게이트)의 물 흐름 애니메이션을 "실행" 버튼 뒤에 가둬서, 플레이어가 관찰 후 스스로 답을 고르는 시뮬레이션형 퍼즐로 바꾼다.

**Architecture:** `index.html` 단일 파일 안에서 CSS 3줄 추가, HTML 마크업 소폭 추가(레벨 바 2개 + 실행 버튼 + 관찰 텍스트), JS는 기존 `renderP3()`를 "잠금 상태로 리셋"하도록 바꾸고 새 함수 `runOsmoSim()`을 추가한다. `checkP3()`는 변경 없음.

**Tech Stack:** 바닐라 HTML/CSS/JS, 빌드 도구·프레임워크·테스트 러너 없음. 브라우저에서 파일 직접 열어 수동 검증.

## Global Constraints

- 새 파일, 새 의존성, 새 라이브러리 없음 — `index.html` 하나만 수정.
- `checkP3()` 정답 판정 로직은 절대 변경하지 않는다 (spec: 데이터 흐름 항목).
- git 저장소 아님 (`git status` 불가) — 커밋 단계는 생략, 대신 수동 검증 체크리스트로 마무리.
- 스펙 범위 밖(퍼즐1/2, 2막/3막, 농도 슬라이더화)은 절대 건드리지 않는다.

---

### Task 1: 삼투압 게이트 실행-후-관찰 흐름 구현

**Files:**
- Modify: `index.html:198-208` (CSS, `.osmo-chamber` 근처에 레벨 바 스타일 추가)
- Modify: `index.html:334-356` (HTML, modal-3 마크업)
- Modify: `index.html:587-652` (JS, 퍼즐3 로직)

**Interfaces:**
- Consumes: 기존 `fillDots(containerId, count)`, `spawnOsmoWater()`, `openModalBase`, `closeModal`, `setDigit`, `checkAllSolved`, `saveState`, `refreshHotspots` — 전부 그대로 사용, 시그니처 불변.
- Produces: 새 전역 함수 `runOsmoSim()` (인자 없음, `onclick`에서 호출) — 이후 어떤 작업도 이 함수에 의존하지 않음 (범위 안에서 최종 기능).

- [ ] **Step 1: CSS — 레벨 바 + 비활성 스타일 추가**

`index.html`에서 `.osmo-arrow.selected{...}` 규칙(라인 208) 바로 뒤, `.atp-switch-row{...}` 규칙(라인 209) 앞에 삽입:

```css
  .osmo-arrow:disabled,.atp-opt:disabled{opacity:.35;cursor:not-allowed;pointer-events:none;}
  .osmo-run-row{display:flex;align-items:center;gap:12px;margin-bottom:10px;flex-wrap:wrap;}
  .osmo-run-row .btn{padding:8px 16px;font-size:12px;flex:none;}
  .osmo-run-row .feedback{margin-top:0;color:var(--text-dim);}
  .osmo-level{position:absolute;left:6px;right:6px;bottom:6px;height:4px;background:rgba(255,255,255,0.15);
    border-radius:2px;overflow:hidden;z-index:1;}
  .osmo-level-fill{height:100%;width:100%;background:var(--cyan);transition:width 2.6s ease;}
```

(`.osmo-chamber`는 이미 `position:relative`라 절대배치 자식이 그대로 붙는다. 새 파일 없음, 같은 `<style>` 블록 안.)

- [ ] **Step 2: HTML — modal-3 마크업에 레벨 바 / 실행 버튼 / 관찰 텍스트 추가**

현재:
```html
    <div class="modal-overlay" id="modal-3"><div class="modal">
      <button class="modal-close" onclick="closeModal(3)">✕</button>
      <h3>삼투압 게이트</h3><div class="modal-sub">PUZZLE 3 · 막을 통한 물질 이동</div>
      <div class="clue-box">세포 안 용질 농도 3%, 세포 밖 용질 농도 9% — 세포 밖이 고장액(高張液)이다. 막 중앙의 화살표를 클릭해 삼투에 의해 물이 이동하는 방향을 고르고, 이 이동에 ATP가 필요한지 답하라.</div>
      <div class="osmo-gate-wrap"><img class="osmo-gate-art" id="osmo-gate-art" src="assets/sprites/devices/device3-gate.png" alt=""></div>
      <div class="osmo-diagram">
        <div class="osmo-chamber"><div class="osmo-label">세포 안<br>용질 3%</div><div class="osmo-dots" id="osmo-dots-in"></div></div>
        <div class="osmo-membrane">
          <button class="osmo-arrow" id="osmo-arrow-left" title="세포 밖 → 안">◀</button>
          <button class="osmo-arrow" id="osmo-arrow-right" title="세포 안 → 밖">▶</button>
        </div>
        <div class="osmo-chamber"><div class="osmo-label">세포 밖<br>용질 9%</div><div class="osmo-dots" id="osmo-dots-out"></div></div>
        <div class="osmo-water-layer" id="osmo-water-layer"></div>
      </div>
      <div class="atp-switch-row">
        <span style="font-size:13px;color:var(--text-dim);">이 이동에 ATP가 필요한가?</span>
        <div class="atp-switch" id="atp-switch">
          <button class="atp-opt" data-v="yes">필요 (능동수송)</button>
          <button class="atp-opt" data-v="no">불필요 (확산·삼투)</button>
        </div>
      </div>
      <div class="feedback" id="p3-feedback"></div>
    </div></div>
```

다음으로 교체:
```html
    <div class="modal-overlay" id="modal-3"><div class="modal">
      <button class="modal-close" onclick="closeModal(3)">✕</button>
      <h3>삼투압 게이트</h3><div class="modal-sub">PUZZLE 3 · 막을 통한 물질 이동</div>
      <div class="clue-box">세포 안 용질 농도 3%, 세포 밖 용질 농도 9% — 세포 밖이 고장액(高張液)이다. 시뮬레이션을 실행해 물이 실제로 어느 쪽으로 이동하는지 관찰한 뒤, 막 중앙의 화살표로 방향을 고르고 이 이동에 ATP가 필요한지 답하라.</div>
      <div class="osmo-gate-wrap"><img class="osmo-gate-art" id="osmo-gate-art" src="assets/sprites/devices/device3-gate.png" alt=""></div>
      <div class="osmo-diagram">
        <div class="osmo-chamber"><div class="osmo-label">세포 안<br>용질 3%</div><div class="osmo-dots" id="osmo-dots-in"></div>
          <div class="osmo-level"><div class="osmo-level-fill" id="osmo-level-in"></div></div>
        </div>
        <div class="osmo-membrane">
          <button class="osmo-arrow" id="osmo-arrow-left" title="세포 밖 → 안">◀</button>
          <button class="osmo-arrow" id="osmo-arrow-right" title="세포 안 → 밖">▶</button>
        </div>
        <div class="osmo-chamber"><div class="osmo-label">세포 밖<br>용질 9%</div><div class="osmo-dots" id="osmo-dots-out"></div>
          <div class="osmo-level"><div class="osmo-level-fill" id="osmo-level-out"></div></div>
        </div>
        <div class="osmo-water-layer" id="osmo-water-layer"></div>
      </div>
      <div class="osmo-run-row">
        <button class="btn ghost" id="osmo-run-btn" onclick="runOsmoSim()">시뮬레이션 실행</button>
        <div class="feedback" id="p3-observe"></div>
      </div>
      <div class="atp-switch-row">
        <span style="font-size:13px;color:var(--text-dim);">이 이동에 ATP가 필요한가?</span>
        <div class="atp-switch" id="atp-switch">
          <button class="atp-opt" data-v="yes">필요 (능동수송)</button>
          <button class="atp-opt" data-v="no">불필요 (확산·삼투)</button>
        </div>
      </div>
      <div class="feedback" id="p3-feedback"></div>
    </div></div>
```

- [ ] **Step 3: JS — `renderP3()`를 잠금-리셋으로 바꾸고 `runOsmoSim()` 추가**

현재 (`index.html:587-631`):
```js
/* ============ puzzle 3 ============ */
let p3Dir=null, p3Atp=null, p3Solved=false;
function fillDots(id,count){
  const el=document.getElementById(id); if(!el) return; el.innerHTML="";
  for(let i=0;i<count;i++){
    const d=document.createElement('div'); d.className='osmo-dot';
    d.style.left=(Math.random()*88)+'%'; d.style.top=(Math.random()*80)+'%';
    el.appendChild(d);
  }
}
function spawnOsmoWater(){
  const layer = document.getElementById('osmo-water-layer');
  layer.innerHTML = "";
  const COUNT = 14;
  for(let i=0;i<COUNT;i++){
    const dot = document.createElement('div');
    dot.className = 'osmo-water';
    dot.style.top = (8 + Math.random()*84) + '%';
    dot.style.animationDuration = (3 + Math.random()*2.2) + 's';
    dot.style.animationDelay = (-Math.random()*5) + 's';
    layer.appendChild(dot);
  }
}
function renderP3(){
  document.getElementById('p3-feedback').textContent="";
  p3Dir=null; p3Atp=null; p3Solved=false;
  document.getElementById('osmo-gate-art').classList.remove('solved');
  fillDots('osmo-dots-in', 4);
  fillDots('osmo-dots-out', 12);
  spawnOsmoWater();
  const arrowL=document.getElementById('osmo-arrow-left'), arrowR=document.getElementById('osmo-arrow-right');
  arrowL.disabled=false; arrowR.disabled=false;
  arrowL.classList.remove('selected'); arrowR.classList.remove('selected');
  arrowL.onclick=()=>{ p3Dir='in'; updateP3ArrowUI(); checkP3(); };
  arrowR.onclick=()=>{ p3Dir='out'; updateP3ArrowUI(); checkP3(); };
  document.querySelectorAll('.atp-opt').forEach(btn=>{
    btn.disabled=false;
    btn.classList.remove('selected');
    btn.onclick=()=>{
      p3Atp = btn.dataset.v;
      document.querySelectorAll('.atp-opt').forEach(b=>b.classList.toggle('selected', b===btn));
      checkP3();
    };
  });
}
```

다음으로 교체 (`fillDots`, `spawnOsmoWater`는 그대로 두고 `renderP3`만 바꾸고, 그 뒤에 `runOsmoSim` 신규 추가):
```js
/* ============ puzzle 3 ============ */
let p3Dir=null, p3Atp=null, p3Solved=false, p3Running=false, p3RunGen=0;
function fillDots(id,count){
  const el=document.getElementById(id); if(!el) return; el.innerHTML="";
  for(let i=0;i<count;i++){
    const d=document.createElement('div'); d.className='osmo-dot';
    d.style.left=(Math.random()*88)+'%'; d.style.top=(Math.random()*80)+'%';
    el.appendChild(d);
  }
}
function spawnOsmoWater(){
  const layer = document.getElementById('osmo-water-layer');
  layer.innerHTML = "";
  const COUNT = 14;
  for(let i=0;i<COUNT;i++){
    const dot = document.createElement('div');
    dot.className = 'osmo-water';
    dot.style.top = (8 + Math.random()*84) + '%';
    dot.style.animationDuration = (3 + Math.random()*2.2) + 's';
    dot.style.animationDelay = (-Math.random()*5) + 's';
    layer.appendChild(dot);
  }
}
function renderP3(){
  document.getElementById('p3-feedback').textContent="";
  document.getElementById('p3-observe').textContent="";
  p3Dir=null; p3Atp=null; p3Solved=false; p3Running=false;
  document.getElementById('osmo-gate-art').classList.remove('solved');
  document.getElementById('osmo-dots-in').innerHTML="";
  document.getElementById('osmo-dots-out').innerHTML="";
  document.getElementById('osmo-water-layer').innerHTML="";
  document.getElementById('osmo-level-in').style.width="100%";
  document.getElementById('osmo-level-out').style.width="40%";
  const runBtn=document.getElementById('osmo-run-btn');
  runBtn.disabled=false; runBtn.textContent="시뮬레이션 실행";
  const arrowL=document.getElementById('osmo-arrow-left'), arrowR=document.getElementById('osmo-arrow-right');
  arrowL.disabled=true; arrowR.disabled=true;
  arrowL.classList.remove('selected'); arrowR.classList.remove('selected');
  arrowL.onclick=()=>{ p3Dir='in'; updateP3ArrowUI(); checkP3(); };
  arrowR.onclick=()=>{ p3Dir='out'; updateP3ArrowUI(); checkP3(); };
  document.querySelectorAll('.atp-opt').forEach(btn=>{
    btn.disabled=true;
    btn.classList.remove('selected');
    btn.onclick=()=>{
      p3Atp = btn.dataset.v;
      document.querySelectorAll('.atp-opt').forEach(b=>b.classList.toggle('selected', b===btn));
      checkP3();
    };
  });
}
function runOsmoSim(){
  if(p3Running || p3Solved) return;
  p3Running = true;
  const myGen = ++p3RunGen;
  const runBtn=document.getElementById('osmo-run-btn');
  runBtn.disabled=true; runBtn.textContent="시뮬레이션 실행 중…";
  document.getElementById('p3-observe').textContent="";
  fillDots('osmo-dots-in', 4);
  fillDots('osmo-dots-out', 12);
  spawnOsmoWater();
  document.getElementById('osmo-level-in').style.width="55%";
  document.getElementById('osmo-level-out').style.width="100%";
  setTimeout(()=>{
    if(myGen !== p3RunGen) return;
    if(!document.getElementById('modal-3').classList.contains('active')) return;
    p3Running = false;
    runBtn.disabled=false; runBtn.textContent="다시 실행";
    document.getElementById('p3-observe').textContent="관찰 결과: 물 입자가 세포 안 → 밖으로 이동했다.";
    if(!p3Solved){
      document.getElementById('osmo-arrow-left').disabled=false;
      document.getElementById('osmo-arrow-right').disabled=false;
      document.querySelectorAll('.atp-opt').forEach(b=>b.disabled=false);
    }
  }, 2800);
}
```

`updateP3ArrowUI()`, `checkP3()` (라인 632-652)는 그대로 둔다. 단 `checkP3()`의 정답 분기(`if(dirOk && atpOk){...}`) 안, 기존 마지막 줄 `document.querySelectorAll('.atp-opt').forEach(b=>b.disabled=true);` 바로 다음에 한 줄만 추가:

```js
    document.getElementById('osmo-run-btn').disabled=true;
```

- [ ] **Step 4: 브라우저 수동 검증**

`index.html`을 브라우저로 열고:
1. 새 게임 시작 → 룸 진입 → 삼투압 게이트(퍼즐3) 상호작용.
2. 모달이 열리자마자 화살표(◀▶)와 ATP 버튼이 흐릿하게(비활성) 보이는지, 챔버가 비어있고 레벨 바가 안=100%/밖=40%인지 확인.
3. "시뮬레이션 실행" 클릭 → 버튼이 "시뮬레이션 실행 중…"으로 바뀌고 클릭 불가 확인 → 용질 점이 나타나고 물 입자가 안→밖으로 흐르는 게 보이는지, 레벨 바가 안=55%/밖=100%로 서서히 변하는지 확인.
4. 약 2.8초 후 "관찰 결과: 물 입자가 세포 안 → 밖으로 이동했다." 텍스트가 뜨고, 화살표/ATP 버튼이 활성화되고, 실행 버튼이 "다시 실행"으로 바뀌는지 확인.
5. ▶(세포 안→밖) + "불필요(확산·삼투)" 선택 → 초록색 정답 피드백과 함께 코드 A 셋째 자리 "2"가 채워지는지, 실행 버튼이 다시 비활성화되는지 확인.
6. 모달을 닫고 퍼즐3을 재입장 → 처음 상태(비활성 컨트롤, 빈 챔버)로 리셋되는지 확인.
7. 재입장 후 실행 → 이번엔 ◀(밖→안) + "필요"처럼 오답 조합 선택 → 기존과 동일하게 빨간 오답 피드백만 뜨고 코드가 바뀌지 않는지 확인 (회귀 없음 확인).
8. 콘솔(F12)에 에러가 없는지 확인.

- [ ] **Step 5: 완료 확인**

Step 4의 8개 체크리스트가 전부 통과하면 이 태스크는 끝. (git 저장소가 아니므로 별도 커밋 없음 — 파일 저장 상태 그대로가 최종 결과물.)

---

## Self-Review

- **스펙 커버리지:** 배경/현재상태/설계 3개 컴포넌트(실행 버튼, 레벨 바, 관찰 텍스트)/데이터 흐름/에러·엣지 케이스(모달 재입장 stale timeout, 이미 정답 상태에서 재실행) 전부 Step 1-3 코드에 반영됨. 테스트 계획 5개 항목은 Step 4의 1-7번 체크로 커버됨 (콘솔 에러 확인 8번은 계획에 없던 항목이라 추가함).
- **플레이스홀더 스캔:** "TBD"/"나중에"/설명만 있고 코드 없는 단계 없음. 전부 실제 diff 코드 포함.
- **타입/이름 일관성:** `runOsmoSim`, `p3Running`, `p3RunGen`, `osmo-level-in`/`osmo-level-out`, `p3-observe`, `osmo-run-btn` — HTML/CSS/JS 세 군데에서 동일한 id/함수명 사용 확인됨.
