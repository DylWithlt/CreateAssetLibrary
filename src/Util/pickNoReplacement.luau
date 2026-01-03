local pickRandom = require(script.Parent.pickRandom)
local pickRandomIgnore = require(script.Parent.pickRandomIgnore)
return function(options: { any }, n: number): { any }
	local ret = {}

	for i = 1, n do
		local newPick = pickRandomIgnore(options, ret) or pickRandom(ret)
		table.insert(ret, newPick)
	end

	return ret
end
