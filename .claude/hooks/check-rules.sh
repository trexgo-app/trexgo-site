#!/usr/bin/env bash
# SessionStart: сообщаем только о подтверждённых изменениях общих правил.
# Проверка рекомендательная. Ошибки Git и данные origin в сессию не выводим.
set -u
exec 2>/dev/null
export GIT_TERMINAL_PROMPT=0 GCM_INTERACTIVE=never GIT_ASKPASS=false
export GIT_OPTIONAL_LOCKS=0

project="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
[[ -n "$project" ]] || exit 0
common=$(git -C "$project" rev-parse --path-format=absolute --git-common-dir) || exit 0
# В linked worktree общий каталог Git остаётся в основном клоне.
workspace=$(dirname "$(dirname "$common")") || exit 0
[[ -e "$workspace/.git" && -f "$workspace/rules/collaboration.md" ]] || exit 0
cd "$workspace" || exit 0

# Не двигаем refs, не трогаем FETCH_HEAD других сессий и глубину истории.
tip=$(git ls-remote --exit-code origin refs/heads/main) || exit 0
remote=${tip%%[[:space:]]*}
[[ "$remote" =~ ^[0-9a-f]{40,64}$ ]] || exit 0
local_head=$(git rev-parse HEAD) || exit 0
[[ "$local_head" != "$remote" ]] || exit 0
if ! git cat-file -e "$remote^{commit}"; then
    git fetch --quiet --no-tags --no-prune --no-recurse-submodules \
        --no-write-fetch-head --no-auto-maintenance --refmap= origin "$remote" || exit 0
fi

# Одних локальных правок либо изменений вне rules/ недостаточно для предупреждения.
base=$(git merge-base "$local_head" "$remote") || exit 0
git diff --no-ext-diff --no-textconv --quiet "$base" "$remote" -- rules/
[[ $? == 1 ]] || exit 0
git diff --no-ext-diff --no-textconv --quiet "$remote" -- rules/
[[ $? == 1 ]] || exit 0
printf '%s\n' 'В main рабочего пространства обновились правила. Локальная папка rules/ отличается от удалённой версии.'
exit 0
