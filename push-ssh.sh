#!/usr/bin/env bash
# Публикация по SSH с deploy key (без токена)
#   GH_USER=<логин> GH_REPO=drag3d ./push-ssh.sh
set -euo pipefail
: "${GH_USER:?нужен GH_USER}"
GH_REPO="${GH_REPO:-Drag3d}"
export GIT_SSH_COMMAND="ssh -i /home/user/.ssh/drag3d_deploy -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
echo "→ проверка ключа"
ssh -i /home/user/.ssh/drag3d_deploy -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -T git@github.com || true
git remote remove origin >/dev/null 2>&1 || true
git remote add origin "git@github.com:${GH_USER}/${GH_REPO}.git"
git branch -M main
git push -u origin main
echo
echo "Запушено. Включить Pages (один раз):"
echo "  https://github.com/${GH_USER}/${GH_REPO}/settings/pages  →  Deploy from a branch → main → / (root) → Save"
echo "Игра: https://${GH_USER}.github.io/${GH_REPO}/"
