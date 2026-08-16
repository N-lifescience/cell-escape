# 삼투압 게이트 전면 재설계 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 퍼즐3(삼투압 게이트)를 캔버스 기반 입자 시뮬레이션 + 막 채널 선택 + 퍼즐2 연동 잠금 구조로 전면 재작성한다.

**Architecture:** `index.html` 단일 파일 안에서 세 영역을 교체한다 — (1) CSS: `.osmo-diagram` 관련 스타일을 캔버스/채널선택기/잠금오버레이용으로 교체, (2) HTML: `modal-3` 마크업을 캔버스+채널선택기+잠금오버레이 구조로 교체, (3) JS: 퍼즐3 블록(`fillDots`/`spawnOsmoWater`/`renderP3`/`runOsmoSim`/`updateP3ArrowUI`/`checkP3`)을 입자 엔진 기반으로 재작성. `checkP3()`의 정답 판정 로직(방향='out', ATP='no')과 코드 자리 확보 방식은 그대로 유지한다.

**Tech Stack:** 바닐라 HTML/CSS/JS. `<canvas>` 2D 컨텍스트 + `requestAnimationFrame`. 새 라이브러리·빌드 도구 없음. 이 프로젝트엔 테스트 러너가 없어 검증은 전부 브라우저 수동 확인(파일을 직접 열어 클릭/관찰)으로 한다.

## Global Constraints

- 새 파일, 새 의존성, 새 라이브러리 없음 — `index.html` 하나만 수정.
- `checkP3()`의 정답 조건(`p3Dir==='out' && p3Atp==='no'`)과 코드 자리(`setDigit(2,"2")`)는 절대 바꾸지 않는다.
- 퍼즐1/퍼즐2 자체 로직은 건드리지 않는다. 퍼즐2는 `solvedSet.has(2)` 조회로만 참조한다.
- 스펙 범위 밖(2막/3막, 농도 슬라이더화)은 건드리지 않는다.
- 참고 스펙: `docs/superpowers/specs/2026-08-09-osmotic-gate-simulation-design.md`

---

### Task 1: CSS — 캔버스 레이아웃 + 채널 선택기 + 잠금 오버레이 스타일

**Files:**
- Modify: `index.html:191-218` (기존 `.osmo-diagram`부터 `.osmo-level-fill`까지 블록 전체 교체. 183-190의 `.osmo-gate-wrap`/`.osmo-gate-art`/`gateActivate` 키프레임과 219-222의 `.atp-switch-row`/`.atp-switch`/`.atp-opt`는 그대로 둔다.)

**Interfaces:**
- Consumes: 없음 (순수 스타일).
- Produces: `#osmo-canvas`, `.osmo-chamber-label`(`.in`/`.out`), `.osmo-membrane-controls`, `.osmo-level`(`.in`/`.out`), `.osmo-level-fill`, `.osmo-lock-overlay`(`.hidden`), `.channel-row`, `.channel-opt`(`.selected`) — Task 2(HTML)와 Task 3(JS)이 이 클래스/id를 그대로 사용한다.

- [ ] **Step 1: 기존 191-218 라인 블록을 아래로 교체**

현재(index.html:191-218):
```css
  .osmo-diagram{position:relative;display:flex;align-items:stretch;height:130px;border:1px solid var(--line);border-radius:4px;overflow:hidden;margin-bottom:14px;}
  .osmo-water-layer{position:absolute;inset:0;pointer-events:none;overflow:hidden;}
  .osmo-water{position:absolute;width:4px;height:4px;border-radius:50%;background:#eaf6ff;opacity:0;
    box-shadow:0 0 5px rgba(234,246,255,0.9);animation-name:osmoFlow;animation-timing-function:linear;animation-iteration-count:infinite;}
  @keyframes osmoFlow{
    0%{ left:9%; opacity:0; }
    10%{ opacity:0.95; }
    88%{ opacity:0.95; }
    100%{ left:89%; opacity:0; }
  }
  .osmo-chamber{flex:1;position:relative;background:#0c1120;padding:8px;}
  .osmo-label{font-family:var(--mono);font-size:11px;color:var(--text-dim);text-align:center;position:relative;z-index:1;}
  .osmo-dots{position:absolute;inset:26px 6px 6px 6px;}
  .osmo-dot{position:absolute;width:5px;height:5px;border-radius:50%;background:var(--cyan);opacity:0.75;}
  .osmo-membrane{width:48px;flex:none;background:rgba(111,168,255,0.06);
    border-left:1px dashed var(--blue-dim);border-right:1px dashed var(--blue-dim);
    display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;}
  .osmo-arrow{width:30px;height:30px;border-radius:50%;background:#101728;border:1px solid var(--line);
    color:var(--text-dim);cursor:pointer;font-size:12px;transition:all .15s ease;}
  .osmo-arrow:hover:not(:disabled){border-color:var(--blue-dim);}
  .osmo-arrow.selected{border-color:var(--cyan);color:var(--cyan);background:rgba(91,227,238,0.18);box-shadow:0 0 10px rgba(91,227,238,0.35);}
  .osmo-arrow:disabled,.atp-opt:disabled,#osmo-run-btn:disabled{opacity:.35;cursor:not-allowed;pointer-events:none;}
  .osmo-run-row{display:flex;align-items:center;gap:12px;margin-bottom:10px;flex-wrap:wrap;}
  .osmo-run-row .btn{padding:8px 16px;font-size:12px;flex:none;}
  .osmo-run-row .feedback{margin-top:0;color:var(--text-dim);}
  .osmo-level{position:absolute;left:6px;right:6px;bottom:6px;height:4px;background:rgba(255,255,255,0.15);
    border-radius:2px;overflow:hidden;z-index:1;}
  .osmo-level-fill{height:100%;width:100%;background:var(--cyan);transition:width 2.6s ease;}
```

다음으로 교체:
```css
  .osmo-diagram{position:relative;height:150px;border:1px solid var(--line);border-radius:4px;overflow:hidden;margin-bottom:14px;background:#0c1120;}
  #osmo-canvas{position:absolute;inset:0;width:100%;height:100%;display:block;}
  .osmo-chamber-label{position:absolute;top:8px;font-family:var(--mono);font-size:14px;font-weight:600;color:var(--text);
    text-shadow:0 1px 3px rgba(0,0,0,0.9);z-index:2;}
  .osmo-chamber-label span{color:var(--cyan);}
  .osmo-chamber-label.in{left:8px;}
  .osmo-chamber-label.out{right:8px;text-align:right;}
  .osmo-membrane-controls{position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);
    display:flex;flex-direction:column;gap:8px;z-index:2;}
  .osmo-arrow{width:30px;height:30px;border-radius:50%;background:#101728;border:1px solid var(--line);
    color:var(--text-dim);cursor:pointer;font-size:12px;transition:all .15s ease;}
  .osmo-arrow:hover:not(:disabled){border-color:var(--blue-dim);}
  .osmo-arrow.selected{border-color:var(--cyan);color:var(--cyan);background:rgba(91,227,238,0.18);box-shadow:0 0 10px rgba(91,227,238,0.35);}
  .osmo-arrow:disabled,.atp-opt:disabled,#osmo-run-btn:disabled,.channel-opt:disabled{opacity:.35;cursor:not-allowed;pointer-events:none;}
  .osmo-level{position:absolute;bottom:6px;width:42%;height:4px;background:rgba(255,255,255,0.15);border-radius:2px;overflow:hidden;z-index:2;}
  .osmo-level.in{left:8px;}
  .osmo-level.out{right:8px;}
  .osmo-level-fill{height:100%;width:30%;background:var(--cyan);transition:width .4s ease;}
  .osmo-lock-overlay{position:absolute;inset:0;z-index:3;display:flex;align-items:center;justify-content:center;
    text-align:center;padding:16px;font-size:13px;line-height:1.6;color:var(--text-dim);background:rgba(5,7,12,0.88);}
  .osmo-lock-overlay.hidden{display:none;}
  .osmo-run-row{display:flex;align-items:center;gap:12px;margin-bottom:10px;flex-wrap:wrap;}
  .osmo-run-row .btn{padding:8px 16px;font-size:12px;flex:none;}
  .osmo-run-row .feedback{margin-top:0;color:var(--text-dim);}
  .channel-row{display:flex;align-items:center;gap:8px;margin-bottom:10px;flex-wrap:wrap;}
  .channel-row .channel-label{font-size:12px;color:var(--text-dim);flex:none;}
  .channel-opt{font-family:var(--sans);font-size:11px;background:#101728;border:1px solid var(--line);color:var(--text-dim);
    padding:6px 10px;border-radius:14px;cursor:pointer;transition:all .15s ease;}
  .channel-opt:hover:not(:disabled){border-color:var(--blue-dim);}
  .channel-opt.selected{background:var(--blue);color:var(--bg);border-color:var(--blue);font-weight:700;}
```

- [ ] **Step 2: 브라우저로 열어 CSS 파싱 에러 없는지 확인**

`index.html`을 브라우저로 열고 콘솔(F12)에 CSS 관련 에러가 없는지 확인. (이 시점엔 아직 HTML/JS를 안 바꿔서 옛 마크업과 새 CSS가 안 맞아 레이아웃이 깨져 보이는 게 정상 — Task 2까지 끝나야 정상화됨. 여기선 콘솔 에러 유무만 확인.)

---

### Task 2: HTML — modal-3 마크업을 캔버스 구조로 교체

**Files:**
- Modify: `index.html:344-374` (`modal-3` 전체 블록)

**Interfaces:**
- Consumes: Task 1의 CSS 클래스/id 전부.
- Produces: `#osmo-canvas`(width=480,height=150 속성), `#osmo-conc-in`/`#osmo-conc-out`, `#osmo-lock-overlay`, `#p3-clue`, `.channel-opt[data-channel]`(simple/facilitated/active), `#osmo-arrow-left`/`#osmo-arrow-right`, `#osmo-level-in`/`#osmo-level-out`, `#osmo-run-btn`, `#p3-observe`, `#atp-switch`, `.atp-opt[data-v]`, `#p3-feedback` — Task 3(JS)가 이 id들을 그대로 참조한다.

- [ ] **Step 1: 344-374 라인 블록을 아래로 교체**

현재(index.html:344-374):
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

다음으로 교체:
```html
    <div class="modal-overlay" id="modal-3"><div class="modal">
      <button class="modal-close" onclick="closeModal(3)">✕</button>
      <h3>삼투압 게이트</h3><div class="modal-sub">PUZZLE 3 · 막을 통한 물질 이동</div>
      <div class="clue-box" id="p3-clue">농도 데이터 판독 불가 — 소기관 경로 진단(퍼즐 2)을 먼저 완료하라.</div>
      <div class="osmo-gate-wrap"><img class="osmo-gate-art" id="osmo-gate-art" src="assets/sprites/devices/device3-gate.png" alt=""></div>
      <div class="osmo-diagram">
        <canvas id="osmo-canvas" width="480" height="150"></canvas>
        <div class="osmo-chamber-label in">세포 안<br><span id="osmo-conc-in">?</span></div>
        <div class="osmo-chamber-label out">세포 밖<br><span id="osmo-conc-out">?</span></div>
        <div class="osmo-membrane-controls">
          <button class="osmo-arrow" id="osmo-arrow-left" title="세포 밖 → 안">◀</button>
          <button class="osmo-arrow" id="osmo-arrow-right" title="세포 안 → 밖">▶</button>
        </div>
        <div class="osmo-level in"><div class="osmo-level-fill" id="osmo-level-in"></div></div>
        <div class="osmo-level out"><div class="osmo-level-fill" id="osmo-level-out"></div></div>
        <div class="osmo-lock-overlay" id="osmo-lock-overlay">농도 데이터 판독 불가 — 소기관 경로 진단(퍼즐 2)을 먼저 완료하라.</div>
      </div>
      <div class="channel-row">
        <span class="channel-label">막 채널:</span>
        <button class="channel-opt" data-channel="simple">단순확산</button>
        <button class="channel-opt" data-channel="facilitated">촉진확산</button>
        <button class="channel-opt" data-channel="active">능동수송</button>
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

- [ ] **Step 2: 브라우저로 열어 레이아웃 확인**

`index.html`을 열고 퍼즐3 모달을 열어본다. 이 시점엔 아직 JS(Task 3)를 안 바꿔서 `renderP3`가 옛 id(`osmo-dots-in` 등)를 찾다 콘솔 에러가 날 수 있음 — 정상. 캔버스 박스와 라벨/화살표/채널 버튼이 레이아웃상 겹치지 않고 배치되는지만 육안 확인.

---

### Task 3: JS — 입자 엔진 + renderP3/runOsmoSim 재작성

**Files:**
- Modify: `index.html:605-721` (`/* ============ puzzle 3 ============ */` 주석부터 `checkP3()` 끝까지 전체)

**Interfaces:**
- Consumes: `solvedSet`(Set, 기존 전역), `setDigit(i,val)`, `checkAllSolved()`, `saveState()`, `refreshHotspots()` — 전부 기존 함수, 시그니처 불변. Task 1/2에서 만든 CSS 클래스와 HTML id 전부.
- Produces: `renderP3()`, `runOsmoSim()`, `checkP3()`, `updateP3ArrowUI()` — `modal-3` 오픈 시 `renderP3()` 호출은 기존 코드(`index.html:494` 부근 `if(id===3){ renderP3(); }`)가 이미 하고 있으므로 그 부분은 안 건드림.

- [ ] **Step 1: 605-721 라인 블록 전체를 아래로 교체**

현재 블록은 `fillDots`, `spawnOsmoWater`, `renderP3`, `runOsmoSim`, `updateP3ArrowUI`, `checkP3` 여섯 함수로 구성되어 있다 (정확한 현재 코드는 `index.html:605-721`을 직접 열어서 확인 — 아래 새 코드로 통째로 바꾼다).

다음 코드로 교체:
```js
/* ============ puzzle 3 ============ */
let p3Dir=null, p3Atp=null, p3Solved=false, p3Running=false, p3RunGen=0, p3Channel='simple';
const OSMO_W=480, OSMO_H=150, OSMO_MEMBRANE_X0=216, OSMO_MEMBRANE_X1=264;
const OSMO_CHANNEL_GAPS={
  simple:      [[55,85]],
  facilitated: [[15,45],[60,90],[105,135]],
  active:      [[55,85]],
};
const OSMO_CHANNEL_RATE={ simple:0.006, facilitated:0.02, active:0.006 };
let osmoParticles=[];
let osmoAtpFlashes=[];
let osmoRafId=null;

function osmoCanvasCtx(){
  const cv=document.getElementById('osmo-canvas');
  if(!cv) return null;
  const dpr=window.devicePixelRatio||1;
  if(cv.width!==Math.round(OSMO_W*dpr) || cv.height!==Math.round(OSMO_H*dpr)){
    cv.width=Math.round(OSMO_W*dpr); cv.height=Math.round(OSMO_H*dpr);
  }
  const ctx=cv.getContext('2d');
  ctx.setTransform(dpr,0,0,dpr,0,0);
  return ctx;
}

function initOsmoParticles(){
  osmoParticles=[];
  const mk=(kind,chamber,count)=>{
    const xr = chamber==='in' ? [8, OSMO_MEMBRANE_X0-8] : [OSMO_MEMBRANE_X1+8, OSMO_W-8];
    for(let i=0;i<count;i++){
      osmoParticles.push({
        kind, chamber,
        x: xr[0]+Math.random()*(xr[1]-xr[0]),
        y: 10+Math.random()*(OSMO_H-20),
        vx:(Math.random()-0.5)*0.6, vy:(Math.random()-0.5)*0.6,
      });
    }
  };
  mk('water','in',20); mk('water','out',8);
  mk('solute','in',4); mk('solute','out',12);
  osmoAtpFlashes=[];
}

function osmoChamberBounds(chamber){
  return chamber==='in' ? [6,OSMO_MEMBRANE_X0-6] : [OSMO_MEMBRANE_X1+6,OSMO_W-6];
}

function stepOsmoParticles(){
  const rate = OSMO_CHANNEL_RATE[p3Channel];
  const gaps = OSMO_CHANNEL_GAPS[p3Channel];
  osmoParticles.forEach(p=>{
    p.x+=p.vx; p.y+=p.vy;
    if(Math.random()<0.02){ p.vx=(Math.random()-0.5)*0.6; p.vy=(Math.random()-0.5)*0.6; }
    const [lo,hi]=osmoChamberBounds(p.chamber);
    if(p.y<8||p.y>OSMO_H-8) p.vy*=-1;
    p.y=Math.max(8,Math.min(OSMO_H-8,p.y));
    if(p.x<lo){ p.x=lo; p.vx*=-1; }
    if(p.x>hi){ p.x=hi; p.vx*=-1; }
    if(p.kind==='water'){
      const nearMembrane = p.chamber==='in' ? p.x>OSMO_MEMBRANE_X0-14 : p.x<OSMO_MEMBRANE_X1+14;
      if(nearMembrane){
        const inGap = gaps.some(([g0,g1])=>p.y>=g0-4 && p.y<=g1+4);
        if(inGap){
          const chance = p.chamber==='in' ? rate : rate/4;
          if(Math.random()<chance){
            p.chamber = p.chamber==='in' ? 'out' : 'in';
            p.x = p.chamber==='in' ? OSMO_MEMBRANE_X0-8 : OSMO_MEMBRANE_X1+8;
            if(p3Channel==='active') osmoAtpFlashes.push({x:(OSMO_MEMBRANE_X0+OSMO_MEMBRANE_X1)/2,y:p.y,life:18});
          }
        }
      }
    }
  });
  osmoAtpFlashes.forEach(f=>f.life--);
  osmoAtpFlashes=osmoAtpFlashes.filter(f=>f.life>0);
}

function drawOsmoParticles(){
  const ctx=osmoCanvasCtx(); if(!ctx) return;
  ctx.clearRect(0,0,OSMO_W,OSMO_H);
  ctx.fillStyle='#0c1120'; ctx.fillRect(0,0,OSMO_W,OSMO_H);
  ctx.strokeStyle='rgba(111,168,255,0.35)'; ctx.setLineDash([4,4]);
  ctx.beginPath(); ctx.moveTo(OSMO_MEMBRANE_X0,0); ctx.lineTo(OSMO_MEMBRANE_X0,OSMO_H); ctx.stroke();
  ctx.beginPath(); ctx.moveTo(OSMO_MEMBRANE_X1,0); ctx.lineTo(OSMO_MEMBRANE_X1,OSMO_H); ctx.stroke();
  ctx.setLineDash([]);
  ctx.fillStyle='rgba(111,168,255,0.06)'; ctx.fillRect(OSMO_MEMBRANE_X0,0,OSMO_MEMBRANE_X1-OSMO_MEMBRANE_X0,OSMO_H);
  ctx.fillStyle='#0c1120';
  OSMO_CHANNEL_GAPS[p3Channel].forEach(([g0,g1])=>{ ctx.fillRect(OSMO_MEMBRANE_X0,g0,OSMO_MEMBRANE_X1-OSMO_MEMBRANE_X0,g1-g0); });
  osmoParticles.forEach(p=>{
    if(p.kind==='water'){
      ctx.fillStyle='#5be3ee'; ctx.shadowColor='rgba(91,227,238,0.8)'; ctx.shadowBlur=4;
      ctx.beginPath(); ctx.arc(p.x,p.y,3,0,Math.PI*2); ctx.fill();
    } else {
      ctx.shadowBlur=0; ctx.fillStyle='#ffbf5c';
      ctx.beginPath(); ctx.arc(p.x,p.y,7,0,Math.PI*2); ctx.fill();
    }
  });
  ctx.shadowBlur=0;
  osmoAtpFlashes.forEach(f=>{
    ctx.fillStyle=`rgba(255,191,92,${f.life/18})`;
    ctx.font='12px sans-serif'; ctx.textAlign='center';
    ctx.fillText('⚡',f.x,f.y-8);
  });
}

function updateOsmoLevels(){
  const countIn = osmoParticles.filter(p=>p.kind==='water'&&p.chamber==='in').length;
  const countOut = osmoParticles.filter(p=>p.kind==='water'&&p.chamber==='out').length;
  const total = countIn+countOut || 1;
  document.getElementById('osmo-level-in').style.width = Math.max(15,Math.round(countIn/total*100))+'%';
  document.getElementById('osmo-level-out').style.width = Math.max(15,Math.round(countOut/total*100))+'%';
}

function renderP3(){
  document.getElementById('p3-feedback').textContent="";
  document.getElementById('p3-observe').textContent="";
  p3Dir=null; p3Atp=null; p3Solved=false; p3Running=false; p3RunGen++; p3Channel='simple';
  if(osmoRafId){ cancelAnimationFrame(osmoRafId); osmoRafId=null; }
  document.getElementById('osmo-gate-art').classList.remove('solved');
  const unlocked = solvedSet.has(2);
  document.getElementById('osmo-lock-overlay').classList.toggle('hidden', unlocked);
  document.getElementById('p3-clue').textContent = unlocked
    ? '막의 채널 종류를 골라 시뮬레이션을 실행해 물이 실제로 어느 쪽으로 이동하는지 관찰한 뒤, 막 중앙의 화살표로 방향을 고르고 이 이동에 ATP가 필요한지 답하라.'
    : '농도 데이터 판독 불가 — 소기관 경로 진단(퍼즐 2)을 먼저 완료하라.';
  document.getElementById('osmo-conc-in').textContent = unlocked ? '용질 3%' : '?';
  document.getElementById('osmo-conc-out').textContent = unlocked ? '용질 9%' : '?';
  initOsmoParticles();
  drawOsmoParticles();
  document.getElementById('osmo-level-in').style.width="60%";
  document.getElementById('osmo-level-out').style.width="30%";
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
  if(!solvedSet.has(2) || p3Running || p3Solved) return;
  p3Running = true;
  const myGen = ++p3RunGen;
  const runBtn=document.getElementById('osmo-run-btn');
  runBtn.disabled=true; runBtn.textContent="시뮬레이션 실행 중…";
  document.querySelectorAll('.channel-opt').forEach(b=>b.disabled=true);
  document.getElementById('p3-observe').textContent="";
  initOsmoParticles();
  const startTime = performance.now();
  const DURATION = 3000;
  function frame(now){
    if(myGen !== p3RunGen) return;
    if(!document.getElementById('modal-3').classList.contains('active')){ osmoRafId=null; return; }
    stepOsmoParticles();
    drawOsmoParticles();
    updateOsmoLevels();
    if(now-startTime < DURATION){
      osmoRafId = requestAnimationFrame(frame);
    } else {
      osmoRafId = null;
      p3Running = false;
      if(!p3Solved){
        runBtn.disabled=false; runBtn.textContent="다시 실행";
        document.querySelectorAll('.channel-opt').forEach(b=>b.disabled=false);
        document.getElementById('osmo-arrow-left').disabled=false;
        document.getElementById('osmo-arrow-right').disabled=false;
        document.querySelectorAll('.atp-opt').forEach(b=>b.disabled=false);
      }
      document.getElementById('p3-observe').textContent="관찰 결과: 물 입자가 세포 안 → 밖으로 이동했다.";
    }
  }
  osmoRafId = requestAnimationFrame(frame);
}

function updateP3ArrowUI(){
  document.getElementById('osmo-arrow-left').classList.toggle('selected', p3Dir==='in');
  document.getElementById('osmo-arrow-right').classList.toggle('selected', p3Dir==='out');
}
function checkP3(){
  if(p3Solved || p3Dir===null || p3Atp===null) return;
  const fb=document.getElementById('p3-feedback');
  const dirOk = p3Dir==='out';
  const atpOk = p3Atp==='no';
  if(dirOk && atpOk){
    p3Solved=true;
    document.getElementById('osmo-gate-art').classList.add('solved');
    fb.innerHTML='<span style="color:var(--green)">✓ 세포 밖이 고장액이므로 물은 삼투에 의해 농도가 낮은 세포 안에서 높은 세포 밖으로 이동, ATP 불필요. 코드 A 셋째 자리 확보: 2</span>';
    setDigit(2,"2"); solvedSet.add(3); checkAllSolved(); saveState(); refreshHotspots();
    document.getElementById('osmo-arrow-left').disabled=true;
    document.getElementById('osmo-arrow-right').disabled=true;
    document.querySelectorAll('.atp-opt').forEach(b=>b.disabled=true);
    document.querySelectorAll('.channel-opt').forEach(b=>b.disabled=true);
    document.getElementById('osmo-run-btn').disabled=true;
  } else {
    fb.innerHTML='<span style="color:var(--red)">오답이 있다. 다시 선택하라.</span>';
  }
}
```

- [ ] **Step 2: 브라우저 수동 검증 (전체 회귀 체크리스트)**

`index.html`을 브라우저로 열고:
1. 새 게임 시작 → 룸 진입 → 퍼즐2(소기관 경로)를 아직 풀지 않은 상태로 퍼즐3(삼투압 게이트) 진입 → 농도가 "?"로 표시되고, 잠금 오버레이 문구("농도 데이터 판독 불가…")가 뜨고, 채널 버튼·실행 버튼이 비활성인지 확인.
2. 퍼즐2를 풀고 코드 A 둘째 자리가 채워지는지 확인 → 퍼즐3 재진입 → 잠금 해제, 농도 "용질 3%"/"용질 9%" 노출, 채널 버튼·실행 버튼 활성 확인.
3. 채널 버튼(단순확산/촉진확산/능동수송)을 각각 눌러보고 캔버스 위 막 통로 그림(구멍 개수)이 바뀌는지 확인.
4. "시뮬레이션 실행" 클릭 → 버튼 비활성+"실행 중…" 표시, 채널 버튼도 비활성화되는지 확인 → 청록색 작은 물 입자와 호박색 큰 용질 입자가 색·크기로 뚜렷이 구분되는지, 물 입자가 시간이 지나며 안→밖으로 순유입되는 게 보이는지, 레벨 바가 그에 따라 변하는지 확인. 능동수송 채널을 고르고 실행하면 막 통로 부근에 ⚡ 이펙트가 뜨는지 확인.
5. 약 3초 후 "관찰 결과: 물 입자가 세포 안 → 밖으로 이동했다." 텍스트, 화살표/ATP 버튼 활성화, 실행 버튼이 "다시 실행"으로 바뀌는지 확인.
6. ▶(세포 안→밖) + "불필요(확산·삼투)" 선택 → 초록 정답 피드백, 코드 A 셋째 자리 "2" 채워짐, 화살표/ATP/채널/실행 버튼 전부 비활성화되는지 확인.
7. 모달 닫고 재입장 → 잠금 해제 상태 유지, 컨트롤이 초기 상태(비활성 화살표/ATP, 활성 채널/실행 버튼)로 리셋되는지 확인.
8. 재입장 후 실행 도중 모달을 닫아본다 → 콘솔(F12)에 에러 없이 조용히 멈추는지 확인(rAF 루프가 stale 상태로 계속 돌지 않는지).
9. 재입장 후 오답 조합(◀ + "필요") 선택 → 빨간 오답 피드백만 뜨고 코드가 안 바뀌는지 확인(회귀 없음).
10. 콘솔에 에러가 없는지 최종 확인.

- [ ] **Step 3: 완료 확인**

Step 2의 10개 체크리스트가 전부 통과하면 이 태스크(및 이 플랜)는 끝. (테스트 러너가 없는 정적 HTML 프로젝트이므로 이 수동 검증이 최종 결과물이다. git 커밋은 사용자가 별도로 요청할 때 진행한다.)

---

## Self-Review

- **스펙 커버리지:** 캔버스 입자 엔진(A) → Task 3의 `initOsmoParticles`/`stepOsmoParticles`/`drawOsmoParticles`. 막 채널 선택기(B) → Task 2 HTML `.channel-opt` + Task 3 `OSMO_CHANNEL_GAPS`/`OSMO_CHANNEL_RATE`/클릭 핸들러. 퍼즐2 체인(C) → Task 3 `renderP3()`의 `solvedSet.has(2)` 분기 + Task 2 `#osmo-lock-overlay`/`#p3-clue`/`#osmo-conc-in`/`#osmo-conc-out`. 답변 판정(D) → `checkP3()` 원문 그대로(채널 버튼 비활성화 한 줄만 추가). 시각/가독성(E) → Task 1 CSS 폰트 14px/대비, Task 3 캔버스 색상(청록 vs 호박색, 크기 3px vs 7px). 에러 케이스(rAF stale, DPR) → Task 3 `osmoCanvasCtx()`의 dpr 스케일, `frame()`의 `myGen`/모달 active 가드. 전부 반영됨.
- **플레이스홀더 스캔:** "TBD"/설명만 있고 코드 없는 단계 없음. 전부 실제 diff 코드 포함.
- **타입/이름 일관성:** `renderP3`/`runOsmoSim`/`checkP3`/`updateP3ArrowUI`, `osmo-canvas`/`osmo-conc-in`/`osmo-conc-out`/`osmo-lock-overlay`/`p3-clue`/`channel-opt`/`osmo-level-in`/`osmo-level-out`/`osmo-run-btn`/`p3-observe` — CSS/HTML/JS 세 태스크에서 동일한 id/class/함수명 사용 확인됨. `fillDots`/`spawnOsmoWater`/`osmo-dots-in`/`osmo-dots-out`/`osmo-water-layer`(구버전 잔재)는 Task 2/3에서 완전히 제거되어 더 이상 참조되지 않음.
