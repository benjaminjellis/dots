-- Run separately from Hyprland so selection and recording never block its event loop.
local function quote(value)
	return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function command(args)
	local quoted = {}
	for i, value in ipairs(args) do
		quoted[i] = quote(value)
	end
	return table.concat(quoted, " ")
end

local function run(args)
	return os.execute(command(args)) == true
end

local function capture(args)
	local pipe = io.popen(command(args), "r")
	if not pipe then return nil end
	local output = pipe:read("*a")
	local ok = pipe:close()
	if not ok then return nil end
	return output:gsub("%s+$", "")
end

local function notify(title, message)
	run({ "notify-send", title, message })
end

if arg[1] ~= "--record" then
	local uid = assert(capture({ "id", "-u" }))
	local running = capture({ "pgrep", "-u", uid, "-x", "wf-recorder" })
	if running and running ~= "" then
		run({ "pkill", "-INT", "-u", uid, "-x", "wf-recorder" })
	else
		-- Keep the lock through selection and recording; repeated presses can still stop above.
		local runtime = assert(os.getenv("XDG_RUNTIME_DIR"))
		run({ "flock", "-n", runtime .. "/dots-screen-record.lock", "lua", arg[0], "--record" })
	end
	return
end

if not run({ "wf-recorder", "--version" }) then
	notify("Screen recording", "Install wf-recorder first")
	return
end

local geometry = capture({ "slurp" })
if not geometry or geometry == "" then return end
local sink = capture({ "pactl", "get-default-sink" })
if not sink or sink == "" then
	notify("Recording failed", "Could not find the desktop audio output")
	return
end

local directory = assert(os.getenv("HOME")) .. "/Videos"
if not run({ "mkdir", "-p", directory }) then return end
local random = assert(io.open("/proc/sys/kernel/random/uuid", "r"))
local recording_id = random:read("*l")
random:close()
local output = directory .. "/recording-" .. recording_id .. ".mp4"

notify("Recording started", "Super+Shift+R to stop")
if run({ "wf-recorder", "--geometry", geometry, "--audio=" .. sink .. ".monitor", "--file", output }) then
	notify("Recording saved", output)
else
	notify("Recording failed", "Check " .. output)
end
