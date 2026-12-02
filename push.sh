#!/usr/bin/env bash
# Публикация DRAG 3D на GitHub + GitHub Pages.
#   GH_TOKEN=ghp_xxx GH_USER=ваш_логин GH_REPO=drag-3d ./push.sh
# Токен: fine-grained PAT → Contents: Read and write, Pages: Read and write (или classic с правами repo).
set -euo pipefail
: "${GH_TOKEN:?нужен GH_TOKEN}"
: "${GH_USER:?нужен GH_USER}"
GH_REPO="${GH_REPO:-drag-3d}"
API="https://api.github.com"
AUTH=(-H "Authorization: Bearer ${GH_TOKEN}" -H "Accept: application/vnd.github+json")

echo "→ репозиторий ${GH_USER}/${GH_REPO}"
curl -s "${AUTH[@]}" -X POST "$API/user/repos" \
  -d "{\"name\":\"${GH_REPO}\",\"private\":false,\"description\":\"DRAG 3D — drag racing PWA on Three.js\",\"has_issues\":true}" >/dev/null || true

git remote remove origin >/dev/null 2>&1 || true
git remote add origin "https://x-access-token:${GH_TOKEN}@github.com/${GH_USER}/${GH_REPO}.git"
git branch -M main
git push -u origin main --force

echo "→ GitHub Pages"
curl -s "${AUTH[@]}" -X POST "$API/repos/${GH_USER}/${GH_REPO}/pages" \
  -d '{"source":{"branch":"main","path":"/"}}' >/dev/null 2>&1 || \
curl -s "${AUTH[@]}" -X PUT "$API/repos/${GH_USER}/${GH_REPO}/pages" \
  -d '{"source":{"branch":"main","path":"/"}}' >/dev/null 2>&1 || true

# убираем токен из конфига git
git remote set-url origin "https://github.com/${GH_USER}/${GH_REPO}.git"

echo "Готово: https://${GH_USER}.github.io/${GH_REPO}/   (Pages собирается ~30–90 секунд)"
