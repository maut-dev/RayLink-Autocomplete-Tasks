<p align="right"><strong>English</strong> &nbsp;/&nbsp; <a href="README.ru.md">Русский</a></p>

# Autocomplete Tasks — RayLink Co-op Edition

[![Latest Release](https://img.shields.io/github/v/release/maut-dev/RayLink-Autocomplete-Tasks?label=Release&color=c8862a)](https://github.com/maut-dev/RayLink-Autocomplete-Tasks/releases/latest)

Fork of **[Tosox/Autocomplete-Tasks](https://github.com/Tosox/Autocomplete-Tasks)** (`v2.1.5`) adapted for **[RayLink Co-op](https://github.com/stormie-labs/RayLink-Coop)** (S.T.A.L.K.E.R. Anomaly 1.5.3 / G.A.M.M.A.) — works seamlessly in **Hostplay Co-op**, **Dedicated / Split-Levels Server**, and **Single Player**.

> Original addon by [Tosox](https://github.com/Tosox/Autocomplete-Tasks), based on [AeneasH's Autocomplete Unofficial](https://www.moddb.com/mods/stalker-anomaly/addons/autocomplete-unofficial-1-5-1).

## Description

This addon automatically completes tasks as soon as their objectives are met without having to return to the task giver. By default it completes camp assault, bounty, spring clean, and BTR destruction tasks, with full category customization in MCM.

## What's New for RayLink Co-op

- **World-authority execution:** ships `gamedata/configs/coop_compat_autocomplete_tasks.ltx` (`z_autocomplete_tasks_core = host`) plus `coop_mode.decides_world()` guards so clients and map servers never run the autocompletion timer or mutate mirrored task stubs.
- **Taker-preserving rewards:** completes tasks via `coop_tasks.run_as(taker, ...)`, preventing host-talking reward theft and respecting `coop_share_rewards` (0/1/2/3) and `rep_share`.
- **Co-op aware PDA check:** adds the MCM toggle **Co-op: Accept PDA from any player** (enabled by default; disable to check only the task taker's inventory), supporting split levels.
- **Client dialog safety:** checks `coop.talk_holder` and `coop_mode.facts_of` before removing hostage/spy squads, deferring autocompletion until players finish talking.
- **Co-op companion cleanup:** spy extraction cleanup calls `axr_companions.dismiss_special_squad` (`coop_npc_companions` compatible) and works safely even when the spy NPC is offline or on another level.
- **Localized audience-aware confirmation news:** broadcasts via `coop.sync.broadcast` with per-player localization, `pda_tips` sound, split-level task audience filtering, and zero double-relay.
- **Vanilla bug fixes:** item-to-money compensation applies only to autocompleted tasks (manual turn-ins at traders keep physical item rewards), compensation cache invalidates on `on_option_change` / `load_state`, and the timer loop is `pcall`-protected.

## Installation (MO2 / G.A.M.M.A. / RayLink)

> **Important:** RayLink compares `gamedata/` files on join, so both the **host** and all **clients** must have the same mod files installed.

1. Download the latest MO2 archive from **[Releases](https://github.com/maut-dev/RayLink-Autocomplete-Tasks/releases/latest)**.
2. Disable or remove the original single-player `Autocomplete Tasks` mod if installed.
3. Install the downloaded `.zip` via [Mod Organizer 2](https://github.com/ModOrganizer2/modorganizer/releases/) (or copy `gamedata/` into your game directory).
4. Configure task categories in **MCM → Autocomplete Tasks** (host settings govern the co-op session).

## How to Whitelist / Blacklist a Task

1. Find the task ID (e.g. `bar_visitors_barman_stalker_trader_task_2`). Vanilla tasks are defined in `gamedata/configs/misc/task/tm_*.ltx`.
2. If you only know the task name, search for it in `gamedata/configs/text/eng/st_quests_*.xml` and copy the string `id` without the `_name` suffix.
3. Paste the task ID into **MCM → Autocomplete Tasks → Other → Whitelist / Blacklist** (comma-separated) and apply changes.

## Preview

<img src="readme-res/general.png" alt="general" width="519" />

<img src="readme-res/general_tasks.png" alt="general_tasks" width="526" />

<img src="readme-res/special_tasks.png" alt="special_tasks" width="530" />

## Credits

- Original mod: **[Tosox/Autocomplete-Tasks](https://github.com/Tosox/Autocomplete-Tasks)** (MIT License)
- Co-op engine & script layer: **[RayLink-Coop](https://github.com/stormie-labs/RayLink-Coop)** & **[RayLink-Engine](https://github.com/stormie-labs/RayLink-Engine)**
