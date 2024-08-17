local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(script.Parent.Parent.lib.Attributes)
local Fusion = require(script.Parent.Parent.Packages.Fusion)
local paths = require(script.Parent.Parent.config.paths)

local New = Fusion.New
local Value = Fusion.Value
local OnEvent = Fusion.OnEvent
local Computed = Fusion.Computed
local ForValues = Fusion.ForValues
local Children = Fusion.Children
local Out = Fusion.Out

export type Value = {
	set: (self: {}, any) -> (),
	get: (self: {}) -> any,
}

local attributeLUT: { [Instance]: Value } = {}
--[[
]]

local instanceAttributeLUT: { [Instance]: { [string]: { value: Value, selected: Value } } } =
	{}
local attributeInstancesLUT: { [string]: { Instance } } = {}

--[[
	[instance] = Value{
		[attributeName]= Value(attributeValue)
	},
	
	[attributeName] = {instances}
]]

local function map<T, U>(t: { T }, mapper: (value: T) -> U): { any }
	local newTable = {}

	for key, value in t do
		newTable[key] = mapper(value)
	end

	return newTable
end

local function getKeys<K, V>(dict: { [K]: V }): { K }
	local keys = {}
	for k, _ in dict do
		table.insert(keys, k)
	end
	return keys
end

local function listenToInstance(instance: Instance)
	local attributes = instance:GetAttributes()

	if not attributeLUT[instance] then
		instance[attributes] = Value(getKeys(attributes))
	end

	if not instanceAttributeLUT[instance] then
		instanceAttributeLUT[instance] = Value(map(attributes, function(value)
			return Value(value)
		end))
	end

	for k, v in attributes do
		local f = attributeInstancesLUT[k]
		if not f then
			attributeInstancesLUT[k] = { instance }
		else
			table.insert(attributes[k], instance)
		end
	end

	instance.AttributeChanged:Connect(function(name)
		attributes = instance:GetAttributes()
		local attributeKeys = getKeys(instance:GetAttributes())

		if not instance:GetAttribute(name) then
			-- remove from attributeLUT
			attributeLUT[attributes]:set(attributeKeys)

			-- remove from attributeInstancesLUT
			local nameMap = attributeInstancesLUT[name]
			if nameMap then
				local f = table.find(nameMap:get(), name)
				if f then
					table.remove(nameMap:get(), f)
					nameMap:set(nameMap:get())
				end
			end

			-- remove from instanceAttributeLUT
			local vals = instanceAttributeLUT[instance]
			if vals then vals[name] = nil end

			return
		end

		-- update attribute value instanceAttributeLUT
		local vals = instanceAttributeLUT[instance]
		if not vals then
			vals = Value(map(attributes, function(value)
				return Value(value)
			end))
			instanceAttributeLUT[instance] = vals
		end

		local val = vals[name]
		if not val then
			val = Value(instance:GetAttribute(name))
			vals[name] = val
		end
		val:set(instance:GetAttribute(name))

		-- make sure this attribute is in attributeLUT
		local attributesCache = attributeLUT[instance]
		if not attributesCache then
			attributesCache = Value(attributeKeys)
			attributeLUT[instance] = attributesCache
		end

		attributesCache:set(attributeKeys)

		-- make sure the instance is in attributeInstancesLUT
		local f = attributeInstancesLUT[name]
		if not f then
			attributeInstancesLUT[name] = { instance }
		else
			local inst = table.find(f, instance)
			if not inst then table.insert(f, instance) end
		end
	end)

	instance.AncestryChanged:Connect(function(_, parent)
		if parent then return end

		-- instance[attributes[]]
	end)
end

-- local function listenToInstanceRemoving(instance, parent)
-- 	if parent then return end

-- 	for name, _ in instance:GetAttributes() do
-- 		if not attributeInstancesLUT[name] then continue end

-- 		local attributes = attributeInstancesLUT[name]:get()
-- 		table.remove(attributeInstancesLUT[name]:get(), table.find())
-- 		attributeInstancesLUT[name]:set(attributeInstancesLUT[name]:get())
-- 	end
-- end

for _, path in paths do
	listenToInstance(path:GetDescendants())
	path.DescendantAdded:Connect(listenToInstance)
end

-- value that search bar updated on enter.
local searchQuery = Value("")

-- value that will populate the list
local searchResult = Computed(function()
	local searchedAttributes: { Instance } = attributeLUT[searchQuery:get()]

	local foundAttribute: any = attributeInstancesLUT[searchQuery:get()]
	if not foundAttribute then return {} end

	return foundAttribute:get()
end)

local function SearchBar()
	local searchText = Value()

	return New("Frame") {
		Name = "Searchbar",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, 0, 0, 5),
		Size = UDim2.new(1, -5, 0, 50),
		LayoutOrder = 1,

		[Children] = {
			New("TextBox") {
				Name = "Input",
				ClearTextOnFocus = false,
				FontFace = Font.new("rbxassetid://16658221428"),
				PlaceholderColor3 = Color3.fromRGB(65, 65, 65),
				PlaceholderText = "Enter Attribute",
				Text = "",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Color3.fromRGB(36, 36, 36),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(0.892, 1),
				ZIndex = 2,

				[OnEvent("FocusLost")] = function(enterPressed)
					if enterPressed then searchQuery:set(searchText:get()) end
				end,

				[Out("Text")] = searchText,

				[Children] = {
					New("UIPadding") {
						Name = "UIPadding",
						PaddingLeft = UDim.new(0, 15),
						PaddingRight = UDim.new(0, 15),
					},

					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 17,
					},
				},
			},

			New("UIStroke") {
				Name = "UIStroke",
				Color = Color3.fromRGB(85, 85, 85),
				Thickness = 0.75,
			},

			New("UICorner") {
				Name = "UICorner",
				CornerRadius = UDim.new(0.1, 0),
			},
		},
	}
end

local function Results()
	return New("Frame") {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -5, 1, 0),
		LayoutOrder = 2,

		[Children] = {
			New("UIStroke") {
				Name = "UIStroke",
				Color = Color3.fromRGB(85, 85, 85),
				Thickness = 0.75,
			},

			New("UICorner") {
				Name = "UICorner",
				CornerRadius = UDim.new(0.02, 0),
			},

			New("ScrollingFrame") {
				Name = "List",
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarImageColor3 = Color3.fromRGB(88, 88, 88),
				ScrollBarImageTransparency = 0.6,
				ScrollBarThickness = 2,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(33, 33, 33),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Selectable = false,
				Size = UDim2.fromScale(0.95, 0.9),

				[Children] = {
					New("UIListLayout") {
						Name = "UIListLayout",
						Padding = UDim.new(0.05, 0),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					},

					ForValues(),
				},
			},
		},
	}
end

local function Buttons()
	return New("Frame") {
		Name = "Container",
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, -5, 0, 120),
		LayoutOrder = 3,

		[Children] = {
			New("UIListLayout") {
				Padding = UDim.new(0, 5),
				VerticalFlex = Enum.UIFlexAlignment.Fill,
			},
			New("TextButton") {
				Name = "ClearAll",
				FontFace = Font.new(
					"rbxassetid://16658246179",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "Remove All Attributes",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				Active = false,
				BackgroundColor3 = Color3.fromRGB(11, 90, 175),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Selectable = false,
				Size = UDim2.fromScale(1, 0.5),

				[Children] = {
					New("UICorner") {
						Name = "UICorner",
						CornerRadius = UDim.new(0.1, 0),
					},

					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 15,
					},
				},
			},

			New("TextButton") {
				Name = "SelectAll",
				FontFace = Font.new(
					"rbxassetid://16658246179",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "Select All",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true,
				Active = false,
				BackgroundColor3 = Color3.fromRGB(11, 90, 175),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Selectable = false,
				Size = UDim2.fromScale(1, 0.5),

				[Children] = {
					New("UICorner") {
						Name = "UICorner",
						CornerRadius = UDim.new(0.1, 0),
					},

					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 15,
					},
				},
			},
		},
	}
end

return function()
	return New("Frame") {
		Name = "Search",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(46, 46, 46),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 1, -10),

		[Children] = {
			-- New("UICorner") {
			-- 	Name = "UICorner",
			-- 	CornerRadius = UDim.new(0.02, 0),
			-- },
			New("UIListLayout") {
				VerticalFlex = Enum.UIFlexAlignment.Fill,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			},

			SearchBar(),
			Results(),
			Buttons(),
		},
	}
end
