local Janitor = require(script.Parent.Parent.Packages.Janitor)
local buttons = require(script.Parent.Buttons)
local paths = require(script.Parent.Parent.config.paths)

local category = {}
category.janitor = Janitor.new()

function category:newCategory(name: string, instances: { Instance }, parent)
	local categoryUI = self.janitor:Add(
		script.parent.parent.ui:FindFirstChild("Category"):Clone()
	)

	categoryUI.Top.AttributeName.Text = name
	categoryUI.Top.Count.Text = `{#instances} Instances`
	categoryUI.Parent = parent

	for _, instance in instances do
		local buttonjanitor = self.janitor:Add(Janitor.new(), "Destroy")
		local button =
			buttonjanitor:Add(buttons.new(instance, name, buttonjanitor))

		button.Parent = categoryUI.Instances
	end

	-- Uh, add more stuff?
	for _, path in paths do
		self.janitor:Add(path.DescendantAdded:Connect(function(object)
			if not object:GetAttribute(name) then return end

			local buttonjanitor = self.janitor:Add(Janitor.new(), "Destroy")
			local button =
				buttonjanitor:Add(buttons.new(object, name, buttonjanitor))

			button.Parent = categoryUI.Instances
		end))
	end
end

return category
