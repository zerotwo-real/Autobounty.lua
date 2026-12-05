----- open source------pls join my discord server  https://discord.gg/frozy
local _FZ = {}
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer
if _G.FROZY_HUB_autobounty_Loaded and getgenv and getgenv().AutoBountyMainReady then
	return
end

_G.FROZY_HUB_autobounty_Loaded = true
_FZ.Players = game:GetService("Players")
_FZ.RunService = game:GetService("RunService")
_FZ.ReplicatedStorage = game:GetService("ReplicatedStorage")
_FZ.Workspace = game:GetService("Workspace")
_FZ.VirtualInputManager = game:GetService("VirtualInputManager")
_FZ.VirtualUser = game:GetService("VirtualUser")
print("[Auto Bounty] starting...")
local _Remotes = _FZ.ReplicatedStorage:WaitForChild("Remotes", 15)
_FZ.CommF = _Remotes and _Remotes:WaitForChild("CommF_", 15)
_FZ.CommE = _Remotes and _Remotes:WaitForChild("CommE", 15)

local LocalPlayer = _FZ.Players.LocalPlayer
local _Modules = _FZ.ReplicatedStorage:WaitForChild("Modules", 15)
_FZ.Net = _Modules and _Modules:WaitForChild("Net", 15)
if not (_FZ.CommF and _FZ.CommE and _FZ.Net) then
    warn("[Auto Bounty] Blox Fruits remotes not found (wrong game/place, or the game changed). Opening UI anyway.")
end

function _FZ.T(text)
    return text
end

if getgenv and getgenv().AutoBountyMainLoaded and getgenv().AutoBountyMainReady then
    return
end
if getgenv then
    getgenv().AutoBountyMainLoaded = true
end

_FZ.LastCaughtError = nil

function _FZ.SafeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        _FZ.LastCaughtError = tostring(err)
    end
    return ok, err
end


_FZ.ConfigLoading = true

_FZ.InjectedConfig = (function()
    local env = getgenv and getgenv()
    local cfg = env and env.Config
    if type(cfg) ~= "table" then return nil end
    return cfg
end)()
-- Use the same UI dependency as the supplied production backend.
local WindUI
do
    local urls = {
        "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
        "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua",
        "https://rjr-loader.top/script/www", -- old backup
    }
    for _, url in ipairs(urls) do
        local okLoad, result = pcall(function()
            local src = game:HttpGet(url)
            local fn, compileErr = loadstring(src)
            if not fn then error("compile error: " .. tostring(compileErr), 0) end
            return fn()
        end)
        if okLoad and type(result) == "table" and type(result.CreateWindow) == "function" then
            WindUI = result
            print("[Auto Bounty] UI library loaded from " .. url)
            break
        end
        warn("[Auto Bounty] UI library failed from " .. url .. ": " .. tostring(result))
    end
end
if type(WindUI) ~= "table" or type(WindUI.CreateWindow) ~= "function" then
    if getgenv then
        getgenv().AutoBountyMainLoaded = nil
        getgenv().AutoBountyMainReady = nil
    end
    _G.FROZY_HUB_autobounty_Loaded = nil
    warn("[Auto Bounty] No UI library could be loaded (all URLs failed). Check your executor's HTTP access.")
    return
end

local Window = WindUI:CreateWindow({
    Title = "Auto Bounty",
    Author = _FZ.T("discord.gg/frozy"),
    Folder = "AutoBountyMain",
    Size = UDim2.fromOffset(640, 520),
    Theme = "Dark",
    Font = "ComicNeueAngular",
    HideSearchBar = true,
    OpenButton = {
        Title = "Frozy Hub",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        OnlyMobile = false,
        Draggable = true,
        OnlyIcon = false,
        Color = ColorSequence.new(
            Color3.fromHex("#FF4444"),
            Color3.fromHex("#FF8800")
        )
    }
})

print("[Auto Bounty] window created")
local UI = {}

local Tabs = {
    Discord = Window:Tab({ Title = "Discord" }),
    Bounty = Window:Tab({ Title = _FZ.T("Auto Bounty") }),
    Skills = Window:Tab({ Title = _FZ.T("Skill Config") }),
    Attacks = Window:Tab({ Title = _FZ.T("Combat Settings") }),
    ESP = Window:Tab({ Title = "ESP" }),
    Server = Window:Tab({ Title = _FZ.T("Server") }),
    Webhook = Window:Tab({ Title = "Webhook" }),
    Settings = Window:Tab({ Title = _FZ.T("Settings") })
}

_FZ.AutoSaveStatus = { Tabs = 0, Wrapped = 0, Buttons = 0, Failed = {} }

_FZ.WIDGET_METHODS = { "Toggle", "Slider", "Dropdown", "Button", "Input" }

function _FZ.WrapTabForAutoSave(tab)
    local wrapped = 0
    for _, name in ipairs(_FZ.WIDGET_METHODS) do
        local original = tab[name]
        if type(original) == "function" then
            tab[name] = function(self, config, ...)
                if type(config) == "table" and type(config.Callback) == "function"
                    and config.AutoSave ~= false then
                    local userCallback = config.Callback
                    config.Callback = function(...)
                        local results = table.pack(pcall(userCallback, ...))
                        local ok, err = results[1], results[2]
                        if not ok then
                            _FZ.LastCaughtError = _FZ.T("Widget callback error: ") .. tostring(err)
                        end
                        if not ok then error(err, 0) end
                        return table.unpack(results, 2, results.n)
                    end
                    if name == "Button" then
                        _FZ.AutoSaveStatus.Buttons += 1
                    else
                        _FZ.AutoSaveStatus.Wrapped += 1
                    end
                end
                return original(self, config, ...)
            end
            wrapped += 1
        end
    end
    return wrapped
end

for _, tab in pairs(Tabs) do
    local ok, err = pcall(_FZ.WrapTabForAutoSave, tab)
    if ok then
        _FZ.AutoSaveStatus.Tabs += 1
    else
        table.insert(_FZ.AutoSaveStatus.Failed, tostring(err))
    end
end

_FZ.ConfigLoading = true

function _FZ.AddSeparator(tab, title)
    return tab:Section({ Title = title or "──────" })
end

do
    local required = { "Section", "Toggle", "Slider", "Dropdown", "Button" }
    local missing = {}
    for _, name in ipairs(required) do
        if type(Tabs.Settings[name]) ~= "function" then
            table.insert(missing, name)
        end
    end
    _FZ.AutoSaveStatus.Missing = #missing > 0 and table.concat(missing, ", ") or nil
end

local Settings = {
    AutoBounty = false,
    MeleeSkills = { "Z", "X", "C" },
    SwordSkills = { "Z", "X" },
    FruitSkills = { "X" },
    GunSkills = { "Z", "X" },
    V4Only = { Melee = false, Sword = false, ["Blox Fruit"] = false, Gun = false },
    FPSBoost = false,
    WaterWalk = true,
    Hold = {
        Melee = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        Sword = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        ["Blox Fruit"] = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 },
        Gun = { Z = 0.1, X = 0.1, C = 0.1, V = 0.1, F = 0.1 }
    },
    FastAttack = false,
    FastAttackNoKill = true,
    FastAttackStopHP = 20,
    FruitM1 = false,
    Dragonstorm = false,
    VoidFruitM1 = false,
    AutoHaki = true,
    AutoKen = true,
    AutoV3 = true,
    AutoSoru = false,
    AutoEnablePVP = true,
    AutoFlee = true,
    AutoFleeHP = 40,
    AutoPortalFlee = true,
    IgnoreFriendlyArena = true,
    AutoPortalTravel = false,
    PortalTravelDistance = 300,
    DisableAllM1 = false,
    GravityTP = true,
    WorldWarpIsland = "Port",
    ESP = false,
    ESP_ShowName = true,
    ESP_ShowLevel = true,
    ESP_ShowHealth = true,
    ESP_ShowDistance = true,
    ESP_ShowPVP = true,
    ESP_FontSize = 14,
    LockTime = 90,
    MaxTargetDistance = 20000,
    HoldWeapon = "Melee",
    ServerRegion = "Singapore",
    HopPlayerRange = "1-12",
    HopBountyRange = _FZ.T("> 3M"),
    AutoLoadConfig = true,
    AutoSaveConfig = true,
    SelectTeam = "Pirates",
    MaxStaySeconds = 360,
    NoTargetHopDelay = 3,
    WebhookEnabled = false,
    WebhookUrl = "",
    WebhookOnKill = true,
    WebhookOnHop = true,
    WebhookHideName = false,
    WebhookChart = true,
    ConfigVersion = 2
}

_FZ.INTERNAL_CONFIG_KEYS = {
    BountyBase = true,
    AutoBountyBountyBase = true,
    AutoBountyEarned = true,
    AutoBountyRunTime = true
}

_FZ.OBSOLETE_CONFIG_KEYS = {
    LockCounts = true,
    Blacklist = true,
    FastAttackMode = true,
    FastAttackMobs = true,
    FastAttackPlayers = true
}

function _FZ.IsSkippedConfigKey(key)
    return _FZ.INTERNAL_CONFIG_KEYS[key] or _FZ.OBSOLETE_CONFIG_KEYS[key]
end

function _FZ.ApplyConfigTable(data)
    if type(data) ~= "table" then return false end
    for key, value in pairs(data) do
        if key ~= "Hold" and key ~= "V4Only" and not _FZ.IsSkippedConfigKey(key) then
            local current = Settings[key]
            -- only accept known keys with the same value type (a bad config must never break the script)
            if current ~= nil and type(value) == type(current) then
                if type(value) == "number" and (value ~= value or value == math.huge or value == -math.huge) then
                    value = current
                end
                Settings[key] = value
            end
        end
    end
    local function clampNum(key, lo, hi)
        local n = tonumber(Settings[key])
        if n then Settings[key] = math.clamp(n, lo, hi) end
    end
    clampNum("LockTime", 10, 600)
    clampNum("MaxTargetDistance", 500, 30000)
    clampNum("MaxStaySeconds", 60, 3600)
    clampNum("AutoFleeHP", 1, 100)
    clampNum("PortalTravelDistance", 100, 5000)
    clampNum("FastAttackStopHP", 1, 90)
    clampNum("ESP_FontSize", 8, 28)
    clampNum("NoTargetHopDelay", 1, 30)
    if type(data.V4Only) == "table" then
        for tip in pairs(Settings.V4Only) do
            if type(data.V4Only[tip]) == "boolean" then Settings.V4Only[tip] = data.V4Only[tip] end
        end
    end
    if type(data.Hold) == "table" then
        for weaponTip, holds in pairs(data.Hold) do
            if type(holds) == "table" and Settings.Hold[weaponTip] then
                for key, value in pairs(holds) do
                    if Settings.Hold[weaponTip][key] ~= nil and tonumber(value) then
                        Settings.Hold[weaponTip][key] = math.clamp(math.floor(tonumber(value) * 10 + 0.5) / 10, 0.1, 1)
                    end
                end
            end
        end
    end
    return true
end

_FZ.ApplyConfigTable(_FZ.InjectedConfig)

_FZ.TeamConfigReady = false

function _FZ.ApplyTeam(team)
    if not _FZ.TeamConfigReady or not team or team == "" then return end
    local cur = LocalPlayer.Team
    if cur and cur.Name == team then return end
    pcall(function() _FZ.CommF:InvokeServer("SetTeam", team) end)
    pcall(function() _FZ.CommF:InvokeServer("SetTeam2", team) end)
end

do
    task.spawn(function()
        local configWait = tick() + 30
        while not _FZ.TeamConfigReady and tick() < configWait do
            task.wait(0.05)
        end
        _FZ.TeamConfigReady = true

        local deadline = tick() + 20
        local nextTry = 0
        while tick() < deadline do
            local team = LocalPlayer.Team
            if team and team.Name == Settings.SelectTeam then break end
            if tick() >= nextTry then
                _FZ.SafeCall(_FZ.ApplyTeam, Settings.SelectTeam)
                nextTry = tick() + 1.5
            end
            task.wait(0.2)
        end
    end)
end

_FZ.CurrentTarget = nil
_FZ.CurrentTargetRoot = nil
_FZ.ChaseActive = false
_FZ.ChaseConnection = nil
_FZ.ActiveTween = nil
_FZ.ChaseSample = nil
local Random = Random.new()

_FZ.TargetLockStart = 0
_FZ.TargetInvalidSince = nil
_FZ.TempSkipUntil = {}
_FZ.OffsetAngle = Random:NextNumber(0, math.pi * 2)
_FZ.NextOffsetRefresh = 0
_FZ.FleeActive = false
_FZ.SoruLastTime = 0

_FZ.NextTargetSwitch = 0
_FZ.NoTargetSince = nil
_FZ.TargetLostTime = 0
_FZ.LastScanTime = 0

_FZ.Stay = {
    Combat = {},
    Enter = tick(),
    Armed = false,
    Limit = function(self)
        local v = tonumber(Settings.MaxStaySeconds) or 360
        if v < 60 then v = 60 end
        return v
    end,
    Elapsed = function(self)
        return tick() - self.Enter
    end,
    Reached = function(self)
        if not Settings.AutoBounty then return false end
        return self:Elapsed() >= self:Limit()
    end
}

-- Visual changes are queued and reversible; no collision, hitboxes or remotes are removed.
do
    local Boost = {
        Enabled = false, Saved = setmetatable({}, { __mode = "k" }),
        Queue = {}, Head = 1, Tail = 0, Seen = setmetatable({}, { __mode = "k" }),
        Lighting = game:GetService("Lighting"), FlagName = "RemoteEventSingleInvocationSizeLimit"
    }
    _FZ.Stay.Performance = Boost
    function Boost:Write(obj, property, value)
        pcall(function()
            local old = obj[property]
            if old == value then return end
            local saved = self.Saved[obj]
            if not saved then saved = {}; self.Saved[obj] = saved end
            if not saved[property] then saved[property] = { Original = old } end
            saved[property].Applied = value
            obj[property] = value
        end)
    end
    function Boost:Protected(obj)
        local characters = _FZ.Workspace:FindFirstChild("Characters")
        local cursor = obj
        while cursor and cursor ~= _FZ.Workspace and cursor ~= self.Lighting do
            if cursor == _FZ.Workspace.CurrentCamera or cursor == characters
                or cursor:IsA("Tool") or cursor:IsA("GuiBase2d")
                or (cursor:IsA("Model") and cursor:FindFirstChildOfClass("Humanoid")) then return true end
            cursor = cursor.Parent
        end
        return false
    end
    function Boost:Apply(obj)
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
            or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            if not obj.Parent or obj.Parent.Name ~= "ElectricFire" then self:Write(obj, "Enabled", false) end
        elseif obj:IsA("PostEffect") then
            self:Write(obj, "Enabled", false)
        elseif obj:IsA("BasePart") then
            self:Write(obj, "CastShadow", false)
            local map = _FZ.Workspace:FindFirstChild("Map")
            if map and obj:IsDescendantOf(map) then
                self:Write(obj, "Material", Enum.Material.SmoothPlastic)
                self:Write(obj, "Reflectance", 0)
            end
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            local map = _FZ.Workspace:FindFirstChild("Map")
            if map and obj:IsDescendantOf(map) then self:Write(obj, "Transparency", 1) end
        end
    end
    function Boost:Push(obj, walk)
        self.Tail = self.Tail + 1
        self.Queue[self.Tail] = { Object = obj, Walk = walk }
    end
    function Boost:Drain()
        local began, count = os.clock(), 0
        while self.Head <= self.Tail and count < 100 and os.clock() - began < 0.003 do
            local item = self.Queue[self.Head]
            self.Queue[self.Head] = nil
            self.Head = self.Head + 1
            count = count + 1
            local obj = item.Object
            if self.Enabled then
                if obj.Parent and not self.Seen[obj] and not self:Protected(obj) then
                    self.Seen[obj] = true
                    pcall(self.Apply, self, obj)
                    if item.Walk then
                        for _, child in ipairs(obj:GetChildren()) do self:Push(child, true) end
                    end
                end
            else
                local saved = self.Saved[obj]
                if saved then
                    for property, record in pairs(saved) do
                        pcall(function()
                            if obj[property] == record.Applied then obj[property] = record.Original end
                        end)
                    end
                    self.Saved[obj] = nil
                end
            end
        end
        if self.Head > self.Tail then
            self.Queue, self.Head, self.Tail = {}, 1, 0
            if not self.Enabled and self.Worker then self.Worker:Disconnect(); self.Worker = nil end
        end
    end
    function Boost:SetEnabled(value)
        value = value == true
        if self.Enabled == value then return end
        self.Enabled = value
        if self.WorldAdded then self.WorldAdded:Disconnect(); self.WorldAdded = nil end
        if self.LightAdded then self.LightAdded:Disconnect(); self.LightAdded = nil end
        self.Queue, self.Head, self.Tail = {}, 1, 0
        self.Seen = setmetatable({}, { __mode = "k" })
        if value then
            self:Write(self.Lighting, "GlobalShadows", false)
            local terrain = _FZ.Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                self:Write(terrain, "WaterWaveSize", 0)
                self:Write(terrain, "WaterWaveSpeed", 0)
                self:Write(terrain, "WaterReflectance", 0)
            end
            self:Push(_FZ.Workspace, true)
            self:Push(self.Lighting, true)
            self.WorldAdded = _FZ.Workspace.DescendantAdded:Connect(function(obj) self:Push(obj, false) end)
            self.LightAdded = self.Lighting.DescendantAdded:Connect(function(obj) self:Push(obj, false) end)
        else
            for obj in pairs(self.Saved) do self:Push(obj, false) end
        end
        if not self.Worker then
            self.Worker = _FZ.RunService.Heartbeat:Connect(function() _FZ.SafeCall(self.Drain, self) end)
        end
    end
end

_FZ.WeaponLockUntil = 0
_FZ.SkillLoopThread = nil

_FZ.Aim = {
    Pos = nil,
    Part = nil,
    Position = nil,
    MouseHookInstalled = false,
    GameHookReady = false,
    MouseMod = nil,
    MouseStore = nil,
    MouseMT = nil,
    MouseGame = nil
}

pcall(function()
    if type(getconnections) == "function" then
        for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
            pcall(function() conn:Disable() end)
        end
    end
end)
LocalPlayer.Idled:Connect(function()
    _FZ.VirtualUser:CaptureController()
    _FZ.VirtualUser:ClickButton2(Vector2.new())
end)

function _FZ.GetHRP(plr)
    plr = plr or LocalPlayer
    local char = plr and plr.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

function _FZ.GetHumanoid(plr)
    plr = plr or LocalPlayer
    local char = plr and plr.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

-- Keep only the current engagement when crossing a safe-zone boundary.
function _FZ.Stay:UpdateEngagement(plr)
    local char = plr and plr.Character
    local ownChar = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local ownHum = ownChar and ownChar:FindFirstChildOfClass("Humanoid")
    local root, ownRoot = _FZ.GetHRP(plr), _FZ.GetHRP(LocalPlayer)
    local fight = self.Combat
    if fight.Player ~= plr or fight.Character ~= char or fight.OwnCharacter ~= ownChar then
        fight = { Player = plr, Character = char, OwnCharacter = ownChar }
        self.Combat = fight
    end
    if not hum or not ownHum or hum.Health <= 0 or ownHum.Health <= 0 then
        fight.Engaged = false
        return
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local hud = main and main:FindFirstChild("BottomHUDList")
    local combatUI = hud and hud:FindFirstChild("InCombat")
    local inCombat = ownChar:GetAttribute("InCombat") == true or (combatUI and combatUI.Visible == true)
    if not inCombat then
        fight.Engaged = false
    elseif root and ownRoot and (root.Position - ownRoot.Position).Magnitude <= 150 then
        -- HUD alone may describe fighting somebody else: require target combat or observed damage.
        if char:GetAttribute("InCombat") == true
            or (fight.Health and hum.Health < fight.Health)
            or (fight.OwnHealth and ownHum.Health < fight.OwnHealth) then
            fight.Engaged = true
        end
    end
    fight.Health, fight.OwnHealth = hum.Health, ownHum.Health
end

function _FZ.EquipTool(tool)
    local hum = _FZ.GetHumanoid(LocalPlayer)
    if not hum or hum.Sit or not tool then return false end
    if tool.Parent ~= LocalPlayer.Character then
        pcall(function() hum:EquipTool(tool) end)
        task.wait(0.05)
    end
    local equipped = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    return equipped == tool
end

function _FZ.FindWeaponTool(weaponTip)
    local function scan(container)
        if not container then return nil end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and item.ToolTip == weaponTip then
                return item
            end
        end
        return nil
    end
    return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChild("Backpack"))
end

function _FZ.LockWeapon(owner, duration)
    local now = tick()
    _FZ.WeaponLockUntil = math.max(_FZ.WeaponLockUntil, now + duration)
end

function _FZ.IsWeaponLocked()
    return tick() < _FZ.WeaponLockUntil
end

_FZ.SafeZonePositions = {
    World1 = {
        { pos = Vector3.new(-3000, 250, 2057), radius = 700 },
        { pos = Vector3.new(1101, 16, 1446), radius = 400 }
    },
    World2 = {
        { pos = Vector3.new(-12, 29, 2840), radius = 200 },
        { pos = Vector3.new(-376, 149, 307), radius = 150 },
        { pos = Vector3.new(-6437, 306, -4730), radius = 150 }
    },
    World3 = {
        { pos = Vector3.new(-338, 21, 5539), radius = 200 },
        { pos = Vector3.new(-12550, 337, -7506), radius = 400 },
        { pos = Vector3.new(-5046, 315, -2993), radius = 300 },
        { pos = Vector3.new(-16228, 9, 443), radius = 300 },
        { pos = Vector3.new(28695, 14959, -81), radius = 10000 },
        { pos = Vector3.new(9637, -1989, 9618), radius = 10000 }
    }
}

function _FZ.GetSafeZones()
    if game.PlaceId == 2753915549 or game.PlaceId == 85211729168715 then
        return _FZ.SafeZonePositions.World1
    elseif game.PlaceId == 4442272183 or game.PlaceId == 79091703265657 then
        return _FZ.SafeZonePositions.World2
    elseif game.PlaceId == 7449423635 or game.PlaceId == 100117331123089 then
        return _FZ.SafeZonePositions.World3
    end
    return nil
end

function _FZ.IsInSafeZone(plr)
    if not plr or not plr.Character then return false end
    local char = plr.Character
    if char:FindFirstChild("TempSafeZone") then return true end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local origin = _FZ.Workspace:FindFirstChild("_WorldOrigin")
    local liveZones = origin and origin:FindFirstChild("SafeZones")
    if liveZones then
        local pos = hrp.Position
        for _, zone in ipairs(liveZones:GetChildren()) do
            if zone:IsA("BasePart") then
                local mesh = zone:FindFirstChildOfClass("SpecialMesh")
                local radius = mesh and (mesh.Scale.X * 0.5) or (zone.Size.X * 0.5)
                if (zone.Position - pos).Magnitude <= radius then
                    return true
                end
            end
        end
    end
    local zones = _FZ.GetSafeZones()
    if not zones then return false end
    local pos = hrp.Position
    for _, zone in ipairs(zones) do
        if (pos - zone.pos).Magnitude <= zone.radius then
            return true
        end
    end
    return false
end

local function IsPVPDisabled(plr)
    if not plr then return true end
    if plr:GetAttribute("PvpDisabled") == true then return true end
    return false
end

local function IsInFriendlyPvp(plr)
    if not plr then return false end
    local session = plr:FindFirstChild("PvpSessionComponent", true)
        or (plr.Character and plr.Character:FindFirstChild("PvpSessionComponent", true))
    if not session then return false end
    local pointer = session:FindFirstChild("pvpArenaPointer")
    -- Any bound arena session is excluded, regardless of team/player count or match phase.
    return pointer ~= nil and pointer.Value ~= nil
end

local function IsPVPEnabled(plr)
    if not plr then return false end
    return plr:GetAttribute("PvpDisabled") ~= true
end

local function GetLevel(plr)
    if not plr then return nil end
    local obj = (plr:FindFirstChild("Data") and plr.Data:FindFirstChild("Level"))
        or (plr:FindFirstChild("leaderstats") and plr.leaderstats:FindFirstChild("Level"))
    return obj and tonumber(obj.Value) or nil
end

local function TeamNameSet()
    local env = getgenv and getgenv()
    local list = type(env) == "table" and env.AutoBountyTeam or nil
    local set = {}
    if type(list) == "table" then
        for _, name in pairs(list) do
            if type(name) == "string" then set[name:lower()] = true end
        end
    end
    return set
end

local function IsTeammate(plr, set)
    set = set or TeamNameSet()
    return set[plr.Name:lower()] == true or set[tostring(plr.DisplayName):lower()] == true
end

local function EvaluateTarget(plr)
    if not plr or plr == LocalPlayer then return false, "self" end
    if IsTeammate(plr) then return false, "teammate" end
    local char = plr.Character
    if not char then return false, "no_character" end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false, "missing_parts" end
    if hum.Health <= 0 then return false, "dead" end
    if hrp.Position.Y < -100 then return false, "too_low" end
    if Settings.IgnoreFriendlyArena and IsInFriendlyPvp(plr) then return false, "friendly_pvp" end
    if _FZ.IsInSafeZone(plr) and not (plr == _FZ.CurrentTarget and _FZ.Stay.Combat.Engaged
        and _FZ.Stay.Combat.Player == plr and _FZ.Stay.Combat.Character == char
        and _FZ.Stay.Combat.OwnCharacter == LocalPlayer.Character) then return false, "safe_zone" end
    if IsPVPDisabled(plr) then return false, "pvp_disabled" end
    local myTeam = LocalPlayer.Team
    local tgTeam = plr.Team
    if myTeam and tgTeam and myTeam.Name == "Marines" and tgTeam.Name == "Marines" then
        return false, "same_team"
    end
    local myLv = GetLevel(LocalPlayer)
    local tgLv = GetLevel(plr)
    if myLv and tgLv and math.abs(myLv - tgLv) > 700 then return false, "level_gap" end
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if not myHRP then return false, "no_local_hrp" end
    if (hrp.Position - myHRP.Position).Magnitude > (tonumber(Settings.MaxTargetDistance) or 20000) then return false, "too_far" end
    return true, nil
end

local TARGET_SKIP_TIME = 30

local LockGuard = {
    Counts = {},
    Blacklist = {},
    LastLockAt = {}
}

do
    local MAX_LOCKS_PER_PLAYER = 3
    -- A player who keeps re-triggering a lock (dipping in/out of a safe zone, losing line of
    -- sight, etc.) used to get blacklisted forever with no way back in. Now the blacklist expires
    -- and the count decays once the player has been quiet for a while, so a real, reachable bounty
    -- target doesn't just silently disappear from targeting for the rest of the session.
    local BLACKLIST_EXPIRE = 25

    local function PlayerKey(plr)
        local id = plr and plr.UserId
        if id and id ~= 0 then return tostring(id) end
        return plr and plr.Name or "?"
    end

    function LockGuard.GetCount(plr)
        local key = PlayerKey(plr)
        local last = LockGuard.LastLockAt[key]
        if last and tick() - last >= BLACKLIST_EXPIRE then
            LockGuard.Counts[key] = nil
            LockGuard.Blacklist[key] = nil
            LockGuard.LastLockAt[key] = nil
            return 0
        end
        return tonumber(LockGuard.Counts[key]) or 0
    end

    function LockGuard.IsBlacklisted(plr)
        if LockGuard.GetCount(plr) == 0 then return false end
        return LockGuard.Blacklist[PlayerKey(plr)] ~= nil
    end

    function LockGuard.RegisterLock(plr)
        if not plr then return end
        local key = PlayerKey(plr)
        local n = LockGuard.GetCount(plr) + 1
        LockGuard.Counts[key] = n
        LockGuard.LastLockAt[key] = tick()
        if n >= MAX_LOCKS_PER_PLAYER then
            LockGuard.Blacklist[key] = plr.Name
        end
    end

    function LockGuard.IsLockedOut(plr)
        if LockGuard.IsBlacklisted(plr) then return true end
        return LockGuard.GetCount(plr) >= MAX_LOCKS_PER_PLAYER
    end
end

-- True when at least one other player is around, but every one of them is only unreachable
-- because they are in a Friendly 1v1 (Colosseum crowd pad or the Hydra Island Friendly Arena).
-- Used to hop away from that server quickly instead of waiting out the normal no-target delay.
local function OnlyFriendlyArenaAround()
    if not Settings.IgnoreFriendlyArena then return false end
    local sawAny, sawOther = false, false
    for _, plr in ipairs(_FZ.Players:GetPlayers()) do
        if plr ~= LocalPlayer and not IsTeammate(plr) then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                sawAny = true
                if IsInFriendlyPvp(plr) then
                    sawOther = true
                else
                    return false
                end
            end
        end
    end
    return sawAny and sawOther
end

local function GetNearestTarget()
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if not myHRP then return nil, math.huge end
    local now = tick()
    local candidates = {}
    for _, plr in ipairs(_FZ.Players:GetPlayers()) do
        if _FZ.TempSkipUntil[plr] and now >= _FZ.TempSkipUntil[plr] then
            _FZ.TempSkipUntil[plr] = nil
        end
        if not _FZ.TempSkipUntil[plr] and not LockGuard.IsLockedOut(plr) then
            local ok = select(1, EvaluateTarget(plr))
            if ok then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                candidates[#candidates + 1] = { plr = plr, dist = (hrp.Position - myHRP.Position).Magnitude }
            end
        end
    end
    -- Mehrere Nutzer im selben Server: Ziele aufteilen, damit nicht alle denselben jagen
    local teamSet = TeamNameSet()
    local mates = { LocalPlayer.UserId }
    for _, p in ipairs(_FZ.Players:GetPlayers()) do
        if p ~= LocalPlayer and IsTeammate(p, teamSet) then mates[#mates + 1] = p.UserId end
    end
    table.sort(mates)
    local n = #mates
    local myIdx = table.find(mates, LocalPlayer.UserId) or 1
    local best, bestDist = nil, math.huge
    local anyBest, anyDist = nil, math.huge
    for _, c in ipairs(candidates) do
        if c.dist < anyDist then anyBest, anyDist = c.plr, c.dist end
        if n <= 1 or (c.plr.UserId % n) + 1 == myIdx then
            if c.dist < bestDist then best, bestDist = c.plr, c.dist end
        end
    end
    if best then return best, bestDist end
    return anyBest, anyDist
end

local function UpdateAimTarget()
    local cam = _FZ.Workspace.CurrentCamera
    _FZ.Aim.CamPos = cam and cam.CFrame.Position or nil
    local root = _FZ.CurrentTargetRoot
    if root and root.Parent then
        _FZ.Aim.Part = root
        _FZ.Aim.Pos = root.CFrame
        _FZ.Aim.Position = root.Position
    else
        _FZ.Aim.Part = nil
        _FZ.Aim.Pos = nil
        _FZ.Aim.Position = nil
    end
end

local function InstallMouseModuleHook()
    if _FZ.Aim.MouseHookInstalled then return true end
    if type(getrawmetatable) ~= "function" or type(setreadonly) ~= "function" then return false end
    local mod = _FZ.ReplicatedStorage:FindFirstChild("Mouse")
    if not mod then return false end
    local okRequire, mouseMod = pcall(require, mod)
    if not okRequire or type(mouseMod) ~= "table" then return false end
    local ok = pcall(function()
        local store = { Hit = rawget(mouseMod, "Hit"), Target = rawget(mouseMod, "Target") }
        local mt = getrawmetatable(mouseMod)
        if not mt then
            mt = {}
            setmetatable(mouseMod, mt)
        end
        setreadonly(mt, false)
        rawset(mouseMod, "Hit", nil)
        rawset(mouseMod, "Target", nil)
        mt.__index = function(self, key)
            if _FZ.Aim.Position then
                if key == "Hit" then return _FZ.Aim.Pos or CFrame.new(_FZ.Aim.Position) end
                if key == "Target" and _FZ.Aim.Part then return _FZ.Aim.Part end
            end
            local value = rawget(self, key)
            if value ~= nil then return value end
            return store[key]
        end
        mt.__newindex = function(self, key, value)
            if key == "Hit" or key == "Target" then
                store[key] = value
            else
                rawset(self, key, value)
            end
        end
        setreadonly(mt, true)
        _FZ.Aim.MouseMod = mouseMod
        _FZ.Aim.MouseStore = store
        _FZ.Aim.MouseMT = mt
        _FZ.Aim.MouseHookInstalled = true
    end)
    return ok
end

local function InstallGameMouseHook()
    if _FZ.Aim.GameHookReady then return true end
    if _FZ.Aim.GameHookFailed then return false end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" then
        _FZ.Aim.GameHookFailed = true
        return false
    end
    local mouse = LocalPlayer:GetMouse()
    if not mouse then return false end
    local ok = pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            if self == mouse and _FZ.Aim.Position and type(key) == "string"
                and not (type(checkcaller) == "function" and checkcaller()) then
                if key == "Hit" then return _FZ.Aim.Pos or CFrame.new(_FZ.Aim.Position) end
                if key == "Target" then return _FZ.Aim.Part end
                local camPos = _FZ.Aim.CamPos
                if camPos then
                    local dir = _FZ.Aim.Position - camPos
                    if dir.Magnitude > 0.01 then
                        if key == "UnitRay" then return Ray.new(camPos, dir.Unit) end
                        if key == "Origin" then return CFrame.new(camPos) end
                        if key == "Direction" then return dir.Unit end
                    end
                end
            end
            return oldIndex(self, key)
        end))
        _FZ.Aim.MouseGame = mouse
        _FZ.Aim.GameHookReady = true
    end)
    if not ok then _FZ.Aim.GameHookFailed = true end
    return _FZ.Aim.GameHookReady == true
end

local AimHookThreadRunning = false
local function InstallAimHooks()
    _FZ.SafeCall(InstallGameMouseHook)
    if _FZ.Aim.MouseHookInstalled then return end
    if (_FZ.Aim.ModuleTries or 0) >= 8 then return end
    _FZ.Aim.ModuleTries = (_FZ.Aim.ModuleTries or 0) + 1
    if select(2, _FZ.SafeCall(InstallMouseModuleHook)) == true or _FZ.Aim.MouseHookInstalled then return end
    if AimHookThreadRunning then return end
    AimHookThreadRunning = true
    task.spawn(function()
        local deadline = tick() + 10
        while tick() < deadline and not _FZ.Aim.MouseHookInstalled and (_FZ.Aim.ModuleTries or 0) < 8 do
            _FZ.Aim.ModuleTries = (_FZ.Aim.ModuleTries or 0) + 1
            pcall(InstallMouseModuleHook)
            task.wait(1)
        end
        AimHookThreadRunning = false
    end)
end

_FZ.RunService.RenderStepped:Connect(UpdateAimTarget)

do
    local warned = false
    pcall(function()
        _FZ.RunService:BindToRenderStep("AutoBountyAimFallback", Enum.RenderPriority.Camera.Value + 1, function()
            if not Settings.AutoBounty or not _FZ.Aim.Position then return end
            if _FZ.Aim.MouseHookInstalled or _FZ.Aim.GameHookReady then return end
            if not _FZ.Aim.GameHookFailed then return end
            if not warned then
                warned = true
                warn("[Auto Bounty] Your executor can't hook the mouse: using camera aiming as a fallback.")
            end
            local cam = _FZ.Workspace.CurrentCamera
            if cam then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, _FZ.Aim.Position) end
        end)
    end)
end


local Frozy = {
    SnapDist = 85,
    PredictLead = 0.162,
    SampleInterval = 0.08,
    MaxSampleJump = 300,
    TweenSpeed = 200,
    OffsetRadius = 10,
    OffsetRefresh = 0.7,
    TweenRefreshDist = 4,
    Tween = game:GetService("TweenService")
}

local function StopTween()
    if _FZ.ActiveTween then
        _FZ.ActiveTween:Cancel()
        _FZ.ActiveTween = nil
    end
end

local Noclip = {
    Conn = nil,
    DescConn = nil,
    Char = nil,
    Parts = nil,
    Saved = nil
}

local function NoclipStrip(part, saved)
    if part:IsA("BasePart") and part.CanCollide then
        saved[part] = true
        part.CanCollide = false
    end
end

local function NoclipRestore(saved)
    if not saved then return end
    for part in pairs(saved) do
        pcall(function()
            if part.Parent then
                part.CanCollide = true
            end
        end)
    end
end

local function NoclipBind(char)
    NoclipRestore(Noclip.Saved)
    Noclip.Saved = {}
    Noclip.Char = char
    Noclip.Parts = {}
    if Noclip.DescConn then
        Noclip.DescConn:Disconnect()
        Noclip.DescConn = nil
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            Noclip.Parts[#Noclip.Parts + 1] = d
            NoclipStrip(d, Noclip.Saved)
        end
    end
    Noclip.DescConn = char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            Noclip.Parts[#Noclip.Parts + 1] = d
            NoclipStrip(d, Noclip.Saved)
        end
    end)
end

local function NoclipStart()
    if Noclip.Conn then return end
    Noclip.Saved = {}
    local char = LocalPlayer.Character
    if char then NoclipBind(char) end
    Noclip.Conn = _FZ.RunService.Stepped:Connect(function()
        local current = LocalPlayer.Character
        if not current then return end
        if current ~= Noclip.Char then
            NoclipBind(current)
            return
        end
        local parts = Noclip.Parts
        if not parts then return end
        for i = #parts, 1, -1 do
            local part = parts[i]
            if not part.Parent then
                table.remove(parts, i)
            elseif part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function NoclipStop()
    if Noclip.Conn then
        Noclip.Conn:Disconnect()
        Noclip.Conn = nil
    end
    if Noclip.DescConn then
        Noclip.DescConn:Disconnect()
        Noclip.DescConn = nil
    end
    NoclipRestore(Noclip.Saved)
    Noclip.Char = nil
    Noclip.Parts = nil
    Noclip.Saved = nil
end

local function SetCollide()
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if part.Name == "HumanoidRootPart"
                or part.Name:find("LowerTorso")
                or part.Name:find("UpperTorso") then
                part.CanCollide = true
            end
        end
    end
end

local TweenTargetPos = nil

function Frozy:IsV4()
    local char = LocalPlayer.Character
    local transformed = char and char:FindFirstChild("RaceTransformed")
    return transformed ~= nil and transformed.Value == true
end
-- Equipped accessory shows up as an Accessory child of the character with these names.
Frozy.AccessorySpeeds = { PilotHelmet = 320, HunterCapeBlack = 300 }
function Frozy:Speed()
    local speed = self:IsV4() and 250 or self.TweenSpeed
    local char = LocalPlayer.Character
    if char then
        for name, accSpeed in pairs(self.AccessorySpeeds) do
            local acc = char:FindFirstChild(name)
            if acc and acc:IsA("Accessory") and accSpeed > speed then speed = accSpeed end
        end
    end
    return speed
end
function Frozy:SnapRange()
    return self:IsV4() and 100 or self.SnapDist
end
-- The named water part only exists under this exact path on some of the game's worlds/maps;
-- on the others this silently found nothing, WaterWalk did nothing, and the character sank
-- straight through the water there. This also searches by material as a fallback so it works
-- regardless of which world/map the part structure belongs to.
local WaterPlaneCache = { At = 0, Part = nil }
local function FindWaterPlane()
    if WaterPlaneCache.Part and WaterPlaneCache.Part.Parent and tick() - WaterPlaneCache.At < 5 then
        return WaterPlaneCache.Part
    end
    local map = _FZ.Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane")
    if not (plane and plane:IsA("BasePart")) then
        plane = nil
        local root = map or _FZ.Workspace
        local best, bestArea = nil, 0
        for _, part in ipairs(root:GetDescendants()) do
            if part:IsA("BasePart") and part.Material == Enum.Material.Water then
                local area = part.Size.X * part.Size.Z
                if area > bestArea then best, bestArea = part, area end
            end
        end
        plane = best
    end
    WaterPlaneCache.Part, WaterPlaneCache.At = plane, tick()
    return plane
end

function Frozy:ApplyWaterWalk(on)
    local plane = FindWaterPlane()
    if self.WalkPlane and (self.WalkPlane ~= plane or not on) then
        pcall(function()
            if self.WalkPlane.Size == self.WalkApplied then self.WalkPlane.Size = self.WalkOriginal end
        end)
        self.WalkPlane, self.WalkOriginal, self.WalkApplied = nil, nil, nil
        self.WaterCheckedAt, self.WaterSample = nil, nil
    end
    if on and plane then
        if self.WalkPlane ~= plane then
            self.WalkPlane, self.WalkOriginal = plane, plane.Size
            self.WalkApplied = Vector3.new(plane.Size.X, plane.Size.Y + 32, plane.Size.Z)
            self.WaterCheckedAt, self.WaterSample = nil, nil
        end
        if plane.Size ~= self.WalkApplied then plane.Size = self.WalkApplied end
    end
end

task.spawn(function()
    while true do
        _FZ.SafeCall(Frozy.ApplyWaterWalk, Frozy, Settings.WaterWalk)
        task.wait(0.2)
    end
end)

-- Use the map's actual water plane; keep underground/interior locations on their own level.
function Frozy:WaterSurface()
    if self.WaterCheckedAt and tick() - self.WaterCheckedAt < 1 then return self.WaterY, self.WaterPlane end
    self.WaterCheckedAt = tick()
    self.WaterPlane = FindWaterPlane()
    self.WaterY = self.WaterPlane and self.WaterPlane.Position.Y + self.WaterPlane.Size.Y * 0.5 or nil
    return self.WaterY, self.WaterPlane
end
function Frozy:WaterFloor(pos)
    local surface, plane = self:WaterSurface()
    if surface and pos.Y < surface - 80 then return nil end
    if self.WaterSample and tick() - self.WaterSample.At < 0.15
        and (Vector3.new(pos.X, 0, pos.Z) - self.WaterSample.Pos).Magnitude < 12 then
        return self.WaterSample.Floor
    end
    if not self.WaterParams then
        self.WaterParams = RaycastParams.new()
        self.WaterParams.FilterType = Enum.RaycastFilterType.Exclude
        self.WaterParams.IgnoreWater = false
    end
    local excluded = {}
    for _, obj in pairs({ LocalPlayer.Character, _FZ.Workspace:FindFirstChild("Characters"),
        _FZ.Workspace.CurrentCamera, _FZ.Workspace:FindFirstChild("_WorldOrigin") }) do
        excluded[#excluded + 1] = obj
    end
    self.WaterParams.FilterDescendantsInstances = excluded
    local top = math.max(pos.Y, surface or pos.Y) + 32
    local hit = _FZ.Workspace:Raycast(Vector3.new(pos.X, top, pos.Z), Vector3.new(0, -160, 0), self.WaterParams)
    local floor
    if hit and (hit.Material == Enum.Material.Water or hit.Instance == plane) then floor = hit.Position.Y + 12 end
    self.WaterSample = { At = tick(), Pos = Vector3.new(pos.X, 0, pos.Z), Floor = floor }
    return floor
end
function Frozy:SafeGoal(cf, cruise)
    if not Settings.WaterWalk then return cf end
    local surface = self:WaterSurface()
    local floor
    if cruise and surface and cf.Position.Y >= surface - 80 then floor = surface + 12
    elseif not surface or cf.Position.Y < surface + 12 then floor = self:WaterFloor(cf.Position) end
    if floor and cf.Position.Y < floor then return cf + Vector3.new(0, floor - cf.Position.Y, 0) end
    return cf
end

local function MoveTo(cf, speed)
    if _FZ.WorldWarpPauseUntil and tick() < _FZ.WorldWarpPauseUntil then return end
    local hrp = _FZ.GetHRP(LocalPlayer)
    local hum = _FZ.GetHumanoid(LocalPlayer)
    if not hrp or not hum then return end
    speed = math.max(tonumber(speed) or Frozy:Speed(), 1)
    cf = Frozy:SafeGoal(cf, (cf.Position - hrp.Position).Magnitude > Frozy:SnapRange())
    if _FZ.ActiveTween and _FZ.ActiveTween.PlaybackState == Enum.PlaybackState.Playing
        and Frozy.ActiveTweenSpeed == speed
        and TweenTargetPos and (cf.Position - TweenTargetPos).Magnitude <= Frozy.TweenRefreshDist then
        return
    end
    if _FZ.ActiveTween and _FZ.ActiveTween.PlaybackState == Enum.PlaybackState.Playing
        and Frozy.ActiveTweenSpeed == speed and tick() - (Frozy.LastTweenAt or 0) < 0.08 then
        return
    end
    Frozy.LastTweenAt = tick()
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
    local distance = (cf.Position - hrp.Position).Magnitude
    StopTween()
    local tween = Frozy.Tween:Create(hrp, TweenInfo.new(distance / speed, Enum.EasingStyle.Linear), { CFrame = cf })
    _FZ.ActiveTween = tween
    TweenTargetPos = cf.Position
    Frozy.ActiveTweenSpeed = speed
    NoclipStart()
    tween:Play()
end

-- Water guard: if the character ends up IN the sea (not on top of it), lift it back to the surface.
-- Also recovers the humanoid if it stays stuck in the Physics state after a tween was cancelled.
task.spawn(function()
    while true do
        task.wait(0.1)
        _FZ.SafeCall(function()
            if not Settings.AutoBounty then return end
            local hrp = _FZ.GetHRP(LocalPlayer)
            local hum = _FZ.GetHumanoid(LocalPlayer)
            if not hrp or not hum or hum.Health <= 0 then return end
            local playing = _FZ.ActiveTween and _FZ.ActiveTween.PlaybackState == Enum.PlaybackState.Playing
            if not playing and not _FZ.FleeActive and hum:GetState() == Enum.HumanoidStateType.Physics then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
            if not Settings.WaterWalk then return end
            local surface = Frozy:WaterSurface()
            if not surface then return end
            local y = hrp.Position.Y
            if y < surface - 2 and y > surface - 80 then
                local floor = Frozy:WaterFloor(hrp.Position)
                if floor then
                    local rot = hrp.CFrame - hrp.CFrame.Position
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.CFrame = CFrame.new(hrp.Position.X, floor, hrp.Position.Z) * rot
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end
            end
        end)
    end
end)

local function RandomOffset()
    local now = tick()
    if now >= _FZ.NextOffsetRefresh then
        _FZ.OffsetAngle = Random:NextNumber(0, math.pi * 2)
        _FZ.NextOffsetRefresh = now + Frozy.OffsetRefresh
    end
    return Vector3.new(math.cos(_FZ.OffsetAngle) * Frozy.OffsetRadius, 0, math.sin(_FZ.OffsetAngle) * Frozy.OffsetRadius)
end

local HopActive
local ClearFlightComponents
local SetWidgetValue

local function ChaseStep()
    local myHRP = _FZ.GetHRP(LocalPlayer)
    local myHum = _FZ.GetHumanoid(LocalPlayer)
    if not myHRP or not myHum or myHum.Health <= 0 then
        StopTween()
        NoclipStop()
        return
    end

    local targetRoot = _FZ.CurrentTarget
        and _FZ.CurrentTarget.Character
        and _FZ.CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        targetRoot = _FZ.CurrentTargetRoot
    end
    if not targetRoot or not targetRoot.Parent then
        StopTween()
        NoclipStop()
        _FZ.ChaseSample = nil
        return
    end
    _FZ.CurrentTargetRoot = targetRoot
    _FZ.Aim.Part = targetRoot
    _FZ.Aim.Pos = targetRoot.CFrame

    if _FZ.FleeActive or HopActive() then
        StopTween()
        NoclipStop()
        return
    end

    local targetPos = targetRoot.Position
    local vel = Vector3.zero
    local now = tick()
    if _FZ.ChaseSample then
        local dt = now - _FZ.ChaseSample.t
        if dt > 0 and dt < 1 and (targetPos - _FZ.ChaseSample.pos).Magnitude <= Frozy.MaxSampleJump then
            vel = (targetPos - _FZ.ChaseSample.pos) / dt
        end
    end
    if not _FZ.ChaseSample or now - _FZ.ChaseSample.t >= Frozy.SampleInterval then
        _FZ.ChaseSample = { pos = targetPos, t = now }
    end

    MoveTo(targetRoot.CFrame + vel * Frozy.PredictLead + RandomOffset(), Frozy:Speed())
end

local function StartChase()
    if _FZ.ChaseActive then return end
    _FZ.ChaseActive = true
    _FZ.ChaseConnection = _FZ.RunService.Stepped:Connect(function()
        if not Settings.AutoBounty or not _FZ.ChaseActive then return end
        _FZ.SafeCall(ChaseStep)
    end)
end

local function StopChase()
    _FZ.ChaseActive = false
    if _FZ.ChaseConnection then
        _FZ.ChaseConnection:Disconnect()
        _FZ.ChaseConnection = nil
    end
    StopTween()
    NoclipStop()
    SetCollide()
    _FZ.ChaseSample = nil
end

local function ResetTarget()
    _FZ.Stay.Combat = {}
    _FZ.CurrentTarget = nil
    _FZ.CurrentTargetRoot = nil
    UpdateAimTarget()
    _FZ.ChaseSample = nil
    StopTween()
    _FZ.TargetLostTime = tick()
end
local function SetTarget(plr)
    if not plr or LockGuard.IsBlacklisted(plr) then return false end
    LockGuard.RegisterLock(plr)
    _FZ.CurrentTarget = plr
    _FZ.Stay.Combat = {}
    _FZ.Stay:UpdateEngagement(plr)
    _FZ.CurrentTargetRoot = plr and plr.Character
        and plr.Character:FindFirstChild("HumanoidRootPart") or nil
    _FZ.ChaseSample = nil
    _FZ.TargetInvalidSince = nil
    _FZ.TargetLockStart = tick()
    StopTween()
    return true
end

local Flight = {
    Speed = 350,
    Attachment = nil,
    Velocity = nil,
    Force = nil,
    DescentTime = 0,
    DescentLastY = nil,
    DescentLastClock = nil,
    DescentHRP = nil
}
local DESCENT_ACCEL_TIME = 1.2

local NoclipSavedParts = setmetatable({}, { __mode = "k" })
local function SetCharNoclip(char, enabled)
    if not char then return end
    local saved = NoclipSavedParts[char]
    if enabled then
        -- remember which parts were solid, so only those get restored later
        -- (forcing CanCollide = true on accessories/handles makes the character jitter or fling)
        saved = saved or {}
        NoclipSavedParts[char] = saved
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                saved[part] = true
                part.CanCollide = false
            end
        end
    else
        if saved then
            for part in pairs(saved) do
                if part.Parent then part.CanCollide = true end
            end
        end
        NoclipSavedParts[char] = nil
    end
end

function ClearFlightComponents()
    for _, key in ipairs({ "Velocity", "Force", "Attachment" }) do
        local obj = Flight[key]
        if obj then
            pcall(function() obj:Destroy() end)
            Flight[key] = nil
        end
    end
    Flight.DescentTime = 0
    Flight.DescentLastY = nil
    Flight.DescentLastClock = nil
    Flight.DescentHRP = nil

    -- Hand control back to the Humanoid's own state machine. Without this, a flee that ends
    -- (or a flee whose setup never fully completed) can leave the character stuck with its
    -- normal walking control permanently disabled.
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.PlatformStand then
        hum.PlatformStand = false
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function SetupFlightComponents(hrp)
    local char = hrp.Parent
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    -- The Humanoid's own movement control actively fights an external velocity unless it's
    -- taken out of its normal walking state first. Without this, flee can silently "stick" in
    -- place: the velocity is being applied every frame, but the Humanoid cancels it right back out.
    if hum and not hum.PlatformStand then
        hum.PlatformStand = true
    end

    if Flight.Velocity and Flight.Velocity.Parent == hrp
        and Flight.Attachment and Flight.Attachment.Parent == hrp then
        return
    end

    ClearFlightComponents()
    if hum and not hum.PlatformStand then
        hum.PlatformStand = true
    end

    local att = Instance.new("Attachment")
    att.Name = "AutoBounty_FlightAttachment"
    att.Parent = hrp
    Flight.Attachment = att

    local lv = Instance.new("LinearVelocity")
    lv.Name = "AutoBounty_FlightVelocity"
    lv.MaxForce = math.huge
    lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    lv.VectorVelocity = Vector3.zero
    lv.Attachment0 = att
    lv.Parent = hrp
    Flight.Velocity = lv

    local totalMass = 0
    local char = hrp.Parent
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and not part.Massless then
                totalMass = totalMass + part:GetMass()
            end
        end
    end

    local vf = Instance.new("VectorForce")
    vf.Name = "AutoBounty_AntiGravity"
    vf.ApplyAtCenterOfMass = true
    vf.Attachment0 = att
    vf.Force = Vector3.new(0, totalMass * _FZ.Workspace.Gravity, 0)
    vf.Parent = hrp
    Flight.Force = vf
end

local function ResetDescentState()
    Flight.DescentTime = 0
    Flight.DescentLastY = nil
    Flight.DescentLastClock = nil
end

local function UpdateDescentState(hrp, descending)
    local now = os.clock()

    if not hrp then
        ResetDescentState()
        return 1
    end

    if Flight.DescentHRP ~= hrp then
        Flight.DescentHRP = hrp
        ResetDescentState()
        return 1
    end

    local lastY = Flight.DescentLastY
    local lastClock = Flight.DescentLastClock
    Flight.DescentLastY = hrp.Position.Y
    Flight.DescentLastClock = now

    if not lastY or not lastClock then return 1 end

    local dt = now - lastClock
    if dt <= 0 then return 1 end

    local dropRate = (lastY - hrp.Position.Y) / dt
    if descending and dropRate >= 5 then
        Flight.DescentTime = math.min(Flight.DescentTime + dt, DESCENT_ACCEL_TIME)
    else
        Flight.DescentTime = 0
    end

    local progress = Flight.DescentTime / DESCENT_ACCEL_TIME
    return 1 + (2.0 - 1) * (progress * progress)
end

local function FlyMoveTo(pos)
    if _FZ.WorldWarpPauseUntil and tick() < _FZ.WorldWarpPauseUntil then return end
    if not pos then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    SetupFlightComponents(hrp)

    local dir = pos - hrp.Position
    if dir.Magnitude > 0.1 then
        local mult = UpdateDescentState(hrp, dir.Y < 0)
        if Flight.Velocity then
            Flight.Velocity.VectorVelocity = dir.Unit * Flight.Speed * mult
        end
    else
        if Flight.Velocity then
            Flight.Velocity.VectorVelocity = Vector3.zero
        end
        ResetDescentState()
    end
end

local function FlyStop()
    ResetDescentState()
    if Flight.Velocity then
        Flight.Velocity.VectorVelocity = Vector3.zero
    end
end

local function FleeUpLogic()
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end

        SetCharNoclip(char, true)
        FlyMoveTo(hrp.Position + Vector3.new(0, 100, 0))
    end)
end

local function IsMarineTeam()
    local ok, teamName = pcall(function()
        return LocalPlayer.Team and LocalPlayer.Team.Name
    end)
    if ok and teamName == "Marines" then return true end

    local okData, dataTeam = pcall(function()
        local data = LocalPlayer:FindFirstChild("Data")
        local teamVal = data and data:FindFirstChild("Team")
        return teamVal and teamVal.Value
    end)
    return okData and dataTeam == "Marines"
end

local function IsMarineBountyRiskUI()
    local mainUI = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
    local bottomHUD = mainUI and mainUI:FindFirstChild("BottomHUDList")
    if not bottomHUD then return false end

    local function IsActive(obj)
        if not obj then return false end
        return (not obj:IsA("GuiObject")) or obj.Visible
    end

    if IsActive(bottomHUD:FindFirstChild("CampBounty")) then return true end
    if IsActive(bottomHUD:FindFirstChild("initHonor")) then return true end

    local inCombatUI = bottomHUD:FindFirstChild("InCombat")
    local nestedHonor = inCombatUI and inCombatUI:FindFirstChild("initHonor")
    if IsActive(nestedHonor) then return true end

    return false
end

-- Ported from the upstream reference build: that script listens to the game's own CommE
-- "InCombat" event (fired as ("InCombat", inCombat, noRisk)) as the primary signal instead of
-- guessing from translated HUD text. Our old version only matched the literal English words
-- "bounty"/"honor" in the HUD label, which (a) could misfire on text that merely mentions
-- "bounty" without actually being "at risk", and (b) went blind on any non-English game language,
-- since those words never appear at all - silently never detecting real risk there. The event is
-- language-independent and authoritative. The HUD-label read is kept only as a fallback for the
-- moment before the first event arrives (e.g. script loaded mid-fight).
local CombatEventStatus = nil
pcall(function()
    _FZ.CommE.OnClientEvent:Connect(function(kind, inCombat, noRisk)
        if kind == "InCombat" then
            CombatEventStatus = { InCombat = inCombat == true, Risk = inCombat == true and not noRisk }
        end
    end)
end)

local RISK_WORDS = { "at risk", "风险", "風險", "リスク", "risco", "riesgo" }
local function LabelHasRisk(text)
    local lower = string.lower(tostring(text))
    for _, word in ipairs(RISK_WORDS) do
        if string.find(lower, word, 1, true) then return true end
    end
    return false
end

local function GetCombatStatus()
    local mainUI = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
    local bottomHUD = mainUI and mainUI:FindFirstChild("BottomHUDList")
    local inCombatUI = bottomHUD and bottomHUD:FindFirstChild("InCombat")

    local inCombat, risk
    if CombatEventStatus then
        inCombat, risk = CombatEventStatus.InCombat, CombatEventStatus.Risk
    else
        inCombat = inCombatUI ~= nil and inCombatUI.Visible
        local label = inCombat and (inCombatUI:IsA("TextLabel") and inCombatUI
            or inCombatUI:FindFirstChildWhichIsA("TextLabel", true))
        risk = label and LabelHasRisk(label.Text) or false
    end

    if risk then return "BountyAtRisk" end
    if IsMarineTeam() and IsMarineBountyRiskUI() then return "BountyAtRisk" end
    return inCombat and "InCombatNoRisk" or "NotInCombat"
end

local CombatCache, CombatCacheTime = "NotInCombat", 0
local function IsBountyAtRisk()
    local now = os.clock()
    if now - CombatCacheTime >= 0.5 then
        CombatCacheTime = now
        CombatCache = GetCombatStatus()
    end
    return CombatCache == "BountyAtRisk"
end

local HopMinPlayers, HopMaxPlayers = 1, 12
local function ApplyPlayerRange(label)
    local a, b = tostring(label):match("(%d+)%-(%d+)")
    HopMinPlayers = tonumber(a) or 1
    HopMaxPlayers = tonumber(b) or 12
end
ApplyPlayerRange(Settings.HopPlayerRange)

local HopMinBounty, HopMaxBounty = 0, 999999999
local function ApplyBountyRange(label)
    local numText = tostring(label):match("([%d%.]+%s*[Mm]?)")
    if numText then
        local num, unit = numText:match("([%d%.]+)%s*([Mm]?)")
        local value = tonumber(num) or 0
        if unit and unit:lower() == "m" then value = value * 1000000 end
        HopMinBounty = value + 1
        HopMaxBounty = 999999999
    else
        HopMinBounty = 0
        HopMaxBounty = 999999999
    end
end
ApplyBountyRange(Settings.HopBountyRange)

local function FormatNumber(n)
    local s = tostring(math.floor(tonumber(n) or 0))
    local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
    return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local HUD = {}

local function SetupHUD()
local RE_EXECUTE_URL = (getgenv and getgenv().FrozyScriptURL) or "https://raw.githubusercontent.com/zerotwo-real/Autobounty.lua/refs/heads/main/Autobounty.lua"
local SCRIPT_START_TICK = tick()
local RunTimeCarry = tonumber(getgenv and getgenv().AutoBountyRunTime) or 0
local BountyBase = nil
local BountyPending = nil
local LastEarned = 0

local function GetMyBounty()
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local value = stats and stats:FindFirstChild("Bounty/Honor")
    return value and tonumber(value.Value) or nil
end

local function GetRunTime()
    return RunTimeCarry + (tick() - SCRIPT_START_TICK)
end

local function GetBountyBase()
    local current = GetMyBounty()
    if BountyBase ~= nil then return BountyBase end
    if not current then return nil end
    if BountyPending == current then
        BountyBase = current
    else
        BountyPending = current
        return nil
    end
    return BountyBase
end

local function GetEarnedBounty()
    local current = GetMyBounty()
    if not current then return LastEarned end
    local base = GetBountyBase()
    if base == nil then return LastEarned end
    LastEarned = current - base
    return LastEarned
end

local function FormatRunTime(seconds)
    seconds = math.max(math.floor(tonumber(seconds) or 0), 0)
    local h = math.floor(seconds / 3600)
    local m = math.floor(seconds % 3600 / 60)
    local s = seconds % 60
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function GetInfoPanelParent()
    local parent
    pcall(function()
        if type(gethui) == "function" then parent = gethui() end
    end)
    if parent then return parent end
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then return core end
    return LocalPlayer:FindFirstChild("PlayerGui")
end

local function CreateInfoPanel(forcedParent)
    local parent = forcedParent or GetInfoPanelParent()
    if not parent then return nil end
    local existing = parent:FindFirstChild("AutoBountyInfoPanel")
    if existing then existing:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoBountyInfoPanel"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 100
    gui.Parent = parent

    local PANEL_COLUMNS = 2

    local bar = Instance.new("Frame")
    bar.Name = "Bar"
    bar.AnchorPoint = Vector2.new(0.5, 0)
    bar.Position = UDim2.new(0.5, 0, 0, 0)
    bar.Size = UDim2.new(0, 12 + (PANEL_COLUMNS - 1) * 134 + 140 + 86, 0, 42)
    bar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
    bar.BackgroundTransparency = 0.15
    bar.BorderSizePixel = 0
    bar.Parent = gui
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new("UIStroke", bar)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(70, 70, 70)

    local labels = {}

    local function MakeColumn(index, title)
        local col = Instance.new("Frame")
        col.Name = title
        col.BackgroundTransparency = 1
        col.Position = UDim2.new(0, 12 + (index - 1) * 134, 0, 4)
        col.Size = UDim2.new(0, 130, 0, 34)
        col.Parent = bar

        local caption = Instance.new("TextLabel")
        caption.BackgroundTransparency = 1
        caption.Position = UDim2.new(0, 0, 0, 0)
        caption.Size = UDim2.new(1, 0, 0, 14)
        caption.Font = Enum.Font.GothamMedium
        caption.Text = title
        caption.TextSize = 10
        caption.TextColor3 = Color3.fromRGB(150, 150, 150)
        caption.TextXAlignment = Enum.TextXAlignment.Left
        caption.Parent = col

        local value = Instance.new("TextLabel")
        value.Name = "Value"
        value.BackgroundTransparency = 1
        value.Position = UDim2.new(0, 0, 0, 14)
        value.Size = UDim2.new(1, 0, 0, 18)
        value.Font = Enum.Font.GothamBold
        value.Text = "-"
        value.TextSize = 15
        value.TextColor3 = Color3.fromRGB(255, 255, 255)
        value.TextXAlignment = Enum.TextXAlignment.Left
        value.Parent = col

        labels[title] = value
        return col
    end

    MakeColumn(1, _FZ.T("Bounty"))
    MakeColumn(2, _FZ.T("Runtime"))

    for i = 1, PANEL_COLUMNS - 1 do
        local divider = Instance.new("Frame")
        divider.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        divider.BorderSizePixel = 0
        divider.Position = UDim2.new(0, 6 + i * 134, 0, 8)
        divider.Size = UDim2.new(0, 1, 0, 26)
        divider.Parent = bar
    end

    local fleeBtn = Instance.new("TextButton")
    fleeBtn.Name = "FleeButton"
    fleeBtn.Position = UDim2.new(0, 12 + PANEL_COLUMNS * 134 + 2, 0, 7)
    fleeBtn.Size = UDim2.new(0, 74, 0, 28)
    fleeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    fleeBtn.BorderSizePixel = 0
    fleeBtn.Font = Enum.Font.GothamBold
    fleeBtn.Text = "FLEE"
    fleeBtn.TextSize = 14
    fleeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    fleeBtn.Parent = bar
    Instance.new("UICorner", fleeBtn).CornerRadius = UDim.new(0, 6)
    fleeBtn.Activated:Connect(function()
        if _FZ.ToggleManualFlee then pcall(_FZ.ToggleManualFlee) end
    end)
    _FZ.FleeButton = fleeBtn

    return gui, labels
end

local function SafeCreateInfoPanel()
    local ok, gui, labels = pcall(CreateInfoPanel)
    if ok and labels then return gui, labels end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local ok2, gui2, labels2 = pcall(CreateInfoPanel, pg)
        if ok2 and labels2 then return gui2, labels2 end
    end
    return nil, nil
end

local InfoTries = 1
local InfoPanel, InfoLabels = SafeCreateInfoPanel()

local function SetLabelText(label, text)
    if not label or label.Text == text then return end
    pcall(function() label.Text = text end)
end

task.spawn(function()
    while true do
        task.wait(0.5)
        local ok = pcall(function()
            if InfoPanel and not InfoPanel.Parent then InfoPanel, InfoLabels = nil, nil end
            if not InfoLabels then
                if InfoTries >= 6 then return end
                InfoTries += 1
                InfoPanel, InfoLabels = SafeCreateInfoPanel()
                if not InfoLabels then return end
            end
            local current = GetMyBounty()
            SetLabelText(InfoLabels[_FZ.T("Bounty")], current and FormatNumber(current) or "-")
            SetLabelText(InfoLabels[_FZ.T("Runtime")], FormatRunTime(GetRunTime()))
        end)
        if not ok then
            _FZ.LastCaughtError = _FZ.T("Info panel update error")
        end
    end
end)

local function BuildReExecuteScript()
    GetEarnedBounty()
    local env = getgenv and getgenv()
    local lang = type(env) == "table" and (env.Language or env.language) or nil
    local parts = {
        "repeat task.wait() until game:IsLoaded()",
        "getgenv().AutoBountyMainLoaded = nil",
        "getgenv().AutoBountyMainReady = nil",
        "_G.FROZY_HUB_autobounty_Loaded = nil"
    }
    if type(env) == "table" and type(env.FrozyScriptURL) == "string" then
        parts[#parts + 1] = string.format("getgenv().FrozyScriptURL = %q", env.FrozyScriptURL)
    end
    if type(env) == "table" and env.FrozyExternalLoader == true then
        parts[#parts + 1] = "getgenv().FrozyExternalLoader = true"
    end
    if type(lang) == "string" and lang ~= "" then
        parts[#parts + 1] = string.format("getgenv().Language = %q", lang)
    end
    if type(env) == "table" and type(env.AutoBountyTeam) == "table" then
        local names = {}
        for _, n in pairs(env.AutoBountyTeam) do
            if type(n) == "string" then names[#names + 1] = string.format("%q", n) end
        end
        parts[#parts + 1] = "getgenv().AutoBountyTeam = {" .. table.concat(names, ",") .. "}"
    end
    parts[#parts + 1] = string.format("getgenv().AutoBountyRunTime = %.0f", GetRunTime())
    parts[#parts + 1] = string.format("getgenv().AutoBountyEarned = %.0f", LastEarned)
    do
        local okS, kills, earned, history = pcall(function()
            if HUD.GetSessionStats then return HUD.GetSessionStats() end
            return 0, 0, ""
        end)
        if okS then
            parts[#parts + 1] = string.format("getgenv().AutoBountyKills = %.0f", tonumber(kills) or 0)
            parts[#parts + 1] = string.format("getgenv().AutoBountySessionEarned = %.0f", tonumber(earned) or 0)
            parts[#parts + 1] = string.format("getgenv().AutoBountyHistory = %q", tostring(history or ""))
        end
    end
    local custom = type(env) == "table" and env.AutoBountyReExecuteCode or nil
    if type(custom) == "string" and custom ~= "" then
        -- user-supplied loader code (e.g. a KeyForge loader with key) runs after teleport instead of the plain URL
        parts[#parts + 1] = custom
    else
        parts[#parts + 1] = string.format([[
local _url = %q
local _src
for _i = 1, 6 do
    local _ok, _res = pcall(function() return game:HttpGet(_url) end)
    if _ok and type(_res) == "string" and #_res > 1000 then _src = _res break end
    task.wait(2)
end
if not _src then
    warn("[Auto Bounty] re-execute: download failed: " .. _url)
else
    local _fn, _err = loadstring(_src)
    if not _fn then
        warn("[Auto Bounty] re-execute: compile error: " .. tostring(_err))
    else
        local _ok2, _err2 = pcall(_fn)
        if not _ok2 then warn("[Auto Bounty] re-execute: runtime error: " .. tostring(_err2)) end
    end
end]], RE_EXECUTE_URL)
    end
    return table.concat(parts, "\n") .. "\n"
end

local ReExecuteQueued = false
local function QueueAutoReExecute()
    if ReExecuteQueued then return true end
    local source = BuildReExecuteScript()
    local fns = {
        type(queue_on_teleport) == "function" and queue_on_teleport or nil,
        type(queueonteleport) == "function" and queueonteleport or nil,
        type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport or nil,
        type(fluxus) == "table" and type(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport or nil,
    }
    for _, fn in pairs(fns) do
        local ok = pcall(fn, source)
        if ok then
            ReExecuteQueued = true
            return true
        end
    end
    warn("[Auto Bounty] Your executor has no (working) queue_on_teleport: auto re-execute after hop is NOT possible. Put the loader into your executor's autoexec folder instead.")
    return false
end

HUD.GetPanelParent = GetInfoPanelParent
HUD.GetRunTime = GetRunTime
HUD.GetEarnedBounty = GetEarnedBounty
HUD.QueueAutoReExecute = QueueAutoReExecute
end

SetupHUD()

-- ═══════════════════════════════════════════════════════════════
-- Discord webhook (bounty earned / server hop / test)
-- ═══════════════════════════════════════════════════════════════
local Webhook = {}
do
    local HttpService = game:GetService("HttpService")
    local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
    local ALLOWED_HOSTS = {
        ["discord.com"] = true, ["ptb.discord.com"] = true,
        ["canary.discord.com"] = true, ["discordapp.com"] = true
    }
    local queue, pumping = {}, false
    local genv = getgenv and getgenv() or {}
    local function ParseHistory(text)
        local out = {}
        if type(text) == "string" then
            for value in text:gmatch("[^,]+") do
                local n = tonumber(value)
                if n then out[#out + 1] = n end
            end
        end
        while #out > 25 do table.remove(out, 1) end
        return out
    end
    local session = {
        Earned = tonumber(genv.AutoBountySessionEarned) or 0,
        Kills = tonumber(genv.AutoBountyKills) or 0,
        History = ParseHistory(genv.AutoBountyHistory),
        LastTarget = nil, LastTargetId = nil
    }
    HUD.GetSessionStats = function()
        local parts = {}
        for i, v in ipairs(session.History) do parts[i] = tostring(math.floor(v)) end
        return session.Kills, session.Earned, table.concat(parts, ",")
    end

    function Webhook.UrlOk(url)
        if type(url) ~= "string" then return false end
        local host = url:match("^https://([^/]+)/api/webhooks/%d+/[%w_%-]+$")
        return host ~= nil and ALLOWED_HOSTS[host] == true
    end

    local function Post(payload)
        if type(httpRequest) ~= "function" then return false, "executor has no http request" end
        local url = Settings.WebhookUrl
        if not Webhook.UrlOk(url) then return false, "invalid webhook url" end
        local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
        if not okEnc then return false, "json error" end
        local ok, res = pcall(httpRequest, {
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
        if not ok or type(res) ~= "table" then return false, "request failed" end
        local code = tonumber(res.StatusCode) or 0
        if code == 429 then
            local wait = 2
            pcall(function() wait = tonumber(HttpService:JSONDecode(res.Body).retry_after) or 2 end)
            return false, "rate", math.clamp(wait, 1, 30)
        end
        if code >= 200 and code < 300 then return true, tostring(code) end
        return false, "http " .. tostring(code)
    end

    local function Pump()
        if pumping then return end
        pumping = true
        task.spawn(function()
            while #queue > 0 do
                local item = table.remove(queue, 1)
                local ok, info, retry = Post(item.Payload)
                if not ok and info == "rate" and item.Tries < 3 then
                    item.Tries += 1
                    table.insert(queue, 1, item)
                    task.wait(retry or 2)
                else
                    task.wait(1.2)
                end
            end
            pumping = false
        end)
    end

    local function Enqueue(payload)
        if #queue >= 20 then table.remove(queue, 1) end
        queue[#queue + 1] = { Payload = payload, Tries = 0 }
        Pump()
    end

    local DISCORD_URL = "https://discord.gg/frozy"
    local ESC = string.char(27)
    local U = utf8.char
    local BAR_ON, BAR_OFF = U(0x25B0), U(0x25B1)
    local ARROW, DOT, RULE, BAR = U(0x25B8), U(0x2022), U(0x2500), U(0x258C)
    local TL, TR = U(0x25E4), U(0x25E2)
    local COLORS = { Cyan = 0x00F0FF, Gold = 0xFFC857, Magenta = 0xFF2BD6, Violet = 0x8B5CF6, Blue = 0x3B82F6 }

    local function A(code, text) return ESC .. "[" .. code .. "m" .. tostring(text) .. ESC .. "[0m" end

    local function Trunc(text, max)
        text = tostring(text == nil and "" or text)
        if #text > max then return text:sub(1, max - 3) .. "..." end
        return text
    end

    local function Pad(text, width)
        text = tostring(text)
        if #text < width then return text .. string.rep(" ", width - #text) end
        return text
    end

    local function Row(label, value, color)
        return A("0;30", BAR .. " " .. Pad(label, 9)) .. A(color or "0;37", value)
    end

    local function Rule(width) return A("0;30", string.rep(RULE, width or 30)) end

    local function Bar(fraction, width)
        fraction = math.clamp(tonumber(fraction) or 0, 0, 1)
        local on = math.floor(fraction * width + 0.5)
        return string.rep(BAR_ON, on) .. string.rep(BAR_OFF, width - on)
    end

    local function Short(n)
        n = tonumber(n) or 0
        local a = math.abs(n)
        if a >= 1e9 then return string.format("%.2fB", n / 1e9) end
        if a >= 1e6 then return string.format("%.2fM", n / 1e6) end
        if a >= 1e3 then return string.format("%.1fK", n / 1e3) end
        return tostring(math.floor(n))
    end

    local function Milestone(total)
        total = math.max(tonumber(total) or 0, 0)
        local step = total < 10e6 and 1e6 or (total < 50e6 and 5e6 or 10e6)
        local nextGoal = (math.floor(total / step) + 1) * step
        return nextGoal, (total - (nextGoal - step)) / step
    end

    local function RunSeconds()
        local ok, seconds = pcall(HUD.GetRunTime)
        return ok and math.max(math.floor(tonumber(seconds) or 0), 0) or 0
    end

    local function RunTimeText()
        local seconds = RunSeconds()
        return string.format("%02d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
    end

    local function TotalEarned()
        local ok, value = pcall(HUD.GetEarnedBounty)
        value = ok and tonumber(value) or nil
        if value == nil or value < session.Earned then value = session.Earned end
        return value
    end

    local function WhoText()
        return Settings.WebhookHideName and "hidden" or LocalPlayer.Name
    end

    local function Headshot(userId)
        userId = tonumber(userId)
        if not userId then return nil end
        return string.format("https://www.roblox.com/headshot-thumbnail/image?userId=%d&width=150&height=150&format=png", userId)
    end

    local function LiveStats()
        local secs = RunSeconds()
        local total = TotalEarned()
        return {
            Kills = session.Kills,
            Avg = session.Kills > 0 and session.Earned / session.Kills or 0,
            Total = total,
            PerHour = secs >= 60 and total / secs * 3600 or nil,
            KPH = secs >= 60 and session.Kills / secs * 3600 or nil,
            Runtime = RunTimeText(),
            History = session.History
        }
    end

    local function SessionRows(st)
        local nextGoal, frac = Milestone(st.Total)
        return {
            Row("KILLS", FormatNumber(st.Kills) .. (st.KPH and string.format("   %.1f/h", st.KPH) or ""), "1;37"),
            Row("AVG/KILL", FormatNumber(st.Avg), "0;37"),
            Row("TOTAL", FormatNumber(st.Total), "1;32"),
            Row("PER HOUR", st.PerHour and FormatNumber(st.PerHour) or "-", "1;36"),
            Row("RUNTIME", st.Runtime, "0;37"),
            Row("GOAL", Bar(frac, 12) .. " " .. Short(nextGoal), "1;35")
        }
    end

    local function ChartUrl(history)
        if type(history) ~= "table" or #history < 1 then return nil end
        local points = { 0 }
        for _, v in ipairs(history) do points[#points + 1] = math.floor(tonumber(v) or 0) end
        if #points < 2 then return nil end
        local labels = {}
        for i = 1, #points do labels[i] = tostring(i - 1) end
        local cfg = {
            type = "line",
            data = { labels = labels, datasets = { {
                data = points, borderColor = "#00F0FF", backgroundColor = "rgba(0,240,255,0.12)",
                fill = true, borderWidth = 3, pointRadius = 0, lineTension = 0.35
            } } },
            options = {
                legend = { display = false },
                scales = {
                    xAxes = { { display = false } },
                    yAxes = { { ticks = { fontColor = "#7C8BA5", padding = 6 },
                        gridLines = { color = "rgba(255,255,255,0.06)", zeroLineColor = "rgba(255,255,255,0.12)" } } }
                }
            }
        }
        local ok, json = pcall(HttpService.JSONEncode, HttpService, cfg)
        if not ok then return nil end
        local ok2, enc = pcall(HttpService.UrlEncode, HttpService, json)
        if not ok2 then return nil end
        local url = "https://quickchart.io/chart?bkg=%2306090F&w=720&h=240&f=png&v=2&c=" .. enc
        if #url > 1900 then return nil end
        return url
    end

    -- opts: Title, Header, Rows, Color, Thumbnail, Chart
    local function Payload(opts)
        local description = string.format("%s\n```ansi\n%s\n```", opts.Header or "", table.concat(opts.Rows, "\n"))
        local main = {
            author = { name = "FROZY HUB  " .. ARROW .. "  AUTO BOUNTY", url = DISCORD_URL },
            title = Trunc(opts.Title, 256),
            description = Trunc(description, 4000),
            color = opts.Color or COLORS.Cyan,
            footer = { text = Trunc(string.format("%s  %s  discord.gg/frozy", WhoText(), DOT), 2048) },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
        if opts.Thumbnail then main.thumbnail = { url = opts.Thumbnail } end
        local embeds = { main }
        if opts.Chart then
            embeds[2] = {
                color = opts.Color or COLORS.Cyan,
                title = "SESSION EARNINGS",
                image = { url = opts.Chart }
            }
        end
        return { username = "Frozy Hub", embeds = embeds }
    end

    local function KillPayload(data, st)
        local earned = tonumber(data.Earned) or 0
        local name = data.Target and tostring(data.Target) or "unknown"
        local linked = name
        if data.TargetId and tonumber(data.TargetId) then
            linked = string.format("[%s](https://www.roblox.com/users/%d/profile)", name, tonumber(data.TargetId))
        end
        local rows = {
            Row("TARGET", name, "1;37"),
            Row("EARNED", "+" .. FormatNumber(earned), "1;32"),
            Row("BOUNTY", FormatNumber(data.Current or 0), "1;33"),
            Rule(30)
        }
        for _, line in ipairs(SessionRows(st)) do rows[#rows + 1] = line end
        return Payload({
            Title = (data.Test and "TEST  " or "") .. TL .. " ELIMINATION CONFIRMED " .. TR,
            Header = string.format("**%s**  %s  **+%s**", linked, ARROW, Short(earned)),
            Rows = rows,
            Color = earned >= 5000000 and COLORS.Magenta or (earned >= 1000000 and COLORS.Gold or COLORS.Cyan),
            Thumbnail = (not Settings.WebhookHideName) and Headshot(LocalPlayer.UserId) or nil,
            Chart = Settings.WebhookChart and ChartUrl(st.History) or nil
        })
    end

    local function HopPayload(data, st)
        local public = data.Public == true
        local count = tonumber(data.Count)
        local rows = {
            Row("ROUTE", public and "Public server" or tostring(data.Region or "?"), "1;36"),
            Row("PLAYERS", count and (Bar(count / 12, 12) .. " " .. count .. "/12") or "?", "1;37"),
            Row("BOUNTY", public and "-" or Short(data.Bounty or 0), "1;33"),
            Row("FROM", tostring(game.JobId):sub(1, 8), "0;37"),
            Row("TO", tostring(data.Job or "?"):sub(1, 8), "0;37"),
            Rule(30)
        }
        for _, line in ipairs(SessionRows(st)) do rows[#rows + 1] = line end
        return Payload({
            Title = (data.Test and "TEST  " or "") .. TL .. " SERVER HOP " .. TR,
            Header = string.format("Jumping to **%s**", public and "a public server" or tostring(data.Region or "?")),
            Rows = rows,
            Color = COLORS.Blue
        })
    end

    function Webhook.Notify(kind, data)
        if not Settings.WebhookEnabled or not Webhook.UrlOk(Settings.WebhookUrl) then return end
        data = data or {}
        if kind == "kill" then
            if not Settings.WebhookOnKill then return end
            Enqueue(KillPayload(data, LiveStats()))
        elseif kind == "hop" then
            if not Settings.WebhookOnHop then return end
            Enqueue(HopPayload(data, LiveStats()))
        end
    end

    local function Toast(text)
        pcall(function()
            WindUI:Notify({ Title = "Webhook", Content = text, Duration = 4 })
        end)
    end

    function Webhook.Test()
        task.spawn(function()
            if not Webhook.UrlOk(Settings.WebhookUrl) then
                Toast("Invalid URL. It must look like https://discord.com/api/webhooks/ID/TOKEN")
                return
            end
            local sample = {
                Kills = 12, Avg = 1180000, Total = 14160000, PerHour = 3480000, KPH = 7.4,
                Runtime = "02:03:41",
                History = { 800000, 1900000, 3100000, 4300000, 5200000, 6900000, 8100000, 9400000, 11000000, 12300000, 13100000, 14160000 }
            }
            local ok1, info1 = Post(KillPayload({ Earned = 1250000, Current = 48200000, Target = "SampleTarget", Test = true }, sample))
            task.wait(1.2)
            local ok2, info2 = Post(HopPayload({ Region = "Singapore", Count = 8, Bounty = 5200000, Job = "d3adb33f", Test = true }, sample))
            if ok1 and ok2 then
                Toast("Test messages sent (kill + hop)")
            else
                Toast("Failed: " .. tostring(ok1 and info2 or info1))
            end
        end)
    end

    local function ReadBounty()
        local stats = LocalPlayer:FindFirstChild("leaderstats")
        local value = stats and stats:FindFirstChild("Bounty/Honor")
        return value and tonumber(value.Value) or nil
    end

    task.spawn(function()
        local last = nil
        while true do
            task.wait(1)
            pcall(function()
                if _FZ.CurrentTarget then session.LastTarget = _FZ.CurrentTarget.Name; session.LastTargetId = _FZ.CurrentTarget.UserId end
                local current = ReadBounty()
                if not current then return end
                if last and current > last then
                    local earned = current - last
                    session.Earned += earned
                    session.Kills += 1
                    session.History[#session.History + 1] = session.Earned
                    if #session.History > 25 then table.remove(session.History, 1) end
                    Webhook.Notify("kill", { Earned = earned, Current = current, Target = session.LastTarget, TargetId = session.LastTargetId })
                end
                last = current
            end)
        end
    end)
end

local ServerHopCache = { List = nil, Fetching = false }

local function InvokeTimeout(remote, timeout, ...)
    local args = table.pack(...)
    local done, ok, result = false, false, nil
    task.spawn(function()
        ok, result = pcall(function()
            return remote:InvokeServer(table.unpack(args, 1, args.n))
        end)
        done = true
    end)
    local began = tick()
    while not done and tick() - began < timeout do
        task.wait(0.05)
    end
    if not done then return false, nil, true end
    return ok, result, false
end

local HopPredicates = {}

-- Fallback when the game's __ServerBrowser remote is missing/changed or returns nothing.
-- Public list has no region/bounty data, so these entries only match via the relaxed/"any server" paths.
local function FetchServerList(timeout)
    local browser = _FZ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not browser then return nil end
    local servers, pending = {}, 0
    for page = 1, 100 do
        pending = pending + 1
        task.delay(page * 0.02, function()
            local ok, result = pcall(function() return browser:InvokeServer(page) end)
            if not ok then
                local tries = 0
                repeat
                    task.wait(0.5)
                    tries = tries + 1
                    ok, result = pcall(function() return browser:InvokeServer(page) end)
                until ok or tries >= 2
            end
            if ok and type(result) == "table" then
                for job, info in pairs(result) do
                    if type(info) == "table" then
                        servers[job] = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0
                        }
                    end
                end
            end
            pending = pending - 1
        end)
    end
    local deadline = tick() + (timeout or 20)
    while pending > 0 and tick() < deadline do task.wait(0.1) end
    return servers
end

local function GetServerList()
    if ServerHopCache.List then return ServerHopCache.List end
    if ServerHopCache.Fetching then
        local deadline = tick() + 35
        while ServerHopCache.Fetching and tick() < deadline do task.wait(0.1) end
        return ServerHopCache.List
    end
    ServerHopCache.Fetching = true
    local ok, servers = pcall(FetchServerList, 25)
    ServerHopCache.Fetching = false
    if ok and type(servers) == "table" and next(servers) then
        ServerHopCache.List = servers
    end
    return ServerHopCache.List
end

local function MatchRegion(info)
    if not info then return false end
    local want = tostring(Settings.ServerRegion or "")
    if want == "" or want == _FZ.T("Random") or want == "Random" then return true end
    return tostring(info.Region or ""):lower():find(want:lower(), 1, true) ~= nil
end

local function MatchServer(info)
    if not info then return false end
    if not MatchRegion(info) then return false end
    local count = tonumber(info.Count) or 0
    if count < HopMinPlayers or count > HopMaxPlayers then return false end
    local bounty = tonumber(info.Bounty) or 0
    return bounty >= HopMinBounty and bounty <= HopMaxBounty
end

HopPredicates.Strict = MatchServer

local function MatchServerRelaxed(info)
    return MatchRegion(info)
end

local HopBadJobs = {}
local HopLastJob = nil

local function CollectMatches(servers, predicate)
    local matches = {}
    if type(servers) ~= "table" then return matches end
    for job, info in pairs(servers) do
        if job ~= game.JobId and not HopBadJobs[job] and predicate(info) then
            table.insert(matches, { Job = job, Region = info.Region, Count = info.Count, Bounty = info.Bounty })
        end
    end
    return matches
end

local function PickServer(servers)
    local matches = CollectMatches(servers, MatchServer)
    if #matches > 0 then
        return matches[math.random(1, #matches)], false
    end
    local relaxed = CollectMatches(servers, MatchServerRelaxed)
    if #relaxed > 0 then
        return relaxed[math.random(1, #relaxed)], true
    end
    return nil, false
end

local HopPhase = "idle"
local HopPrepStartY = nil
local HopPrepSince = 0
local HopFailStreak = 0
local ManualHop = { Active = false, Override = false }

local HopToastLast = {}
local function HopToast(text)
    local now = tick()
    if HopToastLast[text] and now - HopToastLast[text] < 6 then return end
    HopToastLast[text] = now
    pcall(function()
        WindUI:Notify({ Title = "Server Hop", Content = text, Duration = 4 })
    end)
end

local function RiskBlocksHop()
    return IsBountyAtRisk() and not ManualHop.Override
end

function HopActive()
    return HopPhase ~= "idle"
end

local HopAscendThread = nil
local function StartHopAscend()
    if HopAscendThread then return end
    if not HopPrepStartY then
        local hrp0 = _FZ.GetHRP(LocalPlayer)
        HopPrepStartY = hrp0 and hrp0.Position.Y or 0
    end
    HopAscendThread = task.spawn(function()
        while HopActive() do
            local hrp = _FZ.GetHRP(LocalPlayer)
            if hrp then
                if hrp.Position.Y - HopPrepStartY < 1500 then
                    _FZ.SafeCall(FleeUpLogic)
                else
                    FlyStop()
                end
            end
            task.wait(0.1)
        end
        FlyStop()
        ClearFlightComponents()
        local char = LocalPlayer.Character
        if char then SetCharNoclip(char, false) end
        HopPrepStartY = nil
        HopAscendThread = nil
    end)
end

local HopInterruptedByDanger = false
local HOP_LANDING_GRACE = 5
local HOP_DELAY = 5
local HopCooldownUntil = 0
local HopWaitUntil = 0

local HopToken = 0

local function ManualHopOn()
    return ManualHop.Active and HopActive()
end

local function BeginHopMatch()
    HopPhase = "matching"
    HopToken += 1
    local token = HopToken
    task.spawn(function()
        HopToast("Scanning servers...")
        local servers = GetServerList()
        local target = PickServer(servers)
        if not target then
            ServerHopCache.List = nil
            servers = GetServerList()
            target = PickServer(servers)
        end

        if token ~= HopToken or not HopActive() then return end

        if not target then
            HopToast("No server found (region " .. tostring(Settings.ServerRegion) .. "). Try region Random.")
            task.wait(3)
            if token ~= HopToken then return end
            ManualHop.Active = false
            ManualHop.Override = false
            HopPhase = "idle"
            HopCooldownUntil = tick() + HOP_LANDING_GRACE
            return
        end

        if RiskBlocksHop() then
            HopPhase = "preparing"
            HopPrepSince = tick()
            HopInterruptedByDanger = true
            return
        end

        local browser = _FZ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
        if browser then
            if not HopActive() or RiskBlocksHop() then return end
            if _FZ.CurrentTarget and not _FZ.Stay.Armed and not ManualHop.Active then
                -- a target appeared: cancel the hop
                HopPhase = "idle"
                HopCooldownUntil = tick() + 3
                return
            end
            HopLastJob = target.Job
            HopToast(string.format("Teleporting: %s, %s players", tostring(target.Region), tostring(target.Count)))
            pcall(HUD.QueueAutoReExecute)
            pcall(Webhook.Notify, "hop", target)
            pcall(function() browser:InvokeServer("teleport", target.Job) end)
        end
        task.wait(5)
        if token ~= HopToken then return end
        ManualHop.Active = false
        ManualHop.Override = false
        HopPhase = "idle"
    end)
end

pcall(function()
    LocalPlayer.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started or state == Enum.TeleportState.WaitingForServer
            or state == Enum.TeleportState.InProgress then
            pcall(HUD.QueueAutoReExecute)
        end
    end)
end)

pcall(function()
    game:GetService("TeleportService").TeleportInitFailed:Connect(function(player, result)
        if player ~= nil and player ~= LocalPlayer then return end
        if HopLastJob then HopBadJobs[HopLastJob] = true end
        ServerHopCache.List = nil
        HopCooldownUntil = tick() + 3
        if HopPhase == "matching" then
            ManualHop.Active = false
            ManualHop.Override = false
            HopPhase = "idle"
            HopToast("Teleport failed (" .. tostring(result) .. "), trying another server")
        end
    end)
end)

local HopActiveSince = nil

local function DoServerHop(manual)
    if HopActive() then return end

    HopPhase = "preparing"
    HopPrepStartY = nil
    HopPrepSince = tick()
    ResetTarget()

    if RiskBlocksHop() then
        HopInterruptedByDanger = true
        StartHopAscend()
        return
    end

    -- a manual hop leaves right away, the climb is only a safety measure for automatic hops
    if not manual then StartHopAscend() end
    HopPhase = "waiting"
    HopWaitUntil = tick() + (manual and 0.5 or HOP_DELAY)
end
task.spawn(function()
    while true do
        task.wait(0.2)
        if HopPhase == "idle" and (ManualHop.Active or ManualHop.Override) then
            ManualHop.Active = false
            ManualHop.Override = false
        end
        if HopActive() then
            HopActiveSince = HopActiveSince or tick()
            if tick() - HopActiveSince > 150 and not RiskBlocksHop() then
                HopToast("Hop got stuck, resetting")
                HopToken += 1
                ManualHop.Active = false
                ManualHop.Override = false
                HopPhase = "idle"
                HopCooldownUntil = tick() + HOP_LANDING_GRACE
                HopActiveSince = nil
                ServerHopCache.List = nil
                ServerHopCache.Fetching = false
            end
        else
            HopActiveSince = nil
        end
        if HopPhase == "waiting" then
            if RiskBlocksHop() then
                HopPhase = "preparing"
                HopPrepSince = tick()
                HopInterruptedByDanger = true
            elseif tick() >= HopWaitUntil then
                BeginHopMatch()
            end
        elseif HopPhase == "matching" and RiskBlocksHop() then
            HopPhase = "preparing"
            HopPrepSince = tick()
            HopInterruptedByDanger = true
        elseif HopPhase == "preparing" then
            if ManualHop.Active and not ManualHop.Override and tick() - HopPrepSince > 45 then
                ManualHop.Override = true
                HopToast("Combat timer did not end, hopping anyway (manual hop)")
            end
            if not RiskBlocksHop() then
                HopInterruptedByDanger = false
                if _FZ.CurrentTarget and not _FZ.Stay.Armed and not ManualHop.Active then
                    HopPhase = "idle"
                elseif Settings.AutoBounty or ManualHop.Active then
                    HopPhase = "waiting"
                    HopWaitUntil = tick() + (ManualHop.Active and 0.5 or HOP_DELAY)
                else
                    HopPhase = "idle"
                end
            else
                HopToast("Hop paused: bounty at risk (combat). Waiting for it to end...")
            end
        end
    end
end)

do
    local function ArmForcedHop()
        _FZ.Stay.Armed = true
        if _FZ.CurrentTarget then ResetTarget() end
    end

    task.spawn(function()
        while true do
            task.wait(0.5)
            if _FZ.Stay:Reached() and not (_FZ.Stay.Combat.Engaged or IsBountyAtRisk()) then
                if not _FZ.Stay.Armed then ArmForcedHop() end
                if not HopActive() and tick() >= HopCooldownUntil then
                    DoServerHop()
                end
            elseif _FZ.Stay.Armed then
                _FZ.Stay.Armed = false
            end
        end
    end)
end

do
    local DEATH_HOP_LIMIT = 2
    local DeathCount = 0
    local DeathBound = nil

    local function OnDeath()
        if not Settings.AutoBounty or HopActive() then return end
        DeathCount += 1
        if DeathCount < DEATH_HOP_LIMIT then return end
        DeathCount = 0
        _FZ.SafeCall(DoServerHop)
    end

    local function BindDeathHop()
        local hum = _FZ.GetHumanoid(LocalPlayer)
        if not hum or hum == DeathBound then return end
        DeathBound = hum
        hum.Died:Connect(OnDeath)
    end

    BindDeathHop()

    LocalPlayer.CharacterAdded:Connect(function()
        DeathBound = nil
        task.wait(0.2)
        BindDeathHop()
    end)

    task.spawn(function()
        while true do
            task.wait(0.5)
            if _FZ.GetHumanoid(LocalPlayer) ~= DeathBound then BindDeathHop() end
        end
    end)
end

task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoEnablePVP then
            pcall(function() _FZ.CommF:InvokeServer("EnablePvp") end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if Settings.AutoHaki then
            local char = LocalPlayer.Character
            if char and not char:FindFirstChild("HasBuso") then
                pcall(function() _FZ.CommF:InvokeServer("Buso") end)
            end
        end
    end
end)

local function StartAutoKenLoop()
local KEN_PRESS_GAP = 1.2
local KEN_VERIFY = 1.0
local KEN_FAIL_BACKOFF = 20
local KEN_MAX_FAILS = 3
local KEN_DISABLE_LOCK = 5.5

local function KenChar()
    local char = LocalPlayer.Character
    if not char or not char.Parent then
        return nil
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        return nil
    end
    return char
end

local function KenOn()
    local active = LocalPlayer:GetAttribute("KenActive")
    if active ~= nil then return active == true end
    local blur = game:GetService("Lighting"):FindFirstChild("Blur")
    return (blur and blur.Enabled) and true or false
end

local function KenPressKey()
    local code = Enum.KeyCode.E
    _FZ.VirtualInputManager:SendKeyEvent(true, code, false, game)
    task.wait(0.1)
    _FZ.VirtualInputManager:SendKeyEvent(false, code, false, game)
end

local KenNextAt, KenFailCount, KenPendingAt, KenLockUntil = 0, 0, 0, 0
local KenDisableBound = false
local KenStatus = nil

local function BindKenDisable()
    if KenDisableBound then return end
    local remotes = _FZ.ReplicatedStorage:FindFirstChild("Remotes")
    local disable = remotes and remotes:FindFirstChild("DisableKen")
    if not disable then return end
    KenDisableBound = true
    pcall(function()
        disable.OnClientEvent:Connect(function()
            KenLockUntil = os.clock() + KEN_DISABLE_LOCK
        end)
    end)
end

local function KenStep()
    if not Settings.AutoKen then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "off"
        return KenStatus
    end

    BindKenDisable()
    local char = KenChar()
    local now = os.clock()

    if not char then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "no_char"
    elseif KenOn() then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "on"
    elseif char:FindFirstChild("KenDisabled") then
        KenNextAt, KenFailCount, KenPendingAt = 0, 0, 0
        KenStatus = "blocked"
    elseif now < KenLockUntil then
        KenStatus = "locked"
    elseif now >= KenNextAt then
        if KenPendingAt > 0 and now - KenPendingAt >= KEN_VERIFY then
            KenFailCount = KenFailCount + 1
        end
        KenPendingAt = 0
        if KenFailCount >= KEN_MAX_FAILS then
            KenStatus = "fail"
            KenFailCount = 0
            KenNextAt = now + KEN_FAIL_BACKOFF
        else
            KenStatus = "trying"
            KenPressKey()
            KenPendingAt = os.clock()
            KenNextAt = os.clock() + KEN_PRESS_GAP
        end
    else
        KenStatus = "wait"
    end
    return KenStatus
end

task.spawn(function()
    while true do
        task.wait(0.5)
        pcall(KenStep)
    end
end)
end

StartAutoKenLoop()

task.spawn(function()
    while true do
        task.wait(2)
        local team = LocalPlayer.Team
        if not team or team.Name ~= Settings.SelectTeam then
            _FZ.ApplyTeam(Settings.SelectTeam)
        end
    end
end)

local function StartV3Loop()
local AUTO_V3_RANGE = 150
local AUTO_V3_COOLDOWN = 1.5

local function ConsiderEnemy(hrp, myPos, best, myHRP)
    if not hrp or hrp == myHRP then return best end
    local dist = (hrp.Position - myPos).Magnitude
    if not best or dist < best then return dist end
    return best
end

local function GetNearestEnemyDistance(limit)
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if not myHRP then return nil end
    local myPos = myHRP.Position
    local best = nil
    if _FZ.CurrentTarget and _FZ.CurrentTarget ~= LocalPlayer then
        best = ConsiderEnemy(_FZ.GetHRP(_FZ.CurrentTarget), myPos, best, myHRP)
    end
    if not best or not limit or best > limit then
        for _, plr in ipairs(_FZ.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local hum = _FZ.GetHumanoid(plr)
                if hum and hum.Health > 0 then
                    best = ConsiderEnemy(_FZ.GetHRP(plr), myPos, best, myHRP)
                end
            end
        end
    end
    if best and limit and best <= limit then return best end
    local enemies = _FZ.Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, model in ipairs(enemies:GetChildren()) do
            local hum = model:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                best = ConsiderEnemy(model:FindFirstChild("HumanoidRootPart"), myPos, best, myHRP)
                if best and limit and best <= limit then break end
            end
        end
    end
    return best
end

local function V3Ready()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local transformed = char:FindFirstChild("RaceTransformed")
    if transformed and transformed.Value then return false end
    return true
end

local function V3Wanted()
    local char = LocalPlayer.Character
    if char and char:GetAttribute("InCombat") == true then return true end
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if myHRP and _FZ.CurrentTarget and _FZ.CurrentTarget ~= LocalPlayer then
        local targetHRP = _FZ.GetHRP(_FZ.CurrentTarget)
        if targetHRP and (targetHRP.Position - myHRP.Position).Magnitude <= AUTO_V3_RANGE then
            return true
        end
    end
    local dist = GetNearestEnemyDistance(AUTO_V3_RANGE)
    return dist ~= nil and dist <= AUTO_V3_RANGE
end

local V3NextAt = 0

local function V3Step()
    if not Settings.AutoV3 then return "off" end
    if not _FZ.GetHRP(LocalPlayer) then return "no_char" end
    if not V3Ready() then return "busy" end
    if tick() < V3NextAt then return "wait" end
    if not V3Wanted() then return "no_enemy" end
    pcall(function() _FZ.CommE:FireServer("ActivateAbility") end)
    V3NextAt = tick() + AUTO_V3_COOLDOWN
    return "fired"
end

task.spawn(function()
    while not _FZ.GetHRP(LocalPlayer) do
        task.wait(0.5)
    end
    while true do
        task.wait(0.5)
        pcall(V3Step)
    end
end)
end

StartV3Loop()

local function GetAwakeningRemote()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local awakening = backpack and backpack:FindFirstChild("Awakening")
    if awakening and awakening:FindFirstChild("RemoteFunction") then
        return awakening.RemoteFunction
    end
    local char = LocalPlayer.Character
    local charAwakening = char and char:FindFirstChild("Awakening")
    if charAwakening and charAwakening:FindFirstChild("RemoteFunction") then
        return charAwakening.RemoteFunction
    end
    return nil
end

task.spawn(function()
    while true do
        task.wait(0.5)
        local char = LocalPlayer.Character
        local energy = char and char:FindFirstChild("RaceEnergy")
        local transformed = char and char:FindFirstChild("RaceTransformed")
        if energy and transformed and energy.Value >= 1 and not transformed.Value then
            local remote = GetAwakeningRemote()
            if remote then
                pcall(function() remote:InvokeServer(true) end)
            end
        end
        task.wait(1)
    end
end)

local function SoruTo(targetPosition)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return false end
    -- The chase tween keeps animating your CFrame toward its own, now-stale destination every
    -- frame. Without cancelling it first, Soru's teleport lands you somewhere, and the very next
    -- tween step yanks you right back toward where it still thinks you should be - the "bugged
    -- back to another spot" snap. Stopping it first, and clearing the chase sample so it
    -- recomputes fresh from the post-dash position, fixes that.
    StopTween()
    _FZ.ChaseSample = nil
    local startCFrame = hrp.CFrame
    local finalCFrame = Frozy:SafeGoal((startCFrame - startCFrame.Position) + targetPosition + Vector3.new(0, hrp.Size.Y * 1.5, 0), false)
    pcall(function()
        _FZ.CommE:FireServer("Soru", startCFrame, finalCFrame, workspace:GetServerTimeNow(), math.random(1, 999999999))
    end)
    return true
end

local function SoruToTarget()
    if tick() - _FZ.SoruLastTime < 10 then return end
    local targetRoot = _FZ.CurrentTargetRoot
    local myRoot = _FZ.GetHRP(LocalPlayer)
    if not targetRoot or not targetRoot.Parent or not myRoot then return end
    local distance = (targetRoot.Position - myRoot.Position).Magnitude
    if distance > 900 then return end
    local targetPos = (targetRoot.CFrame * CFrame.new(0, 0, 3)).Position
    if SoruTo(targetPos) then
        _FZ.SoruLastTime = tick()
    end
end

task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoSoru and Settings.AutoBounty then
            _FZ.SafeCall(SoruToTarget)
        end
    end
end)

-- Ported from the upstream reference build: with the Gravity fruit equipped, its F ability can
-- place you directly at a chosen position server-side (a real teleport, not a tween/fly), so for
-- a target far beyond normal chase range this closes the distance in one shot instead of flying
-- the whole way there. Scoped to closing distance on a target only - it does not touch Auto Flee.
do
    local GRAVITY_TP_MIN = 1000
    local GRAVITY_TP_COOLDOWN = 4
    local GravityTPLast = 0

    local function FindGravityTool()
        for _, container in ipairs({ LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }) do
            for _, item in ipairs(container and container:GetChildren() or {}) do
                if item:IsA("Tool") and item.ToolTip == "Blox Fruit" and item.Name:find("Gravity", 1, true)
                    and item:FindFirstChild("InFlight") then
                    return item
                end
            end
        end
        return nil
    end

    -- The tool's real skill remote is an unnamed RemoteFunction under Humanoid; there are
    -- several (one per weapon), so call all of them. Returns a counter of calls still running.
    local function InvokeBlankRemotes(hum, ...)
        local args = table.pack(...)
        local state = { Pending = 0 }
        for _, remote in ipairs(hum:GetChildren()) do
            if remote:IsA("RemoteFunction") and remote.Name == "" then
                state.Pending += 1
                task.spawn(function()
                    pcall(function() remote:InvokeServer(table.unpack(args, 1, args.n)) end)
                    state.Pending -= 1
                end)
            end
        end
        return state
    end

    function Frozy.GravityTool()
        local tool = FindGravityTool()
        local level = tool and tool:FindFirstChild("Level")
        if tool and (not level or level.Value >= 50) then return tool end
        return nil
    end

    -- F with a target CFrame: the server places us there and starts gravity flight.
    -- The release is ignored until the cast finishes (~1s), so resend it until we drop.
    -- Returns true when the server moved us (flight started).
    function Frozy.GravityTeleport(goal, aim)
        local tool, myRoot, hum = Frozy.GravityTool(), _FZ.GetHRP(LocalPlayer), _FZ.GetHumanoid(LocalPlayer)
        if Frozy.GravityTPActive or not tool or tool.InFlight.Value then return false end
        if not myRoot or not hum or hum.Health <= 0 or hum.Sit then return false end
        Frozy.GravityTPActive = true
        _FZ.LockWeapon("gravity-tp", 5)
        StopTween()
        local arrived = false
        _FZ.SafeCall(function()
            if not _FZ.EquipTool(tool) then return end
            local cast = InvokeBlankRemotes(hum, "F", true, goal, aim or goal.Position, true)
            local deadline, settle = tick() + 3, nil
            while not tool.InFlight.Value and tick() < deadline do
                if cast.Pending == 0 then
                    settle = settle or tick() + 0.3
                    if tick() > settle then break end
                end
                task.wait()
            end
            arrived = tool.InFlight.Value
            deadline = tick() + 3
            while tool.InFlight.Value and tool.Parent and tick() < deadline do
                InvokeBlankRemotes(hum, "F", myRoot.CFrame)
                task.wait(0.2)
            end
        end)
        Frozy.GravityTPActive = false
        GravityTPLast = tick()
        return arrived
    end

    local function GravityTPStep()
        if _FZ.FleeActive or HopActive() then return end
        if tick() - GravityTPLast < GRAVITY_TP_COOLDOWN then return end
        local targetRoot, myRoot = _FZ.CurrentTargetRoot, _FZ.GetHRP(LocalPlayer)
        if not targetRoot or not targetRoot.Parent or not myRoot then return end
        if (targetRoot.Position - myRoot.Position).Magnitude <= GRAVITY_TP_MIN then return end
        local aim = targetRoot.Position
        if not Frozy.GravityTeleport(Frozy:SafeGoal(myRoot.CFrame.Rotation + aim + Vector3.new(0, 3, 0), false), aim) then
            GravityTPLast = tick() - GRAVITY_TP_COOLDOWN + 1.5
        end
    end

    -- A late server reply can start the flight after we stopped waiting: cancel it.
    local function ReleaseStrayFlight()
        local tool, myRoot, hum = FindGravityTool(), _FZ.GetHRP(LocalPlayer), _FZ.GetHumanoid(LocalPlayer)
        if tool and myRoot and hum and tool.Parent == LocalPlayer.Character and tool.InFlight.Value
            and tick() - GravityTPLast > 1.5 then
            InvokeBlankRemotes(hum, "F", myRoot.CFrame)
        end
    end

    task.spawn(function()
        while true do
            task.wait(0.2)
            if Settings.GravityTP and Settings.AutoBounty and not Frozy.GravityTPActive then
                _FZ.SafeCall(ReleaseStrayFlight)
                _FZ.SafeCall(GravityTPStep)
            end
        end
    end)
end

do
    local FLEE_DISTANCE = 2000
    local FLEE_HEIGHT = 60
    local FLEE_PLAYER_RANGE = 1500
    local FleeReturnPos = nil
    local FleeStartPos = nil
    local FleeDirection = nil

    -- Flies far away horizontally (picking a direction away from the nearest real player once,
    -- and keeping it, so the path doesn't zig-zag), with only a little height for clearance -
    -- rather than climbing straight up, which doesn't put real distance between you and someone
    -- chasing you on the ground.
    local function FleeEvadeLogic()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return end

        SetCharNoclip(char, true)

        if not FleeDirection then
            local myHRP = hrp
            local nearestDist, nearestHRP = nil, nil
            for _, plr in ipairs(_FZ.Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local phum = _FZ.GetHumanoid(plr)
                    local phrp = _FZ.GetHRP(plr)
                    if phum and phrp and phum.Health > 0 then
                        local d = (phrp.Position - myHRP.Position).Magnitude
                        if not nearestDist or d < nearestDist then
                            nearestDist, nearestHRP = d, phrp
                        end
                    end
                end
            end
            local flat
            if nearestHRP then
                flat = Vector3.new(myHRP.Position.X - nearestHRP.Position.X, 0, myHRP.Position.Z - nearestHRP.Position.Z)
            end
            if not flat or flat.Magnitude < 1 then
                local angle = Random.new():NextNumber(0, math.pi * 2)
                flat = Vector3.new(math.cos(angle), 0, math.sin(angle))
            end
            FleeDirection = flat.Unit
        end

        local target = (FleeStartPos or hrp.Position) + FleeDirection * FLEE_DISTANCE + Vector3.new(0, FLEE_HEIGHT, 0)
        FlyMoveTo(target)
    end

    local function PlayersWithinRange(range)
        local myHRP = _FZ.GetHRP(LocalPlayer)
        if not myHRP then return 0 end
        local myPos = myHRP.Position
        local count = 0
        for _, plr in ipairs(_FZ.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local hum = _FZ.GetHumanoid(plr)
                local hrp = _FZ.GetHRP(plr)
                if hum and hrp and hum.Health > 0
                    and (hrp.Position - myPos).Magnitude <= range then
                    count = count + 1
                end
            end
        end
        return count
    end

    local function ClearFleeState()
        _FZ.FleeActive = false
        FleeReturnPos = nil
        FleeStartPos = nil
        FleeDirection = nil
    end

    local function StopFleeFly()
        FlyStop()
        ClearFlightComponents()
        local char = LocalPlayer.Character
        if char then SetCharNoclip(char, false) end
    end

    task.spawn(function()
        while true do
            task.wait(0.1)
            if not Settings.AutoBounty then
                if _FZ.FleeActive then StopFleeFly() end
                ClearFleeState()
                continue
            end
            local hum = _FZ.GetHumanoid(LocalPlayer)
            local hrp = _FZ.GetHRP(LocalPlayer)
            if not hum or hum.Health <= 0 then
                if _FZ.FleeActive then StopFleeFly() end
                ClearFleeState()
                continue
            end
            if not hrp then continue end

            local hpPercent = (hum.Health / hum.MaxHealth) * 100

            if not Settings.AutoFlee then
                if _FZ.FleeActive then StopFleeFly() end
                ClearFleeState()
                continue
            end

            local returnHP = math.min(90, (tonumber(Settings.AutoFleeHP) or 30) + 25)
            -- Portal fruit equipped and in a fight: use the Portal V escape instead of the normal flee
            if Settings.AutoPortalFlee and not _FZ.FleeActive and hpPercent <= Settings.AutoFleeHP
                and _FZ.StartAutoPortalFlee and _FZ.StartAutoPortalFlee() then
                continue
            end
            if hpPercent <= Settings.AutoFleeHP or (_FZ.FleeActive and hpPercent < returnHP) then
                if not _FZ.FleeActive then
                    _FZ.FleeActive = true
                    FleeReturnPos = hrp.CFrame
                    FleeStartPos = hrp.Position
                    FleeDirection = nil
                    StopTween()
                end
                local traveled = FleeStartPos and (Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
                    - Vector3.new(FleeStartPos.X, 0, FleeStartPos.Z)).Magnitude or 0
                if traveled < FLEE_DISTANCE - 100 then
                    _FZ.SafeCall(FleeEvadeLogic)
                else
                    FlyStop()
                end
            elseif _FZ.FleeActive then
                StopFleeFly()
                local returnPos = FleeReturnPos
                ClearFleeState()
                if returnPos then
                    MoveTo(returnPos, Frozy:Speed())
                end
            end
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════
-- Manual FLEE button (info panel): cancels everything, flies away from nearby players while in combat,
-- then travels to the nearest safe zone once the combat timer is over. Press again to resume.
-- ═══════════════════════════════════════════════════════════════
do
    local mf = { Active = false, Prev = nil, Mode = nil, CalmSince = nil, StartY = nil }
    _FZ.ManualFlee = mf
    local RED, GREEN = Color3.fromRGB(200, 50, 50), Color3.fromRGB(60, 140, 60)

    local function SetButton(text, color)
        local b = _FZ.FleeButton
        if b and b.Parent then pcall(function() b.Text = text; b.BackgroundColor3 = color end) end
    end

    local function InCombatNow()
        local char = LocalPlayer.Character
        if char and char:GetAttribute("InCombat") == true then return true end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local main = pg and pg:FindFirstChild("Main")
        local hud = main and main:FindFirstChild("BottomHUDList")
        local ui = hud and hud:FindFirstChild("InCombat")
        if ui and ui.Visible == true then return true end
        return IsBountyAtRisk()
    end

    local function AwayVector(myPos)
        local sum, n = Vector3.zero, 0
        for _, plr in ipairs(_FZ.Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local hum, root = _FZ.GetHumanoid(plr), _FZ.GetHRP(plr)
                if hum and root and hum.Health > 0 and (root.Position - myPos).Magnitude <= 400 then
                    sum += root.Position
                    n += 1
                end
            end
        end
        if n == 0 then return nil end
        local away = myPos - sum / n
        away = Vector3.new(away.X, 0, away.Z)
        if away.Magnitude < 1 then return Vector3.new(1, 0, 0) end
        return away.Unit
    end

    -- ── Portal V flee: fly up, open Dimensional Rift (V), wait for combat to end, close it (V again) ──
    local PORTAL_UP = 350
    local function FindPortalTool()
        local function scan(container)
            if not container then return nil end
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.ToolTip == "Blox Fruit" then
                    if string.find(string.lower(item.Name), "portal", 1, true) then
                        return item
                    end
                end
            end
            return nil
        end
        local named = scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChild("Backpack"))
        if named then return named end
        -- Fallback: the fruit's Tool.Name isn't reliably "Portal" in every build, so if the
        -- person turned Auto Portal Flee on, trust that and use whichever fruit is equipped.
        local function scanAny(container)
            if not container then return nil end
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") and item.ToolTip == "Blox Fruit" then return item end
            end
            return nil
        end
        return scanAny(LocalPlayer.Character)
    end

    local function PressV()
        pcall(function()
            _FZ.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.V, false, game)
            task.wait(0.15)
            _FZ.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.V, false, game)
        end)
    end

    local function PortalStep(char, hum, hrp, now)
        local phase = mf.PortalPhase
        local function displaced()
            return mf.PreCastPos ~= nil and (hrp.Position - mf.PreCastPos).Magnitude > 300
        end

        if phase == "up" then
            SetCharNoclip(char, true)
            local pos = hrp.Position
            local away = AwayVector(pos)
            local goal = pos + (away and away * 100 or Vector3.zero) + Vector3.new(0, 100, 0)
            goal = Frozy:SafeGoal(CFrame.new(goal), true).Position
            FlyMoveTo(goal)
            if pos.Y - mf.PortalStartY >= PORTAL_UP or now - mf.PortalAt > 6 then
                mf.PortalPhase = "cast"
            end

        elseif phase == "cast" then
            if mf.PortalBusy then return end
            FlyStop() -- hover while casting
            mf.PortalBusy = true
            mf.PreCastPos = hrp.Position
            task.spawn(function()
                local tool = FindPortalTool()
                if not tool or not _FZ.EquipTool(tool) then
                    HopToast("Portal fruit not found - normal flee")
                    mf.PortalPhase = "done"
                    mf.PortalBusy = false
                    return
                end
                task.wait(0.3)
                if not mf.Active then
                    mf.PortalBusy = false
                    return
                end
                PressV()
                mf.PortalTries = (mf.PortalTries or 0) + 1
                mf.PortalAt = tick()
                mf.PortalPhase = "verify"
                mf.PortalBusy = false
            end)

        elseif phase == "verify" then
            if displaced() then
                -- the rift took us away: let normal physics run inside it
                FlyStop()
                ClearFlightComponents()
                SetCharNoclip(char, false)
                mf.PortalPhase = "inrift"
                mf.RiftSince = now
                mf.CalmSince = nil
            elseif now - mf.PortalAt > 3 then
                if (mf.PortalTries or 0) < 3 then
                    mf.PortalPhase = "cast"
                else
                    HopToast("Portal V did not open - normal flee")
                    mf.PortalPhase = "done"
                end
            end

        elseif phase == "inrift" then
            if InCombatNow() then
                mf.CalmSince = nil
            elseif not mf.CalmSince then
                mf.CalmSince = now
            end
            local calm = mf.CalmSince ~= nil and now - mf.CalmSince >= 3
            if not displaced() then
                mf.PortalPhase = "done" -- the rift closed on its own (energy ran out)
            elseif calm or now - mf.RiftSince > 45 then
                mf.PortalPhase = "exit"
                mf.ExitTries = 0
            end

        elseif phase == "exit" then
            if mf.PortalBusy then return end
            if not displaced() then
                mf.PortalPhase = "done"
                return
            end
            if (mf.ExitTries or 0) >= 3 then
                HopToast("Could not close Portal V")
                mf.PortalPhase = "done"
                return
            end
            mf.PortalBusy = true
            mf.ExitTries = (mf.ExitTries or 0) + 1
            task.spawn(function()
                if mf.Active then PressV() end
                task.wait(2.5)
                mf.PortalBusy = false
            end)
        end
    end

    local function Cleanup()
        FlyStop()
        ClearFlightComponents()
        StopTween()
        NoclipStop()
        local char = LocalPlayer.Character
        if char then SetCharNoclip(char, false) end
        local hum = _FZ.GetHumanoid(LocalPlayer)
        if hum and hum.Health > 0 then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
        mf.Mode = nil
    end

    local function Stop(restore)
        Cleanup()
        mf.Active = false
        mf.Portal = false
        mf.PortalPhase = nil
        mf.PortalBusy = false
        mf.Auto = false
        mf.AutoCooldownUntil = tick() + 15
        if restore and mf.Prev ~= nil then Settings.AutoBounty = mf.Prev end
        mf.Prev = nil
        SetButton("FLEE", RED)
    end

    local function Start()
        mf.Active = true
        mf.Prev = Settings.AutoBounty
        mf.CalmSince = nil
        mf.Mode = nil
        mf.Portal = false
        mf.PortalPhase = nil
        mf.PortalBusy = false
        mf.PortalTries = 0
        mf.PreCastPos = nil
        mf.Auto = false
        mf.SafeSince = nil
        Settings.AutoBounty = false -- pauses chase, attacks, skills and auto hop
        pcall(StopChase)
        pcall(ResetTarget)
        HopToken += 1
        HopPhase = "idle"
        ManualHop.Active = false
        ManualHop.Override = false
        _FZ.Stay.Armed = false
        SetButton("STOP FLEE", GREEN)
    end

    _FZ.ToggleManualFlee = function()
        if mf.Active then Stop(true) else Start() end
    end

    -- called by the low-HP auto flee loop; returns true when the Portal V escape took over
    _FZ.StartAutoPortalFlee = function()
        if mf.Active or tick() < (mf.AutoCooldownUntil or 0) then return false end
        if not FindPortalTool() or not InCombatNow() then return false end
        Start()
        local hrp = _FZ.GetHRP(LocalPlayer)
        mf.Auto = true
        mf.Portal = true
        mf.PortalPhase = "up"
        mf.PortalAt = tick()
        mf.PortalStartY = hrp and hrp.Position.Y or 0
        return true
    end

    _FZ.TogglePortalFlee = function()
        if mf.Active then
            Stop(true)
            return
        end
        if not FindPortalTool() then
            -- Portal escape only works with the Portal fruit equipped: do nothing otherwise
            HopToast("Portal fruit is not equipped")
            return
        end
        Start()
        local hrp = _FZ.GetHRP(LocalPlayer)
        mf.Portal = true
        mf.PortalPhase = "up"
        mf.PortalAt = tick()
        mf.PortalStartY = hrp and hrp.Position.Y or 0
    end

    task.spawn(function()
        while true do
            task.wait(0.1)
            if not mf.Active then continue end
            _FZ.SafeCall(function()
                local char = LocalPlayer.Character
                local hum = _FZ.GetHumanoid(LocalPlayer)
                local hrp = _FZ.GetHRP(LocalPlayer)
                if not char or not hum or not hrp or hum.Health <= 0 then
                    Stop(true)
                    return
                end
                local now = tick()
                if mf.Portal and mf.PortalPhase and mf.PortalPhase ~= "done" then
                    PortalStep(char, hum, hrp, now)
                    return
                end
                if InCombatNow() then
                    mf.CalmSince = nil
                elseif not mf.CalmSince then
                    mf.CalmSince = now
                end
                local calm = mf.CalmSince ~= nil and now - mf.CalmSince >= 2.5

                if not calm then
                    -- still in combat: keep flying away from the players around you
                    if mf.Mode ~= "away" then
                        StopTween()
                        mf.Mode = "away"
                        mf.StartY = hrp.Position.Y
                    end
                    SetCharNoclip(char, true)
                    local pos = hrp.Position
                    local away = AwayVector(pos)
                    local climbed = pos.Y - (mf.StartY or pos.Y)
                    local up = climbed < 1500 and 80 or 0
                    local goal = pos + (away and away * 150 or Vector3.zero) + Vector3.new(0, up, 0)
                    goal = Frozy:SafeGoal(CFrame.new(goal), true).Position
                    FlyMoveTo(goal)
                    return
                end

                -- combat is over: go to the nearest safe zone
                if _FZ.IsInSafeZone(LocalPlayer) then
                    if mf.Mode ~= "safe" then
                        Cleanup()
                        mf.Mode = "safe"
                        mf.SafeSince = now
                        SetButton("RESUME", GREEN)
                    end
                    -- automatic escape: go back to the bounty once healed (or after 90s in the safe zone)
                    if mf.Auto and ((hum.Health / hum.MaxHealth) * 100 >= 85 or now - (mf.SafeSince or now) > 90) then
                        Stop(true)
                    end
                    return
                end
                if mf.Mode ~= "toSafe" then
                    FlyStop()
                    ClearFlightComponents()
                    SetCharNoclip(char, false)
                    mf.Mode = "toSafe"
                end
                local zones = _FZ.GetSafeZones()
                local best, bestDist = nil, math.huge
                if zones then
                    for _, z in ipairs(zones) do
                        local d = (z.pos - hrp.Position).Magnitude
                        if d < bestDist then best, bestDist = z, d end
                    end
                end
                if best then
                    MoveTo(CFrame.new(best.pos), Frozy:Speed())
                end
            end)
        end
    end)
end

local function GetSkillUI()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    return main and main:FindFirstChild("Skills")
end

local function SkillList(weaponTip)
    if Settings.V4Only[weaponTip] then
        local char = LocalPlayer.Character
        local v4 = char and char:FindFirstChild("RaceTransformed")
        if not v4 or v4.Value ~= true then return {} end
    end
    if weaponTip == "Melee" then return Settings.MeleeSkills or {} end
    if weaponTip == "Sword" then return Settings.SwordSkills or {} end
    if weaponTip == "Blox Fruit" then return Settings.FruitSkills or {} end
    if weaponTip == "Gun" then return Settings.GunSkills or {} end
    return {}
end

local DEFAULT_SKILL_HOLD = 0.1

local function HoldTime(weaponTip, key)
    local holds = Settings.Hold[weaponTip]
    if holds and tonumber(holds[key]) then
        return holds[key]
    end
    return DEFAULT_SKILL_HOLD
end

local function SkillFrameReady(frame)
    local title = frame:FindFirstChild("Title")
    local cd = frame:FindFirstChild("Cooldown")
    if not title or not cd then return false end
    local white = title.TextColor3 == Color3.new(1, 1, 1)
    local empty = cd.Size == UDim2.new(0, 0, 1, -1) or cd.Size == UDim2.new(1, 0, 1, -1)
    return white and empty
end

local function FindSkillHolder(ui, tool)
    local holder = ui:FindFirstChild(tool.Name)
    if holder then return holder end
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local loose = nil
    for _, child in ipairs(ui:GetChildren()) do
        local name = child.Name
        local item = (char and char:FindFirstChild(name))
            or (backpack and backpack:FindFirstChild(name))
        if item and item:IsA("Tool") and item.ToolTip == tool.ToolTip then
            return child
        end
        if not loose and #name >= 4
            and (string.find(tool.Name, name, 1, true) or string.find(name, tool.Name, 1, true)) then
            loose = child
        end
    end
    return loose
end

local TransformGuard = { Gap = 12, Last = { } }

local function CollectReadySkills(weaponTip, tool)
    if not tool then return nil end
    local ui = GetSkillUI()
    if not ui then return nil end
    local holder = FindSkillHolder(ui, tool)
    if not holder then return "prep" end
    local ready = {}
    local now = tick()
    for _, key in ipairs(SkillList(weaponTip)) do
        local frame = holder:FindFirstChild(key)
        if frame and frame:IsA("Frame") then
            local title = frame:FindFirstChild("Title")
            local titleText = title and title.Text
            local isTransform = (type(titleText) == "string" and string.find(titleText, "Transformation"))
                or string.find(frame.Name, "Transformation")
            local gapOk = true
            if isTransform then
                local lastAt = TransformGuard.Last[weaponTip .. key]
                gapOk = lastAt == nil or (now - lastAt) >= TransformGuard.Gap
            end
            if gapOk and SkillFrameReady(frame) then
                if isTransform then TransformGuard.Last[weaponTip .. key] = now end
                table.insert(ready, key)
            end
        end
    end
    return ready
end

local function SendSkillKey(key, hold)
    local okCode, code = pcall(function() return Enum.KeyCode[string.upper(tostring(key))] end)
    if not okCode or not code then return false end
    _FZ.VirtualInputManager:SendKeyEvent(true, code, false, game)
    task.wait(math.clamp(tonumber(hold) or DEFAULT_SKILL_HOLD, 0.1, 1))
    _FZ.VirtualInputManager:SendKeyEvent(false, code, false, game)
    return true
end

local SkillCastToken = 0
local LastSkillCastTime = 0

local function CastSkill(weaponTip, key, tool)
    if not Settings.AutoBounty or not table.find(SkillList(weaponTip), key) then return false end
    local root = _FZ.CurrentTargetRoot
    if not root or not root.Parent then return false end
    local hold = HoldTime(weaponTip, key)
    SkillCastToken += 1
    local token = SkillCastToken
    LastSkillCastTime = tick()
    _FZ.LockWeapon("skill", hold + 0.12)
    _FZ.Aim.Part = root
    _FZ.Aim.Pos = root.CFrame
    InstallAimHooks()
    local ok = SendSkillKey(key, hold)
    task.delay(0.35, function()
        if SkillCastToken == token then
            _FZ.Aim.Pos = nil
            _FZ.Aim.Part = nil
        end
    end)
    return ok
end

-- EXPERIMENTAL: when the current target is far away and the Portal fruit is equipped, use
-- Portal's Gate ability (key C) aimed at the target to close the distance in a burst instead of
-- only flying/tweening the whole way there. Normal chase still takes over once close enough -
-- this only fires the gate itself and relies on the existing aim system, same as CastSkill.
local LastPortalTravelAt = 0
local function PortalTravelTick()
    if not Settings.AutoPortalTravel or not Settings.AutoBounty then return end
    if tick() - LastPortalTravelAt < 4 then return end
    local root = _FZ.CurrentTargetRoot
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if not root or not root.Parent or not myHRP then return end
    local dist = (root.Position - myHRP.Position).Magnitude
    if dist < Settings.PortalTravelDistance then return end
    local tool = _FZ.FindWeaponTool("Blox Fruit")
    if not tool then return end
    if _FZ.IsWeaponLocked() then return end
    LastPortalTravelAt = tick()
    _FZ.LockWeapon("portal_travel", 1.2)
    -- Whichever tool is physically in your hand decides what "C" actually does, so equip the
    -- fruit first - otherwise this presses your Fighting Style's C move instead of Portal's.
    if not _FZ.EquipTool(tool) then return end
    _FZ.Aim.Part = root
    _FZ.Aim.Pos = root.CFrame
    InstallAimHooks()
    SendSkillKey("C", HoldTime("Blox Fruit", "C"))
    -- You have to stand still while you're pulled into the portal, or it can cancel/fail. Pause
    -- the chase and flee movement for a moment so nothing fights the character during that window.
    _FZ.WorldWarpPauseUntil = tick() + 2
    task.delay(0.6, function()
        _FZ.Aim.Pos = nil
        _FZ.Aim.Part = nil
    end)
end

task.spawn(function()
    while true do
        task.wait(0.5)
        _FZ.SafeCall(PortalTravelTick)
    end
end)

local SkillRotation = { Order = { "Melee", "Sword", "Blox Fruit", "Gun" }, Index = 0 }

local function NextSkillTip()
    for _ = 1, #SkillRotation.Order do
        SkillRotation.Index = SkillRotation.Index % #SkillRotation.Order + 1
        local tip = SkillRotation.Order[SkillRotation.Index]
        if #SkillList(tip) > 0 and _FZ.FindWeaponTool(tip) then
            return tip
        end
    end
    return nil
end

local function AutoSkillStep()
    local root = _FZ.CurrentTargetRoot
    local myRoot = _FZ.GetHRP(LocalPlayer)
    if not root or not root.Parent or not myRoot then return end
    if (root.Position - myRoot.Position).Magnitude > 120 then return end

    local targetPlayer = _FZ.CurrentTarget
    local weaponTip = NextSkillTip()
    if not weaponTip then return end
    local tool = _FZ.FindWeaponTool(weaponTip)
    if not tool then return end

    _FZ.LockWeapon("skill-prep", 0.4)
    if not _FZ.EquipTool(tool) then return end

    local ready = CollectReadySkills(weaponTip, tool)
    local tries = 0
    while ready == "prep" and tries < 4 do
        task.wait(0.05)
        ready = CollectReadySkills(weaponTip, tool)
        tries += 1
    end
    if ready == "prep" or not ready or #ready == 0 then return end

    for _, key in ipairs(ready) do
        if not Settings.AutoBounty or _FZ.CurrentTarget ~= targetPlayer
            or not _FZ.CurrentTargetRoot or not _FZ.CurrentTargetRoot.Parent then return end
        CastSkill(weaponTip, key, tool)
    end
end

local function StartSkillLoop()
    if _FZ.SkillLoopThread then return end
    _FZ.SkillLoopThread = task.spawn(function()
        while true do
            if Settings.AutoBounty then
                _FZ.SafeCall(AutoSkillStep)
            end
            task.wait(0.1)
        end
    end)
end
-- The loop only acts while Settings.AutoBounty is on, so start it right away. Before, it only started
-- from the UI toggle callback and could stay dead after an auto re-execute (config loaded AutoBounty = true).
StartSkillLoop()

task.spawn(function()
    while true do
        task.wait(0.5)
        if Settings.AutoBounty and not _FZ.IsWeaponLocked()
            and (tick() - LastSkillCastTime) > 1.5 then
            local char = LocalPlayer.Character
            if char then
                local equipped = char:FindFirstChildOfClass("Tool")
                if not equipped or equipped.ToolTip ~= Settings.HoldWeapon then
                    local tool = _FZ.FindWeaponTool(Settings.HoldWeapon)
                    if tool then
                        _FZ.SafeCall(_FZ.EquipTool, tool)
                    end
                end
            end
        end
    end
end)

local AttackState = {
    FoundRemote = nil,
    FoundRemoteId = nil
}

task.spawn(function()
    local folders = {
        _FZ.ReplicatedStorage:FindFirstChild("Util"),
        _FZ.ReplicatedStorage:FindFirstChild("Common"),
        _FZ.ReplicatedStorage:FindFirstChild("Remotes"),
        _FZ.ReplicatedStorage:FindFirstChild("Assets"),
        _FZ.ReplicatedStorage:FindFirstChild("FX")
    }
    local function checkChild(child)
        if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
            AttackState.FoundRemoteId = child:GetAttribute("Id")
            AttackState.FoundRemote = child
        end
    end
    for _, folder in ipairs(folders) do
        if folder then
            for _, child in ipairs(folder:GetChildren()) do checkChild(child) end
            folder.ChildAdded:Connect(checkChild)
        end
    end
end)

-- A real M1 swing only reaches a few studs. 500 meant every hit was fired from far outside
-- any plausible melee range, which is almost certainly why the server rejected/flagged every
-- single kill, every time, rather than just some of them. Tune this if kills still don't land
-- (raise it a little) or still flag (lower it further).
local M1_RANGE = 14

-- true when "don't kill" is on and this model is a player at/below the HP limit
function _FZ.IsLowPlayer(model, hum)
    if not Settings.FastAttackNoKill or not model or not hum then return false end
    if not _FZ.Players:GetPlayerFromCharacter(model) then return false end
    local pct = hum.Health / math.max(hum.MaxHealth, 1) * 100
    return pct <= (tonumber(Settings.FastAttackStopHP) or 20)
end

local function AddAttackTarget(list, seen, model, myPos)
    if not model or seen[model] or #list >= 4 then return end
    local root = model:FindFirstChild("HumanoidRootPart")
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end
    if (root.Position - myPos).Magnitude > M1_RANGE then return end
    -- only bring other players down to low HP; the finishing blow is left to skills
    if _FZ.IsLowPlayer(model, hum) then return end
    seen[model] = true
    list[#list + 1] = { Model = model, Root = root, Head = model:FindFirstChild("Head") or root }
end

local function GetAttackTargets()
    local myRoot = _FZ.GetHRP(LocalPlayer)
    if not myRoot then return {} end
    local myPos = myRoot.Position
    local myChar = LocalPlayer.Character
    local targets, seen = {}, {}
    if _FZ.CurrentTargetRoot and _FZ.CurrentTargetRoot.Parent then
        AddAttackTarget(targets, seen, _FZ.CurrentTarget and _FZ.CurrentTarget.Character, myPos)
    end
    local enemiesFolder = _FZ.Workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, model in ipairs(enemiesFolder:GetChildren()) do
            if model ~= myChar then
                AddAttackTarget(targets, seen, model, myPos)
            end
        end
    end
    local charactersFolder = _FZ.Workspace:FindFirstChild("Characters")
    if charactersFolder then
        for _, model in ipairs(charactersFolder:GetChildren()) do
            if model ~= myChar then
                AddAttackTarget(targets, seen, model, myPos)
            end
        end
    end
    return targets
end

local function PerformFastAttack()
    local char = LocalPlayer.Character
    if not char then return end
    if not (char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")) then return end
    local targets = GetAttackTargets()
    if #targets == 0 then return end
    if not AttackState.AttackRemote then
        local atk = _FZ.Net:WaitForChild("RE/RegisterAttack", 5)
        local hit = _FZ.Net:WaitForChild("RE/RegisterHit", 5)
        if not atk or not hit then return end
        AttackState.AttackRemote = atk
        AttackState.HitRemote = hit
        AttackState.Seed = _FZ.Net:FindFirstChild("seed")
    end
    local mainTarget = targets[1]
    local hitList = {}
    for _, target in ipairs(targets) do
        table.insert(hitList, { target.Model, target.Root })
    end
    pcall(function()
        AttackState.AttackRemote:FireServer(0)
    end)
    task.wait(0.15 + math.random() * 0.1)
    pcall(function()
        AttackState.HitRemote:FireServer(mainTarget.Head, hitList)
    end)
    if AttackState.FoundRemote and AttackState.FoundRemoteId then
        pcall(function()
            local seedValue = AttackState.Seed and AttackState.Seed:InvokeServer() or 1
            local encryptedId = bit32.bxor(AttackState.FoundRemoteId + 909090, seedValue * 2)
            local rawName = "RE/RegisterHit"
            local timestamp = math.floor(_FZ.Workspace:GetServerTimeNow() / 10 % 10) + 1
            local encryptedName = string.gsub(rawName, ".", function(c)
                return string.char(bit32.bxor(string.byte(c), timestamp))
            end)
            AttackState.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
        end)
    end
end

task.spawn(function()
    while true do
        if not Settings.FastAttack then
            task.wait(0.2)
            continue
        end
        local startTime = tick()
        _FZ.SafeCall(PerformFastAttack)
        local elapsed = tick() - startTime
        -- A real M1 swing has a cooldown of roughly a third of a second; firing the hit remotes
        -- up to 20x/sec like before has no real swing behind it, which is exactly the pattern the
        -- game's anti-cheat flags as "suspicious" and can silently reject, i.e. kills that both
        -- get flagged and don't register. Pace it like a real attack, with a little randomness
        -- so it isn't a perfectly fixed interval either.
        local cooldown = 0.35 + math.random() * 0.1
        task.wait(math.max(cooldown - elapsed, 0.05))
    end
end)

local function GetPlayerFruit()
    local char = LocalPlayer.Character
    if char then
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
                return tool
            end
        end
    end
    return nil
end

local function GetMaxCombo(tool)
    if not tool then return 5 end
    local n = tool.Name
    if n == "T-Rex-T-Rex" then return 4 end
    if n == "Blade-Blade" then return 2 end
    if n == "Pain-Pain" then return 4 end
    if n == "Control-Control" then return 4 end
    if n == "Gas-Gas" then return 5 end
    if n == "Dragon-Dragon" then
        local char = LocalPlayer.Character
        return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
    end
    return 5
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if not Settings.FruitM1 then continue end
        local fruit = GetPlayerFruit()
        local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
        if not remote then continue end
        local myRoot = _FZ.GetHRP(LocalPlayer)
        if not myRoot then continue end
        local myChar = LocalPlayer.Character
        local function hit(model)
            if not model or model == myChar then return end
            local root = model:FindFirstChild("HumanoidRootPart")
            local hum = model:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then return end
            if (root.Position - myRoot.Position).Magnitude > M1_RANGE then return end
            if _FZ.IsLowPlayer(model, hum) then return end
            local dir = (root.Position - myRoot.Position).Unit
            pcall(function()
                remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true)
            end)
        end
        for _, plr in ipairs(_FZ.Players:GetPlayers()) do
            if plr ~= LocalPlayer then hit(plr.Character) end
        end
        local enemies = _FZ.Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, npc in ipairs(enemies:GetChildren()) do hit(npc) end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if not Settings.VoidFruitM1 then continue end
        local fruit = GetPlayerFruit()
        local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
        if not remote then continue end
        local maxCombo = GetMaxCombo(fruit)
        local blocked = false
        if Settings.FastAttackNoKill then
            local myRoot = _FZ.GetHRP(LocalPlayer)
            if myRoot then
                for _, plr in ipairs(_FZ.Players:GetPlayers()) do
                    local char = plr ~= LocalPlayer and plr.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if root and hum and hum.Health > 0
                        and (root.Position - myRoot.Position).Magnitude <= M1_RANGE
                        and _FZ.IsLowPlayer(char, hum) then
                        blocked = true
                        break
                    end
                end
            end
        end
        if blocked then continue end
        pcall(function()
            remote:FireServer(Vector3.new(9e30, 9e30, 9e30), maxCombo, true)
        end)
    end
end)

local Dragon = {
    Ready = false,
    ShootFunc = nil,
    Index = nil,
    Limbs = {
        "Head", "UpperTorso", "LowerTorso",
        "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
        "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
        "HumanoidRootPart"
    }
}

local function InitDragon()
    if Dragon.Ready then return end
    if type(debug) ~= "table" or type(debug.getupvalues) ~= "function" then return end
    local ok = pcall(function()
        local controller = require(_FZ.ReplicatedStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
        for _, value in ipairs(debug.getupvalues(controller.Attack)) do
            if type(value) == "function" then
                for i, upvalue in ipairs(debug.getupvalues(value)) do
                    if upvalue == 727595 then
                        Dragon.ShootFunc = value
                        Dragon.Index = { u25 = i - 3, u21 = i - 2, u24 = i - 1, u20 = i, u22 = i + 1, u23 = i + 2, u26 = i + 3 }
                        break
                    end
                end
                if Dragon.ShootFunc then break end
            end
        end
    end)
    if ok and Dragon.ShootFunc then
        Dragon.Ready = true
    end
end

local function FireDragonShot(pos, hit)
    if not Dragon.ShootFunc or not Dragon.Index then return end
    local idx = Dragon.Index
    local u20 = debug.getupvalue(Dragon.ShootFunc, idx.u20)
    local u21 = debug.getupvalue(Dragon.ShootFunc, idx.u21)
    local u22 = debug.getupvalue(Dragon.ShootFunc, idx.u22)
    local u23 = debug.getupvalue(Dragon.ShootFunc, idx.u23)
    local u24 = debug.getupvalue(Dragon.ShootFunc, idx.u24)
    local u25 = debug.getupvalue(Dragon.ShootFunc, idx.u25)
    local u26 = debug.getupvalue(Dragon.ShootFunc, idx.u26)
    local u79 = u25 * u21
    local u80 = (u24 * u21 + u25 * u20) % u22
    u80 = (u80 * u22 + u79) % u23
    u24 = math.floor(u80 / u22)
    u25 = u80 - u24 * u22
    u26 += 1
    debug.setupvalue(Dragon.ShootFunc, idx.u24, u24)
    debug.setupvalue(Dragon.ShootFunc, idx.u25, u25)
    debug.setupvalue(Dragon.ShootFunc, idx.u26, u26)
    _FZ.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Validator2"):FireServer(math.floor(u80 / u23 * 16777215), u26)
    _FZ.Net:WaitForChild("RE/ShootGunEvent"):FireServer(pos, { hit })
end

task.spawn(function()
    local tries = 0
    while not Dragon.Ready and tries < 10 do
        if Settings.Dragonstorm then
            pcall(InitDragon)
            tries += 1
        end
        task.wait(1)
    end
    if not Dragon.Ready then return end
    while true do
        task.wait(0.03)
        if not Settings.Dragonstorm or _FZ.IsWeaponLocked() then continue end
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not tool or tool.Name ~= "Dragonstorm" then continue end
        local targetRoot = _FZ.CurrentTargetRoot
        local myRoot = _FZ.GetHRP(LocalPlayer)
        if not targetRoot or not targetRoot.Parent or not myRoot then continue end
        if (targetRoot.Position - myRoot.Position).Magnitude > 450 then continue end
        pcall(FireDragonShot, targetRoot.Position, targetRoot)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        local loopOk = pcall(function()
        if not Settings.AutoBounty then
            if _FZ.CurrentTarget then ResetTarget() end
            return
        end

        if not _FZ.ChaseActive then StartChase() end

        if _FZ.CurrentTarget then
            _FZ.Stay:UpdateEngagement(_FZ.CurrentTarget)
            local valid, reason = EvaluateTarget(_FZ.CurrentTarget)
            local gone = not _FZ.CurrentTarget:IsDescendantOf(_FZ.Players)
            if valid and not gone then
                _FZ.TargetInvalidSince = nil
                _FZ.CurrentTargetRoot = _FZ.CurrentTarget.Character
                    and _FZ.CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
            else
                -- Target really done (dead / left / respawning): drop at once.
                -- Anything else (flicker in a check mid-fight): give it 2.5s before letting go.
                local final = gone or reason == "dead" or reason == "no_character" or reason == "missing_parts"
                if not final then
                    _FZ.TargetInvalidSince = _FZ.TargetInvalidSince or tick()
                    if tick() - _FZ.TargetInvalidSince >= 2.5 then
                        ResetTarget()
                        _FZ.TargetInvalidSince = nil
                    end
                else
                    ResetTarget()
                    _FZ.TargetInvalidSince = nil
                end
            end
        end

        if _FZ.CurrentTarget and _FZ.TargetLockStart > 0
            and tick() - _FZ.TargetLockStart >= Settings.LockTime then
            if _FZ.Stay.Combat.Engaged or IsBountyAtRisk() then
                -- in a fight: never abandon the opponent, just restart the lock timer
                _FZ.TargetLockStart = tick()
            else
                _FZ.TempSkipUntil[_FZ.CurrentTarget] = tick() + TARGET_SKIP_TIME
                ResetTarget()
                _FZ.TargetInvalidSince = nil
            end
        end

        if not _FZ.CurrentTarget and not _FZ.Stay.Armed and not ManualHopOn() then
            if tick() >= _FZ.NextTargetSwitch then
                _FZ.NextTargetSwitch = tick() + 0.5
                _FZ.LastScanTime = tick()
                local nearest = GetNearestTarget()
                if nearest then
                    _FZ.NoTargetSince = nil
                    SetTarget(nearest)
                else
                    _FZ.NoTargetSince = _FZ.NoTargetSince or tick()
                end
            end
        elseif _FZ.CurrentTarget then
            _FZ.NoTargetSince = nil
        end

        if _FZ.CurrentTarget and HopActive() and not _FZ.Stay.Armed and not ManualHopOn() then
            HopPhase = "idle"
            HopInterruptedByDanger = false
        end

        if not _FZ.CurrentTarget then
            local friendlyArenaOnly = _FZ.NoTargetSince ~= nil and OnlyFriendlyArenaAround()
            local friendlyArenaWait = friendlyArenaOnly
                and tick() - _FZ.NoTargetSince >= 1.5
            local noTargetsLong = _FZ.NoTargetSince ~= nil
                and tick() - _FZ.NoTargetSince >= (tonumber(Settings.NoTargetHopDelay) or 3)
            if IsBountyAtRisk() and _FZ.LastScanTime >= _FZ.TargetLostTime then
                HopInterruptedByDanger = true
                if not HopActive() then
                    DoServerHop()
                end
            elseif friendlyArenaWait and not HopActive() and tick() >= HopCooldownUntil then
                HopToast("Nearby player is in a Friendly 1v1 (Colosseum/Hydra), hopping")
                DoServerHop()
            elseif noTargetsLong and not HopActive() and tick() >= HopCooldownUntil then
                HopToast("No attackable players left (PvP off, safe zone or already killed), hopping")
                DoServerHop()
            end
        end

        UpdateAimTarget()
        end)
        if not loopOk then
            _FZ.LastCaughtError = _FZ.T("Main loop error (auto recovered)")
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    _FZ.ChaseSample = nil
    StopTween()
    NoclipStop()
    SetCollide()
    local hum = _FZ.GetHumanoid(LocalPlayer)
    if hum then
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
    UpdateAimTarget()
    local team = LocalPlayer.Team
    if not team or team.Name ~= Settings.SelectTeam then
        _FZ.ApplyTeam(Settings.SelectTeam)
    end
    if HopActive() then
        ManualHop.Active = false
        ManualHop.Override = false
        HopPhase = "idle"
        ServerHopCache.List = nil
        _FZ.TargetLockStart = tick()
        HopCooldownUntil = tick() + HOP_LANDING_GRACE
    end
end)

local function StartAntiSit()
local AntiSitBound = nil

local function UnsitNow()
    local hum = _FZ.GetHumanoid(LocalPlayer)
    if not hum or not hum.Sit then return false end
    pcall(function() hum.Sit = false end)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    return true
end

local function BindAntiSit()
    local hum = _FZ.GetHumanoid(LocalPlayer)
    if not hum or hum == AntiSitBound then return end
    AntiSitBound = hum
    hum:GetPropertyChangedSignal("Sit"):Connect(function()
        if hum.Sit then UnsitNow() end
    end)
    hum.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Seated then UnsitNow() end
    end)
end

BindAntiSit()

LocalPlayer.CharacterAdded:Connect(function()
    AntiSitBound = nil
    task.wait(0.2)
    BindAntiSit()
end)

task.spawn(function()
    while true do
        task.wait(0.25)
        if _FZ.GetHumanoid(LocalPlayer) ~= AntiSitBound then BindAntiSit() end
        UnsitNow()
    end
end)
end

StartAntiSit()

do
    local function CheckAndDestroyLava(v)
        if not v then return end
        local name = v.Name
        if name == "Lava" then
            pcall(function() v:Destroy() end)
        elseif name == "LavaParts" then
            local parent = v.Parent
            if parent then
                local pName = parent.Name
                if pName == "CircleIsland" or pName == "GhostShipInterior" then
                    local grandParent = parent.Parent
                    if grandParent and grandParent.Name == "Map" then
                        pcall(function() v:Destroy() end)
                    end
                end
            end
        end
    end

    local function SweepLava(container)
        if not container then return end
        pcall(function()
            local n = 0
            for _, v in ipairs(container:GetDescendants()) do
                CheckAndDestroyLava(v)
                n += 1
                if n % 400 == 0 then task.wait() end
            end
        end)
    end

    task.spawn(function()
        SweepLava(_FZ.Workspace)
    end)

    pcall(function()
        _FZ.Workspace.DescendantAdded:Connect(CheckAndDestroyLava)
    end)

    task.spawn(function()
        while true do
            task.wait(Settings.FPSBoost and 120 or 60)
            SweepLava(_FZ.Workspace)
        end
    end)
end

_FZ.Players.PlayerRemoving:Connect(function(plr)
    if plr == _FZ.CurrentTarget then
        ResetTarget()
    end
end)

local ESPObjects = {}

local function RemoveESP(p)
    local objs = ESPObjects[p]
    if objs then
        if objs.Highlight and objs.Highlight.Parent then objs.Highlight:Destroy() end
        if objs.Billboard and objs.Billboard.Parent then objs.Billboard:Destroy() end
        ESPObjects[p] = nil
    end
    if p and p.Character then
        local h = p.Character:FindFirstChild("ESP_Highlight")
        if h then h:Destroy() end
        local head = p.Character:FindFirstChild("Head")
        if head then
            local bill = head:FindFirstChild("ESP_Billboard")
            if bill then bill:Destroy() end
        end
    end
end

local function CreateESP(p)
    if p == LocalPlayer then return end
    local char = p.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    local objs = ESPObjects[p] or {}
    ESPObjects[p] = objs

    if not objs.Highlight or not objs.Highlight.Parent then
        local h = char:FindFirstChild("ESP_Highlight")
        if not h then
            h = Instance.new("Highlight")
            h.Name = "ESP_Highlight"
            h.FillColor = Color3.fromRGB(255, 80, 80)
            h.OutlineColor = Color3.fromRGB(255, 255, 255)
            h.FillTransparency = 0.6
            h.OutlineTransparency = 0.1
            h.Adornee = char
            h.Parent = char
        end
        objs.Highlight = h
    end

    if not objs.Billboard or not objs.Billboard.Parent then
        local bill = head:FindFirstChild("ESP_Billboard")
        if not bill then
            bill = Instance.new("BillboardGui")
            bill.Name = "ESP_Billboard"
            bill.AlwaysOnTop = true
            bill.Size = UDim2.new(0, 200, 0, 110)
            bill.StudsOffset = Vector3.new(0, 4.5, 0)
            -- The game's localizer reruns on every text change; with many players that kills fps.
            bill.AutoLocalize = false
            bill.Adornee = head
            bill.Parent = head

            local info = Instance.new("TextLabel", bill)
            info.Name = "InfoLabel"
            info.AutoLocalize = false
            info.Size = UDim2.new(1, 0, 0, 80)
            info.BackgroundTransparency = 1
            info.TextStrokeTransparency = 0.1
            info.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            info.Font = Enum.Font.GothamBold
            info.TextSize = Settings.ESP_FontSize
            info.TextColor3 = Color3.fromRGB(255, 255, 255)
            info.RichText = true
            info.TextYAlignment = Enum.TextYAlignment.Bottom

            local barBG = Instance.new("Frame", bill)
            barBG.Name = "HealthBarBG"
            barBG.Size = UDim2.new(0, 110, 0, 5)
            barBG.Position = UDim2.new(0.5, -55, 0, 92)
            barBG.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
            barBG.BorderSizePixel = 0
            local c1 = Instance.new("UICorner", barBG)
            c1.CornerRadius = UDim.new(1, 0)

            local barFG = Instance.new("Frame", barBG)
            barFG.Name = "HealthBarFG"
            barFG.Size = UDim2.new(1, 0, 1, 0)
            barFG.BackgroundColor3 = Color3.fromRGB(0, 255, 130)
            barFG.BorderSizePixel = 0
            local c2 = Instance.new("UICorner", barFG)
            c2.CornerRadius = UDim.new(1, 0)
        end
        objs.Billboard = bill
    end
end

local function UpdateESPText(p, objs, hum, hrp, myHRP)
    local bill = objs.Billboard
    local info = bill:FindFirstChild("InfoLabel")
    local barBG = bill:FindFirstChild("HealthBarBG")
    local barFG = barBG and barBG:FindFirstChild("HealthBarFG")
    if info then
        local display = ""
        if Settings.ESP_ShowName then
            display = display .. "<b>" .. p.Name .. "</b>\n"
        end
        if Settings.ESP_ShowLevel then
            local lv = GetLevel(p) or "???"
            display = display .. '<font color="#FFFFFF">Lv. ' .. tostring(lv) .. '</font>\n'
        end
        if Settings.ESP_ShowPVP then
            if IsPVPEnabled(p) then
                display = display .. '<font color="#00FF88">' .. _FZ.T("[ PVP ON ]") .. '</font>\n'
            else
                display = display .. '<font color="#FF4D4D">' .. _FZ.T("[ PVP OFF ]") .. '</font>\n'
            end
        end
        local line = ""
        if Settings.ESP_ShowHealth then
            line = '<font color="#FFFFFF">HP: ' .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. '</font> '
        end
        if Settings.ESP_ShowDistance and myHRP then
            line = line .. '<font color="#FFFFFF">[' .. math.floor((myHRP.Position - hrp.Position).Magnitude) .. 'm]</font>'
        end
        if line ~= "" then display = display .. line end
        if info.Text ~= display then info.Text = display end
        if info.TextSize ~= Settings.ESP_FontSize then info.TextSize = Settings.ESP_FontSize end
    end
    if barBG and barFG then
        local shown = Settings.ESP_ShowHealth
        if objs.BarShown ~= shown then
            objs.BarShown = shown
            barBG.Visible = shown
        end
        if shown then
            local pct = math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100 + 0.5) / 100
            if objs.BarPct ~= pct then
                objs.BarPct = pct
                barFG.Size = UDim2.fromScale(pct, 1)
                if pct > 0.5 then
                    barFG.BackgroundColor3 = Color3.fromRGB(255 * (1 - pct) * 2, 255, 50)
                else
                    barFG.BackgroundColor3 = Color3.fromRGB(255, 255 * pct * 2, 50)
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.25)
        if Settings.ESP then
            local myHRP = _FZ.GetHRP(LocalPlayer)
            for _, p in ipairs(_FZ.Players:GetPlayers()) do
                if p ~= LocalPlayer then
                    local char = p.Character
                    local head = char and char:FindFirstChild("Head")
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if head and hrp and hum and hum.Health > 0 then
                        CreateESP(p)
                        local objs = ESPObjects[p]
                        if objs and objs.Billboard then
                            UpdateESPText(p, objs, hum, hrp, myHRP)
                        end
                    else
                        RemoveESP(p)
                    end
                end
            end
        end
    end
end)

_FZ.Players.PlayerRemoving:Connect(function(p)
    RemoveESP(p)
end)

UI["AutoBounty"] = Tabs.Bounty:Toggle({
    Title = _FZ.T("Auto Bounty"),
    Desc = "",
    Value = Settings.AutoBounty,
    Callback = function(value)
        Settings.AutoBounty = value
        if value then
            _FZ.TargetLockStart = tick()
            StartChase()
            StartSkillLoop()
        else
            StopChase()
            ResetTarget()
        end
    end
})

local WeaponSkillKeys = {
    Melee      = { "Z", "X", "C" },
    Sword      = { "Z", "X" },
    ["Blox Fruit"] = { "Z", "X", "C", "V", "F" },
    Gun        = { "Z", "X" }
}

local function AddSkillConfig(weaponTip, title, defaultSkills, idxPrefix)
    local keys = WeaponSkillKeys[weaponTip]
    UI[idxPrefix .. "Skills"] = Tabs.Skills:Dropdown({
        Title = title .. _FZ.T(" Skills"),
        Values = keys,
        Multi = true,
        AllowNone = true,
        Value = defaultSkills,
        Callback = function(value)
            local selected = {}
            if type(value) == "table" then
                for key, on in pairs(value) do
                    if on == true then
                        table.insert(selected, key)
                    elseif type(on) == "string" then
                        table.insert(selected, on)
                    end
                end
            elseif type(value) == "string" then
                local current = {}
                for _, key in ipairs(Settings[idxPrefix .. "Skills"] or {}) do
                    current[key] = true
                end
                current[value] = not current[value]
                for key, on in pairs(current) do
                    if on then table.insert(selected, key) end
                end
            end
            table.sort(selected)
            Settings[idxPrefix .. "Skills"] = selected
        end
    })
    UI[idxPrefix .. "V4Only"] = Tabs.Skills:Toggle({
        Title = title .. " · " .. _FZ.T("V4 Only"),
        Desc = _FZ.T("Only cast this category's selected skills while transformed into V4"),
        Value = Settings.V4Only[weaponTip],
        Callback = function(value) Settings.V4Only[weaponTip] = value == true end
    })
    local holds = Settings.Hold[weaponTip]
    for _, key in ipairs(keys) do
        if holds[key] ~= nil then
            UI[idxPrefix .. "Hold" .. key] = Tabs.Skills:Slider({
                Title = title .. " " .. key .. _FZ.T(" Charge"),
                Value = { Min = 0.1, Max = 1, Default = holds[key] },
                Step = 0.1,
                IsTextbox = true,
                Callback = function(value)
                    holds[key] = math.clamp(math.floor(value * 10 + 0.5) / 10, 0.1, 1)
                end
            })
        end
    end
end

AddSkillConfig("Melee", _FZ.T("Melee"), { "Z", "X", "C" }, "Melee")
AddSkillConfig("Sword", _FZ.T("Sword"), { "Z", "X" }, "Sword")
AddSkillConfig("Blox Fruit", _FZ.T("Fruit"), { "X" }, "Fruit")
AddSkillConfig("Gun", _FZ.T("Gun"), { "Z", "X" }, "Gun")

local M1_LOCKED_SETTINGS = { "FastAttack", "FruitM1", "VoidFruitM1", "Dragonstorm" }

local function ForceAllM1Off()
    for _, key in ipairs(M1_LOCKED_SETTINGS) do
        if Settings[key] then
            Settings[key] = false
            if UI[key] then SetWidgetValue(UI[key], "toggle", false) end
        end
    end
end

UI["DisableAllM1"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Disable all M1"),
    Desc = "Hard off-switch: forces Fast Attack, Fruit M1, Void Fruit M1 and Dragonstorm off completely, so none of them can trigger a suspicious-kill flag",
    Value = Settings.DisableAllM1,
    Callback = function(value)
        Settings.DisableAllM1 = value
        if value then ForceAllM1Off() end
    end
})

task.spawn(function()
    while true do
        task.wait(0.3)
        if Settings.DisableAllM1 then ForceAllM1Off() end
    end
end)

UI["FastAttack"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Fast Attack"),
    Value = Settings.FastAttack,
    Callback = function(value)
        if Settings.DisableAllM1 then
            if UI["FastAttack"] then SetWidgetValue(UI["FastAttack"], "toggle", false) end
            return
        end
        Settings.FastAttack = value
    end
})

UI["FastAttackNoKill"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Don't kill players (Fast Attack / M1)"),
    Desc = _FZ.T("Fast Attack, Fruit M1 and Void Fruit M1 stop at low HP so skills finish them"),
    Value = Settings.FastAttackNoKill,
    Callback = function(value)
        Settings.FastAttackNoKill = value
    end
})

UI["FastAttackStopHP"] = Tabs.Attacks:Slider({
    Title = _FZ.T("M1 / Fast Attack stop at HP (%)"),
    Value = { Min = 1, Max = 90, Default = Settings.FastAttackStopHP },
    Step = 1,
    IsTextbox = true,
    Callback = function(value)
        Settings.FastAttackStopHP = value
    end
})

UI["FruitM1"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Fruit M1"),
    Value = Settings.FruitM1 == true,
    Callback = function(value)
        if Settings.DisableAllM1 then
            if UI["FruitM1"] then SetWidgetValue(UI["FruitM1"], "toggle", false) end
            return
        end
        Settings.FruitM1 = value
    end
})

UI["Dragonstorm"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Dragonstorm"),
    Value = Settings.Dragonstorm == true,
    Callback = function(value)
        if Settings.DisableAllM1 then
            if UI["Dragonstorm"] then SetWidgetValue(UI["Dragonstorm"], "toggle", false) end
            return
        end
        Settings.Dragonstorm = value
    end
})

UI["VoidFruitM1"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Void Fruit M1"),
    Value = Settings.VoidFruitM1 == true,
    Callback = function(value)
        if Settings.DisableAllM1 then
            if UI["VoidFruitM1"] then SetWidgetValue(UI["VoidFruitM1"], "toggle", false) end
            return
        end
        Settings.VoidFruitM1 = value
    end
})

_FZ.AddSeparator(Tabs.Attacks, _FZ.T("Combat Assist"))

UI["AutoEnablePVP"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Enable PvP"),
    Value = Settings.AutoEnablePVP,
    Callback = function(v)
        Settings.AutoEnablePVP = v
    end
})

UI["AutoHaki"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Buso"),
    Desc = "",
    Value = Settings.AutoHaki,
    Callback = function(v)
        Settings.AutoHaki = v
    end
})

UI["AutoKen"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Ken"),
    Desc = "",
    Value = Settings.AutoKen,
    Callback = function(v)
        Settings.AutoKen = v
    end
})

UI["AutoV3"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto V3"),
    Desc = _FZ.T("Auto use race V3 ability"),
    Value = Settings.AutoV3,
    Callback = function(v)
        Settings.AutoV3 = v
    end
})

UI["AutoSoru"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Soru"),
    Desc = "",
    Value = Settings.AutoSoru,
    Callback = function(v)
        Settings.AutoSoru = v
    end
})

UI["GravityTP"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Gravity Insta TP"),
    Desc = "With the Gravity fruit equipped, uses F to teleport straight to targets over 1000 studs away",
    Value = Settings.GravityTP,
    Callback = function(v)
        Settings.GravityTP = v
    end
})

Tabs.Attacks:Button({
    Title = _FZ.T("Portal V Flee"),
    Desc = "Fly up, Portal [V], wait until combat is over, close [V], go to safe zone. Press again to stop.",
    Callback = function()
        if _FZ.TogglePortalFlee then pcall(_FZ.TogglePortalFlee) end
    end
})

UI["AutoFlee"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Flee"),
    Desc = "",
    Value = Settings.AutoFlee,
    Callback = function(v)
        Settings.AutoFlee = v
    end
})

UI["AutoPortalFlee"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Portal V Flee"),
    Desc = "Low HP in PvP with Portal equipped: fly up, Portal [V], wait, close [V], safe zone",
    Value = Settings.AutoPortalFlee,
    Callback = function(v)
        Settings.AutoPortalFlee = v
    end
})

UI["AutoFleeHP"] = Tabs.Attacks:Slider({
    Title = _FZ.T("Flee HP threshold (%)"),
    Value = { Min = 1, Max = 100, Default = Settings.AutoFleeHP },
    Step = 1,
    IsTextbox = true,
    Callback = function(v)
        Settings.AutoFleeHP = v
    end
})

UI["IgnoreFriendlyArena"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Ignore Friendly 1v1 (Colosseum/Hydra)"),
    Desc = "Skip players dueling in a Friendly 1v1 and hop to another server instead of waiting",
    Value = Settings.IgnoreFriendlyArena,
    Callback = function(v)
        Settings.IgnoreFriendlyArena = v
    end
})

UI["AutoPortalTravel"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Portal Travel to Target (experimental)"),
    Desc = "Requires Portal equipped. Opens a Gate toward a far-away target to close distance faster",
    Value = Settings.AutoPortalTravel,
    Callback = function(v)
        Settings.AutoPortalTravel = v
    end
})

UI["PortalTravelDistance"] = Tabs.Attacks:Slider({
    Title = _FZ.T("Portal Travel min distance (studs)"),
    Desc = "A target can usually only be locked once their character is loaded nearby, so a high value here may rarely or never trigger - lower it if it never fires",
    Value = { Min = 100, Max = 5000, Default = Settings.PortalTravelDistance },
    Step = 50,
    IsTextbox = true,
    Callback = function(v)
        Settings.PortalTravelDistance = v
    end
})

UI["ESP"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Enable ESP"),
    Value = Settings.ESP,
    Callback = function(v)
        Settings.ESP = v
        if not v then
            for _, p in ipairs(_FZ.Players:GetPlayers()) do RemoveESP(p) end
        end
    end
})

UI["ESP_ShowName"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Show Name"),
    Value = Settings.ESP_ShowName,
    Callback = function(v) Settings.ESP_ShowName = v end
})

UI["ESP_ShowLevel"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Show Level"),
    Value = Settings.ESP_ShowLevel,
    Callback = function(v) Settings.ESP_ShowLevel = v end
})

UI["ESP_ShowHealth"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Show Health"),
    Value = Settings.ESP_ShowHealth,
    Callback = function(v) Settings.ESP_ShowHealth = v end
})

UI["ESP_ShowDistance"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Show Distance"),
    Value = Settings.ESP_ShowDistance,
    Callback = function(v) Settings.ESP_ShowDistance = v end
})

UI["ESP_ShowPVP"] = Tabs.ESP:Toggle({
    Title = _FZ.T("Show PvP State"),
    Value = Settings.ESP_ShowPVP,
    Callback = function(v) Settings.ESP_ShowPVP = v end
})

UI["ESP_FontSize"] = Tabs.ESP:Slider({
    Title = _FZ.T("Font Size"),
    Value = { Min = 8, Max = 28, Default = Settings.ESP_FontSize },
    Step = 1,
    IsTextbox = true,
    Callback = function(v) Settings.ESP_FontSize = v end
})

UI["ServerRegion"] = Tabs.Server:Dropdown({
    Title = _FZ.T("Server Region"),
    Desc = "",
    Values = { _FZ.T("Random"), "Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore" },
    Multi = false,
    Value = Settings.ServerRegion,
    Callback = function(v) Settings.ServerRegion = v end
})

UI["HopPlayerRange"] = Tabs.Server:Dropdown({
    Title = _FZ.T("Hop Player Range"),
    Desc = _FZ.T("Only hop to servers within this player range"),
    Values = { "1-12", "3-12", "5-12", "7-12", "9-12" },
    Multi = false,
    Value = Settings.HopPlayerRange,
    Callback = function(v)
        Settings.HopPlayerRange = v
        ApplyPlayerRange(v)
    end
})

UI["HopBountyRange"] = Tabs.Server:Dropdown({
    Title = _FZ.T("Hop Bounty Range"),
    Desc = _FZ.T("Only hop to servers above this bounty"),
    Values = { _FZ.T("> 3M"), _FZ.T("> 5M"), _FZ.T("> 10M"), _FZ.T("> 15M"), _FZ.T("> 25M"), _FZ.T("> 35M"), _FZ.T("> 50M") },
    Multi = false,
    Value = Settings.HopBountyRange,
    Callback = function(v)
        Settings.HopBountyRange = v
        ApplyBountyRange(v)
    end
})

local WORLD_WARP_ISLANDS = {
    "Port", "Cake Land", "Turtle Mountain", "Ice Cream Land", "Tiki Outpost", "Turtle Mansion",
    "Great Tree", "Hydra Town", "Haunted Castle", "Peanut Land", "Turtle Entrance", "Hydra Arena",
    "Chocolate Land", "Sea Castle", "Turtle Center", "Haunted Ship", "Dark Arena", "Docks 2",
    "Skull", "Doghouse", "Lava", "Raid", "Snow", "Colosseum", "Graveyard", "Lab", "Mansion",
    "Cafe", "Remote", "Docks 1", "Docks 4", "Winter Castle", "Docks 3"
}

local function FindGatewayFrame()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return nil end
    for _, sg in ipairs(playerGui:GetChildren()) do
        if sg.Name:lower():find("gateway", 1, true) then return sg end
    end
    -- Fallback: find it by its visible title text instead of its name, in case the name differs.
    for _, sg in ipairs(playerGui:GetChildren()) do
        for _, label in ipairs(sg:GetDescendants()) do
            if label:IsA("TextLabel") and tostring(label.Text):upper():find("GATEWAY", 1, true) then
                return sg
            end
        end
    end
    return nil
end

local function FindIslandButton(container, islandName)
    local wanted = islandName:lower():gsub("%s+", "")
    for _, obj in ipairs(container:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local text = tostring(obj.Text):lower():gsub("%s+", "")
            if text == wanted then
                -- The label itself might not be the clickable part; walk up to the nearest button.
                local node = obj
                while node and node ~= container do
                    if node:IsA("TextButton") or node:IsA("ImageButton") then return node end
                    node = node.Parent
                end
                return obj
            end
        end
    end
    return nil
end

local function ClickGuiObject(obj)
    local ok = pcall(function()
        local pos = obj.AbsolutePosition
        local size = obj.AbsoluteSize
        local x, y = pos.X + size.X / 2, pos.Y + size.Y / 2
        _FZ.VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
        task.wait(0.05)
        _FZ.VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
    end)
    return ok
end

local function WorldWarpTo(islandName)
    local function toast(msg) pcall(function() WindUI:Notify({ Title = "World Warp", Content = msg, Duration = 4 }) end) end
    local tool = _FZ.FindWeaponTool("Blox Fruit")
    if not tool then toast("No Blox Fruit equipped") return end
    if not _FZ.EquipTool(tool) then toast("Could not equip the fruit") return end
    _FZ.LockWeapon("world_warp", 1.5)
    SendSkillKey("C", HoldTime("Blox Fruit", "C"))
    _FZ.WorldWarpPauseUntil = tick() + 2
    task.spawn(function()
        local gateway
        local deadline = tick() + 3
        while tick() < deadline do
            gateway = FindGatewayFrame()
            if gateway then break end
            task.wait(0.1)
        end
        if not gateway then
            toast("Gateway menu did not open (need 200 Portal mastery?)")
            return
        end
        local button = FindIslandButton(gateway, islandName)
        if not button then
            toast("Couldn't find the \"" .. islandName .. "\" button in the Gateway menu")
            return
        end
        if ClickGuiObject(button) then
            toast("Warping to " .. islandName)
        else
            toast("Found the button but the click failed")
        end
    end)
end

UI["WorldWarpIsland"] = Tabs.Server:Dropdown({
    Title = _FZ.T("World Warp destination"),
    Desc = "Requires Portal equipped with 200+ mastery. Searches the Gateway menu by visible text, so it depends on that menu's exact layout - report back if it can't find the button",
    Values = WORLD_WARP_ISLANDS,
    Multi = false,
    Value = Settings.WorldWarpIsland,
    Callback = function(value)
        Settings.WorldWarpIsland = value
    end
})

Tabs.Server:Button({
    Title = _FZ.T("World Warp Now"),
    Desc = "Presses Portal's C and clicks the selected island in the Gateway menu",
    AutoSave = false,
    Callback = function()
        WorldWarpTo(Settings.WorldWarpIsland)
    end
})

Tabs.Server:Button({
    Title = _FZ.T("Manual Hop"),
    Desc = "",
    Callback = function()
        ManualHop.Active = true
        ManualHop.Override = false
        HopFailStreak = 0
        HopPhase = "idle"
        ServerHopCache.List = nil
        DoServerHop(true)
    end
})

Tabs.Server:Section({
    Title = _FZ.T("Current Server ID"),
    Desc = game.JobId
})

UI["MaxStaySeconds"] = Tabs.Server:Slider({
    Title = _FZ.T("Max Stay Per Server (s)"),
    Desc = "",
    Value = { Min = 60, Max = 1800, Default = Settings.MaxStaySeconds },
    Step = 30,
    IsTextbox = true,
    Callback = function(v)
        Settings.MaxStaySeconds = v
    end
})

UI["NoTargetHopDelay"] = Tabs.Server:Slider({
    Title = "Hop when no targets left (s)",
    Desc = "Everyone has PvP off, is in a safe zone or was already killed",
    Value = { Min = 1, Max = 30, Default = Settings.NoTargetHopDelay },
    Step = 1,
    IsTextbox = true,
    Callback = function(v)
        Settings.NoTargetHopDelay = v
    end
})

UI["MaxTargetDistance"] = Tabs.Bounty:Slider({
    Title = _FZ.T("Max Target Distance"),
    Desc = "",
    Value = { Min = 500, Max = 30000, Default = Settings.MaxTargetDistance },
    Step = 100,
    IsTextbox = true,
    Callback = function(value)
        Settings.MaxTargetDistance = value
    end
})

UI["LockTimeBounty"] = Tabs.Bounty:Slider({
    Title = _FZ.T("Lock Time"),
    Desc = "",
    Value = { Min = 60, Max = 150, Default = Settings.LockTime },
    Step = 1,
    IsTextbox = true,
    Callback = function(value)
        Settings.LockTime = value
    end
})

UI["HoldWeapon"] = Tabs.Bounty:Dropdown({
    Title = _FZ.T("Hold Weapon"),
    Desc = "",
    Values = { "Melee", "Sword", "Blox Fruit", "Gun" },
    Multi = false,
    Value = Settings.HoldWeapon,
    Callback = function(v) Settings.HoldWeapon = v end
})

UI["SelectTeam"] = Tabs.Bounty:Dropdown({
    Title = _FZ.T("Select Team"),
    Desc = "",
    Values = { "Pirates", "Marines" },
    Multi = false,
    Value = Settings.SelectTeam,
    Callback = function(v)
        Settings.SelectTeam = v
        if not _FZ.ConfigLoading then
            _FZ.ApplyTeam(v)
        end
    end
})


do
    local WebhookTab = Tabs.Webhook
    UI["WebhookEnabled"] = WebhookTab:Toggle({
        Title = "Enable Webhook",
        Desc = "Send bounty and hop reports to a Discord channel",
        Value = Settings.WebhookEnabled,
        Callback = function(v) Settings.WebhookEnabled = v == true end
    })
    if type(WebhookTab.Input) == "function" then
        UI["WebhookUrl"] = WebhookTab:Input({
            Title = "Webhook URL",
            Desc = "https://discord.com/api/webhooks/ID/TOKEN",
            Value = Settings.WebhookUrl,
            Placeholder = "https://discord.com/api/webhooks/...",
            Callback = function(v) Settings.WebhookUrl = tostring(v or ""):gsub("%s+", "") end
        })
    end
    UI["WebhookOnKill"] = WebhookTab:Toggle({
        Title = "Report bounty earned",
        Value = Settings.WebhookOnKill,
        Callback = function(v) Settings.WebhookOnKill = v == true end
    })
    UI["WebhookOnHop"] = WebhookTab:Toggle({
        Title = "Report server hops",
        Value = Settings.WebhookOnHop,
        Callback = function(v) Settings.WebhookOnHop = v == true end
    })
    UI["WebhookHideName"] = WebhookTab:Toggle({
        Title = "Hide my username",
        Value = Settings.WebhookHideName,
        Callback = function(v) Settings.WebhookHideName = v == true end
    })
    UI["WebhookChart"] = WebhookTab:Toggle({
        Title = "Earnings chart",
        Desc = "Adds a session earnings graph (rendered by quickchart.io, no names sent)",
        Value = Settings.WebhookChart,
        Callback = function(v) Settings.WebhookChart = v == true end
    })
    WebhookTab:Button({
        Title = "Send Test Message",
        AutoSave = false,
        Callback = function() Webhook.Test() end
    })
end

local HttpService = game:GetService("HttpService")
local CONFIG_FOLDER = "AutoBountyMain"
local LEGACY_CONFIG_FILE = CONFIG_FOLDER .. "/config.json"

local function GetAccountTag()
    local name = "unknown"
    local id = "0"
    if LocalPlayer then
        name = tostring(LocalPlayer.Name or name)
        if LocalPlayer.UserId then id = tostring(LocalPlayer.UserId) end
    end
    name = name:gsub("[^%w_%-]", "_")
    return name .. "_" .. id
end

local ACCOUNT_TAG = GetAccountTag()
local CONFIG_FILE = CONFIG_FOLDER .. "/config_" .. ACCOUNT_TAG .. ".json"
local CONFIG_FALLBACK_FILE = "AutoBountyMain_config_" .. ACCOUNT_TAG .. ".json"

local function EnsureConfigFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        if not isfolder(CONFIG_FOLDER) then
            pcall(makefolder, CONFIG_FOLDER)
        end
        return true
    end
    return false
end

local function ListToMap(list)
    local map = {}
    if type(list) == "table" then
        for _, key in ipairs(list) do map[key] = true end
    end
    return map
end

local SYNC_ITEMS = {
    { "AutoBounty", "toggle", function() return Settings.AutoBounty end },
    { "AutoFlee", "toggle", function() return Settings.AutoFlee end },
    { "AutoPortalFlee", "toggle", function() return Settings.AutoPortalFlee end },
    { "MeleeSkills", "multi", function() return ListToMap(Settings.MeleeSkills) end },
    { "SwordSkills", "multi", function() return ListToMap(Settings.SwordSkills) end },
    { "FruitSkills", "multi", function() return ListToMap(Settings.FruitSkills) end },
    { "GunSkills", "multi", function() return ListToMap(Settings.GunSkills) end },
    { "MeleeV4Only", "toggle", function() return Settings.V4Only.Melee end },
    { "SwordV4Only", "toggle", function() return Settings.V4Only.Sword end },
    { "FruitV4Only", "toggle", function() return Settings.V4Only["Blox Fruit"] end },
    { "GunV4Only", "toggle", function() return Settings.V4Only.Gun end },
    { "FPSBoost", "toggle", function() return Settings.FPSBoost end },
    { "WaterWalk", "toggle", function() return Settings.WaterWalk end },
    { "FastAttack", "toggle", function() return Settings.FastAttack end },
    { "FastAttackNoKill", "toggle", function() return Settings.FastAttackNoKill end },
    { "FastAttackStopHP", "value", function() return Settings.FastAttackStopHP end },
    { "FruitM1", "toggle", function() return Settings.FruitM1 end },
    { "Dragonstorm", "toggle", function() return Settings.Dragonstorm end },
    { "VoidFruitM1", "toggle", function() return Settings.VoidFruitM1 end },
    { "AutoEnablePVP", "toggle", function() return Settings.AutoEnablePVP end },
    { "AutoHaki", "toggle", function() return Settings.AutoHaki end },
    { "AutoKen", "toggle", function() return Settings.AutoKen end },
    { "AutoV3", "toggle", function() return Settings.AutoV3 end },
    { "AutoSoru", "toggle", function() return Settings.AutoSoru end },
    { "AutoFlee", "toggle", function() return Settings.AutoFlee end },
    { "AutoFleeHP", "value", function() return Settings.AutoFleeHP end },
    { "IgnoreFriendlyArena", "toggle", function() return Settings.IgnoreFriendlyArena end },
    { "AutoPortalTravel", "toggle", function() return Settings.AutoPortalTravel end },
    { "PortalTravelDistance", "value", function() return Settings.PortalTravelDistance end },
    { "DisableAllM1", "toggle", function() return Settings.DisableAllM1 end },
    { "GravityTP", "toggle", function() return Settings.GravityTP end },
    { "WorldWarpIsland", "dropdown", function() return Settings.WorldWarpIsland end },
    { "HoldWeapon", "dropdown", function() return Settings.HoldWeapon end },
    { "SelectTeam", "dropdown", function() return Settings.SelectTeam end },
    { "ESP", "toggle", function() return Settings.ESP end },
    { "ESP_ShowName", "toggle", function() return Settings.ESP_ShowName end },
    { "ESP_ShowLevel", "toggle", function() return Settings.ESP_ShowLevel end },
    { "ESP_ShowHealth", "toggle", function() return Settings.ESP_ShowHealth end },
    { "ESP_ShowDistance", "toggle", function() return Settings.ESP_ShowDistance end },
    { "ESP_ShowPVP", "toggle", function() return Settings.ESP_ShowPVP end },
    { "ESP_FontSize", "value", function() return Settings.ESP_FontSize end },
    { "ServerRegion", "dropdown", function() return Settings.ServerRegion end },
    { "HopPlayerRange", "dropdown", function() return Settings.HopPlayerRange end },
    { "HopBountyRange", "dropdown", function() return Settings.HopBountyRange end },
    { "LockTimeBounty", "value", function() return Settings.LockTime end },
    { "MaxTargetDistance", "value", function() return Settings.MaxTargetDistance end },
    { "MaxStaySeconds", "value", function() return Settings.MaxStaySeconds end },
    { "NoTargetHopDelay", "value", function() return Settings.NoTargetHopDelay end },
    { "AutoLoadConfig", "toggle", function() return Settings.AutoLoadConfig end },
    { "AutoSaveConfig", "toggle", function() return Settings.AutoSaveConfig end },
    { "WebhookEnabled", "toggle", function() return Settings.WebhookEnabled end },
    { "WebhookUrl", "input", function() return Settings.WebhookUrl end },
    { "WebhookOnKill", "toggle", function() return Settings.WebhookOnKill end },
    { "WebhookOnHop", "toggle", function() return Settings.WebhookOnHop end },
    { "WebhookHideName", "toggle", function() return Settings.WebhookHideName end },
    { "WebhookChart", "toggle", function() return Settings.WebhookChart end }
}

for weaponTip, prefix in pairs({ Melee = "Melee", Sword = "Sword", ["Blox Fruit"] = "Fruit", Gun = "Gun" }) do
    local keys = WeaponSkillKeys[weaponTip]
    for _, key in ipairs(keys) do
        local id = prefix .. "Hold" .. key
        table.insert(SYNC_ITEMS, { id, "value", function()
            local holds = Settings.Hold[weaponTip]
            return holds and holds[key] or DEFAULT_SKILL_HOLD
        end })
    end
end

function SetWidgetValue(widget, kind, value)
    local preferSelect = (kind == "dropdown" or kind == "multi")
    local order = preferSelect and { "Select", "Set" } or { "Set", "Select" }
    for _, name in ipairs(order) do
        local fn = widget[name]
        if type(fn) == "function" then
            if select(1, pcall(fn, widget, value)) then return true end
        end
    end
    return false
end

local function SyncUITo()
    for _, item in ipairs(SYNC_ITEMS) do
        local id, kind, getter = item[1], item[2], item[3]
        local widget = UI[id]
        if widget then
            local value = getter()
            if kind == "toggle" then
                value = value == true
            elseif type(value) == "table" then
                local list = {}
                for key, on in pairs(value) do
                    if on then list[#list + 1] = key end
                end
                value = list
            end
            SetWidgetValue(widget, kind, value)
        end
    end
end

local LastSaveError = nil
local LastSaveOk = false

function _FZ.SaveConfig(silent)
    if type(writefile) ~= "function" then
        LastSaveError = _FZ.T("Executor does not support writefile")
        LastSaveOk = false
        return false
    end
    EnsureConfigFolder()
    for _, key in ipairs({ "BountyBase", "AutoBountyBountyBase", "AutoBountyEarned", "AutoBountyRunTime" }) do
        Settings[key] = nil
    end
    local ok, encoded = pcall(function() return HttpService:JSONEncode(Settings) end)
    if not ok then
        LastSaveError = _FZ.T("Serialize failed: ") .. tostring(encoded)
        LastSaveOk = false
        return false
    end

    local ok2, err = pcall(writefile, CONFIG_FILE, encoded)
    if not ok2 then
        local ok3, err3 = pcall(writefile, CONFIG_FALLBACK_FILE, encoded)
        if ok3 then
            CONFIG_FILE = CONFIG_FALLBACK_FILE
            ok2, err = true, nil
        else
            err = tostring(err) .. _FZ.T(" / fallback failed too: ") .. tostring(err3)
        end
    end

    if ok2 then
        LastSaveError = nil
        LastSaveOk = true
    else
        LastSaveError = tostring(err)
        LastSaveOk = false
    end

    return ok2 == true
end

local function LoadConfig(silent)
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end
    local source = CONFIG_FILE
    if not isfile(CONFIG_FILE) then
        if type(isfile) == "function" and isfile(CONFIG_FALLBACK_FILE) then
            source = CONFIG_FALLBACK_FILE
        elseif isfile(LEGACY_CONFIG_FILE) then
            source = LEGACY_CONFIG_FILE
        else
            return false
        end
    end
    local ok, raw = pcall(readfile, source)
    if not ok or type(raw) ~= "string" or raw == "" then
        return false
    end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then
        return false
    end

    _FZ.ApplyConfigTable(data)

    ApplyPlayerRange(Settings.HopPlayerRange)
    ApplyBountyRange(Settings.HopBountyRange)

    local loadedVersion = tonumber(data.ConfigVersion) or 1
    if loadedVersion < 2 then
        for _, holds in pairs(Settings.Hold) do
            for key in pairs(holds) do
                holds[key] = DEFAULT_SKILL_HOLD
            end
        end
        Settings.ConfigVersion = 2
    end
    _FZ.ConfigLoading = true
    SyncUITo()
    _FZ.ConfigLoading = false
    if source ~= CONFIG_FILE then
        _FZ.SaveConfig(true)
    end
    return true
end

UI["WaterWalk"] = Tabs.Settings:Toggle({
    Title = _FZ.T("Water Walk / Water Protection"),
    Desc = _FZ.T("Thickens the water plane and protects chase/Soru destinations"),
    Value = Settings.WaterWalk,
    Callback = function(value)
        Settings.WaterWalk = value == true
        Frozy:ApplyWaterWalk(Settings.WaterWalk)
    end
})

UI["FPSBoost"] = Tabs.Settings:Toggle({
    Title = _FZ.T("FPS Boost"),
    Desc = _FZ.T("Simplifies map and effects with frame-batched processing"),
    Value = Settings.FPSBoost,
    Callback = function(value)
        Settings.FPSBoost = value == true
        _FZ.Stay.Performance:SetEnabled(Settings.FPSBoost)
    end
})
_FZ.Stay.Performance:SetEnabled(Settings.FPSBoost)

_FZ.AddSeparator(Tabs.Settings, _FZ.T("Config Save"))

UI["AutoSaveConfig"] = Tabs.Settings:Toggle({
    Title = _FZ.T("Auto Save On Change"),
    Desc = "",
    Value = Settings.AutoSaveConfig,
    Callback = function(v)
        Settings.AutoSaveConfig = v
    end
})

UI["AutoLoadConfig"] = Tabs.Settings:Toggle({
    Title = _FZ.T("Auto Load On Start"),
    Desc = "",
    Value = Settings.AutoLoadConfig,
    Callback = function(v)
        Settings.AutoLoadConfig = v
    end
})

Tabs.Settings:Button({
    Title = _FZ.T("Save Config"),
    Callback = function() _FZ.SaveConfig(false) end
})

local ConfigExport = {}

do
    local KEYWORDS = {
        ["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true, ["elseif"] = true,
        ["end"] = true, ["false"] = true, ["for"] = true, ["function"] = true, ["if"] = true,
        ["in"] = true, ["local"] = true, ["nil"] = true, ["not"] = true, ["or"] = true,
        ["repeat"] = true, ["return"] = true, ["then"] = true, ["true"] = true,
        ["until"] = true, ["while"] = true
    }

    local function IsIdentifierKey(key)
        return type(key) == "string"
            and key:match("^[%a_][%w_]*$") ~= nil
            and not KEYWORDS[key]
    end

    local function Quote(text)
        local escaped = text:gsub("\\", "\\\\"):gsub("\"", "\\\"")
        escaped = escaped:gsub("%c", function(c)
            if c == "\n" then return "\\n" end
            if c == "\r" then return "\\r" end
            if c == "\t" then return "\\t" end
            return string.format("\\%d", string.byte(c))
        end)
        return "\"" .. escaped .. "\""
    end

    local function KeyToLua(key)
        if IsIdentifierKey(key) then return key end
        if type(key) == "number" and key == math.floor(key) then
            return "[" .. string.format("%d", key) .. "]"
        end
        return "[" .. Quote(tostring(key)) .. "]"
    end

    local ToLua

    ToLua = function(value, indent)
        local kind = type(value)
        if kind == "number" then
            if value ~= value or value == math.huge or value == -math.huge then return "0" end
            if value == math.floor(value) and math.abs(value) < 1e15 then
                return string.format("%d", value)
            end
            return string.format("%.14g", value)
        elseif kind == "boolean" then
            return value and "true" or "false"
        elseif kind == "string" then
            return Quote(value)
        elseif kind == "table" then
            local pad = string.rep("    ", indent)
            local inner = string.rep("    ", indent + 1)
            local parts = {}
            local arrayLen = #value
            for i = 1, arrayLen do
                parts[#parts + 1] = inner .. ToLua(value[i], indent + 1)
            end
            local keys = {}
            for key in pairs(value) do
                local isArrayIndex = type(key) == "number" and key >= 1 and key <= arrayLen
                    and key == math.floor(key)
                if not isArrayIndex then
                    keys[#keys + 1] = key
                end
            end
            table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
            for _, key in ipairs(keys) do
                parts[#parts + 1] = inner .. KeyToLua(key) .. " = " .. ToLua(value[key], indent + 1)
            end
            if #parts == 0 then return "{}" end
            return "{\n" .. table.concat(parts, ",\n") .. ",\n" .. pad .. "}"
        end
        return "nil"
    end

    function ConfigExport.Text(data)
        local clean = {}
        for key, value in pairs(data or {}) do
            if not _FZ.IsSkippedConfigKey(key) and key ~= "WebhookUrl" then
                clean[key] = value
            end
        end
        return "getgenv().Config = " .. ToLua(clean, 0)
    end
end

local function CopyToClipboard(text)
    if type(text) ~= "string" then return false end
    local writers = {
        setclipboard,
        toclipboard,
        writeclipboard,
        type(syn) == "table" and syn.write_clipboard or nil
    }
    for _, writer in ipairs(writers) do
        if type(writer) == "function" then
            if select(1, pcall(writer, text)) then return true end
        end
    end
    return false
end

-- ═══════════════════════════════════════════════════════════════
-- Discord tab (top of the tab bar)
-- ═══════════════════════════════════════════════════════════════
local DISCORD_INVITE_URL = "https://discord.gg/frozy"
local DiscordCard = Tabs.Discord:Paragraph({
    Title = "Frozy Hub",
    Desc = _FZ.T("Join our server") .. "\n" .. DISCORD_INVITE_URL,
    Thumbnail = "",
    ThumbnailSize = 120,
    Buttons = {{
        Title = _FZ.T("Copy Discord Invite Link"),
        Callback = function()
            CopyToClipboard(DISCORD_INVITE_URL)
            WindUI:Notify({ Type = "Success", Title = "Frozy Hub", Content = _FZ.T("Discord link copied"), Duration = 3 })
        end
    }}
})
Tabs.Settings:Button({
    Title = _FZ.T("Export Config to Clipboard"),
    Desc = _FZ.T("Copies getgenv().Config = {...}; paste it before the loader line to import"),
    AutoSave = false,
    Callback = function()
        CopyToClipboard(ConfigExport.Text(Settings))
    end
})

Tabs.Settings:Button({
    Title = _FZ.T("Load Config"),
    Callback = function() LoadConfig(false) end
})

Tabs.Settings:Button({
    Title = _FZ.T("Delete Config"),
    AutoSave = false,
    Callback = function()
        if type(delfile) == "function" and type(isfile) == "function" and isfile(CONFIG_FILE) then
            pcall(delfile, CONFIG_FILE)
        end
    end
})

local LastSavedSnapshot = nil
task.spawn(function()
    while true do
        task.wait(1)
        if Settings.AutoSaveConfig and type(writefile) == "function" and not _FZ.ConfigLoading then
            local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
            if ok and snapshot then
                if snapshot ~= LastSavedSnapshot then
                    _FZ.SaveConfig(true)
                    LastSavedSnapshot = snapshot
                end
            end
        end
    end
end)

Window:SelectTab(Tabs.Bounty.Index)

if Settings.AutoLoadConfig then
    task.spawn(function()
        task.wait(0.5)
        LoadConfig(true)
        if _FZ.InjectedConfig then
            _FZ.ConfigLoading = true
            _FZ.ApplyConfigTable(_FZ.InjectedConfig)
            SyncUITo()
            _FZ.ConfigLoading = false
            if Settings.AutoSaveConfig then
                _FZ.SaveConfig(true)
            end
        end
        _FZ.ConfigLoading = false
        _FZ.TeamConfigReady = true
        local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
        if ok then LastSavedSnapshot = snapshot end
    end)
else
    _FZ.ConfigLoading = false
    if _FZ.InjectedConfig then
        _FZ.ApplyConfigTable(_FZ.InjectedConfig)
        SyncUITo()
    end
    _FZ.TeamConfigReady = true
    if Settings.AutoSaveConfig then
        _FZ.SaveConfig(true)
        local ok, snapshot = pcall(function() return HttpService:JSONEncode(Settings) end)
        if ok then LastSavedSnapshot = snapshot end
    end
end



if getgenv then getgenv().AutoBountyMainReady = true end
