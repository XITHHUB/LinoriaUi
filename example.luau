local repo = 'https://raw.githubusercontent.com/XITHHUB/LinoriaUi/refs/heads/main/'
local Library = loadstring(game:HttpGet(repo .. 'Libary.luau'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.luau'))()
local SaveManager = loadstring(game:HttpGet(repo .. 'addons/SaveManager.luau'))()

local Window = Library:CreateWindow({
    Title = 'My Awesome Script v1.0',
    Center = true,
    AutoShow = true,
    TabPadding = 8, 
    MenuFadeTime = 0.2
})

local Tabs = {
    Combat = Window:AddTab('Combat'),
    Player = Window:AddTab('Player'),
    Visuals = Window:AddTab('Visuals'),
    Misc = Window:AddTab('Misc'),
    Settings = Window:AddTab('Settings'),
}


local CombatBox = Tabs.Combat:AddLeftGroupbox('Combat Features')

CombatBox:AddToggle('AimbotEnabled', {
    Text = 'Aimbot',
    Default = false,
    Tooltip = 'Automatically aim at enemies',
    
    Callback = function(Value)
        print('Aimbot is now:', Value and 'ON' or 'OFF')
    end
})

Toggles.AimbotEnabled:OnChanged(function()
    if Toggles.AimbotEnabled.Value then
        print('✓ Aimbot activated!')
    else
        print('✗ Aimbot deactivated!')
    end
end)

CombatBox:AddSlider('AimbotFOV', {
    Text = 'Aimbot FOV',
    Default = 100,
    Min = 50,
    Max = 360,
    Rounding = 0,
    Suffix = '°',
    Tooltip = 'Field of view for aimbot detection',
    
    Callback = function(Value)
        print('FOV set to:', Value)
    end
})

CombatBox:AddSlider('AimbotSmooth', {
    Text = 'Smoothness',
    Default = 1.0,
    Min = 0.1,
    Max = 5.0,
    Rounding = 1,    
    Suffix = 'x',
    Tooltip = 'How smooth the aimbot movement is',
})

CombatBox:AddDropdown('AimbotTarget', {
    Text = 'Target Part',
    Values = { 'Head', 'Torso', 'HumanoidRootPart', 'Random' },
    Default = 1,
    Multi = false,
    Tooltip = 'Which body part to aim at',
    
    Callback = function(Value)
        print('Now targeting:', Value)
    end
})


CombatBox:AddDropdown('IgnoreTeam', {
    Text = 'Ignore Teams',
    Values = { 'Red Team', 'Blue Team', 'Green Team' },
    Default = 1,
    Multi = true,
    Tooltip = 'Teams to ignore when aimbotting',
})


CombatBox:AddDivider()
CombatBox:AddButton({
    Text = 'Kill All Enemies',
    Func = function()
        print('Attempting to kill all enemies...')
        Library:Notify('Killed all enemies!', 3)
    end,
    DoubleClick = true,
    Tooltip = 'Double click to kill all enemies'
})

local MovementBox = Tabs.Player:AddLeftGroupbox('Movement')

MovementBox:AddToggle('SpeedHack', {
    Text = 'Speed Hack',
    Default = false,
    Tooltip = 'Increase your walk speed',
})

MovementBox:AddSlider('WalkSpeed', {
    Text = 'Speed',
    Default = 16,
    Min = 16,
    Max = 200,
    Rounding = 0,
    Suffix = ' studs/s',
})


local function UpdateSpeed()
    local player = game.Players.LocalPlayer
    if player.Character and player.Character:FindFirstChild('Humanoid') then
        if Toggles.SpeedHack.Value then
            player.Character.Humanoid.WalkSpeed = Options.WalkSpeed.Value
        else
            player.Character.Humanoid.WalkSpeed = 16
        end
    end
end

Toggles.SpeedHack:OnChanged(UpdateSpeed)
Options.WalkSpeed:OnChanged(UpdateSpeed)

MovementBox:AddToggle('JumpHack', {
    Text = 'Jump Hack',
    Default = false,
})

MovementBox:AddSlider('JumpPower', {
    Text = 'Jump Power',
    Default = 50,
    Min = 50,
    Max = 300,
    Rounding = 0,
})

MovementBox:AddToggle('Noclip', {
    Text = 'Noclip',
    Default = false,
    Tooltip = 'Walk through walls',
})

local TeleportBox = Tabs.Player:AddRightGroupbox('Teleport')

TeleportBox:AddInput('TeleportX', {
    Default = '0',
    Numeric = true,
    Finished = true,
    Text = 'X Position',
    Placeholder = '0',
})

TeleportBox:AddInput('TeleportY', {
    Default = '50',
    Numeric = true,
    Finished = true,
    Text = 'Y Position',
    Placeholder = '50',
})

TeleportBox:AddInput('TeleportZ', {
    Default = '0',
    Numeric = true,
    Finished = true,
    Text = 'Z Position',
    Placeholder = '0',
})

TeleportBox:AddButton({
    Text = 'Teleport',
    Func = function()
        local player = game.Players.LocalPlayer
        if player.Character and player.Character:FindFirstChild('HumanoidRootPart') then
            local x = tonumber(Options.TeleportX.Value) or 0
            local y = tonumber(Options.TeleportY.Value) or 50
            local z = tonumber(Options.TeleportZ.Value) or 0
            
            player.Character.HumanoidRootPart.CFrame = CFrame.new(x, y, z)
            Library:Notify('Teleported to: ' .. x .. ', ' .. y .. ', ' .. z, 2)
        end
    end,
    Tooltip = 'Teleport to specified coordinates'
})

TeleportBox:AddDivider()
TeleportBox:AddDropdown('TeleportToPlayer', {
    SpecialType = 'Player',
    Text = 'Teleport to Player',
    Tooltip = 'Select a player to teleport to',
})

TeleportBox:AddButton({
    Text = 'Go to Player',
    Func = function()
        local targetName = Options.TeleportToPlayer.Value
        if targetName then
            local target = game.Players:FindFirstChild(targetName)
            if target and target.Character and target.Character:FindFirstChild('HumanoidRootPart') then
                local player = game.Players.LocalPlayer
                if player.Character and player.Character:FindFirstChild('HumanoidRootPart') then
                    player.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
                    Library:Notify('Teleported to ' .. targetName, 2)
                end
            end
        end
    end,
})

local ESPBox = Tabs.Visuals:AddLeftGroupbox('ESP Settings')

ESPBox:AddLabel('ESP Color'):AddColorPicker('ESPColor', {
    Default = Color3.fromRGB(255, 0, 0),
    Title = 'ESP Color',
    Transparency = 0.5,
    
    Callback = function(Value)
        print('ESP color changed to:', Value)
    end
})

Options.ESPColor:OnChanged(function()
    local color = Options.ESPColor.Value
    local transparency = Options.ESPColor.Transparency
    print('Color:', color, 'Transparency:', transparency)
end)

ESPBox:AddToggle('ShowNames', {
    Text = 'Show Names',
    Default = true,
})

ESPBox:AddToggle('ShowDistance', {
    Text = 'Show Distance',
    Default = true,
})

ESPBox:AddToggle('ShowHealth', {
    Text = 'Show Health',
    Default = false,
})

local VisualsTabBox = Tabs.Visuals:AddRightTabbox()

local ChamsTab = VisualsTabBox:AddTab('Chams')
ChamsTab:AddToggle('ChamsEnabled', { Text = 'Enable Chams' })
ChamsTab:AddLabel('Fill Color'):AddColorPicker('ChamsFillColor', {
    Default = Color3.fromRGB(255, 0, 255),
    Title = 'Fill Color',
})

local TrailsTab = VisualsTabBox:AddTab('Trails')
TrailsTab:AddToggle('TrailsEnabled', { Text = 'Enable Trails' })
TrailsTab:AddSlider('TrailLength', {
    Text = 'Trail Length',
    Default = 5,
    Min = 1,
    Max = 20,
    Rounding = 0,
})


local MiscBox = Tabs.Misc:AddLeftGroupbox('Misc Features')

MiscBox:AddLabel('Fly Keybind'):AddKeyPicker('FlyKey', {
    Default = 'F',
    SyncToggleState = false,
    Mode = 'Toggle',
    Text = 'Fly',
    NoUI = false,
    
    Callback = function(Value)
        print('Fly toggled:', Value)
    end,
})

Options.FlyKey:OnClick(function()
    local state = Options.FlyKey:GetState()
    print('Fly is now:', state and 'ON' or 'OFF')
end)

MiscBox:AddToggle('AutoFarm', {
    Text = 'Auto Farm',
    Default = false,
}):AddKeyPicker('AutoFarmKey', {
    Default = 'Z',
    SyncToggleState = true,
    Mode = 'Toggle',
    Text = 'Auto Farm',
    NoUI = false,
})

local FarmDepBox = MiscBox:AddDependencyBox()

FarmDepBox:AddSlider('FarmSpeed', {
    Text = 'Farm Speed',
    Default = 1,
    Min = 0.5,
    Max = 5,
    Rounding = 1,
    Suffix = 'x',
})

FarmDepBox:AddDropdown('FarmMode', {
    Text = 'Farm Mode',
    Values = { 'Closest', 'Furthest', 'Random' },
    Default = 1,
})

FarmDepBox:SetupDependencies({
    { Toggles.AutoFarm, true }
})

local MenuBox = Tabs.Settings:AddLeftGroupbox('Menu')

MenuBox:AddLabel('Menu Toggle'):AddKeyPicker('MenuKeybind', {
    Default = 'RightShift',
    NoUI = true,
    Text = 'Menu Keybind',
})

Library.ToggleKeybind = Options.MenuKeybind

MenuBox:AddButton({
    Text = 'Unload Script',
    Func = function()
        Library:Unload()
    end,
    DoubleClick = true,
    Tooltip = 'Double click to unload the script completely'
})

Library:SetWatermarkVisibility(true)

local FrameTimer = tick()
local FrameCounter = 0
local FPS = 60

local WatermarkConnection = game:GetService('RunService').RenderStepped:Connect(function()
    FrameCounter = FrameCounter + 1
    
    if (tick() - FrameTimer) >= 1 then
        FPS = FrameCounter
        FrameTimer = tick()
        FrameCounter = 0
    end
    
    Library:SetWatermark(string.format(
        'My Script | %d FPS | %d ms',
        math.floor(FPS),
        math.floor(game:GetService('Stats').Network.ServerStatsItem['Data Ping']:GetValue())
    ))
end)

Library.KeybindFrame.Visible = true

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

SaveManager:IgnoreThemeSettings()

SaveManager:SetIgnoreIndexes({ 'MenuKeybind' })

ThemeManager:SetFolder('MyScript')
SaveManager:SetFolder('MyScript/Configs')

SaveManager:BuildConfigSection(Tabs.Settings)

ThemeManager:ApplyToTab(Tabs.Settings)

SaveManager:LoadAutoloadConfig()

Library:OnUnload(function()
    WatermarkConnection:Disconnect()
    
    local player = game.Players.LocalPlayer
    if player.Character then
        if player.Character:FindFirstChild('Humanoid') then
            player.Character.Humanoid.WalkSpeed = 16
            player.Character.Humanoid.JumpPower = 50
        end
    end
    
    print('Script unloaded successfully!')
    Library.Unloaded = true
end)
