local Selection = game:GetService("Selection")

local Fusion = require(script.Parent.Parent.Packages.Fusion)
local icons = require(script.Parent.Parent.icons)

local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local Value = Fusion.Value

local ui = script.Parent.Parent.ui

local buttons = {}
buttons.acitveButtons = {}

function buttons.new(object: Instance, value, buttonJanitor)
	local button = ui:FindFirstChild("Button"):Clone()
	button.ObjectName.Text = object.Name
	button.Icon.Image =
		`rbxassetid://{icons[object.ClassName] or icons.Unknown}`
	button.Value.Text = tostring(object:GetAttribute(value))

	buttons.active(button.Select, object) -- Connect the onhover to buttons
	buttons.acitveButtons[object] = true

	buttonJanitor:Add(function()
		buttons.acitveButtons[object] = nil
	end)

	buttonJanitor:Add(object:GetAttributeChangedSignal(value):Connect(function()
		if object:GetAttribute(value) ~= nil then
			button.Value.Text = tostring(object:GetAttribute(value))
			return
		end

		buttonJanitor:Destroy()
	end))

	buttonJanitor:Add(object.AncestryChanged:Connect(function(_, parent)
		if parent then return end
		buttonJanitor:Destroy()
	end))

	return button
end

function buttons.active(Button, Object: Instance)
	local initalState = Value(false)

	Hydrate(Button.Parent) {
		BackgroundTransparency = Computed(function()
			return initalState:get() and 0 or 1
		end),
	}

	Button.MouseEnter:Connect(function()
		initalState:set(true)
	end)

	Button.MouseLeave:Connect(function()
		initalState:set(false)
	end)

	Button.MouseButton1Click:Connect(function()
		Selection:Set { Object }
	end)
end

-- function buttons.bubbleEffect(button: TextButton | ImageButton)
-- 	return New("Frame") {
-- 		Size = Spring(UDim2.fromScale(1, 1), 15, 0.5),

-- 		Parent = button,

-- 		[Children] = {
-- 			New("UICorner") {
-- 				CornerRadius = UDim.new(1, 0),
-- 			},
-- 		},
-- 	}
-- end

return buttons
