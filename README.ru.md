<p align="right"><a href="README.md">English</a> &nbsp;/&nbsp; <strong>Русский</strong></p>

# Autocomplete Tasks — RayLink Co-op Edition

[![Последний релиз](https://img.shields.io/github/v/release/maut-dev/RayLink-Autocomplete-Tasks?label=Release&color=c8862a)](https://github.com/maut-dev/RayLink-Autocomplete-Tasks/releases/latest)

Форк **[Tosox/Autocomplete-Tasks](https://github.com/Tosox/Autocomplete-Tasks)** (`v2.1.5`) с полноценной поддержкой **[RayLink Co-op](https://github.com/stormie-labs/RayLink-Coop)** для S.T.A.L.K.E.R. Anomaly 1.5.3 / G.A.M.M.A. — работает в обычном **коопе (Hostplay)**, на **выделенном сервере / раздельных локациях (Split-Levels)** и в **одиночной игре**.

> Оригинальный мод от [Tosox](https://github.com/Tosox/Autocomplete-Tasks), основанный на [Autocomplete Unofficial от AeneasH](https://www.moddb.com/mods/stalker-anomaly/addons/autocomplete-unofficial-1-5-1).

## Описание

Мод автоматически сдаёт задания сразу после выполнения их условий — возвращаться к заказчику не нужно. По умолчанию включены зачистки лагерей, награда за голову, «Сафари» и уничтожение БТР; все категории гибко настраиваются в меню MCM.

## Что добавлено для RayLink Co-op

- **Авторитет хоста / world-сервера:** добавлен конфиг маршрутизации `gamedata/configs/coop_compat_autocomplete_tasks.ltx` (`z_autocomplete_tasks_core = host`) и проверки `coop_mode.decides_world()` — клиенты и map-серверы не запускают таймер автосдачи и не ломают зеркала задач.
- **Корректная выдача наград и зачёта:** автокомплит выполняется через `coop_tasks.run_as(taker, ...)` от имени игрока, взявшего задание. Даже если хост в этот момент разговаривает с другим NPC, награда не «уходит» хосту и распределяется согласно `coop_share_rewards` (0/1/2/3) и `rep_share`.
- **Кооп-проверка КПК (`pda_check`):** в MCM добавлена опция **«Кооп: учитывать КПК любого игрока»** (включена по умолчанию). Если отключить — проверяется КПК строго у игрока, взявшего квест. Поддерживается работа на раздельных локациях.
- **Защита диалогов клиентов:** перед автосдачей заданий с удалением отряда (заложники / шпион) проверяется `coop.talk_holder` и `coop_mode.facts_of` — если кто-то из игроков сейчас говорит с NPC из отряда, сдача безопасно откладывается до закрытия диалога (без вылетов).
- **Чистая отвязка компаньонов:** при эвакуации шпиона вызывается `axr_companions.dismiss_special_squad` (обновляющий трекер `coop_npc_companions`), а очистка безопасно срабатывает даже если NPC в оффлайне или на другой карте.
- **Локализованные уведомления всем участникам:** PDA-сообщение от заказчика рассылается через `coop.sync.broadcast` с учётом аудитории задания (в режиме раздельных карт), без дублирования от `coop_core_world_news`, со звуком `pda_tips` и переводом на язык каждого игрока.
- **Исправления оригинала:** компенсация предметов деньгами применяется только к реально автозавершённым задачам (при ручной сдаче у торговца вы по-прежнему получаете физические предметы); кэш компенсации сбрасывается при смене настроек MCM и загрузке сохранения; цикл таймера защищён через `pcall`.

## Установка (MO2 / G.A.M.M.A. / RayLink)

> **Важно:** RayLink сверяет файлы `gamedata/` при подключении, поэтому мод должен быть установлен **одинаково у хоста и у всех клиентов**.

1. Скачайте последний архив мода со страницы **[Releases](https://github.com/maut-dev/RayLink-Autocomplete-Tasks/releases/latest)**.
2. Отключите или удалите оригинальный одиночный мод `Autocomplete Tasks` (если был установлен).
3. Установите скачанный `.zip` через [Mod Organizer 2](https://github.com/ModOrganizer2/modorganizer/releases/) (либо скопируйте папку `gamedata/` в корень игры).
4. Настройте категории заданий в **MCM → Autocomplete Tasks** (в коопе действуют настройки хоста).

## Как добавить задание в белый / чёрный список

1. Найдите ID задания (например, `bar_visitors_barman_stalker_trader_task_2`). Ванильные задания описаны в `gamedata/configs/misc/task/tm_*.ltx`.
2. Если вы знаете только название задания, найдите его в `gamedata/configs/text/rus/st_quests_*.xml` и скопируйте атрибут `id` без суффикса `_name`.
3. Вставьте ID в поле **MCM → Autocomplete Tasks → Другие настройки → Белый список / Чёрный список** (через запятую) и примените настройки.

## Скриншоты

<img src="readme-res/general.png" alt="general" width="519" />

<img src="readme-res/general_tasks.png" alt="general_tasks" width="526" />

<img src="readme-res/special_tasks.png" alt="special_tasks" width="530" />

## Благодарности

- Оригинальный мод: **[Tosox/Autocomplete-Tasks](https://github.com/Tosox/Autocomplete-Tasks)** (лицензия MIT)
- Кооп-движок и скриптовый слой: **[RayLink-Coop](https://github.com/stormie-labs/RayLink-Coop)** и **[RayLink-Engine](https://github.com/stormie-labs/RayLink-Engine)**
