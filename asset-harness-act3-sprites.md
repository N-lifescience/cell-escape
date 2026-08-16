# 에셋 하네스 — 3막 이후 스프라이트(장치·소품) 생성 일반 양식

`asset-harness.md` §3/§6(1막에서 검증된 스프라이트 생성 루프)을 막 특정 내용 없이 재사용 가능한 형태로 뽑아낸 문서. 배경(clean-plate) 생성은 이 문서 범위 밖 — `asset-harness-backgrounds.md` 참고.

## 0. 개요 및 3막 대상

`세포와_물질대사_방탈출_기획안.md` §5 (3막: 에너지 코어 — 세포호흡과 광합성)의 3개 퍼즐 및 탈출문/소품 7종을 기준으로 §2 오브젝트 목록이 정의되었습니다.
스프라이트 생성 시에는 §1 공통 규칙과 §3 후처리 프로세스(`prep-asset.ps1`)를 엄격히 준수합니다.

## 1. 공통 규칙 (모든 막, 모든 스프라이트 동일)

- **참조 이미지 필수.** 기존 `assets/sprites/devices/*.png` 또는 완성된 그 막의 clean-plate 배경을 스타일 참조로 같이 첨부해서 요청 — 텍스트 설명만으로는 톤이 튐(배경 문서 §2 방법 A와 동일 이유).
- **마젠타(#ff00ff) 단색 배경**으로 생성 요청. 소품/장치 객체 하나만, 등각투영, 손그림 픽셀아트 톤.
- **텍스트/라벨 절대 금지** — 스프라이트 자체에 글자 넣지 않음.
- **반짝이(sparkle) 아이콘**: 안티그래비티는 잘 안 생기는 편이지만 나오면 프롬프트로 지우려 하지 말고 다운로드 후 PowerShell로 그 부분만 마젠타로 덮어쓴 다음 재크롭 (`asset-harness.md` §6 참고).
- **색보정은 그 막의 clean-plate 배경과 통일** — 배경이 남색-시안 톤이면 스프라이트도 그 조명 아래 있는 것처럼 자연스럽게(과하게 튀는 원색 금지).

## 2. 이번 막 오브젝트 목록 (3막: 에너지 코어 — 생성 및 후처리 완료)

| id | 이름 | 타입 | 실측 해상도 (`naturalW`x`naturalH`) | 최종 파일 경로 |
|---|---|---|---|---|
| `device7-respiration-conveyor` | 세포호흡 컨베이어 장치 | device | 982 x 648 | `assets/sprites/devices/device7-respiration-conveyor.png` |
| `device8-fermentation-valve` | 발효 배출 밸브 장치 | device | 863 x 919 | `assets/sprites/devices/device8-fermentation-valve.png` |
| `device9-photosynthesis-console` | 광합성 엽록체 콘솔 | device | 841 x 971 | `assets/sprites/devices/device9-photosynthesis-console.png` |
| `act3-exit-door` | 호메오 코어 통로 게이트 | gate | 880 x 1021 | `assets/sprites/devices/act3-exit-door.png` |
| `atp-synthase-pod` | ATP 합성효소 파드 | decor | 872 x 985 | `assets/sprites/decor/atp-synthase-pod.png` |
| `chloroplast-chamber` | 엽록체 바이오 챔버 | decor | 530 x 1000 | `assets/sprites/decor/chloroplast-chamber.png` |
| `fermentation-tank` | 무산소 발효 보조 탱크 | decor | 850 x 966 | `assets/sprites/decor/fermentation-tank.png` |
| `nadh-battery` | NADH/FADH2 전자전달 배터리 랙 | decor | 558 x 1022 | `assets/sprites/decor/nadh-battery.png` |
| `co2-scrubber` | CO2 가스 정화 환기 모듈 | decor | 536 x 1012 | `assets/sprites/decor/co2-scrubber.png` |
| `thylakoid-column` | 틸라코이드 막 바이오 컬럼 | decor | 534 x 1018 | `assets/sprites/decor/thylakoid-column.png` |

## 3. 안티그래비티에게 줄 작업 지시 (템플릿 — 대괄호 채운 뒤 사용)

```
이 저장소(세포 이스케이프 방탈출) [N]막 스프라이트(장치/소품) 작업을 진행해줘.
반드시 asset-harness.md 와 asset-harness-act3-sprites.md 를 먼저 읽고 그 워크플로를
그대로 따를 것 — 특히:

1. 생성할 때 배경은 항상 단색 마젠타(#ff00ff)로, 소품/장치 객체 하나만.
2. 이미지 안에 텍스트/라벨/글자 절대 금지.
3. 반짝이(sparkle) 아이콘 나오면 프롬프트로 지우려 하지 말고 다운로드 후
   PowerShell로 그 부분만 마젠타로 덮어쓴 다음 재크롭.
4. 등각투영, 손그림 픽셀아트 톤 — 기존 assets/sprites/devices/*.png 또는
   assets/backgrounds/act[N]-clean-plate.png 를 스타일 레퍼런스로 첨부해서 요청.
5. 완성한 각 파일은 scripts/prep-asset.ps1 -Src <raw경로> -Out <최종경로> 로
   마젠타 크로마키+알파 트림 후처리하고, 원본은
   assets/sprites/_raw/{name}-raw.png(또는 jpg) 로 보관.
6. index.html 의 hotspots 배열은 건드리지 마라 — 이번 작업 범위는 에셋 파일
   생성/후처리까지만.

만들 목록: [여기에 §2 표 내용을 device{n}-이름, decor-이름 형식으로 나열]

작업 끝나고 뭘 만들었는지 목록으로 알려줘.
```

## 4. 완료 체크리스트

- [x] 원본이 `_raw/`에 남아있음 (`assets/sprites/_raw/*-raw.jpg`)
- [x] 코너 반짝이 얼룩 없음
- [x] `naturalW/naturalH`가 최종 PNG 실측값과 일치
- [x] 톤이 1막/2막 장치 및 기존 스프라이트들과 나란히 놓고 봐도 안 튐 (남색-시안 SF 톤)
- [x] 텍스트/글자/라벨 없음
