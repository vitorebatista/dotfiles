-- narrow_displays: drop the least important items from displays too narrow for the
-- whole bar (a portrait 1080pt monitor: the app name ran into the CPU widgets).
--
-- Items show on every display by default. For each item below, `display` is set to
-- the list of wide displays, so it disappears only from the narrow ones. Runs once
-- per load; display_reload.lua reloads the bar when the displays change, which
-- re-runs this with the new arrangement.
--
-- ponytail: a fixed width threshold and a fixed list. Tune MIN_WIDTH or the list
-- if another monitor crowds.

local MIN_WIDTH = 1300 -- points; the portrait DELL is 1080, the others are 1512+

local HIDE_ON_NARROW = {
	"front_app",
	"widgets.cpu", "widgets.memory", "widgets.disk", "widgets.cpu.bracket", "widgets.cpu.padding",
	"widgets.wifi.up", "widgets.wifi.down", "widgets.wifi.bracket", "widgets.wifi_padding", "widgets.wifi.padding",
}

local json = require("dkjson")

-- The query comes back empty while SketchyBar is still loading this config, so ask a
-- couple of seconds later and retry a few times.
local function apply(attempts_left)
	sbar.exec("sleep 2; /opt/homebrew/bin/sketchybar --query displays", function(displays)
		if type(displays) == "string" and displays ~= "" then displays = json.decode(displays) end
		if type(displays) ~= "table" or #displays == 0 then
			if attempts_left > 0 then apply(attempts_left - 1) end
			return
		end
		local wide, has_narrow = {}, false
		for _, d in ipairs(displays) do
			if (d.frame and d.frame.w or 0) < MIN_WIDTH then
				has_narrow = true
			else
				table.insert(wide, tostring(d["arrangement-id"]))
			end
		end
		if not has_narrow or #wide == 0 then return end -- nothing to drop, or nowhere left to show them
		local display = table.concat(wide, ",")
		for _, name in ipairs(HIDE_ON_NARROW) do
			sbar.set(name, { display = display })
		end
	end)
end

apply(5)
