local function deepClone(t)
	local clone = {}
	for k, v in pairs(t) do
		clone[k] = type(v) == "table" and deepClone(v) or v
	end
	return clone
end

return deepClone
