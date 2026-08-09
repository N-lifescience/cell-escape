# 2막 퍼즐 3종 설계 — 효소·물질대사

## 배경

Act1 인트로 나레이션(`index.html` `narrationLines`, 419번째 줄)에 이미 2막 위기가 예고돼 있음: "삼투압 불안정, **물질대사 속도 저하, ATP 생산량 부족**." 삼투압은 Act1 퍼즐3(osmotic gate)에서 이미 처리했고, 남은 "물질대사 속도 저하 / ATP 생산량 부족"이 2막의 주제.

2막 장치는 이미 이름이 정해져 있음(`asset-harness-act2.md` 참고, 그림도 생성 완료·미통합):
- `device4-reaction-dial` → 반응속도/촉매작용(활성화 에너지)
- `device5-enzyme-matcher` → 효소-기질 특이성(자물쇠-열쇠 모델)
- `device6-thermo-ph-console` → 온도/pH가 효소 활성에 미치는 영향(최적 온도·pH 곡선)

사용자 확인 완료된 매핑. 이 스펙은 이 셋의 **게임 로직/데이터 모델**만 다룸 — 배경·스프라이트 에셋 자체는 범위 밖(별도 `asset-harness-act2.md`로 안티그래비티 인계 진행 중).

## 확정된 방향 (사용자 승인)

1. Act1과 동일한 엔진 패턴 재사용: `openPuzzle(id)` 분기, `solvedSet`, 퍼즐별 `renderPX()`/`checkPX()` 함수, `codeDigits`류 진행 표시, `checkAllSolved()`, `saveState()`, `refreshHotspots()`.
2. 세 퍼즐은 서로 다른 인터랙션 스타일로 — Act1(리스트 선택형/순서 클릭형/설정-실행-관찰형)과도 최대한 안 겹치게: 퍼즐4는 설정-실행-관찰형(도메인은 완전히 다름 — 에너지 언덕 그래프), 퍼즐5는 신규 스타일(짝맞추기), 퍼즐6은 신규 스타일(실시간 듀얼축 튜닝).
3. 팔레트: 초록(`--green:#57e6a8`)/앰버(`--amber:#ffbf5c`) 비중 상향 — 미확정, 이 스펙 승인 후 별도 확인.
4. 나레이션: Act1 패턴 그대로(호메오 대사 로그 → 상황 설명 → 장치 3개 안내 → 증명 요구), 이동/조작 안내 줄은 생략(이미 1막에서 학습함).

## 퍼즐4 — 반응 다이얼 (활성화 에너지·촉매작용)

**개념**: 촉매(효소)는 활성화 에너지 장벽을 낮춰 반응속도를 높인다. ΔG(반응 전후 에너지차)는 안 바뀜 — 언덕 높이만 바뀜.

**비주얼**: 반응물(왼쪽 고원) → 에너지 언덕(가운데, 촉매 설정에 따라 높이 변함) → 생성물(오른쪽, 더 낮은 고원 — 발열반응). 파티클 하나가 반응물에서 출발해 "실행" 시 언덕을 넘는지 시도.

**인터랙션**:
- 다이얼 A: 촉매 종류 3택1 — `무촉매` / `부적합 무기촉매` / `정답 효소`
- 슬라이더 B: 촉매 농도 (0~100, 정답 구간 있음 — 예: 40~70)
- `실행` 버튼 클릭 시 판정 애니메이션 실행

**판정**:
| 상태 | 결과 |
|---|---|
| 무촉매 | 언덕 높이 그대로, 파티클 못 넘고 굴러떨어짐 |
| 부적합 촉매 (종류 무관하게) | 언덕 살짝만 낮아짐, 여전히 못 넘음 |
| 정답 효소 + 농도 정답 구간 밖 (너무 적음) | 언덕 부분적으로만 낮아짐, 못 넘음 |
| 정답 효소 + 농도 정답 구간 밖 (너무 많음, 90+) | "효소 변성" 경고 텍스트, 실패 |
| 정답 효소 + 농도 정답 구간 (40~70) | 파티클이 언덕 부드럽게 넘어 생성물 쪽 도착 → 클리어 |

**데이터 모델 스케치** (구현 단계에서 확정):
```js
let p4Catalyst = null; // 'none' | 'wrong' | 'correct'
let p4Conc = 50;        // 0~100 슬라이더 값
const P4_CONC_MIN = 40, P4_CONC_MAX = 70;
function checkP4Run(){
  if(p4Catalyst==='correct' && p4Conc>=P4_CONC_MIN && p4Conc<=P4_CONC_MAX) return 'success';
  if(p4Catalyst==='correct' && p4Conc>90) return 'denatured';
  return 'fail';
}
```

## 퍼즐5 — 효소 매처 (효소-기질 특이성, 자물쇠-열쇠 모델)

**개념**: 효소 활성부위는 특정 기질하고만 맞는 입체구조(자물쇠-열쇠). 모양 비슷해도 안 맞으면 결합 안 됨.

**비주얼**: 활성부위(자물쇠 실루엣) 3개 고정 배치 + 기질 후보(열쇠 실루엣) 5~6개 (정답 3 + 오답 2~3, 유사구조/거울상 함정 모양).

**인터랙션**: 기질을 드래그해서 활성부위에 드롭 (구현 편의에 따라 클릭→클릭 페어링으로 대체 가능, 최종 결정은 구현 단계).
- 모양 정확히 맞음 → 결합 성공, 그 활성부위 초록 잠금해제 표시, 그 기질은 자리에 고정
- 안 맞음 → "결합 실패" 피드백(짧은 흔들림 애니메이션 등), 기질 원래 자리로 튕겨나감, **리셋 없음** — 이미 맞춘 것 유지한 채 재시도 가능(매칭 게임 특성상 부분진행 유지가 자연스러움, Act1 퍼즐2의 즉시 리셋 방식과 의도적으로 다름)

**판정**: 3쌍 모두 결합되면 클리어.

**데이터 모델 스케치**:
```js
const p5Sites = [
  {id:'site-a', shape:'A', x:.., y:..},
  {id:'site-b', shape:'B', x:.., y:..},
  {id:'site-c', shape:'C', x:.., y:..},
];
const p5Substrates = [
  {id:'sub-1', shape:'A', correct:true},
  {id:'sub-2', shape:'B', correct:true},
  {id:'sub-3', shape:'C', correct:true},
  {id:'sub-4', shape:'A-mirror', correct:false}, // 함정: 유사 구조
  {id:'sub-5', shape:'D', correct:false},
];
let p5Matched = {}; // {siteId: substrateId}
function onP5Drop(substrateId, siteId){
  const site = p5Sites.find(s=>s.id===siteId);
  const sub = p5Substrates.find(s=>s.id===substrateId);
  if(sub.shape === site.shape){ p5Matched[siteId] = substrateId; checkP5Done(); }
  else { /* 튕겨나가는 피드백만, 상태 변화 없음 */ }
}
function checkP5Done(){ if(Object.keys(p5Matched).length === p5Sites.length){ /* 클리어 */ } }
```

## 퍼즐6 — 온도-pH 콘솔 (최적 온도·pH, 효소 활성 곡선)

**개념**: 효소 활성은 온도·pH에 따라 종 모양(bell curve) 곡선을 그림 — 최적점 벗어나면 활성 급감, 극단에서는 변성으로 0에 수렴.

**비주얼**: 슬라이더 2개(온도 0~100℃, pH 0~14) + 실시간 활성도 게이지(%).

**인터랙션**: 슬라이더 드래그 시 게이지가 **즉시** 반응 (버튼 없음, Act1 퍼즐3의 "실행 버튼 눌러야 결과 나옴" 방식과 의도적으로 다름 — 라이브 튜닝). 활성도가 임계값(90%) 이상인 상태에서 `확정` 버튼을 눌러야 최종 클리어(우연히 스쳐 지나가는 것 방지).

**판정**:
- 활성도 = 온도 벨커브 값 × pH 벨커브 값 (0~1 각각, 곱해서 0~100%)
- 극단값(온도 90+ 또는 pH 1 이하/13 이상)에서는 "변성" 경고 텍스트 표시, 게이지 0 근처 고정
- 게이지 ≥90%일 때만 `확정` 버튼 활성화

**데이터 모델 스케치**:
```js
const P6_OPT_TEMP = 37, P6_TEMP_TOL = 8;   // 정답 예시값, 구현 단계에서 실측 조정
const P6_OPT_PH = 7.4, P6_PH_TOL = 1.2;
function bellCurve(value, optimal, tolerance){
  const d = (value - optimal) / tolerance;
  return Math.exp(-(d*d));
}
function p6Activity(temp, ph){
  return bellCurve(temp, P6_OPT_TEMP, P6_TEMP_TOL) * bellCurve(ph, P6_OPT_PH, P6_PH_TOL) * 100;
}
```

## 나레이션 (초안, `narrationLines` 스타일 이어감)

```
"…물질대사 속도 저하 지속. 반응 촉매 실효, 효소 특이성 오류, 항상성 붕괴 확인.",
"이 구역은 대사 제어 구역이다. 다음 통로는 물질대사가 정상화돼야 열린다.",
"정상화할 장치는 셋. 반응 속도, 효소의 특이성, 그리고 온도와 pH.",
"증명해라. 대사가 되살아나면, 다음 통로가 열린다."
```

Act1 종료 후 Act2 진입 시점에 재생 (기존 `narrationLines` 뒤에 이어붙이거나, Act2 전용 인덱스 분리 — 구현 단계에서 결정).

## 통합 / 데이터 흐름

- 기존 패턴 그대로: `openPuzzle(4|5|6)` → 해당 `renderPX()` 호출, `checkPX()` 통과 시 `solvedSet.add(4|5|6)` + `checkAllSolved()` + `saveState()` + `refreshHotspots()`.
- 3개 다 풀리면 `act2-exit-door`(type:'gate') 활성화 — Act1 게이트와 동일 메커니즘.
- decor 5종(`atp-battery1`, `enzyme-tank1`, `hologram-table1`, `metabolic-pipes1`, `plasma-centrifuge1`, `specimen-pod1`)은 퍼즐과 무관한 상호작용 노트 — Act1 크레이트/환풍구 패턴 그대로(`noteTitle`/`noteText`).
- `hotspots` 배열 좌표 배치는 이 스펙 범위 밖 — 브라우저 위치 에디터(P 키)로 별도 확정.

## 범위 밖

- 배경/스프라이트 에셋 생성·정리 — `asset-harness-act2.md`, 안티그래비티 진행 중.
- 팔레트 색상 값 최종 확정 — 사용자 별도 승인 필요.
- 3막 — 미착수.
- `hotspots` 좌표, 정확한 정답 구간 수치(농도 40~70, 온도 37±8, pH 7.4±1.2 등) — 초안 값, 구현 단계에서 브라우저로 실측 조정 가능.
