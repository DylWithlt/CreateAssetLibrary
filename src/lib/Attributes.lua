-- local Selection = game:GetService("Selection")
local attributeLibrary = {}
-- local copiedAttribute = {}

function attributeLibrary.searchByName(Name: string)
	local t = {}

	for _, instance in game:GetDescendants() do
		if instance:GetAttribute(Name) == nil then continue end
		table.insert(t, instance)
	end

	return t
end

-- function attributeLibrary.copy(object, attribute)
-- 	-- if copiedAttribute == object:GetAttribute(attribute) then return end
-- 	local selectedObjects = Selection:Get()
-- 	if #selectedObjects <= 0 then return end

-- end

function attributeLibrary.countAllAttributes(Attributes: { [string]: any })
	local finalCount = 0

	for _, _ in Attributes do
		finalCount += 1
	end

	return finalCount
end

function attributeLibrary.getAllAttributes()
	local att = {}

	for _, instance in game:GetDescendants() do
		local attributes = instance:GetAttributes()

		if attributeLibrary.countAllAttributes(attributes) <= 0 then
			continue
		end

		for name, _ in attributes do
			if att[name] then
				table.insert(att[name], instance)
				continue
			end

			att[name] = {}
			-- print(instance.Name)
			table.insert(att[name], instance)
		end
	end

	return att
end

function attributeLibrary.searchByValue(Value: string)
	local t = {}

	for _, instance in game:GetDescendants() do
		if #instance:GetAttributes() <= 0 then continue end

		for _, value in instance:GetAttributes() do
			if value ~= Value then continue end

			table.insert(t, instance)
			break -- breaks the loop after finding the value %
		end
	end

	return t
end

return attributeLibrary
