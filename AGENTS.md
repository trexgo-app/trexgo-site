# AGENTS.md

Shared instructions for Codex and Claude Code.

## Workspace rules

From any checkout or worktree, locate the primary checkout with
`git rev-parse --path-format=absolute --git-common-dir`: in these non-bare
repositories its parent is the primary checkout. Find `rules/collaboration.md`
in that checkout or its parent; that directory is the workspace. Resolve
workspace paths below against it, not against the current worktree.
Before editing or accessing sensitive data, read `rules/collaboration.md`.
Open each applicable rule before the action it governs.
If the workspace rules are unavailable, stop before editing and explain why.

## Перед правками

Сайт публичный. Перед изменениями сайта откройте `rules/code.md` в найденном
workspace. До правки текста проверьте `knowledge/content/landing/sources-and-approach.md`
и источники в `knowledge/wiki/etrn/`. Публикуйте только согласованные факты.
Стратегия, гипотезы, внутренние решения, доступы и ссылки на приватные документы
в тексты сайта не попадают. Секреты выкладки хранятся в GitHub Secrets.

## Что это за репозиторий

Лендинг TrexGo (https://trexgo.ru) — статический сайт из HTML/CSS/JS, без фреймворка и сборки.
Продукт: личный кабинет для работы с электронными перевозочными документами с передачей
в ГИС ЭПД через партнёра — Платформу ОФД.

Весь контент — на русском языке.

**Здесь только лендинг.** Личный кабинет — отдельный репозиторий `trexgo-lk`. Не смешивать:
код кабинета, работа с API Платформы ОФД, база данных сюда не попадают никогда.

Текущее состояние проекта, адреса, проверки — [knowledge/documentation/site/operations/deployment/index.md](https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/operations/deployment/index.md).
Конфигурация хостинга — [knowledge/documentation/site/config-snapshots/mchost.md](https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/config-snapshots/mchost.md).

## Gotchas

- **Правки показывать локально, а не пушить ради проверки.** Сайт статический:
  `python -m http.server 8000` из этой папки → `http://127.0.0.1:8000/`. Stage на
  хостинге — для финальной проверки; приёмка владельца нужна, когда это
  зафиксировано в плане. Порядок приёмки — `rules/workflow.md`. Ограничения контуров — [knowledge/documentation/site/operations/deployment/index.md](https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/operations/deployment/index.md).
- **Репозиторий — источник правды.** Production-выкладка обновляет файлы репозитория,
  но не удаляет посторонние серверные файлы; stage использует `--delete`.
  Правки напрямую по FTP затрутся при следующем push. Канон — `rules/deploy.md` в workspace.
- **PHP работает как FastCGI** — его настройки через `.htaccess` не меняются, только
  панель или `.user.ini`.
- **Кодировка базы по умолчанию cp1251.** Таблицы создавать явно в `utf8mb4`,
  иначе кириллица и эмодзи побьются.
- **Сертификат wildcard `*.trexgo.ru`** — поддомены первого уровня покрыты
  (в том числе `stage.trexgo.ru`), второго — нет. Сроки — [knowledge/documentation/site/config-snapshots/mchost.md](https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/config-snapshots/mchost.md).
- Форма заявки на stage — заглушка (`ops/stage-overlay/api/leads.php`), на боевом
  сайте работает по-настоящему.
- Блок Яндекс.Метрики на stage вырезается из HTML при выкладке (`pull-deploy.sh`) —
  просмотры и тестовые заявки не должны попадать в боевой счётчик. Номер счётчика
  и список целей — [knowledge/documentation/site/operations/deployment/index.md](https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/operations/deployment/index.md).
- **Ссылки в HTML только относительные** (`privacy.html`, не `/privacy.html`) — сохраняйте
  переходы внутри проверяемого контура.
- **`stage.trexgo.ru` — рабочий стенд под Basic Auth**, закрыт от поисковиков
  (`ops/stage-overlay/`). Не добавлять в `sitemap.xml`, не ссылаться с боевых страниц.

## Тон и содержание

Аудитория — перевозчики, логисты, грузоотправители: люди занятые и практичные.

- Пишем по делу, без маркетингового шума и восклицаний.
- Не обещаем того, чего продукт не делает. Не выдумываем цифры, отзывы, клиентов и метрики —
  если нужен факт, спрашиваем у владельца.
- Термины отрасли (ЭТрН, ЭПЛ, ГИС ЭПД, титул, УКЭП) употребляем корректно, при первом
  упоминании расшифровываем.

## Структура

Основные страницы лежат в корне, включая `index.html`, `etrn.html` и
ролевые лендинги. Их общие стили и сценарии — `role-landing.css` и
`role-landing.js`. Состав индексируемых страниц проверяйте по `sitemap.xml`.
Презентации описаны в README. У раздела `kontur/` своя папка. Для новой страницы следуйте разделу «Новая страница» в `rules/code.md`.

## Разработка и проверки

Start setup and checks at README.md. Read the relevant current operations guide
before changing configuration; config snapshots and development/agent-context.md
are historical evidence and must not override current rules. Keep executable
schemas, fixtures and generated contracts in this repository. Answer in Russian;
preserve unrelated edits, use isolated worktrees and inspect diff/status.
Pure documentation uses the workflow exception; runtime changes reach production
and are verified in the same session. Documentation checks remain advisory.

## Документация этого репозитория

Follow `rules/docs.md` in the workspace. Detailed documentation has one canonical home in the
private knowledge repository:
https://github.com/vanss13-ops/trexgo-knowledge-base/blob/main/documentation/site/index.md

Keep short setup/check instructions, executable resources and local agent rules
in site. Update the appropriate knowledge page in the same task when behavior,
configuration or operations change. Link paired repository changes and the
reviewed code revision. New detailed documents must not be added to site/docs.

Link directly to the final knowledge page. When moving a document, update its
known consumers and remove the old file; do not create redirect Markdown files
or keep a parallel tree of old addresses. Historical documentation belongs
in the corresponding archive in knowledge. Never publish private material in site.
