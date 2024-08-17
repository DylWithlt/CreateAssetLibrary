local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(script.Parent.Parent.Packages.Fusion)
local New = Fusion.New
local Children = Fusion.Children

return function()
	return New("Frame") {
		Name = "Button",
		BackgroundColor3 = Color3.fromRGB(11, 90, 175),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.025, 0),
		Size = UDim2.fromScale(0.95, 0.148),

		[Children] = {
			New("ImageLabel") {
				Name = "Icon",
				Image = "rbxassetid://18960661068",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.0203, 0.5),
				Size = UDim2.fromScale(0.0203, 0.459),

				[Children] = {
					New("UIAspectRatioConstraint") {
						Name = "UIAspectRatioConstraint",
						AspectRatio = 1.06,
					},
				},
			},

			New("TextLabel") {
				Name = "ObjectName",
				FontFace = Font.new(
					"rbxassetid://16658246179",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "Part1",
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
				Size = UDim2.fromScale(0.0667, 0.344),

				[Children] = {
					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 21,
					},
				},
			},

			New("UICorner") {
				Name = "UICorner",
				CornerRadius = UDim.new(0.1, 0),
			},

			New("UIStroke") {
				Name = "UIStroke",
				Color = Color3.fromRGB(85, 85, 85),
				Thickness = 0.75,
			},

			New("TextButton") {
				Name = "Select",
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json"
				),
				Text = "",
				TextColor3 = Color3.fromRGB(0, 0, 0),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 999,

				[Children] = {
					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 14,
					},
				},
			},

			New("TextLabel") {
				Name = "Value",
				FontFace = Font.new(
					"rbxassetid://16658246179",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = "true",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.801, 0.274),
				Size = UDim2.fromScale(0.185, 0.426),

				[Children] = {
					New("UITextSizeConstraint") {
						Name = "UITextSizeConstraint",
						MaxTextSize = 26,
					},
				},
			},
		},
	}
end
