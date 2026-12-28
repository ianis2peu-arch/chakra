-- The look of the interface, in one place: ink, bone and one wheel. Small helpers, no framework.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Ui = {}
local rgb = Color3.fromRGB

Ui.C = {
	Ink = rgb(14, 13, 18), Panel = rgb(23, 21, 29), Raised = rgb(36, 33, 44), Line = rgb(98, 87, 72), Bone = rgb(234, 226, 208), Dim = rgb(160, 150, 136),
	Gold = rgb(218, 180, 108), Blood = rgb(188, 62, 56), Teal = rgb(128, 224, 212), Good = rgb(146, 196, 122), Violet = rgb(170, 148, 236), Black = rgb(0, 0, 0),
}
Ui.Rarity = { Common = rgb(190, 186, 176), Uncommon = rgb(132, 190, 126), Rare = rgb(104, 164, 224), Epic = rgb(178, 128, 226), Legendary = rgb(232, 172, 84), Mythic = rgb(236, 96, 92) }
Ui.Title = Font.fromEnum(Enum.Font.Merriweather)
Ui.Title.Bold = true
Ui.Body = Font.fromEnum(Enum.Font.BuilderSans)
Ui.Strong = Font.fromEnum(Enum.Font.BuilderSansBold)
local C = Ui.C

function Ui.make(class: string, props: any, kids: { Instance }?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
		if class == "Frame" and props.BackgroundColor3 == nil then item.BackgroundTransparency = 1 end
	end
	for key, value in props do
		if key ~= "Parent" then item[key] = value end
	end
	for _, kid in kids or {} do kid.Parent = item end
	item.Parent = props.Parent
	return item
end
local make = Ui.make

function Ui.pad(x: number, y: number?): UIPadding
	return make("UIPadding", { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x) })
end

function Ui.list(gap: number, direction: Enum.FillDirection?, more: any?): UIListLayout
	local props = { Padding = UDim.new(0, gap), FillDirection = direction or Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder }
	for key, value in more or {} do props[key] = value end
	return make("UIListLayout", props)
end

function Ui.text(text: string, size: number, props: any?): TextLabel
	local all = {
		Text = text, TextSize = size, FontFace = Ui.Body, TextColor3 = C.Bone, BackgroundTransparency = 1, TextWrapped = true, RichText = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
	}
	for key, value in props or {} do all[key] = value end
	return make("TextLabel", all)
end

-- A dark sheet with a thin line and two diamonds on opposite corners.
function Ui.panel(props: any, kids: { Instance }?): Frame
	local all = { BackgroundColor3 = C.Panel, BackgroundTransparency = 0.08 }
	for key, value in props do all[key] = value end
	local frame = make("Frame", all, kids)
	make("UIStroke", { Color = C.Line, Thickness = 1, Transparency = 0.25, Parent = frame })
	for _, corner in { Vector2.new(0, 0), Vector2.new(1, 1) } do
		local holder = make("Frame", { Name = "Corner", Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(corner.X, corner.Y), Rotation = 45, BackgroundColor3 = C.Gold, ZIndex = 5 })
		holder.Parent = frame
	end
	return frame
end

function Ui.tween(item: Instance, time: number, goal: any, style: Enum.EasingStyle?): Tween
	local tween = TweenService:Create(item, TweenInfo.new(time, style or Enum.EasingStyle.Quad), goal)
	tween:Play()
	return tween
end

-- onClick may yield. While `enabled` is false the button is dim, and says why when a reason is given.
function Ui.button(text: string, props: any, onClick: () -> ()): TextButton
	local tone = props.Tone or C.Raised
	local all = { Text = text, TextSize = 16, FontFace = Ui.Strong, TextColor3 = C.Bone, BackgroundColor3 = tone, AutoButtonColor = false, Size = UDim2.fromOffset(130, 34), Selectable = true }
	for key, value in props do if key ~= "Tone" then all[key] = value end end
	local button = make("TextButton", all)
	local stroke = make("UIStroke", { Color = C.Line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = button })
	local function over(on) return function()
		Ui.tween(button, 0.12, { BackgroundColor3 = if on then tone:Lerp(C.Bone, 0.14) else tone })
		stroke.Color = if on then C.Gold else C.Line
	end end
	button.MouseEnter:Connect(over(true))
	button.SelectionGained:Connect(over(true))
	button.MouseLeave:Connect(over(false))
	button.SelectionLost:Connect(over(false))
	button.Activated:Connect(onClick)
	return button
end

function Ui.bar(props: any, color: Color3): (Frame, (number) -> ())
	local all = { BackgroundColor3 = C.Ink, BackgroundTransparency = 0.2, ClipsDescendants = true }
	for key, value in props do all[key] = value end
	local frame = make("Frame", all)
	local ghost = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Bone, BackgroundTransparency = 0.45, Parent = frame })
	local fill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, ZIndex = 2, Parent = frame }, {
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(176, 176, 176)) }),
	})
	make("UIStroke", { Color = C.Line, Thickness = 1, Transparency = 0.3, Parent = frame })
	local last = 1
	return frame, function(share: number)
		share = math.clamp(share, 0, 1)
		if math.abs(share - last) < 0.001 then return end
		last = share
		Ui.tween(fill, 0.1, { Size = UDim2.fromScale(share, 1) })
		Ui.tween(ghost, 0.5, { Size = UDim2.fromScale(share, 1) }) -- the pale part shows what was just lost
	end
end

-- A screen that scales with the window. Everything inside is laid out for 1280 x 720.
function Ui.screen(name: string, order: number): ScreenGui
	local gui = make("ScreenGui", { Name = name, ResetOnSpawn = false, DisplayOrder = order, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
	local scale = make("UIScale", { Parent = gui })
	local camera = workspace.CurrentCamera
	local function fit()
		local size = camera.ViewportSize
		scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 720), 0.55, 1.6)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

function Ui.clear(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "Corner" then child:Destroy() end
	end
end

function Ui.reduced(): boolean return GuiService.ReducedMotionEnabled end

return Ui
