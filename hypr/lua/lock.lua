local host = require("lua.utils")

return function()
	local running = os.execute("pidof -q swaylock")
	if running == true or running == 0 then
		return
	end

	local command = "swaylock -f"
	-- Empty Enter starts fingerprint authentication on thopter.
	if not host.is_thopter() then
		command = command .. " --ignore-empty-password"
	end

	hl.exec_cmd(command)
end
