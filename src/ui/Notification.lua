local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(script.Parent.Parent.Packages.Fusion)
local New = Fusion.New
local Children = Fusion.Children

return function()
	return New("Frame") {
		Name = "Notification",
		BackgroundColor3 = Color3.fromRGB(45, 45, 45),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromScale(0, 0.806),
		Size = UDim2.fromScale(1, 0.0934),

		[Children] = {
			New("Frame") {
				Name = "main",
				BackgroundColor3 = Color3.fromRGB(46, 46, 46),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(-2, 0),
				Size = UDim2.fromScale(1, 1),

				[Children] = {
					New("TextLabel") {
						Name = "Text",
						FontFace = Font.new(
							"rbxassetid://16658246179",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Copied all attributes",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.521, 0.5),
						Size = UDim2.fromScale(0.726, 0.252),

						[Children] = {
							New("UITextSizeConstraint") {
								Name = "UITextSizeConstraint",
								MaxTextSize = 14,
							},
						},
					},

					New("ImageLabel") {
						Name = "Icon",
						Image = "rbxassetid://8445470392",
						ImageColor3 = Color3.fromRGB(66, 66, 66),
						ImageRectOffset = Vector2.new(104, 704),
						ImageRectSize = Vector2.new(96, 96),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.0748, 0.487),
						Size = UDim2.fromOffset(25, 25),

						[Children] = {
							New("UIAspectRatioConstraint") {
								Name = "UIAspectRatioConstraint",
								DominantAxis = Enum.DominantAxis.Height,
							},
						},
					},

					New("UICorner") {
						Name = "UICorner",
						CornerRadius = UDim.new(0.1, 0),
					},
				},
			},
		},
	}
end
