-- display_reload: reload the whole bar after the set of displays changes.
--
-- After external displays sleep/reconnect, SketchyBar can leave them with no bar
-- at all, for hours, until a manual `sketchybar --reload` (upstream #430/#497/#675).
-- The earlier wake_refresh toggled bar properties from inside this event loop,
-- which is exactly what is wedged after wake (see 9baecd1). Here the handler only
-- spawns a detached shell that sleeps and then sends one external reload; the
-- daemon processes it whenever it is responsive again.
--
-- SketchyBar's `display_change` fires when the *active* display changes (focus
-- moving between monitors), and it has no connect/disconnect event. So compare the
-- displays themselves (id + frame) against the last ones seen, on that event, on
-- wake, and on a 5s routine poll, and reload only when they differ.
--
-- ponytail: one reload per change (the pending flag lives in this Lua state, which
-- the reload replaces, and a fresh load only records a baseline, so it can't loop).
-- Raise DELAY if displays take longer to settle.

local DELAY = 5 -- seconds to let a burst of display changes settle
local SKETCHYBAR = "/opt/homebrew/bin/sketchybar"

local last_signature = nil
local pending = false

local function signature(displays)
	if type(displays) ~= "table" then return tostring(displays) end
	local parts = {}
	for _, d in ipairs(displays) do
		local f = d.frame or {}
		table.insert(parts, string.format("%s@%s,%s,%sx%s",
			tostring(d.UUID or d.DirectDisplayID), tostring(f.x), tostring(f.y), tostring(f.w), tostring(f.h)))
	end
	table.sort(parts)
	return table.concat(parts, ";")
end

local function check()
	sbar.exec(SKETCHYBAR .. " --query displays", function(displays)
		local sig = signature(displays)
		if sig == "" or sig == "nil" then return end -- query failed or daemon busy: try next time
		if last_signature ~= nil and sig ~= last_signature and not pending then
			pending = true
			sbar.exec("(sleep " .. DELAY .. "; " .. SKETCHYBAR .. " --reload) >/dev/null 2>&1 &")
		end
		last_signature = sig
	end)
end

local watcher = sbar.add("item", "display_reload", { drawing = false, updates = true, update_freq = 5 })
watcher:subscribe({ "routine", "display_change", "system_woke", "forced" }, check)
check()
