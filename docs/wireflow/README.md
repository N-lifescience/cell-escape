# 와이어플로우 점검 기록

도름스 오락실 플레이 점검(wireflow-review 스킬) 기록이다. 새 기록이 위에 온다.

- `2026-12-19-ops.flow.json`: 운영 주소를 1막 끝까지 다시 해 본 흐름이다(PC 1280×800, 휴대폰 가로 844×390, 세로 375×812에서 가로로 돌림). 12-11에 고친 태블릿 세로, 2막 힌트 표시, P4 실행 중 잠금, P7 두 줄 칩, 320 허브, 퍼즐 ✕ 고정, 「E」 위치의 확인 결과와 12-19 문구 고침(cd17563)이 `review.changeRequests`의 `fix-21`부터 `fix-28`에 있다. 12-10에 열어 둔 결정 가운데 태블릿 세로와 2막 힌트 표시는 정해져서 뺐고, P5 글리프와 P6 실시간 마커만 남았다.
- `2026-12-10-fixed.flow.json`: 고친 뒤 다시 해 본 흐름이다. `review.changeRequests`에 항목마다 원래 문제와 확인 결과가 있다.
- `2026-12-10-baseline.flow.json`: 고치기 전 운영본을 학생처럼 끝까지 해 본 흐름이다. 막힌 곳과 고칠 안이 들어 있다.
- HTML은 JSON에서 다시 만든다(저장소에는 넣지 않는다, `.gitignore`).

```bash
node /Volumes/T7/_ai-settings/agents/skills/wireflow-review/scripts/wireflow.cjs check docs/wireflow/2026-12-19-ops.flow.json
node /Volumes/T7/_ai-settings/agents/skills/wireflow-review/scripts/wireflow.cjs build docs/wireflow/2026-12-19-ops.flow.json docs/wireflow/2026-12-19-ops.html
```
