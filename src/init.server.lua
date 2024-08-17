--!strict
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local CoreGui = game:GetService("CoreGui")
local Selection = game:GetService("Selection")
-- Plugin
-- local Attributes = require(script.lib.Attributes)
-- local Category = require(script.components.Category)
local Fusion = require(script.Packages.Fusion)
-- local Notify = require(script.components.Notification)
local Search = require(script.ui.Search)
-- local Widget = require(script.ui.Widget)
-- local Search = require(script.components.Search)
-- local Visualizer = require(script.components.Visualizer)

local PluginToolbar = plugin:CreateToolbar("PropHunt Dev")

local New = Fusion.New
local Value = Fusion.Value
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children

-- Plugin buttons:
local ActivateButton: PluginToolbarButton =
	PluginToolbar:CreateButton("Activate", "", "rbxassetid://18961118626")

-- Plugin widgets:
local AttributeWidget = plugin:CreateDockWidgetPluginGui(
	"AttributeWidget",
	require(script.widgets.attributeInfo)
)

local isActive = Value(false)

Hydrate(ActivateButton) {
	[OnEvent("Click")] = function()
		isActive:set(not isActive:get())
	end,
}

Hydrate(AttributeWidget) {
	Enabled = isActive,
	[Children] = {
		Search(),
	},
}
-- AttributeWidget.Parent = CoreGui

-- local SearchFrame = script.ui:FindFirstChild("Search")
-- local SearchInput: TextBox = SearchFrame.Searchbar.Input
-- local SearchList = SearchFrame.Container.List

-- local SelectAll = SearchFrame.SelectAll
-- local ClearAll = SearchFrame.ClearAll

-- local notifyGUI = script.ui:FindFirstChild("NotificationGui")
-- notifyGUI.Parent = CoreGui

-- local VisualActive = true

-- local Notification = Notify.new(notifyGUI)
-- SearchFrame.Parent = AttributeWidget -- Set search frame to the widget

-- -- Initialize
-- for name, instances in Attributes.getAllAttributes() do
-- 	-- Visualizer:createVisual(instances, { name }, visualizerGui) -- Visuals
-- 	Category:newCategory(name, instances, SearchList)
-- end

-- -- Now add functionality here
-- SearchInput.FocusLost:Connect(function(entered)
-- 	if not entered then return end

-- 	Search.janitor:Cleanup()
-- 	Category.janitor:Cleanup()
-- 	Visualizer.janitor:Cleanup()

-- 	if #Attributes.searchByName(SearchInput.Text) <= 0 then
-- 		Visualizer.locked = false

-- 		for name, instances in Attributes.getAllAttributes() do
-- 			if VisualActive then
-- 				Visualizer:createVisual(instances, { name }, visualizerGui)
-- 			end

-- 			Category:newCategory(name, instances, SearchList)
-- 		end

-- 		return
-- 	end

-- 	Visualizer.locked = true

-- 	if VisualActive then
-- 		Visualizer:createVisual(
-- 			Attributes.searchByName(SearchInput.Text),
-- 			{ SearchInput.Text },
-- 			visualizerGui
-- 		)
-- 	end

-- 	Search:entered(SearchInput.Text, SearchList, visualizerGui)
-- end)

-- -- Add buttons:

-- SelectAll.MouseButton1Click:Connect(function()
-- 	local toSelect = Attributes.searchByName(SearchInput.Text)
-- 	if #toSelect <= 0 then return end

-- 	Selection:Set(toSelect)
-- 	Notify.addNotification(Notification, `Selected {#toSelect} Objects!`)
-- end)

-- ClearAll.MouseButton1Click:Connect(function()
-- 	local toRemoveAttribute = Attributes.searchByName(SearchInput.Text)
-- 	if #toRemoveAttribute <= 0 then return end

-- 	ChangeHistoryService:SetWaypoint("revertChanges")

-- 	for _, object in toRemoveAttribute do
-- 		object:SetAttribute(SearchInput.Text, nil)
-- 	end

-- 	Notify.addNotification(
-- 		Notification,
-- 		`Removed Attributes from {#toRemoveAttribute} Objects!`
-- 	)
-- end)

-- AttributeSearch.Click:Connect(function()
-- 	AttributeWidget.Enabled = not AttributeWidget.Enabled
-- end)

-- ToggleVisual.Click:Connect(function()
-- 	VisualActive = not VisualActive

-- 	if not VisualActive then
-- 		Visualizer.janitor:Cleanup()
-- 	else
-- 		if #Attributes.searchByName(SearchInput.Text) <= 0 then
-- 			for name, instances in Attributes.getAllAttributes() do
-- 				if VisualActive then
-- 					Visualizer:createVisual(instances, { name }, visualizerGui)
-- 				end

-- 				Category:newCategory(name, instances, SearchList)
-- 			end
-- 		else
-- 			Visualizer:createVisual(
-- 				Attributes.searchByName(SearchInput.Text),
-- 				{ SearchInput.Text },
-- 				visualizerGui
-- 			)
-- 		end
-- 	end

-- 	Notify.addNotification(
-- 		Notification,
-- 		`Visuals are {if not VisualActive then "Disabled" else "Enabled"}`
-- 	)
-- end)

-- plugin.Unloading:Connect(function()
-- 	-- On plugin unloaded
-- 	Search.janitor:Cleanup()
-- 	Category.janitor:Cleanup()
-- 	Visualizer.janitor:Destroy()
-- 	Notify.janitor:Destroy()

-- 	visualizerGui:Destroy()
-- 	notifyGUI:Destroy()
-- end)
