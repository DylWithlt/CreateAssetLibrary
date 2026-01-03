local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local Selection = game:GetService("Selection")
local ServerStorage = game:GetService("ServerStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(script.Parent.Parent.Packages.Fusion)
local filter = require(script.Parent.Parent.Util.filter)
local Children = Fusion.Children
local peek = Fusion.peek
local OnEvent = Fusion.OnEvent

local function GetPluginCollectionsFolder()
	local folder = ServerStorage:FindFirstChild("_AssetExplorerPluginStorage")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "_AssetExplorerPluginStorage"
		folder.Parent = ServerStorage
	end

	return folder
end

local function makeIcon(props, value)
	local scope = props.scope
	local clock = props.clock
	local plugin = props.plugin
	local focusedFolder = props.focusedFolder
	local rot = props.rot
	local interactMode = props.interactMode

	local isFolder = value:IsA("Folder")

	local labelText = scope:Value(value.Name)
	local labelBox = scope:New("TextBox") {
		BackgroundTransparency = 1,

		Position = UDim2.fromScale(0, 1),
		AnchorPoint = Vector2.new(0, 1),
		Size = UDim2.fromScale(1, 0.2),
		Text = labelText,
		TextColor3 = Color3.fromRGB(255, 255, 255),

		[Fusion.Out("Text")] = labelText,
		[OnEvent("FocusLost")] = function(enterPressed)
			if not enterPressed then return end

			value.Name = peek(labelText)
		end,
	}

	local content = nil

	if isFolder then
		content = scope:New("ImageLabel") {
			Name = "Folder",
			Image = "rbxassetid://8445470559",
			ImageRectOffset = Vector2.new(604, 204),
			ImageRectSize = Vector2.new(96, 96),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),

			[Children] = {
				scope:New("UIAspectRatioConstraint") {
					Name = "UIAspectRatioConstraint",
					DominantAxis = Enum.DominantAxis.Height,
				},
			},
		}
	else
		local focusObj = value:Clone()

		-- Wrap non-models in a temporary model
		local model
		if value:IsA("Model") then
			model = focusObj
		else
			model = Instance.new("Model")
			focusObj.Parent = model
		end

		-- Calculate bounding box and center
		local size = model:GetExtentsSize()
		local center = model:GetPivot().Position

		-- Field of view and framing
		local fov = 45
		local maxDim = math.max(size.X, size.Y, size.Z)

		-- Compute distance needed to fit model
		local distance = (maxDim / 2) / math.tan(math.rad(fov / 2)) + 2

		-- Camera angle: 45° downward and 45° rotation around Y
		local offset = CFrame.Angles(math.rad(-45), math.rad(45), 0)
			* CFrame.new(0, 0, distance)

		local cam = scope:New("Camera") {
			FieldOfView = fov,
			CFrame = CFrame.lookAt(center + offset.Position, center),
		}

		-- Hover effect handling
		local isHover = scope:Value(false)
		local hoverStart = scope:Value(0)

		-- ViewportFrame creation
		content = scope:New("ViewportFrame") {
			Ambient = Color3.fromRGB(255, 255, 255),
			LightColor = Color3.fromRGB(143, 143, 143),
			LightDirection = Vector3.new(1, 1, 1),
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.8,
			CurrentCamera = cam,

			[OnEvent("MouseEnter")] = function()
				isHover:set(true)
			end,
			[OnEvent("MouseLeave")] = function()
				hoverStart:set(os.clock())
				isHover:set(false)
			end,

			[Children] = {
				scope:New("UICorner") {
					CornerRadius = UDim.new(0, 8),
				},
				cam,
				scope:New("WorldModel") {
					[Children] = model,
				},
			},
		}
	end

	return scope:New("Frame") {
		Name = "Icon",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[Children] = {
			labelBox,

			scope:New("ImageButton") {
				Image = "",
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1, 0.79),
				AnchorPoint = Vector2.new(0.5, 0),

				[OnEvent("Activated")] = function()
					if isFolder then focusedFolder:set(value) end
				end,
				[OnEvent("MouseButton2Click")] = function()
					value:Destroy()
				end,
				[OnEvent("MouseButton1Down")] = function()
					if isFolder then return end
					if peek(interactMode) ~= "picking" then return end
					interactMode:set("placing")

					local dragging = true

					ChangeHistoryService:SetWaypoint("BeforePlacementStart")
					plugin:SelectRibbonTool(
						Enum.RibbonTool.None,
						UDim2.fromScale(0, 0)
					)
					local clone = value:Clone()
					local ogModel = clone

					local wasAModel = clone:IsA("Model")
					if not wasAModel then
						local model = Instance.new("Model")
						clone.Parent = model
						clone = model
					end

					clone.Parent = workspace

					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					params.FilterDescendantsInstances = { clone }

					-- Update position while dragging
					local moveConnection
					moveConnection = RunService.RenderStepped:Connect(function()
						if not dragging then
							moveConnection:Disconnect()
							moveConnection = nil
							return
						end

						local screenPoint = UserInputService:GetMouseLocation()
						local ray = workspace.CurrentCamera:ScreenPointToRay(
							screenPoint.X,
							screenPoint.Y
						)

						local placePos = workspace:Raycast(
							ray.Origin,
							ray.Direction * 200,
							params
						)
						if placePos then
							local extents = clone:GetExtentsSize()
							local worldCF, _ = clone:GetBoundingBox()

							local offset = worldCF.Position
								- clone:GetPivot().Position

							local hitPos = placePos.Position
							clone:PivotTo(
								CFrame.new(
									hitPos
										+ Vector3.new(0, extents.Y / 2, 0)
										- offset
								)
									* CFrame.Angles(0, math.rad(peek(rot)), 0)
							)
						end
					end)

					ContextActionService:BindAction(
						"PlaceGhost",
						function(_, inpState, inpObj)
							if inpState ~= Enum.UserInputState.Begin then
								return Enum.ContextActionResult.Sink
							end

							if not wasAModel then
								ogModel.Parent = workspace
								clone:Destroy() -- clone turned into model
								clone = ogModel
							end

							dragging = false
							interactMode:set("picking")
							Selection:Set { clone }
							ContextActionService:UnbindAction("PlaceGhost")
							ContextActionService:UnbindAction("CancelPlacement")
							ContextActionService:UnbindAction("RotClockwise")
							ChangeHistoryService:SetWaypoint("PlacedItem")

							return Enum.ContextActionResult.Sink
						end,
						false,
						Enum.UserInputType.MouseButton1
					)
					ContextActionService:BindActionAtPriority(
						"RotClockwise",
						function(_, inpState, inpObj)
							if inpState ~= Enum.UserInputState.Begin then
								return Enum.ContextActionResult.Sink
							end

							local newRot = peek(rot) + 45
							if newRot > 360 then
								newRot -= 360
							end

							rot:set(newRot)

							return Enum.ContextActionResult.Sink
						end,
						false,
						4001,
						Enum.KeyCode.R
					)
				end,

				[Children] = {
					scope:New("UIAspectRatioConstraint") {},

					content,
				},
			},
		},
	}
end

return function(props)
	local scope = props.scope

	local baseFolder = GetPluginCollectionsFolder()
	local focusedFolder = scope:Value(baseFolder)
	local displayedChildren = scope:Value {}
	local interactMode = scope:Value("picking")

	local updateScope = scope:innerScope()
	local function updateDisplayed()
		local fold = peek(focusedFolder)
		local children = fold:GetChildren()

		updateScope:doCleanup()
		updateScope = scope:innerScope()
		table.insert(updateScope, fold.ChildAdded:Connect(updateDisplayed))
		table.insert(updateScope, fold.ChildRemoved:Connect(updateDisplayed))

		table.sort(children, function(a, b)
			local aFolder = a:IsA("Folder")
			local bFolder = b:IsA("Folder")
			if aFolder ~= bFolder then return aFolder end

			return a.Name < b.Name
		end)

		displayedChildren:set(children)
	end
	scope:Observer(focusedFolder):onBind(updateDisplayed)

	local pathToBase = scope:Computed(function(use, scope)
		local fold = use(focusedFolder)

		if fold == baseFolder then return {} end

		local parentChain = { fold }
		local cur = fold
		while cur.Parent ~= baseFolder do
			cur = cur.Parent
			table.insert(parentChain, 1, cur)
		end

		return parentChain
	end)

	local selected = scope:Value {}
	local function updateSelected()
		selected:set(Selection:Get())
	end
	Selection.SelectionChanged:Connect(updateSelected)
	updateSelected()

	local filteredSelected = scope:Computed(function(use, scope)
		local _t = use(selected)

		return filter(_t, function(key, value)
			return (value:IsA("BasePart") or value:IsA("Model"))
				and value.Clone
				and not value:IsA("Terrain")
		end)
	end)

	local clock = scope:Value(os.clock())
	table.insert(
		scope,
		RunService.RenderStepped:Connect(function(a0: number)
			clock:set(os.clock())
		end)
	)

	local rot = scope:Value(0)

	return scope:New("Frame") {
		Name = "Main",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[Children] = {
			scope:New("UIListLayout") {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalFlex = Enum.UIFlexAlignment.Fill,
				Padding = UDim.new(0, 5),
			},
			scope:New("Frame") { -- TopBar
				Name = "TopBar",
				Size = UDim2.new(1, 0, 0, 20),
				LayoutOrder = 1,
				BackgroundColor3 = Color3.fromRGB(91, 91, 91),
				[Children] = {

					scope:New("Frame") {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(1, 0, 1, 0),
						Position = UDim2.new(1, -5, 0, 0),
						AnchorPoint = Vector2.new(1, 0),
						BackgroundTransparency = 1,

						[Children] = {
							scope:New("UIListLayout") {
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								HorizontalAlignment = Enum.HorizontalAlignment.Right,
							},
							scope:Computed(function(use, scope)
								return scope:New("Frame") {
									Size = UDim2.fromScale(1, 1),
									BackgroundTransparency = 1,
									LayoutOrder = 1e9,
									[Children] = {
										scope:New("UIAspectRatioConstraint") {},
										scope:New("ImageButton") { -- New folder button
											Name = "CreateNewFolder",
											Image = "rbxassetid://8445470559",
											ImageRectOffset = Vector2.new(
												104,
												904
											),
											ImageRectSize = Vector2.new(96, 96),
											BackgroundTransparency = 1,
											Size = UDim2.fromScale(0.9, 0.9),
											Position = UDim2.fromScale(
												0.5,
												0.5
											),
											AnchorPoint = Vector2.new(0.5, 0.5),

											[Children] = {
												scope:New(
													"UIAspectRatioConstraint"
												) {
													Name = "UIAspectRatioConstraint",
													DominantAxis = Enum.DominantAxis.Height,
												},
											},
											[Fusion.OnEvent("Activated")] = function()
												print("Add new folder")
												local newFolder =
													Instance.new("Folder")
												newFolder.Parent =
													peek(focusedFolder)
											end,
										},
									},
								}
							end),

							scope:Computed(function(use, scope)
								if #use(filteredSelected) > 0 then
									return scope:New("Frame") {
										BackgroundTransparency = 1,
										LayoutOrder = 1e9 + 1,
										Size = UDim2.fromScale(1, 1),

										[Children] = {
											scope:New(
												"UIAspectRatioConstraint"
											) {},

											scope:New("ImageButton") { -- Add PVInstance Button
												Name = "RegisterPV",
												Image = "rbxassetid://8445471499",
												ImageRectOffset = Vector2.new(
													4,
													404
												),
												ImageRectSize = Vector2.new(
													96,
													96
												),
												BackgroundTransparency = 1,
												Size = UDim2.fromScale(
													0.9,
													0.9
												),
												Position = UDim2.fromScale(
													0.5,
													0.5
												),
												AnchorPoint = Vector2.new(
													0.5,
													0.5
												),

												[Children] = {
													scope:New(
														"UIAspectRatioConstraint"
													) {
														Name = "UIAspectRatioConstraint",
														DominantAxis = Enum.DominantAxis.Height,
													},
												},

												[Fusion.OnEvent("Activated")] = function()
													print("Add all selected")

													local _focusedFolder =
														peek(focusedFolder)

													ChangeHistoryService:SetWaypoint(
														"BeforeAdd"
													)
													for _, v in
														peek(filteredSelected)
													do
														local new = v:Clone()
														new:PivotTo(
															new:GetPivot()
																- new:GetPivot().Rotation
														)
														new.Parent =
															_focusedFolder
													end
												end,
											},
										},
									}
								end

								return nil
							end),
						},
					},

					scope:New("Frame") {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 10, 1, 0),
						Position = UDim2.fromOffset(5, 0),
						BackgroundTransparency = 1,
						[Children] = {
							scope:New("UIListLayout") {
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
							},
							scope:New("TextButton") {
								LayoutOrder = 0,
								Text = "Root",
								BackgroundTransparency = 1,
								AutomaticSize = Enum.AutomaticSize.X,
								TextColor3 = Color3.fromRGB(220, 220, 220),
								Size = UDim2.fromScale(0, 1),

								[OnEvent("Activated")] = function()
									focusedFolder:set(baseFolder)
								end,
							},
							scope:ForPairs(
								pathToBase,
								function(use, scope, key, value)
									return key,
										{
											scope:New("ImageLabel") { -- Arrow
												Name = "KeyboardArrowRight",
												Image = "rbxassetid://8445471499",

												ImageRectOffset = Vector2.new(
													104,
													504
												),
												ImageRectSize = Vector2.new(
													96,
													96
												),
												LayoutOrder = key,
												BackgroundTransparency = 1,
												Size = UDim2.fromScale(1, 1),
												[Children] = {
													scope:New(
														"UIAspectRatioConstraint"
													) {
														Name = "UIAspectRatioConstraint",
														DominantAxis = Enum.DominantAxis.Height,
													},
												},
											},

											scope:New("TextButton") { -- Label
												LayoutOrder = key,
												Text = value.Name,
												AutomaticSize = Enum.AutomaticSize.X,
												Size = UDim2.fromScale(0, 1),
												BackgroundTransparency = 1,
												TextColor3 = Color3.fromRGB(
													220,
													220,
													220
												),

												[OnEvent("Activated")] = function()
													focusedFolder:set(value)
												end,
											},
										}
								end
							),
						},
					},
				},
			},
			scope:New("ScrollingFrame") {
				Size = UDim2.new(1, 0, 1, -20),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(1, 0),
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				[Children] = {
					scope:New("UIGridLayout") {
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
					scope:ForPairs(
						displayedChildren,
						function(use, scope, key, value)
							return key,
								scope:New("Frame") {
									Size = UDim2.fromOffset(200, 200),
									BackgroundTransparency = 1,

									[Children] = {
										makeIcon({
											scope = scope,
											clock = clock,
											plugin = props.plugin,
											focusedFolder = focusedFolder,
											rot = rot,
											interactMode = interactMode,
										}, value),
									},
								}
						end
					),
					scope:Computed(function(use, scope)
						if #use(filteredSelected) > 0 then
							return scope:New("Frame") {
								BackgroundTransparency = 1,
								LayoutOrder = 1e9 + 1,
								Size = UDim2.fromScale(1, 1),

								[Children] = {
									scope:New("UIAspectRatioConstraint") {},

									scope:New("ImageButton") { -- Add PVInstance Button
										Name = "RegisterPV",
										Image = "rbxassetid://8445471499",
										ImageRectOffset = Vector2.new(4, 404),
										ImageRectSize = Vector2.new(96, 96),
										BackgroundTransparency = 1,
										Size = UDim2.fromScale(0.9, 0.9),
										Position = UDim2.fromScale(0.5, 0.5),
										AnchorPoint = Vector2.new(0.5, 0.5),

										[Children] = {
											scope:New(
												"UIAspectRatioConstraint"
											) {
												Name = "UIAspectRatioConstraint",
												DominantAxis = Enum.DominantAxis.Height,
											},
										},

										[Fusion.OnEvent("Activated")] = function()
											print("Add all selected")

											local _focusedFolder =
												peek(focusedFolder)

											ChangeHistoryService:SetWaypoint(
												"BeforeAdd"
											)
											for _, v in peek(filteredSelected) do
												v:Clone().Parent =
													_focusedFolder
											end
										end,
									},
								},
							}
						end

						return nil
					end),
				},
			},
		},
	}
end
