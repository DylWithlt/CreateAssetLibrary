--!strict
local RunService = game:GetService("RunService")

local AssetExplorer = require(script.Components.AssetExplorer)
local Fusion = require(script.Packages.Fusion)

local PluginToolbar = plugin:CreateToolbar("CreateAssetLibrary")

-- Plugin buttons:
local ActivateButton: PluginToolbarButton = PluginToolbar:CreateButton(
	"ActivateAssetLib",
	"",
	"rbxassetid://18961118626"
)

local scope = Fusion.scoped(Fusion)
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children
local peek = Fusion.peek

-- Plugin widgets:
local AttributeWidget = plugin:CreateDockWidgetPluginGui(
	"AttributeWidget",
	DockWidgetPluginGuiInfo.new(
		Enum.InitialDockState.Bottom,
		true,
		false,
		300,
		300,
		100,
		100
	)
)

local isActive = scope:Value(false)
local isRunning = scope:Value(false)

local ShouldShow = scope:Computed(function(use)
	return use(isActive) and not use(isRunning)
end)

scope:Hydrate(ActivateButton) {
	[OnEvent("Click")] = function()
		isActive:set(not peek(isActive))
	end,
}

scope:Hydrate(AttributeWidget) {
	Name = "CreateAssetLibrary",
	Title = "Create Asset Library",
	Enabled = ShouldShow,
	[Children] = {
		scope:Computed(function(use, scope)
			if not use(ShouldShow) then return nil end
			return AssetExplorer { scope = scope, plugin = plugin }
		end),
	},
}

RunService.Changed:Connect(function(property)
	if property == "RunMode" then
		if RunService:IsRunning() then
			isRunning:set(true)
		else
			isRunning:set(false)
		end
	end
end)
