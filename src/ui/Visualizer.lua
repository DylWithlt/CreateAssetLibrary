local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(script.Parent.Parent.Packages.Fusion)

local New = Fusion.New
local Children = Fusion.Children

return function()
	return New("BillboardGui") {
		Name = "Visualizer",
		Active = true,
		AlwaysOnTop = true,
		ClipsDescendants = true,
		LightInfluence = 1,
		Size = UDim2.fromScale(10, 100),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,

		[Children] = {
			New("Frame") {
				Name = "ListContainer",
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),

				[Children] = {
					New("UIListLayout") {
						Name = "UIListLayout",
						Padding = UDim.new(0, 2),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					},
				},
			},
		},
	}
end
