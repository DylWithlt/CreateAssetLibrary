local Fusion = require(script.Parent.Parent.packages.Fusion)
local Janitor = require(script.Parent.Parent.packages.Janitor)

local Hydrate = Fusion.Hydrate
local Value = Fusion.Value
local Spring = Fusion.Spring
local Computed = Fusion.Computed

type self = {
	gui: ScreenGui,
	damping: number,
	speed: number,
	removeDelay: number,
}

local notification = {}
notification.janitor = Janitor.new()

function notification.new(gui: ScreenGui)
	local self: self = {} :: self

	self.gui = gui
	self.damping = 0.85
	self.speed = 15
	self.removeDelay = 4

	return self
end

function notification.addNotification(self: self, message: string)
	local initialState = Value(false)

	local ui = notification.janitor:Add(
		script.Parent.Parent.ui:FindFirstChild("Notification"):Clone()
	)

	ui.main.Text.Text = message
	ui.Parent = self.gui:FindFirstChild("Container")

	Hydrate(ui.main) {
		Position = Spring(
			Computed(function()
				return initialState:get() and UDim2.fromScale(0, 0)
					or UDim2.fromScale(-2, 0)
			end),

			self.speed,
			self.damping
		),
	}

	task.delay(0.25, function()
		initialState:set(true)
	end)

	task.delay(self.removeDelay, function()
		ui:Destroy() -- Destroy the ui after 1.75s
	end)
end

return notification
