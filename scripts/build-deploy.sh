#!/usr/bin/env bash
# 정적 배포용 폴더를 만든다. 저장소 루트에는 ref/, docs/, scripts/ 등 게임과
# 무관한 파일이 섞여 있어서 그대로 올리면 안 됨 — index.html + assets/ +
# privacy.html + _headers 만 dist/에 복사한다. 실행: ./scripts/build-deploy.sh
# (저장소 어디서 실행해도 됨) 결과물(dist/)을 그대로 정적 호스팅(Netlify/
# Vercel/GitHub Pages 등)에 업로드하면 됨.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

cp "$ROOT_DIR/index.html" "$DIST_DIR/"
cp "$ROOT_DIR/privacy.html" "$DIST_DIR/"
cp "$ROOT_DIR/_headers" "$DIST_DIR/"
# _raw/는 원본 소스 이미지(용량 큼, 게임에서 안 씀) -- 배포물에서 제외.
rsync -a --exclude='_raw' "$ROOT_DIR/assets/" "$DIST_DIR/assets/"

echo "배포 폴더 생성 완료: $DIST_DIR"
du -sh "$DIST_DIR"
