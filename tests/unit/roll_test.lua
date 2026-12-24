-- ysc_yellow_stash with the real ysc_mcm: presets, chance tiers, pity and the money kept back.
local T = require("harness")

-- opts: saved MCM values; roll: result of math.random; full: true = no free stash box, "stale" = the first pick is refused
local function world(opts, roll, full)
	local w = { vars = {}, paid = {}, stashes = 0 }
	local mcm = T.load_script("ysc_mcm", { ui_mcm = { get = function(path) return opts[path:match("([%w_]+)$")] end } })
	w.stubs = {
		printf = function() end, ysc_mcm = mcm, db = { actor = {} }, task = { completed = 1 },
		math = setmetatable({ random = function() return roll end }, { __index = math }),
		load_var = function(_, k) return w.vars[k] end, save_var = function(_, k, v) w.vars[k] = v end,
		game_difficulties = { get_eco_factor = function() return 2 end },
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
	w.stubs.task_manager = { task_callback = function()
		if w.effects then return w.effects() end
		for _, num in ipairs(w.money) do w.stubs.dialogs.relocate_money(nil, num, "in") end
		if not w.no_stash then w.stubs.xr_effects.reward_stash(nil, nil, { "true" }) end
	end }
	w.stubs.RegisterScriptCallback = function() end
	T.load_script("ysc_yellow_stash", w.stubs).on_game_start()
	-- money is without the economy factor (2)
	function w.quest(...)
		w.money, w.paid, w.yellow = {}, {}, false
		for _, num in ipairs({ ... }) do w.money[#w.money + 1] = num * 2 end
		w.stubs.task_manager.task_callback({}, 1)
		local sum = 0
		for _, num in ipairs(w.paid) do sum = sum + num end
		return w.yellow, sum / 2
	end
	return w
end

T.test("each preset uses its own chance in every tier", function()
	local want = { easy = { 5, 10, 18, 25 }, normal = { 3, 7, 12, 15 }, hard = { 2, 4, 7, 9 } }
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
	T.eq(world({ balance = "unknown" }, 3).quest(0), true)
end)

T.test("hard: two misses add one percent", function()
	local w = world({ balance = "hard" }, 3)
	T.eq(w.quest(0), false)
	T.eq(w.quest(0), false)
	T.eq(w.quest(0), true)
	T.eq(w.vars.ysc_misses, 0)
end)

T.test("a yellow stash keeps back at most 11000", function()
	local function rest(...) local _, paid = world({}, 1).quest(...) return paid end
	T.eq(rest(5000), 0)
	T.eq(rest(11000), 0)
	T.eq(rest(60000), 49000)
	T.eq(rest(8000, 8000), 5000)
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
		for _, case in ipairs({ { roll = 3, yellow = true }, { roll = 4, yellow = false } }) do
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
			w.stubs.task_manager.task_callback({}, 1)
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
