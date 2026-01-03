local RNG = Random.new()

return function<T>(tbl: { T }, except: T | nil)
	if #tbl <= 0 then return nil end
	if #tbl <= 1 then return tbl[1] end

	tbl = table.clone(tbl)

	if except then
		repeat
			local found = table.find(tbl, except)
			if found then table.remove(tbl, found) end
		until not found
	end
	if #tbl <= 0 then return nil end

	return tbl[RNG:NextInteger(1, #tbl)]
end
