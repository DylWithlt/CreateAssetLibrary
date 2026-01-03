local function formatNumber(n: number): string
	local s: string = tostring(n)
	return s:reverse():gsub("...", "%0,", math.floor((#s - 1) / 3)):reverse()
end

return formatNumber
