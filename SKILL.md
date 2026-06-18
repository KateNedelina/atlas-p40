---
name: atlas
description: Build source-backed, offline-safe P4.0 industry atlas dashboards as standalone HTML from an industry name, preserving the Atlas screen logic, case-transferability grouping, source trace, reproducible scoring, Bitrix/CRM enrichment through bitrix24-session-bridge when requested, and optional publication only when explicitly requested. Use when asked to create or update an отраслевой атлас, карту отрасли, карту погружения, отраслевой dashboard, company shortlist, or repeat the transport-logistics ontology/dashboard pattern for another sector.
---

# Atlas
Atlas готовит отраслевой HTML-дашборд для команды П4.0: как устроена отрасль, какие подмножества стоит прорабатывать, с каких компаний начать, где искать повестку и точки входа. Skill должен работать на устройствах разных пользователей: не полагайся на компьютер Kate, абсолютные пути, локальный сервер или скрытые файлы.
## Вход и режимы
Минимальный вход: название отрасли или широкого рынка.

Перед началом зафиксируй `run_manifest`:
- `industry`: исходное название отрасли;
- `sales_goal`: цель для KAM/продаж, если дана;
- `company_source`: нет / РБК-500 / файл пользователя / CRM / смешанный список;
- `crm_mode_requested`: `auto`, `none`, `quick` или `full`;
- `crm_mode_effective`: фактический режим после проверки `bitrix24-session-bridge`;
- `bitrix_bridge_status`: `not_checked`, `ready`, `missing`, `not_configured`, `probe_failed`;
- `publish`: `false` по умолчанию;
- `run_date`: дата запуска в формате `YYYY-MM-DD`;
- `workspace_root`: текущая рабочая папка или папка, выбранная пользователем.

`crm_mode`:
- `auto` - режим по умолчанию для командного запуска Atlas. Агент автоматически ищет и запускает `bitrix24-session-bridge probe`; если bridge установлен и доступ подтвержден, фактический режим становится `quick`; если bridge отсутствует или не настроен, фактический режим становится `none`, а Atlas продолжает работу без CRM-чипов.
- `none` - режим для явного отказа от CRM или если `auto` не смог подтвердить Bitrix-доступ. В этом режиме не ставь чипы `CRM`/`проекты` и не учитывай CRM в скоринге.
- `quick` - проверить наличие карточек, ID, сделок и чипов `CRM`/`сделки`.
- `full` - собрать кейсовую опору, историю, контакты, связи и контекст компании.

В командном сценарии для коллег не жди отдельной просьбы `запусти bitrix24-session-bridge`: в режиме `auto`, `quick` или `full` Atlas сам подключает companion skill и первым шагом выполняет `probe`. Перед CRM-запуском не проси пароль в чате; если доступ не настроен, сообщи пользователю: для учета Bitrix-контекста нужен доступ через `bitrix24-session-bridge`, настроенный переменными `B24_BASE_URL`, `B24_LOGIN`, `B24_PASSWORD` в окружении или в `${CODEX_HOME:-$HOME/.codex}/skills/bitrix24-session-bridge/.env`; пароли нельзя писать в чат, выводить в ответы или сохранять в артефакты Atlas.

Если пользователь не может или не хочет подключать Bitrix, используй `crm_mode_effective=none`: Atlas построит карту по открытым источникам и файлам пользователя без CRM-чипов, CRM-скоринга, ID, сделок, контактов и кейсовой опоры. Это нормальный режим, а не ошибка.

Если пользователь просит CRM-факты, ID, историю сделок, контакты или чипы `CRM`/`проекты`, `crm_mode_requested` не может быть `none`.

Если web/search tool или сеть недоступны, не выдумывай отраслевые факты. Используй только локальные source-файлы или уже предоставленное пользователем содержимое URL. Сами URL без доступа к сети заноси в `pending_sources`, не используй как evidence; если проверенных источников недостаточно для scorecard и актуальных дат, остановись до сборки рейтинга/HTML со статусом `blocked_missing_sources` в `run_manifest`, `research.md` и `qa_report.md`.

Company input contract:
- допустимые форматы: `csv`, `tsv`, `xlsx`, `txt`;
- обязательное поле: `display_name`;
- опциональные поля: `legal_name`, `brand_aliases`, `group_parent`, `subset_hint`, `source_url`, `comment`;
- если имена компаний не извлечены надежно, остановись со статусом `blocked_missing_company_input`.
## Выход
Создавай папку:

`outputs/atlas-<industry-slug>-<YYYYMMDD>/`

Slug contract:
- lowercase ASCII transliteration;
- только `[a-z0-9-]`;
- без пробелов и подчеркиваний;
- максимум 48 символов до даты;
- при конфликте добавь `-v2`, `-v3` и так далее.

Если список компаний не дан, собери публичный company universe: минимум 30-60 кандидатов в отрасли и минимум 10 кандидатов для каждого top-3 подмножества. Если для подмножества меньше 10 подтвержденных компаний, показывай фактическое число и фиксируй причину в `research.md`.

Обязательные файлы:
- `atlas_<industry-slug>_dashboard.html` - один offline-safe standalone HTML;
- `atlas_data.json` - структурный источник данных, из которого собран HTML;
- `sources.json` - реестр источников;
- `research.md` - краткий trace ключевых решений и спорных мест;
- `company_universe.tsv` - все рассмотренные компании;
- `company_identity.tsv` - нормализация бренд / юрлицо / группа / parent;
- `scores.csv` - scorecard подмножеств и компаний;
- `events.tsv` - мероприятия с датами, городами и source id;
- `qa_report.md` - что проверено перед выдачей.
- `qa/offline_url_audit.json` - parser-backed аудит URL/runtime зависимостей HTML.

Условные handoff-файлы:
- `proposal_briefs.tsv`, если есть компании с CRM/проектной историей: `company`, `crm_company_id`, `known_case`, `target_subset`, `hypothesis`, `figaro_input_note`, `source_ids`;
- `warm_bridge_map.tsv`, если есть компании без истории: `company`, `target_function`, `entry_hypothesis`, `bridge_type`, `gpn_relation_hint`, `contact_search_note`, `source_ids`;
- `industry_digest_sources.tsv`, если нужен регулярный дайджест: `source_name`, `source_type`, `url`, `subset`, `signal_type`, `monitoring_frequency`, `why_useful`.

HTML - производный артефакт. При обновлениях сначала обновляй structured data / trace файлы, затем пересобирай HTML.
## Offline-safe HTML
По умолчанию Atlas отдает один локальный файл, который открывается через `file://` без dev server.

Запрещено в runtime HTML:
- `<script src=...>`;
- внешние stylesheet links и `@import`;
- remote fonts/images/media;
- `fetch`, `XMLHttpRequest`, dynamic `import`, `type="module"`;
- service worker;
- ожидание `localhost` или другого сервера;
- зависимость от относительных asset-файлов.

Разрешено:
- обычные `https://` ссылки на источники;
- inline CSS;
- inline JS;
- inline JSON/data.

Если пользователь явно просит сайт с внешними ассетами, сначала уточни, что это уже не стандартный offline-safe Atlas.
## Публикация
Публичная публикация не является обязательным шагом: публикация только по явной просьбе. Делай ее только если пользователь явно просит `опубликуй`, `обнови сайт`, `размести проект`, `publish=true` или дает публичный URL.

Если публикация нужна:
- для любого publish сначала определи provider;
- если target-specific provider недоступен, не делай ручной SSH/rsync/browser-upload и не импровизируй: собери clean `publish/index.html`, поставь `publish=blocked_missing_provider`, верни причину и требуемый provider;
- создай свежий `publish/`;
- клади туда только `index.html` и whitelist безопасных статических ассетов, если пользователь явно отказался от single-file режима;
- не публикуй обязательные trace/data файлы `atlas_data.json`, `sources.json`, `research.md`, `company_universe.tsv`, `company_identity.tsv`, `scores.csv`, `events.tsv`, `qa_report.md`;
- не публикуй `bitrix24_company_contexts/**`, `raw/`, `metadata/`, `documents/`, `.env`, логи, CRM-документы, `communications.tsv`;
- перед публикацией просканируй весь `publish/` на `B24_`, `USER_PASSWORD`, `sessid=`, `serviceUrl`, `/crm/`, `crm.controller`, email/phone patterns, внутренние loader URL;
- дополнительно собери in-memory denylist из непустых значений `B24_LOGIN`, `B24_PASSWORD`, session/cookie/sessid/internal base URL и проверь `publish/`; в отчет выводи только имя ключа и файл, без значения секрета;
- при совпадениях остановись и сделай client-safe экспорт;
- для Kate/`partner.pro-4.ru` используй `publish-kate-project` только если этот skill доступен и пользователь явно просит публикацию туда;
- если target `partner.pro-4.ru`, но `publish-kate-project` недоступен, не делай ручной SSH и не импровизируй: собери clean `publish/index.html`, поставь `publish=blocked_missing_provider`, верни причину и нужный provider/skill.
## Обязательный старт
1. Определи рабочую папку из текущего `cwd`, явного пути пользователя или переменной `AI_NATIVE_ROOT`. Не зашивай абсолютные пути конкретного пользователя.
2. Определи `SKILL_ROOT=${CODEX_HOME:-$HOME/.codex}/skills/atlas`. Если skill запущен из другого места, используй фактическую папку текущего `SKILL.md`.
3. Нормализуй `crm_mode_requested`:
   - если пользователь явно указал `CRM: none`, `без CRM`, `не использовать Bitrix` - поставь `crm_mode_requested=none`;
   - если пользователь явно просит CRM ID, сделки, проекты, историю, контакты, Bitrix или чипы CRM - поставь `quick` или `full` по смыслу запроса;
   - если CRM не упомянута, поставь `crm_mode_requested=auto`, чтобы командный запуск коллег автоматически проверял Bitrix через companion skill.
4. Проверь, есть ли локальный референсный dashboard:
   - сначала `outputs/transport-logistics-ontology-20260615/transport_logistics_ontology.html` относительно `workspace_root`;
   - если нет и доступен `rg`, ищи через `rg --files "$workspace_root" | rg 'transport_logistics_ontology\\.html$|ontology.*\\.html$'`;
   - если `rg` недоступен, используй `find "$workspace_root" -type f`;
   - если нет референса, не останавливайся: используй визуальный контракт ниже как встроенный fallback.
5. Подключи companion skill `bitrix24-session-bridge`, кроме случая явного `crm_mode_requested=none`.

```bash
BITRIX_SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/bitrix24-session-bridge"
command -v python3
test -f "$BITRIX_SKILL_DIR/SKILL.md"
test -f "$BITRIX_SKILL_DIR/scripts/bitrix24_session_client.py"
```

Если companion и `python3` найдены:
- открой и прочитай `$BITRIX_SKILL_DIR/SKILL.md` перед запуском bridge-команд;
- выполни `probe`;
- если `probe` успешен, поставь `bitrix_bridge_status=ready`;
- если `crm_mode_requested=auto`, поставь `crm_mode_effective=quick`;
- если `crm_mode_requested=quick/full`, оставь запрошенный режим как `crm_mode_effective`.

Если companion, `python3`, `.env` или `probe` недоступны:
- поставь `bitrix_bridge_status=missing`, `not_configured` или `probe_failed` по фактической причине;
- при обязательном CRM-запросе остановись, скажи, что нужен установленный `bitrix24-session-bridge` и настроенный Bitrix-доступ (`B24_BASE_URL`/`B24_LOGIN`/`B24_PASSWORD`), напомни не передавать пароль в чат и предложи `crm_mode=none`;
- при `crm_mode_requested=auto` коротко уведомь пользователя до продолжения работы: `Bitrix24 bridge не найден или не настроен, поэтому продолжаю Atlas без CRM: crm_mode_effective=none; CRM-чипы и CRM-скоринг не используются.`;
- после уведомления продолжай с `crm_mode_effective=none`, без CRM-чипов и без CRM-скоринга;
- запиши решение в `research.md` и `qa_report.md`.

6. Если web/search tool и сеть доступны, для текущих отраслевых фактов, ближайших мероприятий, дат, источников, рыночной динамики и актуального состава компаний обязательно используй интернет-поиск. Предпочитай официальные сайты, годовые отчеты, отраслевые ассоциации, профильные медиа и аналитические отчеты. Если web/search недоступен, используй fallback `blocked_missing_sources`.
## Bitrix/CRM
Используй Bitrix только через `bitrix24-session-bridge`. Не собирай CRM ad hoc через случайные HTML-страницы.

Старт bridge всегда один и тот же для `crm_mode_requested=auto/quick/full`:

```bash
python3 "$BITRIX_SKILL_DIR/scripts/bitrix24_session_client.py" probe
```

Считай CRM доступным только если:
- `probe` показывает `login_ok`;
- нужные CRM paths не возвращают auth form или error;
- smoke-проверка `list-companies` или точный company lookup работает;
- для `crm_mode_effective=full` собранный dossier имеет `metadata/run_report.json` со статусом `ok`, `summary.errors == 0`, сохраненной карточкой точного `company_id`, успешной проверкой lazy tabs / side-slider path и без warnings про auth, empty, no saved pages или no company card.

Если bridge установлен, но `.env`, логин, CRM paths, `probe` или smoke-проверка недоступны:
- при обязательном CRM-запросе остановись, кратко объясни настройку `B24_BASE_URL`/`B24_LOGIN`/`B24_PASSWORD` через окружение или `.env`, напомни не передавать пароль в чат и предложи вариант без Bitrix-контекста;
- при `crm_mode_requested=auto` коротко уведомь пользователя до продолжения работы: `Bitrix24 недоступен или не прошел проверку, поэтому продолжаю Atlas без CRM: crm_mode_effective=none; CRM-чипы и CRM-скоринг не используются.`;
- после уведомления переведи запуск в `crm_mode_effective=none`, запиши причину в `research.md` и `qa_report.md`, не используй stale dossier и не ставь CRM-чипы.

Для `crm_mode_effective=quick` используй только легкие проверки:

```bash
python3 "$BITRIX_SKILL_DIR/scripts/bitrix24_session_client.py" list-companies \
  --name-contains 'Название компании'

python3 "$BITRIX_SKILL_DIR/scripts/bitrix24_session_client.py" list-deals \
  --client-contains 'Название компании' \
  --max-pages 5
```

Не скачивай документы, communications и raw dossier в режиме `quick`.

Для `crm_mode_effective=full` используй dossier:

```bash
python3 "$BITRIX_SKILL_DIR/scripts/bitrix24_session_client.py" build-company-dossier \
  'Название компании' \
  --mode full
```

Правила:
- сначала разреши точные варианты через `list-companies`;
- не склеивай похожие названия без проверки ID;
- любые CRM-related чипы ставь только после точного ID и подтверждения;
- любые CRM-чипы, `crm_case_support` и briefs допустимы только из quick/full проверки, выполненной или явно revalidated в текущем `run_manifest` (`run_date`, `run_id`, exact `crm_company_id`, `crm_checked_at`, command/source path);
- `нет CRM-данных` можно писать только после точного company ID, dossier без critical warnings и проверки lazy tabs / side-slider path;
- если первичный HTML пустой, это `CRM не подтверждено`, а не отрицательный факт;
- если CRM не проверялась или `crm_mode_effective=none`, ставь `CRM не оценивался` в trace и не штрафуй компанию в рейтинге.

Семантика CRM-чипов:
- `CRM` - только после exact company ID;
- `сделки` или `есть CRM-сигнал` - после quick deal hit;
- `проекты`, `known_case` и положительный `crm_case_support` - только после `crm_mode_effective=full` dossier или явно подтвержденного статуса/кейса сделки с source id.

В dashboard выводи только управленческий слой: `CRM`, `проекты`, краткая фактология. Сырые HTML, loader URL, массовые контакты и технические детали оставляй вне publish-пакета.

Для внутренних dashboard не маскируй названия компаний-заказчиков, если пользователь не просит client-safe версию.
## Главный принцип группировки
Atlas группирует компании не по формальному ОКВЭД и не по слишком широкому ярлыку отрасли, а по переносимости кейса.

Хорошее подмножество означает:
- адресат узнает в соседней компании похожий операционный контур;
- функции и язык задач похожи;
- опыт одной компании можно использовать в коммуникации с другой без натяжки;
- проектные боли похожи: закупки, операционная эффективность, ремонты, цифровизация, сервис, безопасность, кадры, регуляторика, инвестиционные проекты.

Пример: `Московский метрополитен` и `S7 / Сибирь` не должны попадать в одно подмножество только потому, что обе компании относятся к транспорту.
## Структура дашборда
Сохраняй структуру экранов и визуальную логику референса.
### Обложка
Слева:
- крупный заголовок отрасли;
- подзаголовок: как П4.0 будет разрабатывать отрасль, чтобы в портфеле появились клиенты с запущенными проектами;
- 3-5 числовых чипсов: размер выборки, количество подмножеств, топовые компании, горизонт пилота, число компаний в фокусе.

Справа:
- меню `Логика проработки`;
- пункты:
  - `01. смотрим на отрасль в целом`;
  - `02. строим общую карту рынка`;
  - `03. выбираем приоритетные подмножества`;
  - `04-06. рейтинг и отраслевое погружение`;
  - `07. следующие шаги`.
### 01. Общий обзор
Экран должен давать helicopter view по отрасли, а не набор случайных фактов.

Собери 5-7 карточек:
- состояние рынка сейчас;
- перспектива на 1-3 года;
- ключевые векторы развития;
- инвестиции и инфраструктурные ограничения;
- регуляторика и безопасность;
- цифровизация и операционный контур;
- дефицит компетенций или проектной мощности.

Каждая карточка: факт -> почему важно -> какой повод для разговора дает продажам П4.0.
### 02. Базовая карта рынка
Покажи отрасль как карту подмножеств по переносимости кейса.

Для каждого подмножества:
- название;
- короткое описание операционного контура;
- что делает кейс переносимым внутри подмножества;
- какие функции чаще всего релевантны для П4.0;
- граница: кого не смешивать с этим подмножеством;
- 4+ примера компаний, если они действительно помогают понять карту.

Карточка компании:
- сверху мелко серым: подмножество или составная часть;
- крупно: название компании;
- описание с фактами о масштабе, позиции на рынке и специфике бизнеса;
- чипсы статуса: `РБК-500`, `важный игрок`, `CRM`, `сделки`, `проекты`;
- чипсы сигналов роста: `модернизация`, `крупные проекты`, `тендеры`, `рост найма`.

Не пиши `добавлено вручную`. Если компании нет в РБК-500 или CRM, просто не ставь соответствующий чип.
### 03. Приоритетные подмножества
Заголовок: `Топ-5 подмножеств для первого фокуса`.

Подзаголовок: `Смотрим на рыночный сдвиг, инвестиции, проектную нагрузку, сложность компаний, доступность поводов и fit для внешней проектной мощности П4.0.`

Выбери топ-5 подмножеств по scorecard. Если пользователь просит не учитывать кейсовую опору, убери этот фактор из ранжирования, пересчитай веса и явно отметь это в `research.md`.
### 04-06. Рейтинг и отраслевое погружение
Экран 04-06 должен называться: `Топ-3 подмножества: рейтинг компаний и точки входа`.

Для трех первых подмножеств из топ-5 сделай горизонтальные раскрывающиеся бары. Нумерация баров строго `04`, `05`, `06`. На баре оставь название подмножества и короткую подпись в духе `Рейтинг компаний, роли и отраслевые источники для входа`; не выводи в summary таблицу, источники или длинное описание.

Поведение:
- по клику бар раскрывается;
- остальные бары закрываются;
- после клика шапка выбранного бара должна оказаться сверху экрана;
- используй JS-паттерн `scrollFocusAccordionHeader` или эквивалент, который проходит smoke-test.

Внутри каждого бара:

1. В начале тела бара добавь отдельный заголовочный блок:
   - kicker: `<номер> - <короткое название подмножества>`;
   - h2: `Рейтинг и отраслевое погружение - <полное название подмножества>`;
   - p: управленческий фокус/priority_focus подмножества.
2. Затем рейтинг топ-10 компаний именно этого подмножества.
3. Таблица рейтинга должна иметь ровно эти колонки и порядок: `№`, `Компания`, `Кейс-кластер и роль`, `Описание`, `Чипсы`, `Почему на этом месте`.
4. Колонка `Кейс-кластер и роль` содержит:
   - полное название подмножества/кейс-кластера;
   - визуальный разделитель;
   - роль компании или составную часть (`component`);
   - при необходимости короткую строку `Группа: ...` или parent/ranked entity.
5. Описание компании включает масштаб, позицию на рынке, профиль и специфику бизнеса.
6. Чипсы единообразны:
   - `РБК-500` и `важный игрок` - синий;
   - `CRM` и `проекты` - желтый;
   - сигналы роста - мятный.
7. Колонка `Почему на этом месте` должна помогать принять решение, а не повторять методику. Для каждой компании текст должен быть уникальным и включать:
   - score/место или относительный уровень (`верх рейтинга`, `первая шестерка`, `нижняя часть топ-10`);
   - 1 конкретный факт о компании из подтвержденного описания;
   - `Точка входа: ...` с функциями/контуром, через который есть смысл заходить;
   - сигналы (`модернизация`, `крупные проекты`, `тендеры`, `рост найма`) и число публичных поводов;
   - CRM-интерпретацию отдельно от scorecard: CRM/проекты помогают выбрать маршрут outreach, но не повышают рейтинг, если CRM-фактор исключен или не проверен.

Запрещено в `Почему на этом месте`:
- одинаковая фраза для всех компаний;
- generic-текст вроде `Место определяется по scorecard: масштаб, fit подмножества...`;
- вывод, который не добавляет информации сверх чипов;
- смешивать CRM-чипы со score, если CRM не входила в рассчитанный scorecard.

Ниже рейтинга обязательно идет отраслевое погружение по тому же подмножеству. Это не четвертая карточка и не простой список ссылок, а трехколоночный `source-board`:

1. `Отраслевые мероприятия`
   - карточки событий с тегами: тип (`событие`/`ретро`), дата, город;
   - название события;
   - зачем оно полезно;
   - нижняя строка use-note: что искать через это событие.
2. `Деловые издания и аналитика`
   - карточки источников с тегами: тип источника и publisher;
   - название материала/обзора;
   - краткий сигнал из `confidence_note` или `used_for`;
   - нижняя строка use-note: что отслеживать для входа.
3. `Ассоциации и рабочие каналы`
   - карточки календарей, форумов, ассоциаций, регуляторных или рабочих каналов;
   - нижняя строка use-note: где искать участников, комитеты, рабочие группы и поводы.

Карточки источников должны быть кликабельными только для валидных `https://` URL. Видимый текст ссылки не должен показывать `SRC_...` и не должен начинаться со слова `источник`; используй читаемый publisher/title/year и приглушенный справочный стиль.

Мероприятия сортируй от ближайшей будущей даты к самой дальней. Если дата не объявлена, ставь ниже датированных событий и помечай `дата не объявлена`.
### 07. Следующие шаги
Экран 07 должен выглядеть как финальный рабочий план из референсного транспортного dashboard, а не как обычная сетка маленьких карточек.

Структура:
- один большой белый `next-panel` внутри секции 07;
- kicker: `07 - следующие шаги`;
- h2: `Три параллельных трека проработки`;
- lead: `Работа идет не последовательно, а одновременно: отдельно развиваем компании с историей, отдельно открываем новые компании и параллельно накапливаем отраслевой контекст.`;
- ниже `next-step-grid` из трех карточек.

Карточки `next-step-card`:

1. `трек 1 / существующая история`
   - h3: `Компании, с которыми уже работали`;
   - p: смысл трека - не начинать с холодного поиска, а брать CRM-историю, прошлые проекты, функции заказчика и готовить кастомизированные предложения через Фигаро;
   - `track-list` из 3 действий;
   - нижняя строка `next-step-result`: `Артефакт: пакет кастомизированных предложений для компаний с историей/CRM-историей.`
2. `трек 2 / новые компании`
   - h3: `Компании, с которыми не работали`;
   - p: сначала искать конкретных людей и затем проверять, можно ли зайти не холодно, а через внутренние связи ГПН;
   - `track-list` из 3 действий;
   - нижняя строка `next-step-result`: `Артефакт: карта входа по новым компаниям: компания - функция - лид - контакт - теплый мост.`
3. `трек 3 / отраслевой контекст`
   - h3: `Погружение в отрасль`;
   - p: KAM должен говорить с рынком на одном языке и видеть поводы для контакта раньше тендера или массовой рассылки;
   - `track-list` из 3 действий;
   - нижняя строка `next-step-result`: `Артефакт: отраслевой календарь и регулярный дайджест сигналов для KAM.`

Визуально:
- карточки имеют тонкую рамку, верхнюю цветную полосу и белый фон;
- три акцента карточек должны быть разными, например pink / mint / lime из палитры Atlas;
- на desktop карточки стоят в 3 колонки, на tablet допустимо 2 колонки, на mobile - 1 колонка;
- не добавляй source-row/source chips в экран 07;
- не показывай только имена файлов (`proposal_briefs.tsv`, `warm_bridge_map.tsv`, `industry_digest_sources.tsv`) как главный текст артефакта; человек должен понимать результат без знания файловой структуры.

Не добавляй сроки и ответственных, если пользователь не попросил.

Интеграции Figaro и Robinzon считай optional. Если соответствующий skill/tool доступен, готовь пакет под него; если недоступен, все равно выпускай переносимые handoff-артефакты (`proposal_briefs.tsv`, `warm_bridge_map.tsv`, `industry_digest_sources.tsv`) и помечай `figaro_not_available` или `robinzon_not_available` в `research.md`.
## Источники и trace
Каждый source-backed факт должен иметь `source_id`.

В `sources.json` храни:
- `source_id`;
- `url`;
- `title`;
- `publisher`;
- `published_at` или `date_status`;
- `accessed_at`;
- `source_type`: official, regulator, association, event, media, analytics, crm, user_file;
- `is_primary`;
- `independence_group`;
- `evidence_role`;
- `content_hash_or_snapshot_id`;
- `recency_status`: current, stale или historical;
- `recency_window_months`;
- `content_as_of_date`;
- `recency_checked_at`;
- `stale_reason`;
- `recency_exception_id`;
- `used_for`;
- `confidence_note`.

Recency gates:
- рыночные факты и прогнозы: не старше 24 месяцев, кроме записанного исключения в `recency_exceptions`;
- мероприятия и даты: проверять в день запуска;
- состав компаний / РБК-500: указывать год выпуска и источник;
- старые источники допустимы только как historical context с пометкой.

Для рейтинга, роста и инвестсигналов нужно минимум 2 независимых источника, желательно 1 primary/official. Если есть только один источник, не усиливай вывод: ставь `требует проверки` и снижай confidence.

Stale/historical источники не могут давать score `3` без явного исключения в `research.md`.

Caps для `score_0_3`:
- один источник, не primary/current: максимум `1`;
- один источник, primary/current: максимум `2`;
- `3` допустим только при 2+ независимых источниках или при явном исключении в `recency_exceptions` и `source_selection_decisions`.

Чип `РБК-500` ставь только при подтверждении конкретного выпуска и, если доступно, ранга: например `РБК-500 2025, rank 123`. Если год/ранг не найден, чип не ставь или пометь в trace как неподтвержденный.

В `events.tsv` обязательные поля: `event_name`, `date_status`, `date_text`, `sort_bucket`, `city`, `source_id`, `source_url`, `accessed_at`, `last_checked_at`, `subset_id`. `event_date_iso` обязателен только для `date_status=announced`. Для `date_status=not_announced` оставь `event_date_iso` пустым, заполни `date_text` и ставь такой event ниже объявленных дат. Допустимые `sort_bucket`: `0=announced_future`, `1=not_announced`, `2=retrospective_context`. Сортировка: `sort_bucket ASC, event_date_iso ASC NULLS LAST, event_name ASC`. Прошедшие события помечай `date_status=retrospective`; не показывай их как ближайшие.

`research.md` должен иметь секции: `run_manifest`, `search_queries`, `source_selection_decisions`, `company_universe_inclusion_exclusion`, `score_weight_changes`, `tie_breaks`, `recency_exceptions`, `events_verification_log`, `crm_mode_and_fallbacks`, `tool_availability`.
## Scorecard
Все рейтинги должны воспроизводиться через `scores.csv`.

Базовая шкала: `0-3`.

- `0` - нет evidence или фактор не применим;
- `1` - слабый сигнал;
- `2` - подтвержденный сигнал;
- `3` - сильный подтвержденный сигнал с 2+ источниками.

Если данных нет, используй `N/A`, а не догадку.

Поля `scores.csv`:
- `entity_type`: subset или company;
- `ranking_scope`;
- `scorecard_version`;
- `entity_id`;
- `criterion`;
- `weight`;
- `normalized_weight`;
- `score_0_3` или `N/A`;
- `weighted_score`;
- `total_score_100`;
- `rank`;
- `tie_breaker_applied`;
- `source_ids`;
- `source_count`;
- `independent_source_count`;
- `primary_current_source_count`;
- `source_cap_applied`;
- `cap_exception_id`;
- `confidence`: high, medium, low;
- `rationale`;
- `conflict_note`.
- `rank_sort_key`;
- `tie_breaker_values_json`;
- `public_trigger_count`;
- `p40_fit_score`;
- `systemic_scale_score`;
- `crm_dependency_score`.

Формула:
- исключи критерии со значением `N/A` из знаменателя для конкретной entity;
- нормализуй веса оставшихся критериев до 100;
- `weighted_score = normalized_weight * score_0_3 / 3`;
- `total_score_100 = sum(weighted_score)`;
- `rank` назначай после tie-breakers;
- фиксируй каждое изменение весов в `score_weight_changes` в `research.md`.

Рекомендуемые критерии для подмножеств:
- `p40_fit` - 25;
- `market_shift_growth` - 20;
- `investment_project_load` - 20;
- `company_complexity_gph_friction` - 15;
- `public_trigger_availability` - 10;
- `company_universe_quality` - 10;
- `crm_case_support` - 15, только если `crm_mode_effective=quick/full` и CRM успешно проверена.

Если CRM не проверялась или недоступна, исключи `crm_case_support` из суммы и нормализуй веса остальных критериев до 100. Не штрафуй и не повышай компании за CRM в режиме `none`.

Рекомендуемые критерии для компаний:
- `systemic_scale` - 20;
- `subset_fit` - 20;
- `growth_signals` - 20;
- `project_complexity` - 15;
- `warm_bridge_availability` - 10;
- `crm_case_support` - 15, только если CRM проверена.

Если CRM не проверялась или недоступна, исключи `crm_case_support` из суммы company score и нормализуй остальные company weights до 100. Не штрафуй и не повышай компании за CRM в режиме `none`.

Tie-breakers:

1. выше confidence;
2. больше подтвержденных публичных поводов;
3. выше fit для П4.0;
4. выше системность/масштаб;
5. меньше зависимость от неподтвержденной CRM-опоры;
6. стабильный fallback `entity_id ASC`.

`Почему на этом месте` строится не из общего впечатления и не из шаблонной методической фразы, а из score context, 2-3 сильных/ограничивающих факторов, конкретного факта о компании, точки входа, публичных сигналов и CRM-интерпретации отдельно от scorecard.
## Нормализация компаний
В `company_identity.tsv` фиксируй:
- `display_name`;
- `legal_name`;
- `brand_aliases`;
- `group_parent`;
- `ranked_entity`: group, legal_entity, brand, subsidiary;
- `rbc_year`;
- `rbc_rank`;
- `crm_company_id`;
- `source_ids`;
- `inclusion_decision`.

Не допускай дублей одной компании под разными названиями. Если компания входит в группу, холдинг или периметр более крупного игрока, укажи это в описании и причине места в рейтинге.
## Безопасная генерация HTML/JS
Сначала собери structured data, затем рендерь HTML.

Правила:
- сериализуй данные через `JSON.stringify`;
- заменяй `<` на `\\u003c` при вставке JSON в `<script>`;
- пользовательский и источниковый текст по умолчанию добавляй через `textContent`;
- `escapeHtml` допускается только для text-node HTML insertion, не для атрибутов, style, script или event handler contexts;
- не используй data-driven `innerHTML` и inline event handlers;
- URL ставь через DOM attributes после проверки протокола `https:`;
- если источник доступен только по `http:`, сохрани его в `sources.json` с note, но не делай активной ссылкой в dashboard без явного исключения;
- не вставляй сырые названия компаний/источников в template strings без escaping;
- проверь fixture `A&B "Тест" </script><img src=x onerror=alert(1)>` и URL cases: `javascript:...`, `data:...`, `//host/path`, `http://...`, валидный `https://...?q=<script>&x="`;
- assert: untrusted text попадает через `textContent`, ссылки назначаются через DOM attributes после `new URL(...).protocol === "https:"`, inline handler attributes не генерируются.
## Визуальный контракт
Не изобретай новый дизайн. Сохраняй язык референса:
- строгий HTML-dashboard, не landing page;
- фон с тонкой сеткой;
- белые панели, тонкие линии, тень, радиус около `8px`;
- основной синий `#3382ff`;
- этапные акценты: `#96fcf3`, `#b0f8f0`, `#a8b8f8`, `#fb87ff`, `#f090f8`, `#ffeb15`, `#fff050`, `#e0ff88`;
- компактная типографика в рабочих таблицах и карточках; крупный display-заголовок допустим только на обложке и на финальном экране 07;
- карточки выровнены по верху;
- чипсы в один ряд там, где это возможно;
- легенды компактные, hint по hover, без тяжелых отдельных блоков;
- текст не должен налезать на соседние элементы на desktop и mobile.

Если есть генератор или единый источник данных, редактируй его. Не патчи только итоговый HTML.
## QA перед выдачей
Запиши результаты в `qa_report.md`.

Static checks:
- HTML существует;
- есть все экраны: обложка, 01, 02, 03, 04-06, 07;
- нет старых заголовков или лишних экранов;
- offline-safety проверена parser-backed способом и записана в `qa/offline_url_audit.json`: HTML parser для DOM URL-bearing attributes (`src`, `srcset`, `poster`, `href`, `action`, `formaction`, `manifest`, SVG/image refs), CSS parser/tokenizer для `url(...)`, JS parser/token scan для inline scripts, absolute local paths (`/Users/`, `C:\\`, `file://`) и remote runtime/connect URLs;
- каждая находка в audit имеет `node`, `context`, `value`, `verdict`; allowed только локальные `#...` nav anchors и `<a href="https://...">` source links;
- активные external URLs разрешены только для `<a href="https://...">` source links; все asset/connect/runtime URLs запрещены;
- нет `script src`, stylesheet links, `@import`, `fetch(`, `XMLHttpRequest`, `import(`, `type="module"`, `serviceWorker`, `localhost`;
- 100% строк рейтинга имеют source ids или `N/A` с объяснением;
- 100% датированных мероприятий имеют `event_date_iso`, город и source id; мероприятия без объявленной даты имеют `date_status=not_announced`, `date_text`, `last_checked_at` и сортируются ниже объявленных дат;
- нет source старше recency gate без stale/historical label;
- нет дублей компаний без объясненного parent/group relationship;
- публикация не выполнялась, если пользователь не просил ее явно.

Browser checks:
- открой итоговый HTML как `file://` без dev server;
- проверь viewports `1440x900`, `1024x768`, `390x844`;
- `console` и `pageerror` без ошибок;
- `document.documentElement.scrollWidth <= window.innerWidth + 2`;
- кликни все nav items и 3 accordion bars;
- после клика открыт ровно один бар;
- header выбранного бара попадает в верхнюю часть viewport;
- для экранов 04-06 проверь:
  - есть ровно 3 accordion-бара с номерами `04`, `05`, `06`;
  - таблицы рейтинга имеют колонки `№`, `Компания`, `Кейс-кластер и роль`, `Описание`, `Чипсы`, `Почему на этом месте`;
  - все строки рейтинга имеют непустой `Почему на этом месте`;
  - причины рейтинга уникальны внутри top-3 подмножеств; если всего 30 компаний, ожидай 30 уникальных причин;
  - ни одна причина не содержит generic-фразы `Место определяется по scorecard` или `CRM-чипы добавлены отдельно`;
  - каждая причина содержит score/уровень места, конкретный факт, `Точка входа`, сигналы/публичные поводы и CRM-интерпретацию;
  - под таблицей каждого раскрытого бара есть трехколоночный `source-board` с колонками `Отраслевые мероприятия`, `Деловые издания и аналитика`, `Ассоциации и рабочие каналы`;
  - видимый текст source links/cards не содержит `SRC_` и не начинается со слова `источник`.
- для экрана 07 проверь:
  - h2 ровно `Три параллельных трека проработки`;
  - есть один `next-panel` и один `next-step-grid`;
  - есть 3 `next-step-card`;
  - labels карточек: `трек 1 / существующая история`, `трек 2 / новые компании`, `трек 3 / отраслевой контекст`;
  - заголовки карточек: `Компании, с которыми уже работали`, `Компании, с которыми не работали`, `Погружение в отрасль`;
  - в каждой карточке ровно 3 пункта `track-list`;
  - в каждой карточке есть строка `next-step-result`, начинающаяся с `Артефакт:`;
  - top-border/accent colors трех карточек различаются;
  - в экране 07 нет `source-row` и нет старого класса/паттерна file-only artifact card.
- сохрани или просмотри desktop и mobile screenshots.

Если Playwright/Chrome недоступны, выполни static checks и ручной local-browser check, а в финальном ответе честно укажи ограничение. Если браузер недоступен вообще, выполни static checks, отметь `browser_check=blocked_unavailable` в `qa_report.md` и финальном ответе; не имитируй browser-проверки.

Publication checks, only when explicitly requested:
- publish-пакет содержит только safe HTML/static assets;
- secret/CRM scan чистый;
- `publish-kate-project` или другой provider проверил публичный route;
- public HTML содержит ожидаемые markers и не содержит raw CRM patterns.
## Финальный ответ
Давай короткий результат:
- локальный путь к HTML;
- путь к `atlas_data.json` и trace-файлам;
- что проверено;
- выбранные `crm_mode_requested`, `crm_mode_effective`, `bitrix_bridge_status` и было ли CRM фактически проверено;
- что не делалось, если это важно: например `на сервер не публиковал, так как Atlas по умолчанию делает локальный HTML`.

Не проси коллег вручную копировать файлы: они находятся в рабочей папке пользователя.
