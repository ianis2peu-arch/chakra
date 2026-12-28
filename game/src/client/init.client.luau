-- Client entry. Store last, so every listener exists before the first state arrives.
local StarterGui = game:GetService("StarterGui")
for _, item in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.EmotesMenu } do StarterGui:SetCoreGuiEnabled(item, false) end

for _, name in { "Poses", "Vfx", "Controls", "Hud", "Menus", "Creation", "Store" } do require(script[name]).start() end
