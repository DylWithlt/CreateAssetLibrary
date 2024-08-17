local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(script.Parent.Parent.Packages.Fusion)
local New = Fusion.New
local Children = Fusion.Children

return function()
	return New("Frame") {
		Name = "Category",
		BackgroundColor3 = Color3.fromRGB(11, 90, 175),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.025, 0.198),
		Size = UDim2.fromScale(0.95, 0.714),

		[Children] = {
			New("UIStroke") {
				Name = "UIStroke",
				Color = Color3.fromRGB(85, 85, 85),
				Thickness = 0.75,
			},

			New("Frame") {
				Name = "Top",
				BackgroundColor3 = Color3.fromRGB(11, 90, 175),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 0.15),

				[Children] = {
					New("ImageLabel") {
						Name = "Icon",
						Image = "rbxassetid://18971247370",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.0203, 0.5),
						Size = UDim2.fromScale(0.0159, 0.459),

						[Children] = {
							New("UIAspectRatioConstraint") {
								Name = "UIAspectRatioConstraint",
								AspectRatio = 1.06,
							},
						},
					},

					New("TextLabel") {
						Name = "AttributeName",
						FontFace = Font.new(
							"rbxassetid://16658246179",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "ATTRIBUTE_NAME",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.0363, 0.313),
						Size = UDim2.fromScale(0.331, 0.344),

						[Children] = {
							New("UITextSizeConstraint") {
								Name = "UITextSizeConstraint",
								MaxTextSize = 21,
							},
						},
					},

					New("TextLabel") {
						Name = "Count",
						FontFace = Font.new(
							"rbxassetid://16658246179",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "3 INSTANCES",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Right,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.84, 0.364),
						Size = UDim2.fromScale(0.148, 0.344),

						[Children] = {
							New("UITextSizeConstraint") {
								Name = "UITextSizeConstraint",
								MaxTextSize = 21,
							},
						},
					},
				},
			},

			New("UICorner") {
				Name = "UICorner",
				CornerRadius = UDim.new(0.02, 0),
			},

			New("ScrollingFrame") {
				Name = "Instances",
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarImageColor3 = Color3.fromRGB(75, 75, 75),
				ScrollBarThickness = 2,
				Active = true,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.0114, 0.161),
				Size = UDim2.fromScale(0.976, 0.772),

				[Children] = {
					New("UIListLayout") {
						Name = "UIListLayout",
						Padding = UDim.new(0.05, 0),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
				},
			},
		},
	}
end
