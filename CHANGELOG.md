# Changelog

## v2.1.5-raylink.1 (RayLink Co-op Fork):
* Added full **[RayLink Co-op](https://github.com/stormie-labs/RayLink-Coop)** & **RayLink Engine** support (Hostplay Co-op, Dedicated / Split-Levels Server, and Single Player)
* Added `gamedata/configs/coop_compat_autocomplete_tasks.ltx` callback routing (`z_autocomplete_tasks_core = host`, `autocomplete_tasks_mcm = view`, `autocomplete_tasks_utils = view`)
* Guarded autocompletion loop, `task_manager.task_callback`, and `sim_board:remove_squad` by world authority (`coop_mode.decides_world()`), preventing client/map-server execution and desyncs
* Routed autocompletion through `coop_tasks.run_as(taker, ...)` so task rewards and credit stay with the player who took the task even if the host is currently talking to an NPC (fully compatible with `coop_share_rewards` and `rep_share`)
* Added co-op aware PDA check (`at_general/pda_check_any_player` MCM option): check any party member's PDA (default) or strictly the task taker's PDA, including across split levels
* Added client dialog protection (`coop.talk_holder` and `coop_mode.facts_of`) to defer hostage/spy autocompletion while any player is talking to the task squad
* Updated spy extraction cleanup to call `axr_companions.dismiss_special_squad` (updating `coop_npc_companions`) and safely handle offline / split-level NPCs
* Delivered task completion confirmation messages via `coop.sync.broadcast` with per-player localization, `pda_tips` sound, split-level task audience filtering, and no double-relay
* Fixed item compensation applying to manually turned-in tasks, fixed compensation cache invalidation on `on_option_change` / `load_state`, and guarded against empty `reward_random_item` or invalid item sections
* Cleaned up Russian MCM localization (`windows-1251`) and added Lua test suite (`tests/test_autocomplete_tasks_coop.lua`)

## v1.0.0:
* Initial release

## v1.1.0:
* Renamed the project "Unofficial Autocomplete v4" to "Autocomplete Tasks"
* Added a "PDA Check" MCM option
* Edited language strings
* Optimized code

## v2.0.0:
* No longer requires Modded Exes (for now)
* Added MCM options for different task categories
* Added a "Compensate Item Rewards" MCM option
* Added Milspec PDA to "PDA Check"
* Edited language strings

## v2.0.1:
* Fixed index a nil value

## v2.0.2:
* Fixed release v2.0.1

## v2.0.3:
* Changed the default value of the coefficient of "Compensate item rewards"
* Fixed compensation for multi use items with a defined amount
* Optimized code

## v2.0.4:
* Fixed item compensation not working for special cases

## v2.1.0:
* Receive a message from the task giver after completing the task
* All money rewards after item compensation come in one single money reward
* Lowered default item compensation coefficient
* Customizable autocomplete check interval and more in the MCM settings
* Fixed a CTD when compensating item rewards

## v2.1.1:
* Fixed a CTD when sending the task finish message
* Fixed rare 0 money rewards
* Fixed deletion of on_complete instructions with no arguments
* Added task "esc_2_12_stalker_wolf_task_3" to the blacklist by default

## v2.1.2:
* Added MCM option descriptions
* Reworked Russian translation
* Slightly adjusted item compensation formula
* Removed the reward and task giver message delay for now since it was causing issues
* Fixed task giver message for certain NPCs

## v2.1.3:
* Added support for Hostage Tasks
* Added support for Spy Extraction Tasks

## v2.1.4:
* Fixed the item compensation feature

## v2.1.5:
* Improved accessibility for modders
* Disabled autocompletion for Snitch and Defend Pump Station tasks by default
