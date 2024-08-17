local Janitor = require(script.Parent.Parent.Packages.Janitor)

local visualizer = {}
visualizer.janitor = Janitor.new()
visualizer.locked = false

local ui = script.Parent.Parent.ui:FindFirstChild("Visualizer")
local visuals_att = {}

function visualizer:add(instance, gui)
	local visual = ui:Clone()
	visual.Adornee = instance
	visual.Parent = gui

	visuals_att[instance] = visual
	return visual
end

local function countFrames(Instances: { Instance }): number
	local count = 0

	for _, instance in Instances do
		if not instance:IsA("ImageLabel") and not instance:IsA("Frame") then
			continue
		end

		count += 1
	end

	return count
end

function visualizer:createVisual(
	Instances: { Instance },
	Attribute: { string },
	Gui
)
	-- Cleanup janitor before hand:
	for _, instance in Instances do
		if not instance:IsA("Model") and not instance:IsA("BasePart") then
			continue
		end

		local visual = visuals_att[instance] or visualizer:add(instance, Gui)

		visual.Adornee = instance
		visual.Parent = Gui

		for _, attributes in Attribute do
			-- Add connection
			local jan = self.janitor:Add(Janitor.new())

			local visualFrame = jan:Add(
				script.Parent.Parent.ui
					:FindFirstChild("VisualAttribute")
					:Clone()
			)

			visualFrame.Name = attributes
			visualFrame.AttributeName.Text = attributes
			visualFrame.AttributeValue.Text =
				tostring(instance:GetAttribute(attributes))
			visualFrame.Parent = visual.ListContainer

			jan:Add(
				instance
					:GetAttributeChangedSignal(attributes)
					:Connect(function()
						if instance:GetAttribute(attributes) ~= nil then
							visualFrame.AttributeValue.Text =
								tostring(instance:GetAttribute(attributes))
							return
						end

						jan:Destroy()

						local instances =
							visuals_att[instance].ListContainer:GetChildren()
						if countFrames(instances) >= 1 then return end

						visual:Destroy()
						visuals_att[instance] = nil
					end)
			)

			jan:Add(instance.AncestryChanged:Connect(function(_, parent)
				if parent then return end
				jan:Destroy()

				local instances =
					visuals_att[instance].ListContainer:GetChildren()
				if countFrames(instances) >= 1 then return end

				visual:Destroy()
				visuals_att[instance] = nil
			end))
		end

		if self.locked then continue end

		self.janitor:Add(instance.AttributeChanged:Connect(function(name)
			if visual.ListContainer:FindFirstChild(name) then return end

			-- Visuals:
			local jan = self.janitor:Add(Janitor.new())

			local visualFrame = jan:Add(
				script.Parent.Parent.ui
					:FindFirstChild("VisualAttribute")
					:Clone()
			)

			visualFrame.Name = name
			visualFrame.AttributeName.Text = name
			visualFrame.AttributeValue.Text =
				tostring(instance:GetAttribute(name))
			visualFrame.Parent = visual.ListContainer

			jan:Add(instance:GetAttributeChangedSignal(name):Connect(function()
				if instance:GetAttribute(name) ~= nil then
					visualFrame.AttributeValue.Text =
						tostring(instance:GetAttribute(name))
					return
				end

				jan:Destroy()

				local instances =
					visuals_att[instance].ListContainer:GetChildren()
				if countFrames(instances) >= 1 then return end

				visual:Destroy()
				visuals_att[instance] = nil
			end))

			jan:Add(instance.AncestryChanged:Connect(function(_, parent)
				if parent then return end

				jan:Destroy()

				local instances =
					visuals_att[instance].ListContainer:GetChildren()
				if countFrames(instances) >= 1 then return end

				visual:Destroy()
				visuals_att[instance] = nil
			end))
		end))
	end
end

return visualizer
