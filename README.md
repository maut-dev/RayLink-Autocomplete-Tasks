# Autocomplete Tasks — RayLink Co-op Edition

Fork of **[Tosox/Autocomplete-Tasks](https://github.com/Tosox/Autocomplete-Tasks)** (`v2.1.5`) adapted for **[RayLink Co-op](https://github.com/stormie-labs/RayLink-Coop)** (S.T.A.L.K.E.R. Anomaly 1.5.3 / G.A.M.M.A.) — works seamlessly in **Hostplay Co-op**, **Dedicated / Split-Levels Server**, and **Single Player**.

> Original addon by [Tosox](https://github.com/Tosox/Autocomplete-Tasks), based on [AeneasH's Autocomplete Unofficial](https://www.moddb.com/mods/stalker-anomaly/addons/autocomplete-unofficial-1-5-1).

---

## Что добавлено для RayLink Co-op (RU)

- **Авторитет хоста / world-сервера:** добавлен `gamedata/configs/coop_compat_autocomplete_tasks.ltx` (`z_autocomplete_tasks_core = host`) и проверки `coop_mode.decides_world()` — клиенты и map-серверы не запускают таймер автосдачи и не ломают зеркала задач.
- **Корректная выдача наград и зачёта:** автокомплит выполняется через `coop_tasks.run_as(taker, ...)` от имени игрока, взявшего квест. Даже если хост в этот момент разговаривает с другим NPC, награда не «уходит» хосту и честно распределяется по настройкам `coop_share_rewards` (0/1/2/3) и `rep_share`.
- **Кооп-проверка КПК (`pda_check`):** в MCM добавлена опция **«Кооп: учитывать КПК любого игрока»** (включена по умолчанию). Если выключить — проверяется КПК строго у игрока, взявшего задачу. Работает и в режиме раздельных локаций (split-levels).
- **Защита диалогов клиентов:** перед автосдачей квестов с удалением отряда (заложники / шпион) проверяется `coop.talk_holder` и `coop_mode.facts_of` — если кто-то из игроков сейчас говорит с NPC из отряда, сдача откладывается до закрытия диалога (защита от вылетов).
- **Чистая отвязка компаньонов:** для квестов на эвакуацию шпиона вызывается `axr_companions.dismiss_special_squad` (корректно обновляющий `coop_npc_companions`), а очистка безопасно работает даже при оффлайн-NPC.
- **Локализованные уведомления всем участникам:** PDA-сообщение от заказчика отправляется через `coop.sync.broadcast` с учётом аудитории задачи (в режиме раздельных карт), без дублирования от `coop_core_world_news`, со звуком `pda_tips` и переводом на язык каждого игрока.
- **Исправления оригинала:** компенсация предметов деньгами применяется только к реально автозавершённым задачам (при ручной сдаче у торговца выдаются физические предметы); кэш компенсации сбрасывается при смене настроек MCM и загрузке сохранения; добавлена защита от ошибок в `CreateTimeEvent`.

### Установка (MO2 / G.A.M.M.A. / RayLink)

> **Важно:** RayLink сверяет файлы `gamedata\` при подключении, поэтому мод должен быть установлен **одинаково у хоста и у всех клиентов**.

1. Отключите/удалите оригинальный `Autocomplete Tasks` (если был установлен).
2. Установите архив мода в **Mod Organizer 2** (или скопируйте `gamedata/` в папку игры).
3. Настройте категории в **MCM → Autocomplete Tasks** (в коопе действуют настройки хоста).

---

## What's New for RayLink Co-op (EN)

- **World-authority execution:** ships `gamedata/configs/coop_compat_autocomplete_tasks.ltx` (`z_autocomplete_tasks_core = host`) plus `coop_mode.decides_world()` guards so clients and map servers never run the autocompletion timer or touch mirrored task stubs.
- **Taker-preserving rewards:** runs `tm:set_task_completed(tid)` via `coop_tasks.run_as(taker, ...)`, preventing host-talking reward theft and respecting `coop_share_rewards` and `rep_share`.
- **Co-op aware PDA check:** adds MCM toggle **Co-op: Accept PDA from any player** (enabled by default; disable to check only the task taker's inventory), supporting split levels.
- **Client dialog safety:** checks `coop.talk_holder` and `coop_mode.facts_of` before removing hostage/spy squads, deferring autocompletion until players finish talking.
- **Co-op companion cleanup:** spy extraction cleanup calls `axr_companions.dismiss_special_squad` (`coop_npc_companions` compatible) and works safely even when the spy NPC is offline.
- **Localized audience-aware confirmation news:** broadcasts via `coop.sync.broadcast` with per-player localization, `pda_tips` sound, split-level audience filtering, and zero double-relay.
- **Vanilla bug fixes:** item-to-money compensation applies only to autocompleted tasks (manual turn-ins keep physical items), compensation cache invalidates on `on_option_change` / `load_state`, and timer loop is `pcall`-protected.

### Installation

> Both the **host** and all **clients** must have the mod installed with identical files to pass RayLink's content check.

1. Disable/remove the original single-player `Autocomplete Tasks` mod if installed.
2. Install the mod via [Mod Organizer 2](https://github.com/ModOrganizer2/modorganizer/releases/) (or copy `gamedata/` into your game folder).
3. Configure task categories in **MCM → Autocomplete Tasks** (host settings govern the session).

---

## I want to whitelist/blacklist task X

1. Get the ID of the task (e.g. `bar_visitors_barman_stalker_trader_task_2`). Vanilla tasks are defined in `gamedata/configs/misc/task/tm_*.ltx`.
2. If you only know the name of the task, check `gamedata/configs/text/[eng/rus]/st_quests_*.xml` and copy the string ID without `_name`.
3. Paste the task ID into **MCM → Autocomplete Tasks → Other → Whitelist / Blacklist** (comma-separated) and apply changes.

## Preview

<img src="readme-res/general.png" alt="general" width="519" />

<img src="readme-res/general_tasks.png" alt="general_tasks" width="526" />

<img src="readme-res/special_tasks.png" alt="special_tasks" width="530" />
