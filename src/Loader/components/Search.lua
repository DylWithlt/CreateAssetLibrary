local AttributeSearch = require(script.Parent.Parent.lib.Attributes)

local Buttons = require(script.Parent.Buttons)
local Janitor = require(script.Parent.Parent.packages.Janitor)
local Visualizer = require(script.Parent.Visualizer)
local paths = require(script.Parent.Parent.config.paths)

local Search = {}
Search.janitor = Janitor.new()

function Search:entered(text: string, parent, coreVisual: ScreenGui)
	-- TODO: Cleanup the previous stuff
	self.janitor:Cleanup()

	-- Now add the frames:
	local Objects = AttributeSearch.searchByName(text)

	for _, object in Objects do
		local buttonjanitor = self.janitor:Add(Janitor.new(), "Destroy")
		local button =
			buttonjanitor:Add(Buttons.new(object, text, buttonjanitor))
		button.Parent = parent
	end

	for _, path in paths do
		self.janitor:Add(path.DescendantAdded:Connect(function(object)
			if not object:GetAttribute(text) then
				self.janitor:Add(object.AttributeChanged:Connect(function(name)
					if Buttons.acitveButtons[object] then return end
					if name ~= text then return end

					local buttonjanitor =
						self.janitor:Add(Janitor.new(), "Destroy")
					local button = buttonjanitor:Add(
						Buttons.new(object, text, buttonjanitor)
					)
					button.Parent = parent
					Visualizer:createVisual({ object }, { name }, coreVisual)
				end))

				return
			end

			local buttonjanitor = self.janitor:Add(Janitor.new(), "Destroy")
			local button =
				buttonjanitor:Add(Buttons.new(object, text, buttonjanitor))
			button.Parent = parent
		end))

		self.janitor:Add(task.spawn(function()
			for _, object in path:GetDescendants() do
				self.janitor:Add(object.AttributeChanged:Connect(function(name)
					if Buttons.acitveButtons[object] then return end
					if name ~= text then return end

					local buttonjanitor =
						self.janitor:Add(Janitor.new(), "Destroy")
					local button = buttonjanitor:Add(
						Buttons.new(object, text, buttonjanitor)
					)
					button.Parent = parent
					Visualizer:createVisual({ object }, { name }, coreVisual)
				end))
			end
		end))
	end
end

return Search
