-- Autocomplete Tasks (RayLink Co-op Edition) — Self-contained Lua 5.1 / LuaJIT 2.0.4 test suite.
-- Run with Lua 5.1 / LuaJIT from the repository root:
--   luajit tests/test_autocomplete_tasks_coop.lua

local passed, failed = 0, 0
local function check(cond, msg)
	if cond then
		passed = passed + 1
	else
		failed = failed + 1
		io.stderr:write("FAIL: " .. tostring(msg) .. "\n")
	end
end

local function load_mod_script(path, name)
	local env = setmetatable({}, { __index = _G })
	local chunk, err = loadfile(path)
	assert(chunk, "loadfile failed for " .. path .. ": " .. tostring(err))
	setfenv(chunk, env)
	chunk()
	_G[name] = env
	return env
end

-- Minimal Anomaly + RayLink Co-op stubs
local function reset_env()
	_G.AC_ID = 0
	_G.clsid = { online_offline_group_s = 99 }
	_G.task = { completed = 2, fail = 0 }
	_G.printf = function() end
	_G.str_explode = function(str, sep)
		local out = {}
		for part in tostring(str):gmatch("([^" .. sep .. "]+)") do
			out[#out + 1] = part
		end
		return out
	end

	local callbacks = {}
	_G._callbacks = callbacks
	_G.RegisterScriptCallback = function(name, fn)
		callbacks[name] = callbacks[name] or {}
		callbacks[name][#callbacks[name] + 1] = fn
	end

	local time_events = {}
	_G._time_events = time_events
	_G.CreateTimeEvent = function(ev, act, delay, fn)
		time_events[ev .. ":" .. act] = { delay = delay, fn = fn }
	end
	_G.ResetTimeEvent = function(ev, act, delay)
		if time_events[ev .. ":" .. act] then
			time_events[ev .. ":" .. act].delay = delay
		end
	end

	local mcm_values = {}
	_G._mcm_values = mcm_values
	_G.ui_mcm = {
		get = function(path) return mcm_values[path] end
	}

	_G.game = {
		translate_string = function(s) return "TR(" .. tostring(s) .. ")" end
	}
	_G.xr_sound = {
		played = {},
		set_sound_play = function(id, snd)
			_G.xr_sound.played[#_G.xr_sound.played + 1] = { id = id, snd = snd }
		end
	}
	_G.xr_logic = {
		pick_section_from_condlist = function() return "disc_1" end,
		restored = {},
		restore_scheme_and_logic = function(obj)
			_G.xr_logic.restored[#_G.xr_logic.restored + 1] = obj
		end
	}
	_G.game_difficulties = {
		get_eco_factor = function() return 0.5 end
	}
	_G.ini_file = function()
		return {
			r_string_to_condlist = function() return {} end,
			r_float_ex = function() return 0.8 end
		}
	end
	_G.ini_sys = {
		costs = { medkit = 1000, bandage = 200, water = 400 },
		max_uses = { water = 4 },
		r_float_ex = function(self, sec, key, def)
			if key == "cost" then return self.costs[sec] or def end
			if key == "max_uses" then return self.max_uses[sec] or def end
			return def
		end
	}
	_G.utils_data = {
		sections = {},
		parse_ini_section_to_array = function(_, tid)
			return _G.utils_data.sections[tid]
		end,
		print_table = function() return "{}" end
	}

	local pstor = {}
	_G._pstor = pstor
	_G.load_var = function(_, key) return pstor[key] end
	_G.save_var = function(_, key, val) pstor[key] = val end

	local se_vars = {}
	_G._se_vars = se_vars
	_G.se_save_var = function(id, name, k, v)
		se_vars[id .. ":" .. k] = v
	end

	local news_log = {}
	_G._news_log = news_log
	local actor_items = {}
	_G._actor_items = actor_items
	_G.db = {
		actor = {
			object = function(_, sec) return actor_items[sec] end,
			give_game_news = function(_, title, text, icon, delay, show, ty)
				news_log[#news_log + 1] = { title = title, text = text, icon = icon }
			end,
			stop_talk = function() _G._host_stopped_talk = true end
		},
		storage = {}
	}
	_G._host_stopped_talk = false

	local se_objects = {}
	local online_objects = {}
	_G._se_objects = se_objects
	_G._online_objects = online_objects
	_G.alife_object = function(id) return se_objects[id] end
	_G.level = {
		object_by_id = function(id) return online_objects[id] end
	}

	_G.axr_companions = {
		companion_squads = {},
		dismissed = {},
		dismiss_special_squad = function(sq)
			_G.axr_companions.dismissed[#_G.axr_companions.dismissed + 1] = sq.id
		end
	}

	_G.SIMBOARD = {
		removed = {},
		remove_squad = function(self, sq)
			self.removed[#self.removed + 1] = sq.id
			se_objects[sq.id] = nil
		end
	}
	_G.sim_board = {
		simulation_board = {
			remove_squad = function(self, sq)
				_G.SIMBOARD:remove_squad(sq)
			end
		}
	}

	local tm_instance = {
		task_info = {},
		completed_calls = {},
		set_task_completed = function(self, tid)
			self.completed_calls[#self.completed_calls + 1] = {
				tid = tid,
				exec_peer = _G._exec_peer,
			}
			if self.task_info[tid] then
				self.task_info[tid].status = "completed"
			end
		end
	}
	_G._tm = tm_instance
	_G._callback_seen = {}
	_G.task_manager = {
		task_ini = {},
		get_task_manager = function() return tm_instance end,
		task_callback = function(tsk, stage)
			local tid = tsk:get_id()
			local rt = tm_instance.task_info[tid]
			_G._callback_seen[#_G._callback_seen + 1] = {
				tid = tid,
				stage = stage,
				rewards = rt and rt.on_complete and rt.on_complete[1] and rt.on_complete[1][3] or nil
			}
		end
	}

	_G.coop = nil
	_G.coop_mode = nil
	_G.coop_tasks = nil
	_G.coop_tasks_items = nil
end

local function install_coop(opts)
	local broadcasts = {}
	local handlers = {}
	_G._broadcasts = broadcasts
	_G._exec_peer = nil
	_G.coop = {
		is_active = function() return opts.active == true end,
		is_host = function() return opts.host == true end,
		players = function() return opts.players or {} end,
		talk_holder = function(npc_id) return opts.talk_holders and opts.talk_holders[npc_id] or nil end,
		sync = {
			on = function(name, fn) handlers[name] = fn end,
			broadcast = function(name, args, target)
				broadcasts[#broadcasts + 1] = { name = name, args = args, target = target }
				if handlers[name] and (not target or target.to == 0) then
					handlers[name](args, 0)
				end
				return true, 1
			end
		}
	}
	_G.coop_mode = {
		decides_world = function() return opts.decides_world == true end,
		actor_is_player = function() return opts.actor_is_player ~= false end,
		facts_of = function(peer) return opts.facts and opts.facts[peer] or nil end,
	}
	_G.coop_tasks = {
		taker = function(tid) return opts.takers and opts.takers[tid] or 0 end,
		recipient_body = function(peer) return opts.bodies and opts.bodies[peer] or nil end,
		run_as = function(peer, fn, ...)
			local prev = _G._exec_peer
			_G._exec_peer = peer
			local res = { pcall(fn, ...) }
			_G._exec_peer = prev
			if not res[1] then error(res[2], 0) end
			return unpack(res, 2)
		end,
		task_audience = function() return opts.audience end,
		character_of = function(peer) return opts.chars and opts.chars[peer] or peer end,
	}
	_G.coop_tasks_items = {
		party_has = function(sec) return opts.party_items and opts.party_items[sec] == true or false end
	}
end

local function load_all()
	load_mod_script("gamedata/scripts/autocomplete_tasks_mcm.script", "autocomplete_tasks_mcm")
	load_mod_script("gamedata/scripts/autocomplete_tasks_utils.script", "autocomplete_tasks_utils")
	load_mod_script("gamedata/scripts/z_autocomplete_tasks_core.script", "z_autocomplete_tasks_core")
	z_autocomplete_tasks_core.on_game_start()
end

-- Test 1: Single player autocompletion + item reward compensation + manual turn-in preserved
do
	reset_env()
	load_all()
	_actor_items["device_pda_1"] = true
	_se_objects[10] = {
		clsid = function() return 1 end,
		character_name = function() return "Sidorovich" end,
		community = function() return "trader" end,
		character_icon = function() return "ui_inGame2_Sidorovich" end,
	}
	utils_data.sections["assault_1"] = {
		target_functor = "assault_task_target_functor",
		stage_complete = "1",
		task_complete_descr = "st_done_1",
	}
	utils_data.sections["assault_manual"] = {
		target_functor = "assault_task_target_functor",
		stage_complete = "1",
		task_complete_descr = "st_done_manual",
	}
	_tm.task_info["assault_1"] = {
		stage = 1,
		task_giver_id = 10,
		on_complete = { { nil, nil, { { "reward_money", 3, { "1000" } }, { "reward_item", 3, { "medkit" } } } } }
	}
	_tm.task_info["assault_manual"] = {
		stage = 0,
		task_giver_id = 10,
		on_complete = { { nil, nil, { { "reward_item", 3, { "medkit" } } } } }
	}

	z_autocomplete_tasks_core.actor_on_first_update()
	check(_time_events["autocomplete_tasks:check_autocomplete_tasks"] ~= nil, "SP: timer started")
	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 1 and _tm.completed_calls[1].tid == "assault_1", "SP: assault_1 completed")
	check(#_news_log == 1 and _news_log[1].text == "TR(st_done_1)", "SP: confirmation news shown")

	-- Trigger task_callback for autocompleted task -> items converted to money
	task_manager.task_callback({ get_id = function() return "assault_1" end }, task.completed)
	local r1 = _callback_seen[1].rewards
	check(r1 and #r1 == 1 and r1[1][1] == "reward_random_money", "SP: autocompleted task item compensated to money")

	-- Trigger task_callback for manually turned-in task -> item reward untouched!
	task_manager.task_callback({ get_id = function() return "assault_manual" end }, task.completed)
	local r2 = _callback_seen[2].rewards
	check(r2 and #r2 == 1 and r2[1][1] == "reward_item", "SP: manual turn-in keeps physical item reward")
end

-- Test 2: Co-op Client never starts timer, never autocompletes, never touches task_callback
do
	reset_env()
	install_coop({ active = true, host = false, decides_world = false, actor_is_player = true })
	load_all()
	_actor_items["device_pda_1"] = true
	utils_data.sections["bounty_1"] = { target_functor = "general_bounty_task", stage_complete = "1" }
	_tm.task_info["bounty_1"] = { stage = 1, task_giver_id = 10 }

	z_autocomplete_tasks_core.actor_on_first_update()
	check(_time_events["autocomplete_tasks:check_autocomplete_tasks"] == nil, "Client: timer NOT started")
	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 0, "Client: does NOT call set_task_completed")
end

-- Test 3: Co-op Host runs task completion in taker's peer context (no host reward theft) + party PDA check
do
	reset_env()
	install_coop({
		active = true, host = true, decides_world = true, actor_is_player = true,
		takers = { bounty_client = 2 },
		party_items = { device_pda_2 = true }, -- host has NO PDA, client #2 has PDA
		players = { { id = 0, is_self = true }, { id = 2, avatar_id = 500 } },
		bodies = { [2] = { object = function(_, sec) return sec == "device_pda_2" end } },
	})
	load_all()
	_se_objects[10] = {
		clsid = function() return 1 end,
		character_name = function() return "Wolf" end,
		community = function() return "stalker" end,
		character_icon = function() return "ui_icon_wolf" end,
	}
	utils_data.sections["bounty_client"] = {
		target_functor = "general_bounty_task",
		stage_complete = "1",
		task_complete_descr = "st_wolf_done",
	}
	_tm.task_info["bounty_client"] = { stage = 1, task_giver_id = 10 }

	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 1 and _tm.completed_calls[1].exec_peer == 2,
		"Host: task completed under taker peer #2 (run_as)")
	check(#_broadcasts == 1 and _broadcasts[1].name == "at.confirm" and _broadcasts[1].args.msg == "st_wolf_done",
		"Host: confirmation broadcasted via coop.sync with raw string ID")
	check(#_news_log == 1, "Host: host also received localized confirmation via sync")
end

-- Test 4: Strict taker PDA check (pda_check_any_player = false)
do
	reset_env()
	install_coop({
		active = true, host = true, decides_world = true, actor_is_player = true,
		takers = { bounty_no_pda = 3 },
		party_items = { device_pda_1 = true },
		bodies = { [3] = { object = function() return nil end } }, -- taker #3 has NO PDA
	})
	load_all()
	_mcm_values["autocomplete_tasks/at_general/pda_check_any_player"] = false
	utils_data.sections["bounty_no_pda"] = { target_functor = "general_bounty_task", stage_complete = "1" }
	_tm.task_info["bounty_no_pda"] = { stage = 1, task_giver_id = 10 }

	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 0, "Strict PDA mode: blocks when taker lacks PDA even if party has one")
end

-- Test 5: Hostage/Spy dialog deferral when a CLIENT holds talk lock (`coop.talk_holder`) + spy offline cleanup
do
	reset_env()
	local talk_holders = { [777] = 2 } -- Client #2 is talking to spy NPC 777
	install_coop({
		active = true, host = true, decides_world = true, actor_is_player = false, -- dedicated world server!
		takers = { spy_1 = 2 },
		party_items = { device_pda_3 = true },
		talk_holders = talk_holders,
		players = { { id = 2, avatar_id = 500 }, { id = 3, avatar_id = 600 } },
		chars = { [2] = 500, [3] = 600 },
		audience = {
			record = function(tid)
				if tid == "spy_1" then return { t = 500, inn = { [500] = true } } end
			end
		},
	})
	load_all()
	_mcm_values["autocomplete_tasks/at_general_tasks/spy_extract"] = true

	local spy_squad = {
		id = 888,
		squad_members = function()
			local i = 0
			return function()
				i = i + 1
				if i == 1 then return { id = 777 } end
			end
		end
	}
	_se_objects[888] = spy_squad
	_se_objects[777] = { name = function() return "spy_npc_777" end }
	_se_objects[10] = {
		clsid = function() return 1 end,
		character_name = function() return "Dushman" end,
		community = function() return "killer" end,
		character_icon = function() return "ui_icon_dushman" end,
	}
	_pstor["spy_1"] = { spy_id = 777, squad_id = 888 }
	utils_data.sections["spy_1"] = {
		target_functor = "spy_task_target_functor",
		stage_complete = "2", -- normalized to 1
		task_complete_descr = "st_spy_done",
	}
	_tm.task_info["spy_1"] = { stage = 1, task_giver_id = 10 }

	-- While client #2 is talking to spy 777 -> must defer
	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 0, "Spy task deferred while client holds talk lock on spy NPC")

	-- Client #2 closes dialog -> completes cleanly even on dedicated server with offline spy_obj!
	talk_holders[777] = nil
	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 1 and _tm.completed_calls[1].tid == "spy_1", "Spy task completes after dialog closes")
	check(#axr_companions.dismissed == 1 and axr_companions.dismissed[1] == 888, "Spy cleanup calls dismiss_special_squad")
	check(#SIMBOARD.removed == 1 and SIMBOARD.removed[1] == 888, "Spy squad removed even when spy_obj is offline")
	check(#_broadcasts == 1 and _broadcasts[1].target and _broadcasts[1].target.to == 2,
		"Audience filter: confirmation sent ONLY to peer #2 (not peer #3)")
	check(#_news_log == 0, "Dedicated server ghost actor does not display local news")
end

-- Test 6: Map server does NOT run autocompletion
do
	reset_env()
	install_coop({ active = true, host = false, decides_world = false, actor_is_player = false })
	load_all()
	utils_data.sections["assault_map"] = { target_functor = "assault_task_target_functor", stage_complete = "1" }
	_tm.task_info["assault_map"] = { stage = 1, task_giver_id = 10 }
	z_autocomplete_tasks_core.do_autocompletion()
	check(#_tm.completed_calls == 0, "Map server: does NOT autocomplete tasks")
end

print(string.format("Results: %d passed, %d failed", passed, failed))
if failed > 0 then os.exit(1) end
