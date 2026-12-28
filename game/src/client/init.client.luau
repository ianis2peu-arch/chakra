-- Client entry. A loading screen until the server has built the meshes and the map; then Store last, so every listener
-- exists before the first state arrives.
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
for _, item in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu } do StarterGui:SetCoreGuiEnabled(item, false) end

local Ui = require(script.Ui)
ReplicatedFirst:RemoveDefaultLoadingScreen()
local gui = Ui.screen("Loading", 100)
gui.IgnoreGuiInset = true
local back = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(9, 8, 12), Parent = gui })
Ui.make("TextLabel", { Size = UDim2.fromScale(1, 0.2), Position = UDim2.fromScale(0, 0.34), BackgroundTransparency = 1, Text = "CHAKRA", TextSize = 84, FontFace = Ui.Title, TextColor3 = Ui.C.Bone, Parent = back })
local line = Ui.make("TextLabel", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0.62, 18), BackgroundTransparency = 1, Text = "", TextSize = 16, FontFace = Ui.Body, TextColor3 = Ui.C.Dim, Parent = back })
local track = Ui.make("Frame", { Size = UDim2.fromOffset(320, 3), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.62), BackgroundColor3 = Ui.C.Raised, Parent = back })
local fill = Ui.make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.C.Teal, Parent = track })
while (workspace:GetAttribute("Loading") or 0) < 1 do
	local share = workspace:GetAttribute("Loading") or 0
	fill.Size = UDim2.fromScale(share, 1)
	line.Text = if share < 0.6 then "Carving the dead" else "Raising the Lowmere"
	task.wait(0.1)
end
for _, name in { "Poses", "Vfx", "Cutscene", "Controls", "Hud", "Menus", "Creation", "Store" } do require(script[name]).start() end
Ui.tween(back, 0.6, { BackgroundTransparency = 1 })
task.wait(0.1)
gui:Destroy()
