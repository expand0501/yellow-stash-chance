-- ysc_yellow_stash with the real ysc_mcm: presets, chance tiers, pity and the money kept back.
local T = require("harness")

-- opts: saved MCM values; roll: result of math.random; full: no free stash box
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
			if not full and (w.vars.toolkit_reward_count or 0) >= 1000 then
				w.vars.toolkit_reward_count = 0
				w.yellow = true
			end
		end },
	}
	w.stubs.task_manager = { task_callback = function()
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

return T.run()
