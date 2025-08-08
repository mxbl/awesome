local M = {}

M.pgrep_wrap = function(cmdl)
	local cmd = cmdl
	local i = cmdl:find(" ")
	if i then
		cmd = cmdl:sub(0, i - 1)
	end
	return "pgrep -u " .. os.getenv("USER") .. " -x " .. cmd .. " > /dev/null || " .. cmdl
end

return M
