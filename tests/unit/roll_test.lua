-- ysc_yellow_stash with the real ysc_mcm: presets, chance tiers, pity, goodwill, the money kept back and the message.
local T = require("harness")

-- opts: saved MCM values; roll: wins at this chance in % and above; full: true = no free stash box, "stale" = the first pick is refused
local function world(opts, roll, full)
	local w = { vars = {}, paid = {}, stashes = 0, tips = {}, roll = roll, npcs = {}, goodwill = {}, info = {}, factor = 2 }
	local mcm = T.load_script("ysc_mcm", { ui_mcm = { get = function(path) return opts[path:match("([%w_]+)$")] end } })
	w.stubs = {
		printf = function() end, ysc_mcm = mcm, db = { actor = {} }, task = { completed = 1 },
		math = setmetatable({ random = function(a) return a or (w.roll - 0.5) / 100 end }, { __index = math }),
		alife_object = function(id) return w.npcs[id] end, AC_ID = 0,
		clsid = { online_offline_group_s = "squad" },
		IsStalker = function(_, class) return class == "stalker" end,
		IsTrader = function(_, class) return class == "trader" end,
		sim_offline_combat = { story_id_communities = { petrenko = "dolg" } },
		relation_registry = { community_goodwill = function(comm) return w.goodwill[comm] or 0 end },
		dynamic_news_helper = { send_tip = function(id, name) w.tips[#w.tips + 1] = name .. ":" .. id end },
		load_var = function(_, k) return w.vars[k] end, save_var = function(_, k, v) w.vars[k] = v end,
		game_difficulties = { get_eco_factor = function() return w.factor end },
		dialogs = { relocate_money = function(_, num) w.paid[#w.paid + 1] = num end },
		xr_effects = { reward_stash = function()
			w.stashes = w.stashes + 1
			if full == "stale" and w.stashes == 1 then return end
			if full ~= true and (w.vars.toolkit_reward_count or 0) >= 1000 then
				w.vars.toolkit_reward_count = 0
				w.yellow = true
			end
		end },
	}
	w.stubs.task_manager = { get_task_manager = function() return { task_info = w.info } end, task_callback = function()
		-- the game may drop the quest and raise the goodwill before the roll
		w.info.quest = nil
		if w.raise then w.goodwill[w.raise] = 2000 end
		if w.effects then return w.effects() end
		for _, num in ipairs(w.money) do w.stubs.dialogs.relocate_money(nil, num, "in") end
		if not w.no_stash then w.stubs.xr_effects.reward_stash(nil, nil, { "true" }) end
	end }
	w.stubs.RegisterScriptCallback = function() end
	T.load_script("ysc_yellow_stash", w.stubs).on_game_start()
	w.task = { get_id = function() return "quest" end }
	-- the next quest's giver, standing on "goodwill" with "comm"
	function w.giver(comm, goodwill, npc)
		npc = npc or {}
		w.goodwill[comm] = goodwill
		w.info.quest = { task_giver_id = 7 }
		w.npcs[7] = {
			clsid = function() return npc.class or "stalker" end,
			alive = npc.class ~= "trader" and function() return not npc.dead end or nil,
			section_name = function() return npc.section or "sim" end,
			community = function() return npc.community or comm end,
			character_name = function() return "Giver" end, character_icon = function() return "icon" end,
		}
	end
	-- money is without the economy factor (2)
	function w.quest(...)
		w.money, w.paid, w.yellow = {}, {}, false
		for _, num in ipairs({ ... }) do w.money[#w.money + 1] = num * w.factor end
		w.stubs.task_manager.task_callback(w.task, 1)
		local sum = 0
		for _, num in ipairs(w.paid) do sum = sum + num end
		return w.yellow, sum / w.factor
	end
	return w
end

T.test("each preset uses its own chance in every tier", function()
	local want = { easy = { 4, 8, 14, 20 }, normal = { 2, 5, 9, 12 }, hard = { 1, 3, 5, 7 } }
	local money = { 3999, 6999, 10999, 11000 }
	for name, chances in pairs(want) do
		for tier, chance in ipairs(chances) do
			T.eq(world({ balance = name }, chance).quest(money[tier]), true)
			T.eq(world({ balance = name }, chance + 1).quest(money[tier]), false)
		end
	end
end)

T.test("sliders count only with custom balance on", function()
	T.eq(world({ chance_1 = 50 }, 50).quest(0), false)
	T.eq(world({ chance_1 = 50, custom_balance = true }, 50).quest(0), true)
	T.eq(world({ balance = "unknown" }, 2).quest(0), true)
end)

T.test("hard: four misses add one percent", function()
	local w = world({ balance = "hard" }, 2.4) -- 1.9 %
	for _ = 1, 4 do T.eq(w.quest(0), false) end
	T.eq(w.vars.ysc_misses, 4)
	T.eq(w.quest(0), true)
	T.eq(w.vars.ysc_misses, 0)
end)

T.test("a part of a percent counts", function()
	-- hard, 2 misses: 1.5 %
	local w = world({ balance = "hard" }, 1.9)
	w.vars.ysc_misses = 2
	T.eq(w.quest(0), true)
	w = world({ balance = "hard" }, 2.1)
	w.vars.ysc_misses = 2
	T.eq(w.quest(0), false)
end)

T.test("chance 0 never wins, 100 always", function()
	T.eq(world({ custom_balance = true, chance_1 = 0, pity = 0 }, 0.5).quest(0), false)
	T.eq(world({ custom_balance = true, chance_1 = 100, pity = 0 }, 100).quest(0), true)
end)

-- fetch: the effect that takes the items. fetch_reward_and_remove (most fetch quests) was missed before 1.1.0 was built.
T.test("failed rolls count by quest size", function()
	local function count(opts, money, fetch)
		local w = world(opts, 100)
		local fx = w.stubs.xr_effects
		if fetch then fx[fetch] = function() end end
		w.effects = function()
			fx.reward_stash()
			w.stubs.dialogs.relocate_money(nil, money * 2, "in")
			if fetch then fx[fetch]() end
		end
		w.quest()
		return w.vars.ysc_misses
	end
	T.eq(count({}, 0), 1)
	T.eq(count({}, 10999), 1)
	T.eq(count({}, 11000), 2)
	for _, name in ipairs({ "fetch_reward_and_remove", "remove_fetch_item", "remove_artefact_item" }) do
		T.eq(count({}, 0, name), 0.5)
		T.eq(count({}, 30000, name), 0.5)
	end
	T.eq(count({ miss_by_size = false }, 11000), 1)
	T.eq(count({ miss_by_size = false }, 5000, "remove_fetch_item"), 1)
end)

-- highest whole chance the quest wins at
local function chance(opts, comm, goodwill, npc, money, setup)
	local best = 0
	for roll = 1, 40 do
		local w = world(opts, roll)
		w.giver(comm, goodwill, npc)
		if setup then setup(w) end
		if w.quest(money or 0) then best = roll end
	end
	return best
end

T.test("goodwill adds up to the preset's bonus", function()
	T.eq(chance({}, "dolg", -3000), 2)
	T.eq(chance({}, "dolg", 0), 2)
	T.eq(chance({}, "dolg", 800), 4)
	T.eq(chance({}, "dolg", 2000), 7)
	T.eq(chance({}, "dolg", 3000), 7)
	T.eq(chance({}, "dolg", 2000, nil, 11000), 17)
	T.eq(chance({ balance = "easy" }, "dolg", 2000), 11)
	T.eq(chance({ balance = "hard" }, "dolg", 2000), 4)
	T.eq(chance({ custom_balance = true, goodwill = 0 }, "dolg", 2000), 2)
end)

T.test("goodwill: whose faction counts", function()
	T.eq(chance({}, "stalker", 2000, { community = "trader", class = "trader" }), 7)
	T.eq(chance({}, "dolg", 2000, { community = "stalker", section = "petrenko" }), 7)
	T.eq(chance({}, "dolg", 2000, { dead = true }), 2)
	T.eq(chance({}, "dolg", 2000, { class = "monster" }), 2)
	T.eq(chance({}, "dolg", 2000, nil, 0, function(w) w.npcs[7] = nil end), 2)
	T.eq(chance({}, "dolg", 2000, nil, 0, function(w) w.info.quest.task_giver_id = nil end), 2)
end)

-- the giver id the game stores for an NPC in a squad is the squad's
local function squad(count)
	return function(w)
		w.info.quest.task_giver_id = 9
		w.npcs[9] = {
			clsid = function() return "squad" end,
			npc_count = function() return count end,
			commander_id = function() return 7 end,
		}
	end
end

T.test("goodwill: a squad counts as its commander", function()
	T.eq(chance({}, "dolg", 2000, nil, 0, squad(1)), 7)
	T.eq(chance({}, "dolg", 2000, { dead = true }, 0, squad(1)), 2)
	T.eq(chance({}, "dolg", 2000, nil, 0, squad(0)), 2)
	local w = world({}, 1)
	w.giver("dolg", 0)
	squad(1)(w)
	w.quest(5000)
	T.eq(w.tips[1], "Giver:ysc_msg_all_1")
end)

T.test("goodwill from the quest itself does not count", function()
	T.eq(chance({}, "dolg", 0, nil, 0, function(w) w.raise = "dolg" end), 2)
end)

T.test("the giver's message tells what happened to the money", function()
	local function tip(opts, roll, npc, full, ...)
		local w = world(opts, roll, full)
		if npc then w.giver("dolg", 0, npc) end
		w.quest(...)
		T.eq(#w.tips <= 1, true)
		return w.tips[1]
	end
	T.eq(tip({}, 1, {}, nil, 5000), "Giver:ysc_msg_all_1")
	T.eq(tip({}, 1, {}, nil, 11000), "Giver:ysc_msg_all_1")
	T.eq(tip({}, 1, {}, nil, 60000), "Giver:ysc_msg_part_1")
	T.eq(tip({}, 1, {}, nil), "Giver:ysc_msg_none_1")
	T.eq(tip({ no_money = false }, 1, {}, nil, 5000), "Giver:ysc_msg_none_1")
	T.eq(tip({ giver_message = false }, 1, {}, nil, 5000), nil)
	T.eq(tip({}, 100, {}, nil, 5000), nil)
	T.eq(tip({}, 1, {}, true, 5000), nil)
	T.eq(tip({}, 1, { dead = true }, nil, 5000), nil)
	T.eq(tip({}, 1, nil, nil, 5000), nil)
end)

T.test("a yellow stash keeps back at most 11000", function()
	local function rest(...) local _, paid = world({}, 1).quest(...) return paid end
	T.eq(rest(5000), 0)
	T.eq(rest(11000), 0)
	T.eq(rest(60000), 49000)
	T.eq(rest(8000, 8000), 5000)
end)

-- the engine reads the factor as a 32-bit float: 1.1 arrives as 1.1000000238, 0.9 as 0.8999999762
local function eco_world(factor, roll, paid)
	local w = world({}, roll)
	w.giver("dolg", 0)
	w.factor = tonumber(require("ffi").new("float[1]", factor)[0])
	w.effects = function()
		w.stubs.dialogs.relocate_money(nil, paid, "in")
		w.stubs.xr_effects.reward_stash(nil, nil, { "true" })
	end
	return w, (w.quest())
end

T.test("factor 1.1: a payment on a bound gets the higher tier", function()
	for paid, chance in pairs({ [4400] = 5, [7700] = 9, [12100] = 12 }) do
		local _, won = eco_world(1.1, chance, paid)
		T.eq(won, true)
		_, won = eco_world(1.1, chance, paid - 50)
		T.eq(won, false)
	end
	T.eq(eco_world(1.1, 100, 12100).vars.ysc_misses, 2)
end)

T.test("factor 0.9: 11000 is kept back completely", function()
	local w = eco_world(0.9, 1, 9900)
	T.eq(#w.paid, 0)
	T.eq(w.tips[1], "Giver:ysc_msg_all_1")
end)

T.test("money is paid in full without a yellow stash", function()
	local _, paid = world({}, 100).quest(60000, 500)
	T.eq(paid, 60500)
	_, paid = world({ no_money = false }, 1).quest(60000)
	T.eq(paid, 60000)
	_, paid = world({}, 1, true).quest(60000)
	T.eq(paid, 60000)
	local w = world({}, 1)
	w.no_stash = true
	_, paid = w.quest(60000)
	T.eq(paid, 60000)
end)

local function sum(list)
	local total = 0
	for _, num in ipairs(list) do total = total + num end
	return total
end

T.test("a quest that takes fetch items: lowest chance, paid in full", function()
	for _, name in ipairs({ "remove_fetch_item", "remove_artefact_item" }) do
		for _, case in ipairs({ { roll = 2, yellow = true }, { roll = 3, yellow = false } }) do
			local w = world({}, case.roll)
			local fx = w.stubs.xr_effects
			fx[name] = function() end
			w.effects = function()
				fx.reward_stash()
				w.stubs.dialogs.relocate_money(nil, 22000, "in")
				fx[name]()
			end
			local yellow, paid = w.quest()
			T.eq(yellow == true, case.yellow)
			T.eq(paid, 11000)
		end
	end
end)

T.test("a refused first pick gets a second try", function()
	local w = world({}, 1, "stale")
	local yellow, paid = w.quest(60000)
	T.eq(yellow, true)
	T.eq(paid, 49000)
end)

T.test("several stash rewards: all run, one roll", function()
	local w = world({}, 1)
	w.effects = function()
		for _ = 1, 3 do w.stubs.xr_effects.reward_stash() end
	end
	T.eq(w.quest(), true)
	T.eq(w.stashes, 3)
end)

T.test("PDA item compensation is paid and not held", function()
	local w = world({}, 1)
	local fx = w.stubs.xr_effects
	fx.pmap_compensate_item = function() w.stubs.dialogs.relocate_money(nil, 1000, "in") end
	w.effects = function()
		fx.reward_stash()
		fx.pmap_compensate_item()
		w.stubs.dialogs.relocate_money(nil, 10000, "in")
	end
	local _, paid = w.quest()
	T.eq(paid, 500)
end)

T.test("disabled: the quest runs unchanged", function()
	local w = world({ enabled = false }, 1)
	local yellow, paid = w.quest(60000)
	T.eq(yellow, false)
	T.eq(paid, 60000)
	T.eq(w.stashes, 1)
end)

T.test("a completion inside another keeps its own money", function()
	local w = world({}, 1)
	local depth = 0
	w.effects = function()
		depth = depth + 1
		if depth == 1 then
			w.stubs.task_manager.task_callback(w.task, 1)
			w.stubs.xr_effects.reward_stash()
		else
			-- no stash: its money is paid at once, not added to the outer quest
			w.stubs.dialogs.relocate_money(nil, 30000, "in")
		end
	end
	w.quest()
	T.eq(sum(w.paid), 30000)
end)

return T.run()
