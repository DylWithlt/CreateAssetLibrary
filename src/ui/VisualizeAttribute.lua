local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(script.Parent.Parent.Packages.Fusion)

local New = Fusion.New
local Children = Fusion.Children

return function()
	return New("Frame") {
		Name = "VisualAttribute",
		BackgroundColor3 = Color3.fromRGB(46, 46, 46),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0.01),

		[Children] = {
			New("TextLabel") {
				Name = "AttributeName",
				FontFace = Font.new("rbxassetid://16658246179"),
				Text = "PlayerProperties:",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(0.4, 1),
			},

			New("UICorner") {
				Name = "UICorner",
				CornerRadius = UDim.new(0.1, 0),
			},

			New("TextLabel") {
				Name = "AttributeValue",
				FontFace = Font.new("rbxassetid://16658246179"),
				Text = "AccessType_True",
				TextColor3 = Color3.fromRGB(252, 68, 76),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.4, 0),
				Size = UDim2.fromScale(0.6, 1),
			},

			New("UIPadding") {
				Name = "UIPadding",
				PaddingBottom = UDim.new(0.1, 0),
				PaddingLeft = UDim.new(0.05, 0),
				PaddingRight = UDim.new(0.05, 0),
				PaddingTop = UDim.new(0.1, 0),
			},
		},
	}
end
