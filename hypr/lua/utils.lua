local M = {}

local cache = {}

local function read_first_line(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local line = f:read("*l")
	f:close()
	if line then
		line = line:gsub("%s+$", "")
	end
	return line
end

-- Compute a value once, then keep returning it (works for false too)
local function cached(key, fn)
	if cache[key] == nil then
		cache[key] = fn()
	end
	return cache[key]
end

function M.hostname()
	return cached("hostname", function()
		local name = read_first_line("/etc/hostname")
		if not name or name == "" then
			name = read_first_line("/proc/sys/kernel/hostname")
		end
		return name or os.getenv("HOSTNAME") or ""
	end)
end

function M.is_host(name)
	return M.hostname() == name
end

function M.is_arm64()
	return cached("is_arm64", function()
		local pipe = io.popen("uname -m")
		if not pipe then
			return false
		end

		local arch = pipe:read("*l")
		pipe:close()
		return arch == "aarch64" or arch == "arm64"
	end)
end

-- thopter is an arm64 MacBook Neo
function M.is_thopter()
	return M.is_host("thopter")
end

return M
