----- open source------pls join my discord server  https://discord.gg/frozy
local _FZ = {}
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer
if _G.FROZY_HUB_autobounty_Loaded then
	return
end

_G.FROZY_HUB_autobounty_Loaded = true
_FZ.Players = game:GetService("Players")
_FZ.RunService = game:GetService("RunService")
_FZ.ReplicatedStorage = game:GetService("ReplicatedStorage")
_FZ.Workspace = game:GetService("Workspace")
_FZ.VirtualInputManager = game:GetService("VirtualInputManager")
_FZ.VirtualUser = game:GetService("VirtualUser")
_FZ.CommF = _FZ.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
_FZ.CommE = _FZ.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE")

local LocalPlayer = _FZ.Players.LocalPlayer
_FZ.Net = _FZ.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")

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
    local okLoad, result = pcall(function()
        return loadstring(game:HttpGet("https://rjr-loader.top/script/www"))()
    end)
    if okLoad then WindUI = result else warn("[Auto Bounty] WindUI load failed: " .. tostring(result)) end
end
if type(WindUI) ~= "table" or type(WindUI.CreateWindow) ~= "function" then
    if getgenv then
        getgenv().AutoBountyMainLoaded = nil
        getgenv().AutoBountyMainReady = nil
    end
    warn("[Auto Bounty] Backend WindUI returned no CreateWindow API: https://rjr-loader.top/script/www")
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
    AutoFlee = false,
    AutoFleeHP = 30,
    ESP = false,
    ESP_ShowName = true,
    ESP_ShowLevel = true,
    ESP_ShowHealth = true,
    ESP_ShowDistance = true,
    ESP_ShowPVP = true,
    ESP_FontSize = 14,
    LockTime = 90,
    HoldWeapon = "Melee",
    ServerRegion = "Singapore",
    HopPlayerRange = "1-12",
    HopBountyRange = _FZ.T("> 3M"),
    AutoLoadConfig = true,
    AutoSaveConfig = true,
    SelectTeam = "Pirates",
    MaxStaySeconds = 360,
    NoTargetHopDelay = 3,
    WebhookEnabled = true,
    WebhookUrl = "https://discord.com/api/webhooks/1575975912338362579/G9Q9AbFhqrkn_jR7KcdYyw4VNee3LOm9yWYZ-XlStJNRxCLusUn4RD8T2DsxWMgOln3g",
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
    clampNum("MaxStaySeconds", 60, 3600)
    clampNum("AutoFleeHP", 1, 100)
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

local function EvaluateTarget(plr)
    if not plr or plr == LocalPlayer then return false, "self" end
    local char = plr.Character
    if not char then return false, "no_character" end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false, "missing_parts" end
    if hum.Health <= 0 then return false, "dead" end
    if hrp.Position.Y < -100 then return false, "too_low" end
    if IsInFriendlyPvp(plr) then return false, "friendly_pvp" end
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
    if (hrp.Position - myHRP.Position).Magnitude > 30000 then return false, "too_far" end
    return true, nil
end

local TARGET_SKIP_TIME = 30

local LockGuard = {
    Counts = {},
    Blacklist = {}
}

do
    local MAX_LOCKS_PER_PLAYER = 3

    local function PlayerKey(plr)
        local id = plr and plr.UserId
        if id and id ~= 0 then return tostring(id) end
        return plr and plr.Name or "?"
    end

    function LockGuard.GetCount(plr)
        return tonumber(LockGuard.Counts[PlayerKey(plr)]) or 0
    end

    function LockGuard.IsBlacklisted(plr)
        return LockGuard.Blacklist[PlayerKey(plr)] ~= nil
    end

    function LockGuard.RegisterLock(plr)
        if not plr then return end
        local key = PlayerKey(plr)
        local n = LockGuard.GetCount(plr) + 1
        LockGuard.Counts[key] = n
        if n >= MAX_LOCKS_PER_PLAYER then
            LockGuard.Blacklist[key] = plr.Name
        end
    end

    function LockGuard.IsLockedOut(plr)
        if LockGuard.IsBlacklisted(plr) then return true end
        return LockGuard.GetCount(plr) >= MAX_LOCKS_PER_PLAYER
    end
end

local function GetNearestTarget()
    local myHRP = _FZ.GetHRP(LocalPlayer)
    if not myHRP then return nil, math.huge end
    local best, bestDist = nil, math.huge
    local now = tick()
    for _, plr in ipairs(_FZ.Players:GetPlayers()) do
        if _FZ.TempSkipUntil[plr] and now >= _FZ.TempSkipUntil[plr] then
            _FZ.TempSkipUntil[plr] = nil
        end
        if not _FZ.TempSkipUntil[plr] and not LockGuard.IsLockedOut(plr) then
            local ok = select(1, EvaluateTarget(plr))
            if ok then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local dist = (hrp.Position - myHRP.Position).Magnitude
                if dist < bestDist then
                    best = plr
                    bestDist = dist
                end
            end
        end
    end
    return best, bestDist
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
function Frozy:Speed()
    return self:IsV4() and 250 or self.TweenSpeed
end
function Frozy:SnapRange()
    return self:IsV4() and 100 or self.SnapDist
end
function Frozy:ApplyWaterWalk(on)
    local map = _FZ.Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane")
    if not plane or not plane:IsA("BasePart") then plane = nil end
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
    local map = _FZ.Workspace:FindFirstChild("Map")
    local plane = map and map:FindFirstChild("WaterBase-Plane")
    self.WaterPlane = plane and plane:IsA("BasePart") and plane or nil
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

local function SetCharNoclip(char, enabled)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not enabled
        end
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
end

local function SetupFlightComponents(hrp)
    if Flight.Velocity and Flight.Velocity.Parent == hrp
        and Flight.Attachment and Flight.Attachment.Parent == hrp then
        return
    end

    ClearFlightComponents()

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

local function GetCombatStatus()
    local mainUI = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
    local bottomHUD = mainUI and mainUI:FindFirstChild("BottomHUDList")
    local inCombatUI = bottomHUD and bottomHUD:FindFirstChild("InCombat")

    if inCombatUI and inCombatUI.Visible then
        local rawText = ""
        if inCombatUI:IsA("TextLabel") then
            rawText = inCombatUI.Text
        else
            local childText = inCombatUI:FindFirstChildWhichIsA("TextLabel", true)
            if childText then rawText = childText.Text end
        end

        local lowerText = string.lower(rawText)
        local isBountyRisk = string.find(lowerText, "bounty at risk")
            or string.find(lowerText, "bounty")
        local isHonorRisk = string.find(lowerText, "honor at risk")
            or string.find(lowerText, "honor")

        if IsMarineTeam() and (isHonorRisk or IsMarineBountyRiskUI()) then
            return "BountyAtRisk"
        end
        if isBountyRisk or isHonorRisk then
            return "BountyAtRisk"
        end
        return "InCombatNoRisk"
    end

    if IsMarineTeam() and IsMarineBountyRiskUI() then
        return "BountyAtRisk"
    end
    return "NotInCombat"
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
local RE_EXECUTE_URL = (getgenv and getgenv().FrozyScriptURL) or "https://raw.githubusercontent.com/zerotwo-real/Autobounty.lua/refs/heads/main/Autobounty_fixed.lua"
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
    bar.Size = UDim2.new(0, 12 + (PANEL_COLUMNS - 1) * 134 + 140, 0, 42)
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
    parts[#parts + 1] = string.format('pcall(function() loadstring(game:HttpGet("%s"))() end)', RE_EXECUTE_URL)
    return table.concat(parts, "\n") .. "\n"
end

local ReExecuteQueued = false
local function QueueAutoReExecute()
    if ReExecuteQueued then return true end
    ReExecuteQueued = true
    local source = BuildReExecuteScript()
    if type(queue_on_teleport) == "function" then
        return select(1, pcall(queue_on_teleport, source))
    end
    if type(queueonteleport) == "function" then
        return select(1, pcall(queueonteleport, source))
    end
    if type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
        return select(1, pcall(syn.queue_on_teleport, source))
    end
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
local function FetchPublicServers()
    local servers = {}
    local ok, body = pcall(function()
        return game:HttpGet(("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId))
    end)
    if not ok or type(body) ~= "string" then return servers end
    local ok2, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
    if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then return servers end
    for _, s in ipairs(data.data) do
        local playing = tonumber(s.playing) or 0
        local maxPlayers = tonumber(s.maxPlayers) or 12
        if type(s.id) == "string" and s.id ~= game.JobId and playing < maxPlayers then
            servers[s.id] = { Region = "Unknown", Count = playing, Bounty = 0, Public = true }
        end
    end
    return servers
end

local function FetchServerList(timeout)
    local browser = _FZ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not browser then return FetchPublicServers() end
    local servers = {}
    local deadline = tick() + (timeout or 25)
    local MAX_PAGES, BATCH = 60, 4
    local nextPage, emptyBatches, goodCount = 1, 0, 0
    while nextPage <= MAX_PAGES and tick() < deadline do
        local pending, results = BATCH, {}
        for i = 0, BATCH - 1 do
            local page = nextPage + i
            task.spawn(function()
                local ok, result = InvokeTimeout(browser, 6, page)
                results[i + 1] = (ok and type(result) == "table") and result or false
                pending -= 1
            end)
        end
        nextPage += BATCH
        local began = tick()
        while pending > 0 and tick() - began < 8 do
            task.wait(0.05)
        end
        local added = 0
        for i = 1, BATCH do
            local result = results[i]
            if result then
                for job, info in pairs(result) do
                    if type(info) == "table" and type(job) == "string" then
                        local entry = {
                            Region = tostring(info.Region or "Unknown"),
                            Count = tonumber(info.Count) or 0,
                            Bounty = tonumber(info.Bounty) or 0
                        }
                        servers[job] = entry
                        added += 1
                        if HopPredicates.Strict and HopPredicates.Strict(entry) then goodCount += 1 end
                    end
                end
            end
        end
        if added == 0 then
            emptyBatches += 1
            if emptyBatches >= 2 then break end
        else
            emptyBatches = 0
        end
        if goodCount >= 6 then break end
        task.wait(0.2)
    end
    if next(servers) == nil then
        return FetchPublicServers()
    end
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

-- Only PUBLIC servers may be hop targets: private/reserved/VIP servers are rejected.
local HopPublicIds = nil
local HopBadJobs = {}
local HopLastJob = nil
local PublicIdCache = { At = 0, Ids = nil }

local function FetchPublicIds()
    if PublicIdCache.Ids and tick() - PublicIdCache.At < 60 then return PublicIdCache.Ids end
    local ids, count = {}, 0
    for _, order in ipairs({ "Asc", "Desc" }) do
        local cursor = nil
        for _ = 1, 8 do
            local url = ("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=%s&limit=100"):format(tostring(game.PlaceId), order)
            if cursor then url = url .. "&cursor=" .. cursor end
            -- Retry mit Wartezeit (Roblox rate-limitet die API gern mit HTTP 429)
            local body
            for attempt = 1, 3 do
                local ok, res = pcall(function() return game:HttpGet(url) end)
                if ok and type(res) == "string" and res ~= "" then body = res break end
                task.wait(1.5 * attempt)
            end
            if not body then break end
            local ok2, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
            if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then break end
            for _, srv in ipairs(data.data) do
                if type(srv.id) == "string" then
                    if ids[srv.id] == nil then count += 1 end
                    ids[srv.id] = tonumber(srv.playing) or 0
                end
            end
            local nextCursor = data.nextPageCursor
            if type(nextCursor) ~= "string" or nextCursor == "" then break end
            cursor = nextCursor
            task.wait(0.5)
        end
    end
    if count == 0 then
        -- Abruf fehlgeschlagen: eine aeltere (max. 10 Min) Liste weiterbenutzen statt "alles erlauben"
        if PublicIdCache.Ids and tick() - PublicIdCache.At < 600 then return PublicIdCache.Ids end
        return nil
    end
    PublicIdCache = { At = tick(), Ids = ids }
    return ids
end

local function LooksPrivate(info)
    for key, value in pairs(info) do
        if type(key) == "string" and value and value ~= 0 and value ~= "" then
            local k = key:lower()
            if k:find("private") or k:find("reserved") or k:find("vip") or k:find("accesscode") then
                return true
            end
        end
    end
    return false
end

local function CollectMatches(servers, predicate)
    local matches = {}
    if type(servers) ~= "table" then return matches end
    for job, info in pairs(servers) do
        -- Nur Server erlauben, die nachweislich in der oeffentlichen Roblox-Liste stehen.
        -- Ist die Liste nicht verfuegbar (HopPublicIds == nil), wird NICHT mehr blind erlaubt.
        local isPublic = info.Public == true or (not LooksPrivate(info) and HopPublicIds ~= nil and HopPublicIds[job] ~= nil)
        if job ~= game.JobId and not HopBadJobs[job] and isPublic and predicate(info) then
            table.insert(matches, { Job = job, Region = info.Region, Count = info.Count, Bounty = info.Bounty, Public = info.Public })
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
        local function stale()
            return token ~= HopToken or not HopActive()
        end
        local function giveUp(cooldown)
            ManualHop.Active = false
            ManualHop.Override = false
            HopPhase = "idle"
            HopCooldownUntil = tick() + (cooldown or HOP_LANDING_GRACE)
        end

        HopToast("Scanning servers...")
        do
            local okIds, ids = pcall(FetchPublicIds)
            HopPublicIds = okIds and ids or nil
        end
        local function loadServers()
            if HopPublicIds == nil then
                HopToast("Public server list unavailable, using fallback list")
                return FetchPublicServers()
            end
            return GetServerList()
        end
        local servers = loadServers()
        local target = PickServer(servers)
        if not target then
            ServerHopCache.List = nil
            servers = loadServers()
            target = PickServer(servers)
        end
        if not target and (ManualHop.Active or HopFailStreak >= 2) then
            local any = CollectMatches(servers, function() return true end)
            if #any > 0 then
                target = any[math.random(1, #any)]
                HopToast("No server in region " .. tostring(Settings.ServerRegion) .. ", using any server")
            end
        end

        if stale() then return end

        if not target then
            HopFailStreak += 1
            HopToast("No server found (region " .. tostring(Settings.ServerRegion) .. "). Try region Random.")
            task.wait(3)
            if stale() then return end
            giveUp(HOP_LANDING_GRACE)
            return
        end

        if RiskBlocksHop() then
            HopPhase = "preparing"
            HopPrepSince = tick()
            HopInterruptedByDanger = true
            return
        end

        if _FZ.CurrentTarget and not _FZ.Stay.Armed and not ManualHop.Active then
            -- a target appeared: cancel the hop instead of staying stuck in "matching"
            giveUp(3)
            return
        end

        HopFailStreak = 0
        HopToast(string.format("Teleporting: %s, %s players", tostring(target.Region), tostring(target.Count)))
        pcall(HUD.QueueAutoReExecute)
        pcall(Webhook.Notify, "hop", target)
        HopLastJob = target.Job
        local browser = _FZ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
        local sent, timedOut = false, false
        -- the game's own remote teleports from the server side; a direct client TeleportService call
        -- is only the fallback (it can fail with error 773 "place is restricted")
        if browser and not target.Public then
            local ok, _, to = InvokeTimeout(browser, 8, "teleport", target.Job)
            sent, timedOut = ok, to
        end
        if not sent and not timedOut then
            pcall(function()
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, target.Job, LocalPlayer)
            end)
        end
        task.wait(12)
        if token ~= HopToken then return end
        ServerHopCache.List = nil
        giveUp(10)
    end)
end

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
            if _FZ.Stay:Reached() then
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

do
    local FLEE_ASCEND = 1500
    local FLEE_PLAYER_RANGE = 1500

    local FleeReturnPos = nil
    local FleeStartY = nil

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
        FleeStartY = nil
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
            if not Settings.AutoFlee or not Settings.AutoBounty then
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
            if hpPercent <= Settings.AutoFleeHP then
                if not _FZ.FleeActive then
                    _FZ.FleeActive = true
                    FleeReturnPos = hrp.CFrame
                    FleeStartY = hrp.Position.Y
                    StopTween()
                end
                local climbed = hrp.Position.Y - (FleeStartY or hrp.Position.Y)
                if climbed < FLEE_ASCEND or PlayersWithinRange(FLEE_PLAYER_RANGE) > 0 then
                    _FZ.SafeCall(FleeUpLogic)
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

local M1_RANGE = 500

-- true when "don't kill" is on and this model is a player at/below the HP limit
function _FZ.IsLowPlayer(model, hum)
    if not Settings.FastAttackNoKill or not model or not hum then return false end
    if not _FZ.Players:GetPlayerFromCharacter(model) then return false end
    local pct = hum.Health / math.max(hum.MaxHealth, 1) * 100
    return pct <= (tonumber(Settings.FastAttackStopHP) or 20)
end

local function AddAttackTarget(list, seen, model, myPos)
    if not model or seen[model] or #list >= 15 then return end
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
        task.wait(math.max(0.05 - elapsed, 0.001))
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
            local valid = EvaluateTarget(_FZ.CurrentTarget)
            local gone = not _FZ.CurrentTarget:IsDescendantOf(_FZ.Players)
            if valid and not gone then
                _FZ.TargetInvalidSince = nil
                _FZ.CurrentTargetRoot = _FZ.CurrentTarget.Character
                    and _FZ.CurrentTarget.Character:FindFirstChild("HumanoidRootPart")
            else
                ResetTarget()
                _FZ.TargetInvalidSince = nil
            end
        end

        if _FZ.CurrentTarget and _FZ.TargetLockStart > 0
            and tick() - _FZ.TargetLockStart >= Settings.LockTime then
            _FZ.TempSkipUntil[_FZ.CurrentTarget] = tick() + TARGET_SKIP_TIME
            ResetTarget()
            _FZ.TargetInvalidSince = nil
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
            local noTargetsLong = _FZ.NoTargetSince ~= nil
                and tick() - _FZ.NoTargetSince >= (tonumber(Settings.NoTargetHopDelay) or 3)
            if IsBountyAtRisk() and _FZ.LastScanTime >= _FZ.TargetLostTime then
                HopInterruptedByDanger = true
                if not HopActive() then
                    DoServerHop()
                end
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
            bill.Adornee = head
            bill.Parent = head

            local info = Instance.new("TextLabel", bill)
            info.Name = "InfoLabel"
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

local function UpdateESPText(p, bill, hum, hrp, myHRP)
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
        barBG.Visible = Settings.ESP_ShowHealth
        if Settings.ESP_ShowHealth then
            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            barFG.Size = UDim2.fromScale(pct, 1)
            if pct > 0.5 then
                barFG.BackgroundColor3 = Color3.fromRGB(255 * (1 - pct) * 2, 255, 50)
            else
                barFG.BackgroundColor3 = Color3.fromRGB(255, 255 * pct * 2, 50)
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
                            UpdateESPText(p, objs.Billboard, hum, hrp, myHRP)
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

UI["FastAttack"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Fast Attack"),
    Value = Settings.FastAttack,
    Callback = function(value)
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
        Settings.FruitM1 = value
    end
})

UI["Dragonstorm"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Dragonstorm"),
    Value = Settings.Dragonstorm == true,
    Callback = function(value)
        Settings.Dragonstorm = value
    end
})

UI["VoidFruitM1"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Void Fruit M1"),
    Value = Settings.VoidFruitM1 == true,
    Callback = function(value)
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

UI["AutoFlee"] = Tabs.Attacks:Toggle({
    Title = _FZ.T("Auto Flee"),
    Desc = "",
    Value = Settings.AutoFlee,
    Callback = function(v)
        Settings.AutoFlee = v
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

local function SetWidgetValue(widget, kind, value)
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
    if _FZ.FrozyState and _FZ.FrozyState.Enabled then return true end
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



-- ===== Frozy Hub section: only ONE of (Auto Bounty, Frozy Hub) can be active at a time =====
function _FZ.LoadFrozyTabs(WindUI, Window, FRZ_Host, FRZ_State)
-- Frozy tabs (embedded)
local _RJ = {}
_RJ.RunService = game:GetService("RunService")
_RJ.HttpService = game:GetService("HttpService")
_RJ.Players = game:GetService("Players")
_RJ.ReplicatedStorage = game:GetService("ReplicatedStorage")
_RJ.Workspace = game:GetService("Workspace")
_RJ.UIS = game:GetService("UserInputService")
local LocalPlayer = _RJ.Players.LocalPlayer
_RJ.CONFIG_FILE = "FROZY_NEW_C.json"

_RJ.World1 = game.PlaceId == 2753915549 or game.PlaceId == 85211729168715
_RJ.World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
_RJ.World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089

_RJ.ConfigTransient = {
	SelectPly = true,
	TeleportPly = true,
	SpectatePlys = true,
}

_RJ.Defaults = {
	FastAttackMode = "模式2(部分账号失效用)",
	FastAttackMobs = true,
	FastAttackPlayers = true,
	GunM1Mobs = false,
	GunM1Players = false,
	M1FireInterval = 0.2,
	FruitM1 = false,
	VoidFruitM1 = false,
	AutoHaki = false,
	AutoKen = false,
	AutoV3 = false,
	AutoV4 = false,
	AutoFlee = false,
	AutoFleeHP = 30,
	RaidChip = "Flame",
	AutoSoru = false,

	translateSpeed = 50,
	translateAccel = false,
	jumpHeight = 50,
	jumpEnabled = false,
	InfiniteJump = false,
	Fly = false,
	FlySpeed = 50,
	Noclip = false,
	BoatNoclip = false,
	DashLengthEnabled = false,
	DashLength = 5,
	DodgeNoCooldown = false,
	WalkOnWater = false,
	RemoveWater = false,

	ESPEnabled = true,
	ESP_Name = true,
	ESP_Level = true,
	ESP_Bounty = true,
	ESP_Fruit = true,
	ESP_Distance = true,
	ESP_HP = true,
	ESP_TextSize = 14,
	ESP_Highlight = false,
	ESP_HighlightColor = "FF0000",
	ESP_Layout = "经典",
	ESP_Avatar = false,
	ESP_AvatarSide = "右边",
	ESP_NameColor = "FFFF00",
	ESP_LevelColor = "00FF00",
	ESP_BountyColor = "FFD700",
	ESP_FruitColor = "FF69B4",
	ESP_DistanceColor = "00FFFF",
	ESP_HPColor = "FF5555",

	currentZoom = 0,
	RemoveLava = false,
	RemoveFog = false,
	ClickJump = false,
	BringMobs = false,

	TeleportOffsetX = 0,
	TeleportOffsetY = 0,
	TeleportOffsetZ = 0,
	SelectPly = "",
	TeleportPly = false,
	SpectatePlys = false,
	Lock2 = false,
	TweenNearest = false,
	TweenSpeed = 180,
	LockHotkey = false,
	LockHotkeyKey = "H",

	SilentAimM1R = false,
	SilentAimSkill = false,
	SilentAimSkills = { "Z", "X", "C", "V", "F" },
	SilentAimShowFOV = false,
	SilentAimFOV = 100,
	SilentAimPart = "Head",
	SilentAimFOVThickness = 2,
	SilentAimFOVTransparency = 1,
	SilentAimTargetPlayers = false,
	SilentAimTargetMobs = false,
	SilentAimShowLine = false,
	SilentAimFOVMode = "跟随鼠标",
	SilentAimTeamCheck = false,
	SilentAimExcludePVP = false,
	SilentAimExcludeSafeZone = false,
	SilentAimMethod = "鼠标最近的玩家",

	ServerRegion = "Singapore",
	HopPlayerRange = "1-12",
	HopBountyRange = "大于3m",
	HopMinPlayers = 1,
	HopMaxPlayers = 12,
	HopMinBounty = 3000001,
	HopMaxBounty = 999999999,
	Theme = "Dark",
}

for key, defaultValue in pairs(_RJ.Defaults) do
	if _G[key] == nil then
		_G[key] = defaultValue
	end
end

_RJ.ConfigKeys = {}
for key in pairs(_RJ.Defaults) do
	if not _RJ.ConfigTransient[key] then
		_RJ.ConfigKeys[#_RJ.ConfigKeys + 1] = key
	end
end
table.sort(_RJ.ConfigKeys)

_RJ.ConfigDirty = false
_RJ.ConfigSaving = false
_RJ.ConfigReady = false
_RJ.ConfigLoadedData = {}

function _RJ.EnsureConfigFolder()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" then
		local dir = _RJ.CONFIG_FILE:match("^(.-)/[^/]+$")
		if dir and not isfolder(dir) then
			makefolder(dir)
		end
		return true
	end
	return false
end

function _RJ.DeepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in pairs(value) do
		copy[k] = _RJ.DeepCopy(v)
	end
	return copy
end

function _RJ.CollectConfig()
	local data = {}
	for _, key in ipairs(_RJ.ConfigKeys) do
		local value = _G[key]
		if value ~= nil then
			data[key] = _RJ.DeepCopy(value)
		end
	end
	return data
end

function _RJ.ApplyConfigData(data)
	if type(data) ~= "table" then
		return
	end
	for _, key in ipairs(_RJ.ConfigKeys) do
		if data[key] ~= nil then
			_G[key] = _RJ.DeepCopy(data[key])
		end
	end
end

function _RJ.SaveConfig(force)
	if _RJ.ConfigSaving or FRZ_State.SuspendSave then
		return false
	end
	if not force and not _RJ.ConfigDirty then
		return false
	end
	if typeof(writefile) ~= "function" then
		return false
	end
	_RJ.ConfigSaving = true
	local ok = pcall(function()
		_RJ.EnsureConfigFolder()
		local payload = _RJ.CollectConfig()
		writefile(_RJ.CONFIG_FILE, _RJ.HttpService:JSONEncode(payload))
	end)
	if ok then
		_RJ.ConfigDirty = false
	end
	_RJ.ConfigSaving = false
	return ok
end

function _RJ.QueueSaveConfig()
	if not _RJ.ConfigReady or FRZ_State.SuspendSave then
		return
	end
	_RJ.ConfigDirty = true
end

function _RJ.SaveConfiguration()
	_RJ.QueueSaveConfig()
end

function _RJ.MigrateLegacyKeys(data)
	local migrated = false
	for _, key in ipairs(_RJ.ConfigKeys) do
		if data[key] == nil then
			local legacy = data["G_" .. key]
			if legacy ~= nil then
				data[key] = legacy
				migrated = true
			end
		end
	end
	if migrated then
		for _, key in ipairs(_RJ.ConfigKeys) do
			data["G_" .. key] = nil
		end
	end
	return migrated
end

function _RJ.MigrateAuraKeys(data)
	local migrated = false
	local function ReadOld(name)
		local v = data[name]
		if v == nil then
			v = data["G_" .. name]
		end
		return v
	end
	local function Seed(newKey, value)
		if data[newKey] == nil and value ~= nil then
			data[newKey] = value
			migrated = true
		end
	end

	local oldMobs = ReadOld("AttackMobs")
	local oldPlayers = ReadOld("AttackPlayers")
	local fastMobs, fastPlayers = oldMobs, oldPlayers
	if ReadOld("FastAttack") == false then
		fastMobs, fastPlayers = false, false
	end
	local gunMobs, gunPlayers = oldMobs, oldPlayers
	if ReadOld("DragonGunM1") == false then
		gunMobs, gunPlayers = false, false
	end

	Seed("FastAttackMobs", fastMobs)
	Seed("FastAttackPlayers", fastPlayers)
	Seed("GunM1Mobs", gunMobs)
	Seed("GunM1Players", gunPlayers)
	for _, name in ipairs({ "FastAttack", "AttackMobs", "AttackPlayers", "DragonGunM1" }) do
		if data[name] ~= nil then
			data[name] = nil
			migrated = true
		end
		if data["G_" .. name] ~= nil then
			data["G_" .. name] = nil
			migrated = true
		end
	end
	return migrated
end

function _RJ.LoadConfig()
	if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then
		return false
	end
	if not isfile(_RJ.CONFIG_FILE) then
		return false
	end
	local ok, data = pcall(function()
		return _RJ.HttpService:JSONDecode(readfile(_RJ.CONFIG_FILE))
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	local migrated = _RJ.MigrateLegacyKeys(data)
	if _RJ.MigrateAuraKeys(data) then
		migrated = true
	end
	if migrated then
		_RJ.ConfigDirty = true
	end
	_RJ.ConfigLoadedData = data
	_RJ.ApplyConfigData(data)
	return true
end

_RJ.LoadConfig()
_RJ.ConfigReady = true

task.spawn(function()
	local lastRaw = nil
	while task.wait(1) do
		if not _RJ.ConfigReady then
			continue
		end
		local ok, raw = pcall(function()
			return _RJ.HttpService:JSONEncode(_RJ.CollectConfig())
		end)
		if ok and raw then
			if raw ~= lastRaw then
				lastRaw = raw
				_RJ.ConfigDirty = true
			end
		end
		if _RJ.ConfigDirty then
			_RJ.SaveConfig(true)
		end
	end
end)

_RJ.Translations = {
	["人挤人中心"] = "Frozy",
	["主要功能"] = "Main",
	["杀戮光环"] = "Aura",
	["ESP"] = "ESP",
	["FOV"] = "ESP Draw",
	["绘制"] = "ESP Draw",
	["传送"] = "Teleport",
	["杂项"] = "Misc",
	["服务器"] = "Server",
	["设置"] = "Settings",
	["商店"] = "Shop",
	["公告"] = "Announcement",

	["快速攻击模式"] = "Fast Attack Mode",
	["快速攻击攻击怪物"] = "Fast Attack Mobs",
	["快速攻击攻击玩家"] = "Fast Attack Players",
	["枪械m1攻击怪物"] = "Gun M1 Mobs",
	["枪械m1攻击玩家"] = "Gun M1 Players",
	["枪械 m1 发射间隔"] = "Gun M1 Fire Interval",
	["果实m1"] = "Fruit M1",
	["虚空果实m1"] = "Void Fruit M1",
	["模式1"] = "Mode 1",
	["模式2(部分账号失效用)"] = "Mode 2 (fails on some accounts)",
	["聚怪"] = "Mob Gather",

	["移动速度"] = "Move Speed",
	["加速开关"] = "Speed Boost",
	["跳跃高度"] = "Jump Height",
	["高跳开启"] = "High Jump",
	["无限跳跃"] = "Infinite Jump",
	["穿墙"] = "Noclip",
	["船穿墙"] = "Boat Noclip",
	["飞行"] = "Fly",
	["飞行速度"] = "Fly Speed",
	["自动武装色"] = "Auto Haki",
	["自动开启见闻色(静默)"] = "Auto Ken (Silent)",
	["自动 V3"] = "Auto V3",
	["自动 V4"] = "Auto V4",
	["自动瞬步"] = "Auto Soru",
	["逃跑血量阈值(%)"] = "Flee HP Threshold (%)",

	["ESP 开关"] = "ESP Toggle",
	["显示玩家名字"] = "Show Player Name",
	["显示玩家等级"] = "Show Player Level",
	["显示玩家赏金"] = "Show Bounty",
	["显示恶魔果实"] = "Show Fruit",
	["显示距离"] = "Show Distance",
	["显示血量"] = "Show HP",
	["高亮显示玩家"] = "Highlight Players",
	["高亮颜色"] = "Highlight Color",
	["ESP 字体大小"] = "ESP Text Size",
	["ESP 排版"] = "ESP Layout",
	["经典"] = "Classic",
	["血条样式"] = "HP Bar Style",
	["名字颜色"] = "Name Color",
	["等级颜色"] = "Level Color",
	["赏金颜色"] = "Bounty Color",
	["果实颜色"] = "Fruit Color",
	["距离颜色"] = "Distance Color",
	["血量颜色"] = "HP Color",
	["显示玩家头像"] = "Show Player Avatar",
	["头像位置"] = "Avatar Position",
	["左边"] = "Left",
	["右边"] = "Right",

	["视角缩放距离"] = "Camera Zoom",
	["冲刺无冷却"] = "Dodge No Cooldown",
	["冲刺距离修改开关"] = "Dash Length Toggle",
	["冲刺距离"] = "Dash Length",
	["减画质"] = "Reduce Graphics",
	["移除岩浆 (需重进恢复)"] = "Remove Lava (rejoin to restore)",
	["移除雾 (需重进恢复)"] = "Remove Fog (rejoin to restore)",
	["水上行走"] = "Walk on Water",
	["删除水面"] = "Remove Water Surface",
	["解帧数限制 (仅电脑)"] = "Unlock FPS (PC only)",
	["左键位移"] = "Left-Click Dash",

	["选择目标玩家"] = "Select Target Player",
	["刷新玩家列表"] = "Refresh Player List",
	["观战玩家"] = "Spectate Player",
	["平滑传送至玩家"] = "Tween TP to Player",
	["统一传送速度"] = "Tween Speed",
	["锁人2"] = "Lock 2",
	["传送至最近玩家"] = "TP to Nearest Player",
	["锁人2开启"] = "Lock 2 Started",
	["锁人2关闭"] = "Lock 2 Stopped",
	["最近玩家传送开启"] = "Nearest TP Started",
	["最近玩家传送关闭"] = "Nearest TP Stopped",
	["已停止锁定目标"] = "Stopped locking target",
	["平滑追踪目标，近距离自动锁定"] = "Smooth chase, auto lock when close",
	["平滑追踪最近的玩家"] = "Smoothly chases the nearest player",
	["X轴偏移"] = "X Offset",
	["Y轴偏移"] = "Y Offset",
	["Z轴偏移"] = "Z Offset",
	["快捷传送点"] = "Quick TP Point",
	["豪宅"] = "Mansion",
	["天鹅房间"] = "Swan Room",
	["鬼船"] = "Ship Inside",
	["僵尸岛"] = "Ship Outside",
	["海洋城堡"] = "Castle of the Sea",
	["海龟豪宅"] = "Turtle Mansion",
	["司法"] = "Justice",
	["九头蛇"] = "Hydra",

	["自瞄范围设置"] = "Aimbot Range Settings",
	["显示 FOV 范围"] = "Show FOV Range",
	["FOV 位置"] = "FOV Position",
	["FOV 半径大小"] = "FOV Radius",
	["FOV 范围颜色"] = "FOV Range Color",
	["自瞄设置"] = "Aimbot Settings",
	["M1 自瞄"] = "M1 Aimbot",
	["技能自瞄"] = "Skill Aimbot",
	["指定技能自瞄"] = "Aimbot Skills",
	["瞄准玩家"] = "Target Players",
	["瞄准 NPC"] = "Target NPCs",
	["团队检测"] = "Team Check",
	["排除未开启pvp"] = "Exclude PvP Disabled",
	["排除安全区"] = "Exclude Safe Zone",
	["显示锁定红线"] = "Show Lock Line",
	["瞄准部位"] = "Target Part",
	["静默瞄准方法"] = "Silent Aim Method",
	["鼠标最近的玩家"] = "Closest to Mouse",
	["最近的玩家"] = "Closest Player",
	["选择玩家"] = "Selected Player",
	["跟随鼠标"] = "Follow Mouse",
	["屏幕中心"] = "Screen Center",

	["快捷键锁人"] = "Hotkey Lock",
	["锁人快捷键"] = "Lock Hotkey",
	["快捷锁人"] = "Quick Hotkey Lock",
	["未锁定"] = "Not Locked",
	["距离: "] = "Distance: ",
	["米"] = "m",
	["快捷键: "] = "Hotkey: ",
	["按下按键开始锁定"] = "Press the key to lock",
	["解除锁定"] = "Unlock",
	["开始锁定"] = "Start Lock",
	["正在锁人: "] = "Locking: ",
	["正在锁人..."] = "Locking...",
	["环绕锁人"] = "Orbit Lock",
	["M1 R 自瞄"] = "M1 R Aimbot",
	["选择瞄准玩家"] = "Select Aimbot Player",

	["重置数据"] = "Reset Stats",
	["重置种族"] = "Reroll Race",
	["切换海盗"] = "Join Pirates",
	["切换海军"] = "Join Marines",
	["更换吸血鬼"] = "Change to Ghoul",
	["更换机器人"] = "Change to Cyborg",

	["重进服务器"] = "Rejoin Server",
	["选择服务器区域"] = "Select Server Region",
	["跳服时搜索的服务器区域"] = "Server region used when hopping",
	["跳服时过滤人数范围"] = "Player-count range filter when hopping",
	["跳服时过滤赏金范围"] = "Bounty range filter when hopping",
	["选择人数"] = "Select Players",
	["人数设置"] = "Players Setting",
	["选择赏金"] = "Select Bounty",
	["赏金设置"] = "Bounty Setting",
	["跳服"] = "Server Hop",
	["服务器id"] = "Server ID",
	["输入服务器id"] = "Enter Server ID",
	["加入服务器 id"] = "Join Server ID",
	["自动跳服"] = "Auto Server Hop",
	["准备跳服..."] = "Preparing server hop...",
	["设置区域为: "] = "Region set to: ",
	["区域设置"] = "Region Settings",
	["已切换为: "] = "Switched to: ",
	["跳服失败"] = "Server hop failed",
	["请重新加入游戏"] = "Please rejoin the game",
	["匹配到服务器"] = "Matched Server",
	["未找到匹配的服务器"] = "No matching server found",
	["地区: "] = "Region: ",
	["人数: "] = "Players: ",
	["赏金: "] = "Bounty: ",
	["大于3m"] = ">3M",
	["大于5m"] = ">5M",
	["大于10m"] = ">10M",
	["大于15m"] = ">15M",
	["大于25m"] = ">25M",
	["大于35m"] = ">35M",
	["大于50m"] = ">50M",

	["窗口切换键"] = "Toggle Window Key",
	["切换窗口显示状态"] = "Toggle window visibility",
	["选择主题"] = "Select Theme",
	["保存配置"] = "Save Config",
	["加载配置"] = "Load Config",
	["加载完成"] = "Loaded",
	["自动保存已开启"] = "Auto Save On",

	["请加入我们的服务器"] = "Join our server",
	["复制 Discord 邀请链接"] = "Copy Discord invite link",
	["已复制 Discord 链接"] = "Discord link copied",
	["宣传图"] = "Banner",
	["声明"] = "Disclaimer",
	["此脚本完全免费开源 禁止拿去圈钱"] = "This script is free and open source. Do not sell it.",
	["点击复制"] = "Click to copy",
	["已复制链接"] = "Link copied",

	["自动逃跑/袭击"] = "Auto Flee / Raid",
	["取出果实: 已取出 "] = "Unstore fruit: took out ",
	["取出果实: 取出失败"] = "Unstore fruit: failed to take one out",
	["副本: 召唤袭击"] = "Raid: summoning",
	["副本: 未找到袭击按钮"] = "Raid: summon button not found",
	["副本: 召唤失败"] = "Raid: summon failed",
	["副本: 没有袭击芯片"] = "Raid: no raid chip",

	["复制成功"] = "Copied",
	["已复制当前服务器ID"] = "Current server ID copied",
	["操作失败"] = "Operation Failed",
	["请先输入服务器ID"] = "Please enter server ID first",
	["请先选择目标玩家"] = "Select target player first",
	["已设置为"] = "Set to",
	["未授权"] = "Unauthorized",
	["该功能仅限授权用户"] = "Authorized users only",
	["观战中断"] = "Spectate Interrupted",
	["观战结束"] = "Spectate Ended",
	["目标玩家不存在/角色消失"] = "Target player not found",
	["已恢复本地视角"] = "Camera restored",
	["传送开启"] = "Teleport Started",
	["传送关闭"] = "Teleport Stopped",
	["已开始传送玩家（偏移X:"] = "Started teleporting player (offset X:",
	["已停止传送目标玩家"] = "Stopped teleporting to target",

	["开始"] = "Start",
	["停止"] = "Stop",
	["加速"] = "Speed Up",
	["减速"] = "Slow Down",
	["关闭"] = "Close",
	["隐藏"] = "Hide",
	["显示"] = "Show",

	["水果: "] = "Fruit: ",
	["生命 "] = "HP ",
	["海军"] = "Marine",
	["海贼"] = "Pirate",
	["⚔ PVP已开启 "] = "⚔ PvP On ",
	["PvP已关闭 "] = "PvP Off ",
}

_RJ.ActiveLanguage = "English"
do
	local requested
	if typeof(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		if ok and type(env) == "table" then
			requested = env.Language
		end
	end
	if requested == nil then
		requested = _G.Language
	end
	if type(requested) == "string" then
		local normalized = requested:lower()
		if normalized == "english" or normalized == "en" or requested == "英文" then
			_RJ.ActiveLanguage = "English"
		end
	end
end

function _RJ.L(text)
	if _RJ.ActiveLanguage == "English" then
		local translated = _RJ.Translations[text]
		if translated ~= nil then
			return translated
		end
	end
	return text
end

_G.FOVMode = _G.SilentAimFOVMode or "跟随鼠标"
_RJ.availableThemesCheck = WindUI:GetThemes()
if not _RJ.availableThemesCheck[_G.Theme] then
	_G.Theme = "Dark"
end
function _RJ.MakeTab(cfg)
	if FRZ_Host == Window and type(cfg) == "table" and cfg.Title then cfg.Title = "Frozy " .. tostring(cfg.Title) end
	local tab = FRZ_Host:Tab(cfg)
	local proxy = {}
	function proxy:Toggle(config)
		local userCb = type(config.Callback) == "function" and config.Callback or function() end
		local rec = { State = config.Value == true, Callback = userCb }
		config.Callback = function(v, ...)
			if v == true and not FRZ_State.Enabled then
				task.defer(function()
					if rec.Element then pcall(function() rec.Element:Set(false) end) end
				end)
				FRZ_State.Notify("Frozy Hub is disabled. Turn on 'Enable Frozy Hub' in the Frozy Control tab.")
				return
			end
			rec.State = v == true
			return userCb(v, ...)
		end
		rec.Element = tab:Toggle(config)
		FRZ_State.Toggles[#FRZ_State.Toggles + 1] = rec
		return rec.Element
	end
	return setmetatable(proxy, { __index = function(_, key)
		local member = tab[key]
		if type(member) == "function" then
			return function(_, ...) return member(tab, ...) end
		end
		return member
	end })
end
_RJ.FRZ = {
	[_RJ.L("公告")] = _RJ.MakeTab({ Title = "Discord" }),
	[_RJ.L("主要功能")] = _RJ.MakeTab({ Title = _RJ.L("主要功能") }),
	[_RJ.L("杀戮光环")] = _RJ.MakeTab({ Title = _RJ.L("杀戮光环") }),
	["ESP"] = _RJ.MakeTab({ Title = "ESP" }),
	[_RJ.L("绘制")] = _RJ.MakeTab({ Title = _RJ.L("FOV") }),
	[_RJ.L("传送")] = _RJ.MakeTab({ Title = _RJ.L("传送") }),
	[_RJ.L("杂项")] = _RJ.MakeTab({ Title = _RJ.L("杂项") }),
	[_RJ.L("商店")] = _RJ.MakeTab({ Title = _RJ.L("商店") }),
	[_RJ.L("服务器")] = _RJ.MakeTab({ Title = _RJ.L("服务器") }),
	[_RJ.L("设置")] = _RJ.MakeTab({ Title = _RJ.L("设置") }),
}
function _RJ.ConfigGet(key)
	return _G[key]
end

function _RJ.Bind(key, hook)
	return function(value)
		_G[key] = value
		if type(hook) == "function" then
			hook(value)
		elseif type(hook) == "table" then
			if value then
				if hook.Start then
					hook.Start()
				end
			else
				if hook.Stop then
					hook.Stop()
				end
			end
		end
		_RJ.SaveConfiguration()
	end
end

_RJ.M1_RANGE = 500
_RJ.Net = _RJ.ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
_RJ.RegisterAttack = _RJ.Net:WaitForChild("RE/RegisterAttack")
_RJ.RegisterHit = _RJ.Net:WaitForChild("RE/RegisterHit")
_RJ.RemoteSeed = _RJ.Net:FindFirstChild("seed")
_RJ.State = { FoundRemote = nil, FoundRemoteId = nil, LastAttack = 0 }
task.spawn(function()
	local folders = {
		_RJ.ReplicatedStorage:FindFirstChild("Util"),
		_RJ.ReplicatedStorage:FindFirstChild("Common"),
		_RJ.ReplicatedStorage:FindFirstChild("Remotes"),
		_RJ.ReplicatedStorage:FindFirstChild("Assets"),
		_RJ.ReplicatedStorage:FindFirstChild("FX"),
	}
	local function checkChild(child)
		if child:IsA("RemoteEvent") and child:GetAttribute("Id") then
			_RJ.State.FoundRemoteId = child:GetAttribute("Id")
			_RJ.State.FoundRemote = child
		end
	end
	for _, folder in ipairs(folders) do
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				checkChild(child)
			end
			folder.ChildAdded:Connect(checkChild)
		end
	end
end)

function _RJ.GetTargets()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return {}
	end
	local targets = {}
	local myPos = root.Position
	local function collect(container, include)
		if not container or not include then
			return
		end
		for _, model in ipairs(container:GetChildren()) do
			if model == char then
				continue
			end
			local tRoot = model:FindFirstChild("HumanoidRootPart")
			local tHum = model:FindFirstChildOfClass("Humanoid")
			if tRoot and tHum and tHum.Health > 0 then
				if (tRoot.Position - myPos).Magnitude < _RJ.M1_RANGE then
					table.insert(targets, { Model = model, Root = tRoot, Head = model:FindFirstChild("Head") or tRoot })
				end
			end
		end
	end
	collect(workspace:FindFirstChild("Enemies"), _G.FastAttackMobs)
	collect(workspace:FindFirstChild("Characters"), _G.FastAttackPlayers)
	return targets
end
function _RJ.PerformAttack(useEncryptedChannel)
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hasTool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
	if not hasTool then
		return
	end
	local targets = _RJ.GetTargets()
	if #targets == 0 then
		return
	end
	local mainTarget = targets[1]
	local hitList = {}
	for i, target in ipairs(targets) do
		table.insert(hitList, { target.Model, target.Root })
	end
	pcall(function()
		_RJ.RegisterAttack:FireServer(0)
		_RJ.RegisterHit:FireServer(mainTarget.Head, hitList)
	end)
	if useEncryptedChannel and _RJ.State.FoundRemote and _RJ.State.FoundRemoteId then
		pcall(function()
			local seedValue = _RJ.RemoteSeed and _RJ.RemoteSeed:InvokeServer() or 1
			local encryptedId = bit32.bxor(_RJ.State.FoundRemoteId + 909090, seedValue * 2)
			local rawName = "RE/RegisterHit"
			local timestamp = math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1
			local encryptedName = string.gsub(rawName, ".", function(c)
				return string.char(bit32.bxor(string.byte(c), timestamp))
			end)
			_RJ.State.FoundRemote:FireServer(encryptedName, encryptedId, mainTarget.Head, hitList)
		end)
	end
end
task.spawn(function()
	while true do
		if not (_G.FastAttackMobs or _G.FastAttackPlayers) then
			task.wait(0.3)
			continue
		end
		local startTime = tick()
		pcall(_RJ.PerformAttack, _G.FastAttackMode ~= "模式1")
		local elapsed = tick() - startTime
		task.wait(math.max(0.05 - elapsed, 0.001))
	end
end)
_RJ.FRZ[_RJ.L("杀戮光环")]:Dropdown({
	Title = _RJ.L("快速攻击模式"),
	Values = { "模式1", "模式2(部分账号失效用)" },
	Value = _RJ.ConfigGet("FastAttackMode"),
	Callback = _RJ.Bind("FastAttackMode"),
})
_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
	Title = _RJ.L("快速攻击攻击怪物"),
	Value = _RJ.ConfigGet("FastAttackMobs"),
	Callback = _RJ.Bind("FastAttackMobs"),
})
_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
	Title = _RJ.L("快速攻击攻击玩家"),
	Value = _RJ.ConfigGet("FastAttackPlayers"),
	Callback = _RJ.Bind("FastAttackPlayers"),
})
task.spawn(function()
	local Players = game:GetService("Players")
	local RepStorage = game:GetService("ReplicatedStorage")
	local WS = workspace
	local player = Players.LocalPlayer

	local Net = RepStorage:WaitForChild("Modules"):WaitForChild("Net")
	local ShootGunEvent = Net:WaitForChild("RE/ShootGunEvent")
	local Validator2 = RepStorage:WaitForChild("Remotes"):WaitForChild("Validator2")

	local shootFunc, idx, dragonReady = nil, {}, false
	local LIMB_PARTS = {
		"Head",
		"UpperTorso",
		"LowerTorso",
		"LeftUpperArm",
		"RightUpperArm",
		"LeftLowerArm",
		"RightLowerArm",
		"LeftUpperLeg",
		"RightUpperLeg",
		"LeftLowerLeg",
		"RightLowerLeg",
		"HumanoidRootPart",
	}

	local VALID_SEA_ENEMIES = {
		"Terrorshark",
		"Shark",
		"Piranha",
		"Fish Crew Member",
		"Haunted Crew Member",
		"FishBoat",
		"PirateBrigade",
		"PirateGrandBrigade",
	}

	local function getRandomLimb(character)
		if not character then
			return nil
		end
		local available = {}
		for _, name in ipairs(LIMB_PARTS) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				available[#available + 1] = part
			end
		end
		if #available == 0 then
			return character:FindFirstChild("HumanoidRootPart")
		end
		return available[math.random(1, #available)]
	end

	local function initDragon()
		if dragonReady then
			return
		end
		local success = pcall(function()
			local cc = require(RepStorage:WaitForChild("Controllers"):WaitForChild("CombatController"))
			for _, v in ipairs(debug.getupvalues(cc.Attack)) do
				if type(v) == "function" then
					for i, uv in ipairs(debug.getupvalues(v)) do
						if uv == 727595 then
							shootFunc = v
							idx = { u25 = i - 3, u21 = i - 2, u24 = i - 1, u20 = i, u22 = i + 1, u23 = i + 2, u26 = i
								+ 3 }
							break
						end
					end
					if shootFunc then
						break
					end
				end
			end
		end)
		if success and shootFunc then
			dragonReady = true
		end
	end

	local function fireShot(pos, hit)
		if not shootFunc then
			return
		end
		local u20 = debug.getupvalue(shootFunc, idx.u20)
		local u21 = debug.getupvalue(shootFunc, idx.u21)
		local u22 = debug.getupvalue(shootFunc, idx.u22)
		local u23 = debug.getupvalue(shootFunc, idx.u23)
		local u24 = debug.getupvalue(shootFunc, idx.u24)
		local u25 = debug.getupvalue(shootFunc, idx.u25)
		local u26 = debug.getupvalue(shootFunc, idx.u26)
		local u79 = u25 * u21
		local u80 = (u24 * u21 + u25 * u20) % u22
		u80 = (u80 * u22 + u79) % u23
		u24 = math.floor(u80 / u22)
		u25 = u80 - u24 * u22
		u26 = u26 + 1
		debug.setupvalue(shootFunc, idx.u24, u24)
		debug.setupvalue(shootFunc, idx.u25, u25)
		debug.setupvalue(shootFunc, idx.u26, u26)
		Validator2:FireServer(math.floor(u80 / u23 * 16777215), u26)
		ShootGunEvent:FireServer(pos, { hit })
	end

	local function getAllPlayerBoatModels()
		local models = {}
		local boats = WS:FindFirstChild("Boats")
		if boats then
			for _, v in ipairs(boats:GetChildren()) do
				local owner = v:FindFirstChild("Owner")
				if owner and owner.Value and tostring(owner.Value) ~= "" then
					models[v.Name] = true
				end
			end
		end
		return models
	end

	local function IsSilentAimEnemy(target)
		if not target or target == player then
			return false
		end
		local main = player:FindFirstChild("PlayerGui") and player.PlayerGui:FindFirstChild("Main")
		local frame = main
			and main:FindFirstChild("Allies")
			and main.Allies:FindFirstChild("Container")
			and main.Allies.Container:FindFirstChild("Allies")
			and main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
			and main.Allies.Container.Allies.ScrollingFrame:FindFirstChild("Frame")
		if frame and frame:FindFirstChild(target.Name) then
			return false
		end
		local myTeam = player.Team
		local targetTeam = target.Team
		if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then
			return false
		end
		return true
	end

	local function IsRubberTarget(target)
		local isRubber = false
		pcall(function()
			local fruit = target.Data.DevilFruit.Value
			if typeof(fruit) == "string" and fruit:find("Rubber") then
				isRubber = true
			end
		end)
		return isRubber
	end

	local AttackRange = 450

	local function getClosestSeaTarget()
		local char = player.Character
		if not char then
			return nil
		end
		local myHRP = char:FindFirstChild("HumanoidRootPart")
		if not myHRP then
			return nil
		end

		local best, bestDist = nil, AttackRange
		local playerBoats = getAllPlayerBoatModels()

		if _G.GunM1Mobs then
			local seaBeasts = WS:FindFirstChild("SeaBeasts")
			if seaBeasts then
				for _, e in ipairs(seaBeasts:GetChildren()) do
					local hrp = e:FindFirstChild("HumanoidRootPart")
					local hp = e:FindFirstChild("Health")
					if hrp and hp and hp:IsA("ValueBase") and hp.Value > 0 then
						local segment = e:FindFirstChild("Leviathan Segment")
						if segment then
							local dist = (segment.Position - myHRP.Position).Magnitude
							if dist < bestDist then
								bestDist = dist
								best = segment
							end
						end
						local dist = (hrp.Position - myHRP.Position).Magnitude
						if dist < bestDist then
							bestDist = dist
							best = getRandomLimb(e) or hrp
						end
					end
				end
			end

			local enemies = WS:FindFirstChild("Enemies")
			if enemies then
				for _, e in ipairs(enemies:GetChildren()) do
					if not table.find(VALID_SEA_ENEMIES, e.Name) then
						continue
					end
					if playerBoats[e.Name] then
						continue
					end

					local engine = e:FindFirstChild("Engine")
					local isBoat = engine and e:FindFirstChild("VehicleSeat")
					if isBoat then
						local hp = e:FindFirstChild("Health")
						if hp and hp:IsA("ValueBase") and hp.Value > 0 then
							local dist = (engine.Position - myHRP.Position).Magnitude
							if dist < bestDist then
								bestDist = dist
								best = engine
							end
						end
					else
						local hrp = e:FindFirstChild("HumanoidRootPart")
						local hum = e:FindFirstChildOfClass("Humanoid")
						if hrp and hum and hum.Health > 0 then
							local dist = (hrp.Position - myHRP.Position).Magnitude
							if dist < bestDist then
								bestDist = dist
								best = getRandomLimb(e) or hrp
							end
						end
					end
				end
			end

			local function scanNPC(node, depth)
				if not node then
					return
				end
				for _, enemy in node:GetChildren() do
					local eHum = enemy:FindFirstChildOfClass("Humanoid")
					local eRoot = enemy:FindFirstChild("HumanoidRootPart")
					if eRoot and eHum and eHum.Health > 0 then
						local dist = (eRoot.Position - myHRP.Position).Magnitude
						if dist < bestDist then
							bestDist = dist
							best = getRandomLimb(enemy) or eRoot
						end
					elseif depth < 3 and not enemy:IsA("BasePart") then
						scanNPC(enemy, depth + 1)
					end
				end
			end
			scanNPC(WS:FindFirstChild("Enemies"), 0)
			scanNPC(WS:FindFirstChild("SeaEvents"), 0)
		end

		if _G.GunM1Players then
			for _, p in ipairs(_RJ.Players:GetPlayers()) do
				if p == player then
					continue
				end
				if p:GetAttribute("PvpDisabled") == true then
					continue
				end
				if IsRubberTarget(p) then
					continue
				end
				if not IsSilentAimEnemy(p) then
					continue
				end
				local pChar = p.Character
				local pHRP = pChar and pChar:FindFirstChild("HumanoidRootPart")
				local pHum = pChar and pChar:FindFirstChildOfClass("Humanoid")
				if pHRP and pHum and pHum.Health > 0 then
					local dist = (pHRP.Position - myHRP.Position).Magnitude
					if dist < bestDist then
						bestDist = dist
						best = pHRP
					end
				end
			end
		end

		return best
	end

	task.spawn(function()
		while not dragonReady do
			initDragon()
			task.wait(1)
		end
		print("[Sea Events] Dragonstorm ready")
		while task.wait() do
			if not (_G.GunM1Mobs or _G.GunM1Players) then
				continue
			end
			local char = player.Character
			if not char then
				continue
			end
			local tool = char:FindFirstChildOfClass("Tool")
			if not tool or tool.Name ~= "Dragonstorm" then
				continue
			end
			local target = getClosestSeaTarget()
			if target then
				fireShot(target.Position, target)
			end
		end
	end)
end)
_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
	Title = _RJ.L("枪械m1攻击怪物"),
	Value = _RJ.ConfigGet("GunM1Mobs"),
	Callback = _RJ.Bind("GunM1Mobs"),
})
_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
	Title = _RJ.L("枪械m1攻击玩家"),
	Value = _RJ.ConfigGet("GunM1Players"),
	Callback = _RJ.Bind("GunM1Players"),
})
do
	local FruitAttackConnection = nil
	local FruitAttack = false

	local function GetPlayerFruit()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		for _, tool in pairs(char:GetChildren()) do
			if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
				return tool
			end
		end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			for _, tool in pairs(backpack:GetChildren()) do
				if tool:IsA("Tool") and tool.ToolTip == "Blox Fruit" then
					return tool
				end
			end
		end
		return nil
	end

	local function GetMaxCombo(tool)
		if not tool then
			return 5
		end
		local n = tool.Name
		if n == "T-Rex-T-Rex" then
			return 4
		end
		if n == "Blade-Blade" then
			return 2
		end
		if n == "Pain-Pain" then
			return 4
		end
		if n == "Control-Control" then
			return 4
		end
		if n == "Gas-Gas" then
			return 5
		end
		if n == "Dragon-Dragon" then
			local char = LocalPlayer.Character
			return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
		end
		return 5
	end

	local function SetFruitM1Enabled(enabled)
		FruitAttack = enabled
		if enabled then
			if FruitAttackConnection then
				task.cancel(FruitAttackConnection)
			end
			FruitAttackConnection = task.spawn(function()
				while FruitAttack do
					task.wait(0.1)
					local fruit = GetPlayerFruit()
					if not fruit then
						continue
					end
					local remote = fruit:FindFirstChild("LeftClickRemote")
					if not remote then
						continue
					end
					local char = LocalPlayer.Character
					local myHRP = char and char:FindFirstChild("HumanoidRootPart")
					if not myHRP then
						continue
					end
					for _, player in pairs(_RJ.Players:GetPlayers()) do
						if player ~= LocalPlayer and player.Character then
							local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
							local hum = player.Character:FindFirstChild("Humanoid")
							if
								targetHRP
								and hum
								and hum.Health > 0
								and (targetHRP.Position - myHRP.Position).Magnitude < 500
							then
								local dir = (targetHRP.Position - myHRP.Position).Unit
								pcall(function()
									remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true)
								end)
							end
						end
					end
					local enemiesFolder = _RJ.Workspace:FindFirstChild("Enemies")
					if enemiesFolder then
						for _, npc in pairs(enemiesFolder:GetChildren()) do
							local targetHRP = npc:FindFirstChild("HumanoidRootPart")
							local hum = npc:FindFirstChild("Humanoid")
							if
								targetHRP
								and hum
								and hum.Health > 0
								and (targetHRP.Position - myHRP.Position).Magnitude < 500
							then
								local dir = (targetHRP.Position - myHRP.Position).Unit
								pcall(function()
									remote:FireServer(Vector3.new(dir.X, dir.Y, dir.Z), 1, true)
								end)
							end
						end
					end
				end
			end)
		else
			if FruitAttackConnection then
				task.cancel(FruitAttackConnection)
				FruitAttackConnection = nil
			end
		end
	end

	if _G.FruitM1 then
		SetFruitM1Enabled(true)
	end
	_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
		Title = _RJ.L("果实m1"),
		Value = _G.FruitM1,
		Callback = function(vatt)
			_G.FruitM1 = vatt
			SetFruitM1Enabled(vatt)
			_RJ.SaveConfiguration()
		end,
	})

	local VoidFruitM1Thread = nil
	local voidVec = Vector3.new(9e30, 9e30, 9e30)

	local function SetVoidFruitM1Enabled(enabled)
		if VoidFruitM1Thread then
			task.cancel(VoidFruitM1Thread)
			VoidFruitM1Thread = nil
		end
		if not enabled then
			return
		end
		VoidFruitM1Thread = task.spawn(function()
			while _G.VoidFruitM1 do
				task.wait(0.3)
				local fruit = GetPlayerFruit()
				local remote = fruit and fruit:FindFirstChild("LeftClickRemote")
				if not remote then
					continue
				end
				local maxCombo = GetMaxCombo(fruit)
				pcall(function()
					remote:FireServer(voidVec, maxCombo, true)
				end)
			end
		end)
	end

	if _G.VoidFruitM1 then
		SetVoidFruitM1Enabled(true)
	end
	_RJ.FRZ[_RJ.L("杀戮光环")]:Toggle({
		Title = _RJ.L("虚空果实m1"),
		Value = _G.VoidFruitM1,
		Callback = function(vatt)
			_G.VoidFruitM1 = vatt
			SetVoidFruitM1Enabled(vatt)
			_RJ.SaveConfiguration()
		end,
	})
end
function _RJ.startAutoHakiLoop()
	task.spawn(function()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
		local commF = remotes and remotes:WaitForChild("CommF_", 5)
		while true do
			task.wait(2)
			if _G.AutoHaki and commF then
				local Character = LocalPlayer.Character
				if Character and not Character:FindFirstChild("HasBuso") then
					pcall(function()
						commF:InvokeServer("Buso")
					end)
				end
			end
		end
	end)
end
do
	local function TurnOnV4()
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local energy = char:FindFirstChild("RaceEnergy")
		local transformed = char:FindFirstChild("RaceTransformed")
		if not energy or energy.Value < 1 or not transformed or transformed.Value then
			return
		end
		local awakening = (LocalPlayer.Backpack and LocalPlayer.Backpack:FindFirstChild("Awakening"))
			or char:FindFirstChild("Awakening")
		if awakening then
			pcall(function()
				awakening.RemoteFunction:InvokeServer(true)
			end)
		end
	end

	local function TurnOnV3()
		local CommE = _RJ.ReplicatedStorage:FindFirstChild("Remotes") and _RJ.ReplicatedStorage.Remotes:FindFirstChild("CommE")
		if CommE then
			pcall(function()
				CommE:FireServer("ActivateAbility")
			end)
		end
	end

	local function handleAbility(abilityType)
		task.spawn(function()
			while true do
				if _G["Auto" .. abilityType] then
					if abilityType == "V4" then
						pcall(TurnOnV4)
						task.wait(1)
					elseif abilityType == "V3" then
						pcall(TurnOnV3)
						task.wait(2)
					else
						task.wait(1)
					end
				else
					task.wait(1)
				end
			end
		end)
	end
	handleAbility("V3")
	handleAbility("V4")
end

_RJ.startAutoHakiLoop()

do
	local CollectionService = game:GetService("CollectionService")
	local Lighting = game:GetService("Lighting")

	local function kenAttr(name)
		local value = LocalPlayer:GetAttribute(name)
		if value ~= nil then
			return value
		end
		local char = LocalPlayer.Character
		if char then
			return char:GetAttribute(name)
		end
		return nil
	end

	local function isKenActive()
		local active = kenAttr("KenActive")
		if active ~= nil then
			return active == true
		end
		local blur = Lighting:FindFirstChild("Blur")
		return blur ~= nil and blur.Enabled == true
	end

	local lastKenAt = 0
	task.spawn(function()
		while true do
			task.wait(1)
			if _G.AutoKen and tick() - lastKenAt >= 2 then
				pcall(function()
					local char = LocalPlayer.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if not (char and hum and hum.Health > 0) then
						return
					end
					if char:FindFirstChild("KenDisabled") then
						return
					end
					if not CollectionService:HasTag(char, "Ken") then
						return
					end
					if isKenActive() then
						return
					end
					local remotes = _RJ.ReplicatedStorage:FindFirstChild("Remotes")
					local CommE = remotes and remotes:FindFirstChild("CommE")
					if not (CommE and CommE:IsA("RemoteEvent")) then
						return
					end
					lastKenAt = tick()
					CommE:FireServer("Ken", true)
				end)
			end
		end
	end)
end

_RJ.RAID_FRUIT_MAX_PRICE = 1000000

function _RJ.GetCommF()
	local remotes = _RJ.ReplicatedStorage:FindFirstChild("Remotes")
	return remotes and remotes:FindFirstChild("CommF_")
end

function _RJ.IsRaidChip(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	local n = string.lower(tool.Name)
	return string.find(n, "chip", 1, true) ~= nil or string.find(n, "micro", 1, true) ~= nil
end

function _RJ.HasRaidChip()
	local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
	for _, cont in ipairs(containers) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if _RJ.IsRaidChip(t) then
					return true
				end
			end
		end
	end
	return false
end

function _RJ.LoadCheapestRaidFruit()
	local commF = _RJ.GetCommF()
	if not commF then
		return false
	end

	local ok, list = pcall(function()
		return commF:InvokeServer("GetFruits")
	end)
	if not ok or type(list) ~= "table" then
		return false
	end

	local candidates = {}
	for _, v in ipairs(list) do
		if
			type(v) == "table"
			and type(v.Name) == "string"
			and type(v.Price) == "number"
			and v.Price < _RJ.RAID_FRUIT_MAX_PRICE
		then
			candidates[#candidates + 1] = { Name = v.Name, Price = v.Price }
		end
	end
	table.sort(candidates, function(a, b)
		return a.Price < b.Price
	end)
	if #candidates == 0 then
		return false
	end

	for _, cand in ipairs(candidates) do
		local okLoad, loaded = pcall(function()
			return commF:InvokeServer("LoadFruit", cand.Name)
		end)
		if okLoad and loaded == true then
			task.wait(0.4)
			WindUI:Notify({
				Title = _RJ.L("自动逃跑/袭击"),
				Content = _RJ.L("取出果实: 已取出 ") .. cand.Name,
				Duration = 3,
			})
			return true
		end
	end

	WindUI:Notify({ Title = _RJ.L("自动逃跑/袭击"), Content = _RJ.L("取出果实: 取出失败"), Duration = 3 })
	return false
end

function _RJ.EnsureRaidChip()
	if _RJ.HasRaidChip() then
		return true
	end

	local commF = _RJ.GetCommF()
	if not commF then
		return false
	end

	if not _RJ.LoadCheapestRaidFruit() then
		return false
	end

	task.wait(0.3)
	pcall(function()
		commF:InvokeServer("RaidsNpc", "Select", _G.RaidChip)
	end)
	return _RJ.HasRaidChip()
end

function _RJ.TriggerRaid()
	local map = _RJ.Workspace:FindFirstChild("Map")
	if not map then
		return "nobutton"
	end

	local holder, btn
	if _RJ.World3 then
		holder = map:FindFirstChild("Boat Castle")
		btn = holder and holder:FindFirstChild("RaidSummon2")
	elseif _RJ.World2 then
		holder = map:FindFirstChild("CircleIsland")
		btn = holder and holder:FindFirstChild("RaidSummon2")
	end
	if not btn then
		return "nobutton"
	end

	btn = btn:FindFirstChild("Button") or btn
	btn = btn:FindFirstChild("Main") or btn

	local detector = btn:FindFirstChild("ClickDetector")
	if detector and fireclickdetector then
		pcall(fireclickdetector, detector)
		return true
	end

	local prompt = btn:FindFirstChild("ProximityPrompt")
	if prompt and fireproximityprompt then
		pcall(fireproximityprompt, prompt)
		return true
	end

	return false
end

_RJ.fleeConnection = nil
_RJ.fleeTriggered = false

function _RJ.AutoFleeLoopAlive()
	if not _RJ.fleeConnection then
		return false
	end
	local ok, status = pcall(coroutine.status, _RJ.fleeConnection)
	if not ok then
		return false
	end
	return status ~= "dead"
end

function _RJ.StartAutoFlee()
	if _RJ.AutoFleeLoopAlive() then
		return
	end

	_RJ.fleeConnection = task.spawn(function()
		pcall(_RJ.EnsureRaidChip)

		while _G.AutoFlee do
			task.wait(0.2)
			pcall(function()
				if not _G.AutoFlee then
					return
				end
				local char = LocalPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health <= 0 then
					return
				end

				local hpPercent = (hum.Health / hum.MaxHealth) * 100

				if hpPercent <= _G.AutoFleeHP then
					if not _RJ.fleeTriggered then
						_RJ.fleeTriggered = true
						local hasChip = _RJ.HasRaidChip()
						if not hasChip then
							hasChip = _RJ.EnsureRaidChip()
						end
						local result = "nochip"
						if hasChip then
							result = _RJ.TriggerRaid()
						end
						if result == true then
							WindUI:Notify({
								Title = _RJ.L("自动逃跑/袭击"),
								Content = _RJ.L("副本: 召唤袭击"),
								Duration = 3,
							})
							task.spawn(function()
								task.wait(8)
								if _G.AutoFlee then
									pcall(_RJ.EnsureRaidChip)
								end
							end)
						elseif result == "nobutton" then
							WindUI:Notify({
								Title = _RJ.L("自动逃跑/袭击"),
								Content = _RJ.L("副本: 未找到袭击按钮"),
								Duration = 3,
							})
						elseif result == "nochip" then
							WindUI:Notify({
								Title = _RJ.L("自动逃跑/袭击"),
								Content = _RJ.L("副本: 没有袭击芯片"),
								Duration = 3,
							})
						else
							WindUI:Notify({
								Title = _RJ.L("自动逃跑/袭击"),
								Content = _RJ.L("副本: 召唤失败"),
								Duration = 3,
							})
						end
					end
				else
					_RJ.fleeTriggered = false
				end
			end)
		end
		_RJ.fleeConnection = nil
		_RJ.fleeTriggered = false
	end)
end

function _RJ.StopAutoFlee()
	if _RJ.fleeConnection then
		pcall(task.cancel, _RJ.fleeConnection)
		_RJ.fleeConnection = nil
	end
	_RJ.fleeTriggered = false
end

LocalPlayer.CharacterAdded:Connect(function()
	if _G.AutoFlee then
		task.wait(0.5)
		pcall(_RJ.StartAutoFlee)
	end
end)

if _G.AutoFlee then
	_RJ.StartAutoFlee()
end
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("自动武装色"),
	Value = _RJ.ConfigGet("AutoHaki"),
	Callback = _RJ.Bind("AutoHaki"),
})
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("自动开启见闻色(静默)"),
	Value = _RJ.ConfigGet("AutoKen"),
	Callback = _RJ.Bind("AutoKen"),
})
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("自动 V3"),
	Value = _RJ.ConfigGet("AutoV3"),
	Callback = _RJ.Bind("AutoV3"),
})
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("自动 V4"),
	Value = _RJ.ConfigGet("AutoV4"),
	Callback = _RJ.Bind("AutoV4"),
})
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("自动逃跑/袭击"),
	Value = _RJ.ConfigGet("AutoFlee"),
	Callback = _RJ.Bind("AutoFlee", { Start = _RJ.StartAutoFlee, Stop = _RJ.StopAutoFlee }),
})
_RJ.FRZ[_RJ.L("主要功能")]:Slider({
	Title = _RJ.L("逃跑血量阈值(%)"),
	Value = {
		Min = 1,
		Max = 100,
		Default = _RJ.ConfigGet("AutoFleeHP") or 30,
	},
	Callback = _RJ.Bind("AutoFleeHP"),
})
_RJ.LastSkillPressed = "Z"
_RJ.UIS.InputBegan:Connect(function(input)
	if _RJ.UIS:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == Enum.KeyCode.Z then
		_RJ.LastSkillPressed = "Z"
	elseif input.KeyCode == Enum.KeyCode.X then
		_RJ.LastSkillPressed = "X"
	elseif input.KeyCode == Enum.KeyCode.C then
		_RJ.LastSkillPressed = "C"
	elseif input.KeyCode == Enum.KeyCode.V then
		_RJ.LastSkillPressed = "V"
	elseif input.KeyCode == Enum.KeyCode.F then
		_RJ.LastSkillPressed = "F"
	end
end)
function _RJ.IsSkillSelected(skillName)
	local skills = _G.SilentAimSkills
	if not skills then
		return true
	end
	if type(skills) == "table" then
		if next(skills) == nil then
			return false
		end
		if skills[skillName] ~= nil then
			return skills[skillName] == true
		end
		for _, v in pairs(skills) do
			if v == skillName then
				return true
			end
		end
		return false
	end
	return true
end
function _RJ.IsCurrentSkillEnabled()
	return _RJ.IsSkillSelected(_RJ.LastSkillPressed)
end
_RJ.mt = getrawmetatable(game)
_RJ.oldNamecall = _RJ.mt.__namecall
setreadonly(_RJ.mt, false)
_RJ._FIRESERVER = "FireServer"
_RJ._INVOKESERVER = "InvokeServer"
_RJ.mt.__namecall = newcclosure(function(self, ...)
	if not _G.SilentAimSkill then
		return _RJ.oldNamecall(self, ...)
	end
	local method = getnamecallmethod()
	if method ~= _RJ._FIRESERVER and method ~= _RJ._INVOKESERVER then
		return _RJ.oldNamecall(self, ...)
	end
	if not _RJ.IsCurrentSkillEnabled() or not _G.SilentAimTargetPos then
		return _RJ.oldNamecall(self, ...)
	end
	local sName = tostring(self)
	if sName ~= "RemoteEvent" and sName ~= "CommE" and sName ~= "RemoteFunction" then
		return _RJ.oldNamecall(self, ...)
	end
	local args = { ... }
	for i, v in pairs(args) do
		if typeof(v) == "Vector3" then
			args[i] = _G.SilentAimTargetPos
		end
	end
	return _RJ.oldNamecall(self, unpack(args))
end)
setreadonly(_RJ.mt, true)

_RJ.translateWalkSpeedConn = nil
function _RJ.ApplyTranslateWalkSpeed(humanoid)
	if not humanoid then
		return
	end
	if _G.translateAccel then
		humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
	end
end
function _RJ.StartTranslateAccel()
	if _RJ.translateConnection then
		return
	end
	local function bind(char)
		local humanoid = char:WaitForChild("Humanoid", 5)
		if not humanoid then
			return
		end
		_RJ.ApplyTranslateWalkSpeed(humanoid)
		if _RJ.translateWalkSpeedConn then
			_RJ.translateWalkSpeedConn:Disconnect()
			_RJ.translateWalkSpeedConn = nil
		end
		_RJ.translateWalkSpeedConn = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if _G.translateAccel and humanoid.Health > 0 then
				humanoid.WalkSpeed = math.clamp(_G.translateSpeed, 1, 2000)
			end
		end)
	end
	_RJ.translateConnection = LocalPlayer.CharacterAdded:Connect(bind)
	if LocalPlayer.Character then
		bind(LocalPlayer.Character)
	end
end
function _RJ.StopTranslateAccel()
	if _RJ.translateConnection then
		_RJ.translateConnection:Disconnect()
		_RJ.translateConnection = nil
	end
	if _RJ.translateWalkSpeedConn then
		_RJ.translateWalkSpeedConn:Disconnect()
		_RJ.translateWalkSpeedConn = nil
	end
	local char = LocalPlayer.Character
	local humanoid = char and char:FindFirstChild("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 16
	end
end

function _RJ.updateJumpPower(humanoid)
	if not humanoid then
		return
	end
	if humanoid.UseJumpPower then
		humanoid.JumpPower = _G.jumpEnabled and _G.jumpHeight or 50
	else
		humanoid.JumpHeight = _G.jumpEnabled and _G.jumpHeight or 7.2
	end
end
local function bindHumanoid(humanoid)
	if _RJ.stateConn then
		_RJ.stateConn:Disconnect()
		_RJ.stateConn = nil
	end
	local prop = humanoid.UseJumpPower and "JumpPower" or "JumpHeight"
	_RJ.stateConn = humanoid:GetPropertyChangedSignal(prop):Connect(function()
		if _G.jumpEnabled then
			_RJ.updateJumpPower(humanoid)
		end
	end)
	_RJ.updateJumpPower(humanoid)
end
LocalPlayer.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid then
		bindHumanoid(humanoid)
	end
end)
if LocalPlayer.Character then
	local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
	if humanoid then
		bindHumanoid(humanoid)
	end
end
if _G.translateAccel then
	_RJ.StartTranslateAccel()
end
local ESPRunning = false
local espObjects = {}
local espUpdateConnection = nil
local function getTeamInfo(player)
	if not player.Team then
		return "Unknown", Color3.fromRGB(255, 255, 255)
	end
	if player.Team.Name == "Marines" then
		return _RJ.L("海军"), Color3.fromRGB(0, 170, 255)
	else
		return _RJ.L("海贼"), Color3.fromRGB(255, 70, 70)
	end
end
local function hexToColor3(hex)
	local r = tonumber(hex:sub(1, 2), 16) / 255 or 0
	local g = tonumber(hex:sub(3, 4), 16) / 255 or 1
	local b = tonumber(hex:sub(5, 6), 16) / 255 or 0
	return Color3.new(r, g, b)
end
local function color3ToRGBString(color3)
	return string.format(
		"rgb(%d,%d,%d)",
		math.floor(color3.R * 255 + 0.5),
		math.floor(color3.G * 255 + 0.5),
		math.floor(color3.B * 255 + 0.5)
	)
end
local function NormalizeLayout(l)
	l = l or "经典"
	if l == "血条" then
		return "血条样式"
	end
	if l == "多行" or l == "单行" or l == "双行" or l == "方框" then
		return "经典"
	end
	return l
end
local function FormatBounty(amount)
	if amount >= 1000000 then
		return string.format("%.1f", amount / 1000000) .. "M"
	else
		return string.format("%.1f", amount / 1000) .. "K"
	end
end
local function removeESP(player)
	if espObjects[player] then
		pcall(function()
			espObjects[player].gui:Destroy()
			if espObjects[player].highlight then
				espObjects[player].highlight:Destroy()
			end
		end)
		espObjects[player] = nil
	end
end
local function createESP(player)
	if
		player:GetAttribute("IsAuthor")
		or player.Name == "Mas_Yes"
		or player.Name == "sjqgduf"
		or player.Name == "huha123444"
		or player.Name == "ksxrcm111"
		or player.Name == "Dddyy5"
	then
		return
	end
	if player == LocalPlayer then
		return
	end
	local char = player.Character
	if not char then
		return
	end
	local head = char:FindFirstChild("Head")
	if not head then
		return
	end
	local team, color = getTeamInfo(player)
	local billboard = Instance.new("BillboardGui")
	billboard.Adornee = head
	billboard.Size = UDim2.new(0, 220, 0, 150)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, 0, 1, 0)
	text.BackgroundTransparency = 1
	text.TextScaled = false
	text.TextSize = _G.ESP_TextSize
	text.RichText = true
	text.Font = Enum.Font.SourceSansBold
	text.TextStrokeTransparency = 0
	text.TextColor3 = color
	text.Parent = billboard
	local hpBar = Instance.new("Frame")
	hpBar.Name = "ESP_HPBar"
	hpBar.Size = UDim2.new(1, -60, 0, 6)
	hpBar.Position = UDim2.new(0.5, 0, 1, -8)
	hpBar.AnchorPoint = Vector2.new(0.5, 1)
	hpBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	hpBar.BorderSizePixel = 1
	hpBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	hpBar.Visible = false
	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.Position = UDim2.new(0, 0, 0.5, 0)
	hpFill.AnchorPoint = Vector2.new(0, 0.5)
	hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBar
	hpBar.Parent = billboard
	local avatar = Instance.new("ImageLabel")
	avatar.Name = "ESP_Avatar"
	avatar.Size = UDim2.new(0, 42, 0, 42)
	avatar.AnchorPoint = Vector2.new(0, 0.5)
	avatar.Position = UDim2.new(0, 4, 0.5, 0)
	avatar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	avatar.BackgroundTransparency = 0.2
	avatar.BorderSizePixel = 1
	avatar.BorderColor3 = color
	avatar.Image = ""
	avatar.ScaleType = Enum.ScaleType.Crop
	avatar.Visible = false
	avatar.Parent = billboard
	task.spawn(function()
		pcall(function()
			local url = "https://www.roblox.com/headshot-thumbnail/image?userId="
				.. player.UserId
				.. "&width=420&height=420&format=png"
			pcall(function()
				game:GetService("ContentProvider"):Preload(url)
			end)
			avatar.Image = url
		end)
	end)
	billboard.Parent = head
	local highlight = nil
	if _G.ESP_Highlight then
		local hlColor = hexToColor3(_G.ESP_HighlightColor)
		highlight = Instance.new("Highlight")
		highlight.Name = "ESP_PlayerHighlight"
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.FillColor = hlColor
		highlight.FillTransparency = 0.5
		highlight.OutlineColor = hlColor
		highlight.OutlineTransparency = 0
		highlight.Parent = char
	end
	espObjects[player] = {
		gui = billboard,
		label = text,
		hpBar = hpBar,
		hpFill = hpFill,
		avatar = avatar,
		char = char,
		highlight = highlight,
	}
end
local lastESPUpdate = 0
local ESP_UPDATE_INTERVAL = 0.1
local playerCache = {}
local function getPlayerData(player)
	if not playerCache[player] then
		playerCache[player] = {
			level = "?",
			fruit = "None",
			bounty = 0,
			team = "Unknown",
			color = Color3.fromRGB(255, 255, 255),
			lastUpdate = 0,
		}
	end
	local data = playerCache[player]
	local now = tick()
	if now - data.lastUpdate > 5 then
		pcall(function()
			data.level = player.Data.Level.Value
		end)
		pcall(function()
			data.fruit = player.Data.DevilFruit.Value
		end)
		pcall(function()
			data.bounty = player.leaderstats["Bounty/Honor"].Value
		end)
		data.team, data.color = getTeamInfo(player)
		data.lastUpdate = now
	end
	return data
end
local function updateESP()
	local now = tick()
	if now - lastESPUpdate < ESP_UPDATE_INTERVAL then
		return
	end
	lastESPUpdate = now
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		return
	end
	local myPos = myRoot.Position
	for _, player in ipairs(_RJ.Players:GetPlayers()) do
		if player ~= LocalPlayer then
			if
				player:GetAttribute("IsAuthor")
				or player.Name == "Mas_Yes"
				or player.Name == "sjqgdu6"
				or player.Name == "huha124444"
				or player.Name == "ksxrcn111"
				or player.Name == "Dddyy5"
			then
				if espObjects[player] then
					removeESP(player)
				end
				continue
			end
			local char = player.Character
			local head = char and char:FindFirstChild("Head")
			local data = espObjects[player]
			if char and head then
				if not data or data.char ~= char or not data.gui.Parent then
					removeESP(player)
					createESP(player)
					data = espObjects[player]
				end
			else
				if data then
					removeESP(player)
				end
				continue
			end
			if not data then
				continue
			end
			if char then
				local hum = char:FindFirstChild("Humanoid")
				local root = char:FindFirstChild("HumanoidRootPart")
				if hum and root then
					local distance = math.floor((root.Position - myPos).Magnitude)
					local hp = math.floor((hum.Health / hum.MaxHealth) * 100)
					local pData = getPlayerData(player)
					local level = pData.level
					local fruit = pData.fruit
					local bounty = pData.bounty
					local team = pData.team
					local color = pData.color
					local warnTag = ""
					if bounty > 10000000 then
						warnTag = "⚠ "
					end
					local pvpState = _RJ.L("⚔ PVP已开启 ")
					local pvpIcon = "🔴 "
					local isPvpDisabled = false
					if player:GetAttribute("PvpDisabled") == true then
						pvpState = _RJ.L("PvP已关闭 ")
						pvpIcon = "🟢 "
						isPvpDisabled = true
					end
					data.label.TextColor3 = color
					local layout = NormalizeLayout(_G.ESP_Layout)
					local ts = _G.ESP_TextSize
					if data.label.TextSize ~= ts then
						data.label.TextSize = ts
					end
					local showAvatar = _G.ESP_Avatar and data.avatar.Image ~= ""
					local avatarLeft = _G.ESP_AvatarSide == "左边"
					data.avatar.Visible = showAvatar
					if showAvatar then
						pcall(function()
							if avatarLeft then
								data.avatar.AnchorPoint = Vector2.new(0, 0.5)
								data.avatar.Position = UDim2.new(0, 4, 0.5, 0)
								data.label.AnchorPoint = Vector2.new(0.5, 0.5)
								data.label.Position = UDim2.new(0.5, 18, 0.5, 0)
								data.label.Size = UDim2.new(1, -56, 1, 0)
							else
								data.avatar.AnchorPoint = Vector2.new(1, 0.5)
								data.avatar.Position = UDim2.new(1, -4, 0.5, 0)
								data.label.AnchorPoint = Vector2.new(0.5, 0.5)
								data.label.Position = UDim2.new(0.5, -18, 0.5, 0)
								data.label.Size = UDim2.new(1, -56, 1, 0)
							end
						end)
					else
						pcall(function()
							data.label.AnchorPoint = Vector2.new(0, 0)
							data.label.Position = UDim2.new(0, 0, 0, 0)
							data.label.Size = UDim2.new(1, 0, 1, 0)
						end)
					end
					local namePart, levelPart, fruitPart, bountyPart, distPart, hpPart
					if _G.ESP_Name then
						namePart = warnTag
							.. "["
							.. team
							.. '] <font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_NameColor))
							.. '">'
							.. player.Name
							.. "</font>"
					end
					if _G.ESP_Level then
						levelPart = '<font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_LevelColor))
							.. '">Lv.'
							.. level
							.. "</font>"
					end
					local pvpPart
					if isPvpDisabled then
						pvpPart = '<font color="rgb(0,255,0)">' .. pvpIcon .. pvpState .. "</font>"
					else
						pvpPart = pvpIcon .. pvpState
					end
					if _G.ESP_Fruit then
						fruitPart = '<font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_FruitColor))
							.. '">'
							.. _RJ.L("水果: ")
							.. fruit
							.. "</font>"
					end
					if _G.ESP_Bounty then
						bountyPart = '<font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_BountyColor))
							.. '">'
							.. _RJ.L("赏金: ")
							.. FormatBounty(bounty)
							.. "</font>"
					end
					if _G.ESP_Distance then
						distPart = '<font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_DistanceColor))
							.. '">'
							.. distance
							.. _RJ.L("米")
							.. "</font>"
					end
					if _G.ESP_HP and layout ~= "血条样式" then
						hpPart = '<font color="'
							.. color3ToRGBString(hexToColor3(_G.ESP_HPColor))
							.. '">'
							.. _RJ.L("生命 ")
							.. hp
							.. "%</font>"
					end
					data.gui.StudsOffset = Vector3.new(0, 3, 0)
					local hpBarVisible = layout == "血条样式"
					data.hpBar.Visible = hpBarVisible
					if hpBarVisible then
						pcall(function()
							data.hpFill.Size = UDim2.new(math.clamp(hp / 100, 0, 1), 0, 1, 0)
							if hp > 50 then
								data.hpFill.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
							elseif hp > 25 then
								data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
							else
								data.hpFill.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
							end
						end)
					end
					data.label.Visible = true
					local parts = {}
					if namePart then
						parts[#parts + 1] = namePart
					end
					if levelPart then
						parts[#parts + 1] = levelPart
					end
					if pvpPart then
						parts[#parts + 1] = pvpPart
					end
					if fruitPart then
						parts[#parts + 1] = fruitPart
					end
					if bountyPart then
						parts[#parts + 1] = bountyPart
					end
					if distPart then
						parts[#parts + 1] = distPart
					end
					if hpPart then
						parts[#parts + 1] = hpPart
					end
					data.label.Text = table.concat(parts, "\n")

					if _G.ESP_Highlight then
						local hlColor = hexToColor3(_G.ESP_HighlightColor)
						pcall(function()
							for _, child in ipairs(char:GetChildren()) do
								if child:IsA("Highlight") and child.Name ~= "ESP_PlayerHighlight" then
									child.FillColor = hlColor
									child.OutlineColor = hlColor
									child.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
								end
							end
						end)
						if not data.highlight or not data.highlight.Parent then
							local hl = Instance.new("Highlight")
							hl.Name = "ESP_PlayerHighlight"
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.FillColor = hlColor
							hl.FillTransparency = 0.5
							hl.OutlineColor = hlColor
							hl.OutlineTransparency = 0
							hl.Parent = char
							data.highlight = hl
						else
							data.highlight.FillColor = hlColor
							data.highlight.OutlineColor = hlColor
							data.highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						end
					else
						if data.highlight then
							data.highlight:Destroy()
							data.highlight = nil
						end
					end
				end
			end
		end
	end
end
function EnableESP()
	if ESPRunning then
		return
	end
	ESPRunning = true
	for _, player in ipairs(_RJ.Players:GetPlayers()) do
		createESP(player)
	end
	espUpdateConnection = task.spawn(function()
		while ESPRunning do
			pcall(updateESP)
			task.wait(ESP_UPDATE_INTERVAL)
		end
	end)
end
function DisableESP()
	ESPRunning = false
	espUpdateConnection = nil
	for player, _ in pairs(espObjects) do
		removeESP(player)
	end
	espObjects = {}
end
if not _G.ESP_Initialized then
	_G.ESP_Initialized = true
	_RJ.Players.PlayerRemoving:Connect(function(player)
		removeESP(player)
		playerCache[player] = nil
	end)
end
task.spawn(function()
	task.wait(1)
	if _G.ESPEnabled then
		EnableESP()
	end
end)

_RJ.FRZ[_RJ.L("主要功能")]:Input({
	Title = _RJ.L("移动速度"),
	Value = tostring(_G.translateSpeed),
	Placeholder = "1 - 2000",
	Callback = function(text)
		local v = tonumber(text)
		if v then
			_G.translateSpeed = math.clamp(v, 1, 2000)
			if _G.translateAccel and LocalPlayer.Character then
				local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
				if humanoid then
					humanoid.WalkSpeed = _G.translateSpeed
				end
			end
			_RJ.SaveConfiguration()
		end
	end,
})

_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("加速开关"),
	Value = _G.translateAccel,
	Callback = function(state)
		_G.translateAccel = state
		if state then
			_RJ.StartTranslateAccel()
		else
			_RJ.StopTranslateAccel()
		end
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("主要功能")]:Input({
	Title = _RJ.L("跳跃高度"),
	Value = tostring(_G.jumpHeight),
	Placeholder = "50 - 500",
	Callback = function(text)
		local v = tonumber(text)
		if v then
			_G.jumpHeight = math.clamp(v, 50, 500)
			if _G.jumpEnabled and LocalPlayer.Character then
				_RJ.updateJumpPower(LocalPlayer.Character:FindFirstChild("Humanoid"))
			end
			_RJ.SaveConfiguration()
		end
	end,
})

_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("高跳开启"),
	Value = _G.jumpEnabled,
	Callback = function(state)
		_G.jumpEnabled = state
		if LocalPlayer.Character then
			local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
			if humanoid then
				if state then
					bindHumanoid(humanoid)
				else
					if humanoid.UseJumpPower then
						humanoid.JumpPower = 50
					else
						humanoid.JumpHeight = 7.2
					end
					if _RJ.stateConn then
						_RJ.stateConn:Disconnect()
						_RJ.stateConn = nil
					end
				end
			end
		end
		_RJ.SaveConfiguration()
	end,
})
local Skyjump = { running = false, last = 0 }
function Skyjump.Reset(char)
	if not (char and getgc and getupvalues and setupvalue) then
		return
	end
	local sky = char:FindFirstChild("Skyjump")
	if not sky then
		return
	end
	if Skyjump.fnsSky ~= sky or #Skyjump.fns == 0 then
		Skyjump.fnsSky = sky
		Skyjump.fns = {}
		Skyjump.jumped = nil
		Skyjump.lastUseTbl = nil
		for _, fn in next, getgc() do
			if typeof(fn) == "function" then
				local ok, env = pcall(getfenv, fn)
				if ok and env and env.script == sky then
					table.insert(Skyjump.fns, fn)
				end
			end
		end
	end
	for _, fn in ipairs(Skyjump.fns) do
		local hasLastUse = false
		for i, uv in next, getupvalues(fn) do
			if type(uv) == "table" and uv.LastUse ~= nil then
				uv.LastUse = 0
				Skyjump.lastUseTbl = uv
				hasLastUse = true
			elseif type(uv) == "number" and uv >= 5 and uv <= 100 then
				pcall(setupvalue, fn, i, 0)
			end
		end
		if hasLastUse and not Skyjump.jumped then
			Skyjump.jumped = fn
		end
	end
end
function Skyjump.DoJump()
	if not _G.InfiniteJump then
		return
	end
	local now = tick()
	if now - Skyjump.last < 0.05 then
		return
	end
	Skyjump.last = now
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 or hum.Sit then
		return
	end
	Skyjump.Reset(char)
	pcall(function()
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end)
	if Skyjump.jumped then
		local before = Skyjump.lastUseTbl and Skyjump.lastUseTbl.LastUse
		pcall(Skyjump.jumped, { UserInputState = Enum.UserInputState.Begin })
		if Skyjump.lastUseTbl and before ~= Skyjump.lastUseTbl.LastUse then
			return
		end
	end
	local mult = 1.5
	pcall(function()
		local race = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Race")
		if race and race.Value == "Skypiea" then
			mult = 1.4
		end
	end)
	local jp = 50
	if hum.UseJumpPower then
		jp = hum.JumpPower
	else
		jp = math.sqrt(math.max(hum.JumpHeight or 7.2, 0) * 2 * workspace.Gravity)
	end
	local vel = hrp.AssemblyLinearVelocity
	hrp.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(jp * mult, 50), vel.Z)
	pcall(function()
		local energy = char:FindFirstChild("Energy")
		local cost = 15
		if energy and energy.Value >= cost then
			local remotes = _RJ.ReplicatedStorage:FindFirstChild("Remotes")
			local commE = remotes and remotes:FindFirstChild("CommE")
			if commE then
				commE:FireServer("Dodge", "Geppo", cost, nil, workspace:GetServerTimeNow())
			end
			local skyEv = _RJ.ReplicatedStorage:FindFirstChild("PlayerSkyJumped")
			if skyEv then
				skyEv:Fire()
			end
		end
	end)
end
_RJ.UIS.JumpRequest:Connect(Skyjump.DoJump)
function Skyjump.StartLoop()
	if Skyjump.running then
		return
	end
	Skyjump.running = true
	task.spawn(function()
		while _G.InfiniteJump do
			pcall(Skyjump.Reset, LocalPlayer.Character)
			task.wait(0.1)
		end
		Skyjump.running = false
	end)
end
if _G.InfiniteJump then
	Skyjump.StartLoop()
end
LocalPlayer.CharacterAdded:Connect(function()
	if _G.InfiniteJump then
		task.wait(1)
		Skyjump.StartLoop()
	end
end)
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("无限跳跃"),
	Value = _G.InfiniteJump,
	Callback = function(v)
		_G.InfiniteJump = v
		if v then
			Skyjump.StartLoop()
		end
		_RJ.SaveConfiguration()
	end,
})

local Noclip = {}
Noclip.conn = nil
Noclip.descConn = nil
Noclip.char = nil
Noclip.parts = nil
Noclip.saved = nil

do
	local function NoclipStrip(part, saved)
		if part:IsA("BasePart") and part.CanCollide then
			saved[part] = true
			part.CanCollide = false
		end
	end

	local function NoclipRestore(saved)
		if not saved then
			return
		end
		for part in pairs(saved) do
			pcall(function()
				if part.Parent then
					part.CanCollide = true
				end
			end)
		end
	end

	local function NoclipBind(char)
		NoclipRestore(Noclip.saved)
		Noclip.saved = {}
		Noclip.char = char
		Noclip.parts = {}
		if Noclip.descConn then
			Noclip.descConn:Disconnect()
			Noclip.descConn = nil
		end
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("BasePart") then
				Noclip.parts[#Noclip.parts + 1] = d
				NoclipStrip(d, Noclip.saved)
			end
		end
		Noclip.descConn = char.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				Noclip.parts[#Noclip.parts + 1] = d
				NoclipStrip(d, Noclip.saved)
			end
		end)
	end

	function Noclip.Start()
		if Noclip.conn then
			return
		end
		Noclip.saved = {}
		local char = LocalPlayer.Character
		if char then
			NoclipBind(char)
		end
		Noclip.conn = _RJ.RunService.Stepped:Connect(function()
			local current = LocalPlayer.Character
			if not current then
				return
			end
			if current ~= Noclip.char then
				NoclipBind(current)
				return
			end
			local parts = Noclip.parts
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

	function Noclip.Stop()
		if Noclip.conn then
			Noclip.conn:Disconnect()
			Noclip.conn = nil
		end
		if Noclip.descConn then
			Noclip.descConn:Disconnect()
			Noclip.descConn = nil
		end
		NoclipRestore(Noclip.saved)
		Noclip.char = nil
		Noclip.parts = nil
		Noclip.saved = nil
	end
end
if _G.Noclip then
	Noclip.Start()
end
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("穿墙"),
	Value = _RJ.ConfigGet("Noclip"),
	Callback = _RJ.Bind("Noclip", { Start = Noclip.Start, Stop = Noclip.Stop }),
})

local BoatNoclip = {}
BoatNoclip.gen = 0
BoatNoclip.boat = nil
BoatNoclip.saved = setmetatable({}, { __mode = "k" })

local function BoatNoclipStrip(part)
	if part:IsA("BasePart") and part.CanCollide then
		BoatNoclip.saved[part] = true
		part.CanCollide = false
	end
end

local function BoatNoclipClear()
	for part in pairs(BoatNoclip.saved) do
		BoatNoclip.saved[part] = nil
		if part.Parent then
			pcall(function()
				part.CanCollide = true
			end)
		end
	end
	BoatNoclip.boat = nil
end

local function BoatNoclipRiding()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat then
		return nil
	end
	local boats = _RJ.Workspace:FindFirstChild("Boats")
	if not boats then
		return nil
	end
	for _, boat in ipairs(boats:GetChildren()) do
		if seat:IsDescendantOf(boat) then
			return boat
		end
	end
	return nil
end

local function BoatNoclipTick()
	local boat = BoatNoclipRiding()
	if boat ~= BoatNoclip.boat then
		BoatNoclipClear()
		BoatNoclip.boat = boat
	end
	if not boat then
		return
	end
	for _, d in ipairs(boat:GetDescendants()) do
		BoatNoclipStrip(d)
	end
	local char = LocalPlayer.Character
	if char then
		for _, d in ipairs(char:GetDescendants()) do
			BoatNoclipStrip(d)
		end
	end
end

function BoatNoclip.Start()
	BoatNoclip.gen = BoatNoclip.gen + 1
	local gen = BoatNoclip.gen
	task.spawn(function()
		while BoatNoclip.gen == gen do
			pcall(BoatNoclipTick)
			task.wait(0.1)
		end
	end)
end

function BoatNoclip.Stop()
	BoatNoclip.gen = BoatNoclip.gen + 1
	BoatNoclipClear()
end

if _G.BoatNoclip then
	BoatNoclip.Start()
end
_RJ.FRZ[_RJ.L("主要功能")]:Toggle({
	Title = _RJ.L("船穿墙"),
	Value = _RJ.ConfigGet("BoatNoclip"),
	Callback = _RJ.Bind("BoatNoclip", { Start = BoatNoclip.Start, Stop = BoatNoclip.Stop }),
})
do
	local FLY_MIN_SPEED, FLY_MAX_SPEED = 1, 10000
	local flySpeed = 50
	local FlyOn = false
	local FlyLoopConn = nil
	local FlyHoldConn = nil
	local FlyPanel = nil
	local FlySpeedBox = nil
	local FlyStartBtn = nil
	local FlyToggleWidget = nil
	local FlyControls = nil
	local flyAttachment, flyLv, flyAo
	local flyCharacter, flyHumanoid, flyRoot
	local flyLockedTracks, flyAnimateScript = {}, nil
	local FlyHidePanel

	local function FlyClampSpeed(v)
		v = math.floor(tonumber(v) or 50)
		if v < FLY_MIN_SPEED then
			v = FLY_MIN_SPEED
		end
		if v > FLY_MAX_SPEED then
			v = FLY_MAX_SPEED
		end
		return v
	end

	flySpeed = FlyClampSpeed(_G.FlySpeed)
	_G.FlySpeed = flySpeed

	local function FlyGetControls()
		if FlyControls then
			return FlyControls
		end
		pcall(function()
			local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5))
			FlyControls = PlayerModule:GetControls()
		end)
		return FlyControls
	end

	local function FlySetSpeed(v)
		flySpeed = FlyClampSpeed(v)
		_G.FlySpeed = flySpeed
		if FlySpeedBox then
			FlySpeedBox.Text = tostring(flySpeed)
		end
		_RJ.SaveConfiguration()
	end

	local function FlyStopHold()
		if FlyHoldConn then
			FlyHoldConn:Disconnect()
			FlyHoldConn = nil
		end
	end

	local function FlyClearPhysics()
		if flyAttachment then
			flyAttachment:Destroy()
			flyAttachment = nil
		end
		flyLv, flyAo = nil, nil
	end

	local function FlyLockPose()
		if not flyHumanoid or not flyCharacter then
			return
		end
		flyAnimateScript = flyCharacter:FindFirstChild("Animate")
		if flyAnimateScript then
			flyAnimateScript.Disabled = true
		end
		flyLockedTracks = {}
		for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
			track:AdjustSpeed(0)
			table.insert(flyLockedTracks, track)
		end
	end

	local function FlyUnlockPose()
		for _, track in ipairs(flyLockedTracks) do
			if track then
				pcall(function()
					track:AdjustSpeed(1)
				end)
			end
		end
		flyLockedTracks = {}
		if flyAnimateScript then
			flyAnimateScript.Disabled = false
			flyAnimateScript = nil
		elseif flyCharacter then
			local a = flyCharacter:FindFirstChild("Animate")
			if a then
				a.Disabled = false
			end
		end
	end

	local function FlyKeepPoseLocked()
		if not FlyOn or not flyHumanoid then
			return
		end
		for _, track in ipairs(flyHumanoid:GetPlayingAnimationTracks()) do
			if track.Speed ~= 0 then
				track:AdjustSpeed(0)
			end
		end
	end

	local function FlySetupPhysics()
		flyCharacter = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		flyHumanoid = flyCharacter:WaitForChild("Humanoid")
		flyRoot = flyCharacter:WaitForChild("HumanoidRootPart")

		FlyClearPhysics()
		if not FlyOn then
			return
		end

		FlyLockPose()
		flyHumanoid.PlatformStand = true

		flyAttachment = Instance.new("Attachment")
		flyAttachment.Parent = flyRoot

		flyLv = Instance.new("LinearVelocity")
		flyLv.MaxForce = 9e9
		flyLv.VectorVelocity = Vector3.zero
		flyLv.Attachment0 = flyAttachment
		flyLv.RelativeTo = Enum.ActuatorRelativeTo.World
		flyLv.Parent = flyAttachment

		flyAo = Instance.new("AlignOrientation")
		flyAo.MaxTorque = 9e9
		flyAo.Responsiveness = 200
		flyAo.Mode = Enum.OrientationAlignmentMode.OneAttachment
		flyAo.Attachment0 = flyAttachment
		flyAo.Parent = flyAttachment
	end

	local function FlyBindLoop()
		if FlyLoopConn then
			return
		end
		local controls = FlyGetControls()
		if not controls then
			return
		end
		FlyLoopConn = _RJ.RunService.RenderStepped:Connect(function()
			if not FlyOn or not flyRoot or not flyLv or not flyAo or not workspace.CurrentCamera then
				return
			end
			FlyKeepPoseLocked()

			local cam = workspace.CurrentCamera
			local moveVector = controls:GetMoveVector()
			local direction = Vector3.zero

			if moveVector.Magnitude > 0 then
				local rawDirection = (cam.CFrame.LookVector * -moveVector.Z) + (cam.CFrame.RightVector * moveVector.X)
				if rawDirection.Magnitude > 0.001 then
					direction = rawDirection.Unit
				end
			end

			if direction.Magnitude > 0 then
				local exactSpeed = math.floor(flySpeed * 1000) / 1000
				local targetVelocity = direction * exactSpeed
				flyLv.VectorVelocity = targetVelocity
				flyRoot.AssemblyLinearVelocity = targetVelocity
			else
				flyLv.VectorVelocity = Vector3.zero
				flyRoot.AssemblyLinearVelocity = Vector3.zero
			end

			flyAo.CFrame = cam.CFrame
		end)
	end

	local function FlySyncButtonText()
		if FlyStartBtn then
			FlyStartBtn.Text = FlyOn and _RJ.L("停止") or _RJ.L("开始")
		end
	end

	local function FlyStart()
		if FlyOn then
			return
		end
		FlyOn = true
		FlySetupPhysics()
		FlyBindLoop()
		FlySyncButtonText()
	end

	local function FlyStop()
		if not FlyOn then
			return
		end
		FlyOn = false
		if FlyLoopConn then
			FlyLoopConn:Disconnect()
			FlyLoopConn = nil
		end
		if flyHumanoid then
			pcall(function()
				flyHumanoid.PlatformStand = false
			end)
		end
		FlyClearPhysics()
		FlyUnlockPose()
		FlySyncButtonText()
	end

	local function FlyDestroyPanel()
		FlyStopHold()
		if FlyPanel then
			FlyPanel:Destroy()
			FlyPanel = nil
		end
		FlySpeedBox = nil
		FlyStartBtn = nil
	end

	function FlyBuildPanel()
		if FlyPanel then
			return
		end
		local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
		local existing = PlayerGui:FindFirstChild("FrozyFly")
		if existing then
			existing:Destroy()
		end

		local m = Instance.new("ScreenGui")
		local f = Instance.new("Frame")
		local u = Instance.new("TextButton")
		local d = Instance.new("TextButton")
		local o = Instance.new("TextButton")
		local t = Instance.new("TextLabel")
		local p = Instance.new("TextButton")
		local s = Instance.new("TextBox")
		local n = Instance.new("TextButton")
		local c = Instance.new("TextButton")
		local h = Instance.new("TextButton")
		local h2 = Instance.new("TextButton")

		m.Name = "FrozyFly"
		m.Parent = PlayerGui
		m.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		m.ResetOnSpawn = false

		f.Parent = m
		f.BackgroundColor3 = Color3.fromRGB(163, 255, 137)
		f.BorderColor3 = Color3.fromRGB(103, 221, 213)
		f.Position = UDim2.new(0.100320168, 0, 0.379746825, 0)
		f.Size = UDim2.new(0, 190, 0, 57)
		f.Active = true
		f.Draggable = true

		local function b(x, y, z, q)
			x.Name = y
			x.Parent = f
			x.Position = z
			x.Size = q
			x.Font = Enum.Font.SourceSans
			x.Text = y
			x.TextColor3 = Color3.fromRGB(0, 0, 0)
			x.TextSize = 14
			x.TextScaled = true
			x.TextWrapped = true
		end

		b(u, "↑", UDim2.new(0, 0, 0, 0), UDim2.new(0, 44, 0, 28))
		u.BackgroundColor3 = Color3.fromRGB(79, 255, 152)
		u.Text = _RJ.L("加速")

		b(d, "↓", UDim2.new(0, 0, 0.491228074, 0), UDim2.new(0, 44, 0, 28))
		d.BackgroundColor3 = Color3.fromRGB(215, 255, 121)
		d.Text = _RJ.L("减速")

		o.Name = "onoff"
		o.Parent = f
		o.BackgroundColor3 = Color3.fromRGB(255, 249, 74)
		o.Position = UDim2.new(0.702823281, 0, 0.491228074, 0)
		o.Size = UDim2.new(0, 56, 0, 28)
		o.Font = Enum.Font.SourceSans
		o.Text = _RJ.L("开始")
		o.TextColor3 = Color3.fromRGB(0, 0, 0)
		o.TextScaled = true
		o.TextSize = 14
		o.TextWrapped = true

		b(p, "plus", UDim2.new(0.231578946, 0, 0, 0), UDim2.new(0, 45, 0, 28))
		p.BackgroundColor3 = Color3.fromRGB(133, 145, 255)
		p.Text = "+5"

		s.Parent = f
		s.Name = "speed"
		s.BackgroundColor3 = Color3.fromRGB(255, 85, 0)
		s.Position = UDim2.new(0.468421042, 0, 0.491228074, 0)
		s.Size = UDim2.new(0, 44, 0, 28)
		s.Font = Enum.Font.SourceSans
		s.Text = tostring(flySpeed)
		s.TextColor3 = Color3.fromRGB(0, 0, 0)
		s.TextScaled = true
		s.TextSize = 14
		s.TextWrapped = true
		s.ClearTextOnFocus = false
		s.TextEditable = true
		s.PlaceholderText = "1-10000"

		b(n, "mine", UDim2.new(0.231578946, 0, 0.491228074, 0), UDim2.new(0, 45, 0, 29))
		n.BackgroundColor3 = Color3.fromRGB(123, 255, 247)
		n.Text = "-5"

		t.Parent = f
		t.BackgroundColor3 = Color3.fromRGB(242, 60, 255)
		t.Position = UDim2.new(0.469327301, 0, 0, 0)
		t.Size = UDim2.new(0, 100, 0, 28)
		t.Font = Enum.Font.SourceSans
		t.Text = "FROZY FLY"
		t.TextColor3 = Color3.fromRGB(0, 0, 0)
		t.TextScaled = true
		t.TextSize = 14
		t.TextWrapped = true

		c.Name = "Close"
		c.Parent = f
		c.BackgroundColor3 = Color3.fromRGB(225, 25, 0)
		c.Font = Enum.Font.SourceSans
		c.Size = UDim2.new(0, 45, 0, 28)
		c.Text = _RJ.L("关闭")
		c.TextSize = 30
		c.Position = UDim2.new(0, 0, -1, 27)

		h.Name = "minimize"
		h.Parent = f
		h.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
		h.Font = Enum.Font.SourceSans
		h.Size = UDim2.new(0, 45, 0, 28)
		h.Text = _RJ.L("隐藏")
		h.TextSize = 30
		h.Position = UDim2.new(0, 44, -1, 27)

		h2.Name = "minimize2"
		h2.Parent = f
		h2.BackgroundColor3 = Color3.fromRGB(192, 150, 230)
		h2.Font = Enum.Font.SourceSans
		h2.Size = UDim2.new(0, 45, 0, 28)
		h2.Text = _RJ.L("显示")
		h2.TextSize = 30
		h2.Position = UDim2.new(0, 44, -1, 57)
		h2.Visible = false

		FlyPanel, FlySpeedBox, FlyStartBtn = m, s, o
		FlySyncButtonText()

		o.MouseButton1Click:Connect(function()
			if FlyOn then
				FlyStop()
			else
				FlyStart()
			end
		end)

		p.MouseButton1Click:Connect(function()
			FlySetSpeed(flySpeed + 5)
		end)

		n.MouseButton1Click:Connect(function()
			FlySetSpeed(flySpeed - 5)
		end)

		local function startHold(delta)
			FlyStopHold()
			FlySetSpeed(flySpeed + delta)
			FlyHoldConn = _RJ.RunService.Heartbeat:Connect(function()
				FlySetSpeed(flySpeed + delta)
			end)
		end

		u.MouseButton1Down:Connect(function()
			startHold(1)
		end)
		u.MouseButton1Up:Connect(FlyStopHold)
		u.MouseLeave:Connect(FlyStopHold)

		d.MouseButton1Down:Connect(function()
			startHold(-1)
		end)
		d.MouseButton1Up:Connect(FlyStopHold)
		d.MouseLeave:Connect(FlyStopHold)

		s.FocusLost:Connect(function()
			if s.Text == "" then
				s.Text = tostring(flySpeed)
				return
			end
			local ns = tonumber(s.Text)
			if ns then
				FlySetSpeed(ns)
			else
				s.Text = tostring(flySpeed)
			end
		end)

		c.MouseButton1Click:Connect(function()
			if FlyToggleWidget and FlyToggleWidget.Set then
				pcall(function()
					FlyToggleWidget:Set(false)
				end)
			else
				FlyHidePanel()
			end
		end)

		h.MouseButton1Click:Connect(function()
			u.Visible = false
			d.Visible = false
			o.Visible = false
			p.Visible = false
			s.Visible = false
			n.Visible = false
			h.Visible = false
			h2.Visible = true
			f.BackgroundTransparency = 1
			c.Position = UDim2.new(0, 0, -1, 57)
		end)

		h2.MouseButton1Click:Connect(function()
			u.Visible = true
			d.Visible = true
			o.Visible = true
			p.Visible = true
			s.Visible = true
			n.Visible = true
			h.Visible = true
			h2.Visible = false
			f.BackgroundTransparency = 0
			c.Position = UDim2.new(0, 0, -1, 27)
		end)
	end

	local function FlyShowPanel()
		FlyBuildPanel()
	end

	function FlyHidePanel()
		FlyStop()
		FlyDestroyPanel()
	end

	LocalPlayer.CharacterAdded:Connect(function()
		task.wait(0.15)
		flyCharacter = LocalPlayer.Character
		flyHumanoid = flyCharacter and flyCharacter:FindFirstChildOfClass("Humanoid")
		flyRoot = flyCharacter and flyCharacter:FindFirstChild("HumanoidRootPart")
		if FlyOn then
			FlySetupPhysics()
		end
	end)

	FlyToggleWidget = _RJ.FRZ[_RJ.L("主要功能")]:Toggle({
		Title = _RJ.L("飞行"),
		Icon = "wind",
		Value = _RJ.ConfigGet("Fly"),
		Callback = _RJ.Bind("Fly", { Start = FlyShowPanel, Stop = FlyHidePanel }),
	})
	if _G.Fly then
		FlyShowPanel()
	end
end
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("ESP 开关"),
	Value = _RJ.ConfigGet("ESPEnabled"),
	Callback = _RJ.Bind("ESPEnabled", { Start = EnableESP, Stop = DisableESP }),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示玩家名字"),
	Value = _RJ.ConfigGet("ESP_Name"),
	Callback = _RJ.Bind("ESP_Name"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示玩家等级"),
	Value = _RJ.ConfigGet("ESP_Level"),
	Callback = _RJ.Bind("ESP_Level"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示玩家赏金"),
	Value = _RJ.ConfigGet("ESP_Bounty"),
	Callback = _RJ.Bind("ESP_Bounty"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示恶魔果实"),
	Value = _RJ.ConfigGet("ESP_Fruit"),
	Callback = _RJ.Bind("ESP_Fruit"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示距离"),
	Value = _RJ.ConfigGet("ESP_Distance"),
	Callback = _RJ.Bind("ESP_Distance"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示血量"),
	Value = _RJ.ConfigGet("ESP_HP"),
	Callback = _RJ.Bind("ESP_HP"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("高亮显示玩家"),
	Value = _RJ.ConfigGet("ESP_Highlight"),
	Callback = _RJ.Bind("ESP_Highlight"),
})
local function SaveHexColor(key, color)
	_G[key] = string.format(
		"%02X%02X%02X",
		math.floor(color.R * 255 + 0.5),
		math.floor(color.G * 255 + 0.5),
		math.floor(color.B * 255 + 0.5)
	)
	_RJ.SaveConfiguration()
end
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("高亮颜色"),
	Default = hexToColor3(_G.ESP_HighlightColor),
	Transparency = 0,
	Callback = function(color)
		SaveHexColor("ESP_HighlightColor", color)
	end,
})
_RJ.FRZ["ESP"]:Divider()
_RJ.FRZ["ESP"]:Dropdown({
	Title = _RJ.L("ESP 排版"),
	Values = { "经典", "血条样式" },
	Value = NormalizeLayout(_RJ.ConfigGet("ESP_Layout")),
	Callback = _RJ.Bind("ESP_Layout"),
})
_RJ.FRZ["ESP"]:Toggle({
	Title = _RJ.L("显示玩家头像"),
	Value = _RJ.ConfigGet("ESP_Avatar"),
	Callback = _RJ.Bind("ESP_Avatar"),
})
_RJ.FRZ["ESP"]:Dropdown({
	Title = _RJ.L("头像位置"),
	Values = { "左边", "右边" },
	Value = _RJ.ConfigGet("ESP_AvatarSide"),
	Callback = _RJ.Bind("ESP_AvatarSide"),
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("名字颜色"),
	Default = hexToColor3(_G.ESP_NameColor),
	Callback = function(color)
		SaveHexColor("ESP_NameColor", color)
	end,
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("等级颜色"),
	Default = hexToColor3(_G.ESP_LevelColor),
	Callback = function(color)
		SaveHexColor("ESP_LevelColor", color)
	end,
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("赏金颜色"),
	Default = hexToColor3(_G.ESP_BountyColor),
	Callback = function(color)
		SaveHexColor("ESP_BountyColor", color)
	end,
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("果实颜色"),
	Default = hexToColor3(_G.ESP_FruitColor),
	Callback = function(color)
		SaveHexColor("ESP_FruitColor", color)
	end,
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("距离颜色"),
	Default = hexToColor3(_G.ESP_DistanceColor),
	Callback = function(color)
		SaveHexColor("ESP_DistanceColor", color)
	end,
})
_RJ.FRZ["ESP"]:Colorpicker({
	Title = _RJ.L("血量颜色"),
	Default = hexToColor3(_G.ESP_HPColor),
	Callback = function(color)
		SaveHexColor("ESP_HPColor", color)
	end,
})
_RJ.FRZ["ESP"]:Slider({
	Title = _RJ.L("ESP 字体大小"),
	Value = {
		Min = 8,
		Max = 32,
		Default = _RJ.ConfigGet("ESP_TextSize"),
	},
	Callback = _RJ.Bind("ESP_TextSize"),
})

local function ApplyCameraZoom()
	if _G.currentZoom and _G.currentZoom > 0 then
		LocalPlayer.CameraMaxZoomDistance = _G.currentZoom
		LocalPlayer.CameraMinZoomDistance = 0.5
	else
		LocalPlayer.CameraMaxZoomDistance = 128
		LocalPlayer.CameraMinZoomDistance = 0.5
	end
end

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	ApplyCameraZoom()
end)

task.spawn(function()
	task.wait(0.5)
	ApplyCameraZoom()
end)

local DodgeNoCooldownRunning = false
local function DodgeNoCooldown()
	if _G.DodgeNoCooldown and not DodgeNoCooldownRunning then
		DodgeNoCooldownRunning = true
		task.spawn(function()
			if not getgc or not getupvalues or not setupvalue then
				DodgeNoCooldownRunning = false
				return
			end

			for i, v in next, getgc() do
				local char = LocalPlayer.Character
				if char and char:FindFirstChild("Dodge") then
					if typeof(v) == "function" and getfenv(v).script == char.Dodge then
						for i2, v2 in next, getupvalues(v) do
							if tostring(v2) == "0.4" then
								task.spawn(function()
									repeat
										setupvalue(v, i2, 0)
										task.wait(0.1)
									until not _G.DodgeNoCooldown
									DodgeNoCooldownRunning = false
								end)
							end
						end
					end
				end
			end
		end)
	end
end

if _G.DodgeNoCooldown then
	DodgeNoCooldown()
end

LocalPlayer.CharacterAdded:Connect(function()
	if _G.DodgeNoCooldown then
		task.wait(1)
		DodgeNoCooldown()
	end
end)

local DashConnection = nil
local function ManageDashLength()
	if _G.DashLengthEnabled then
		if DashConnection then
			task.cancel(DashConnection)
		end
		DashConnection = task.spawn(function()
			while _G.DashLengthEnabled do
				task.wait(0.1)
				local character = LocalPlayer.Character
				if character then
					local currentValue = character:GetAttribute("DashLength")
					if currentValue ~= _G.DashLength then
						character:SetAttribute("DashLength", _G.DashLength)
						character:SetAttribute("DashLengthAir", _G.DashLength)
					end
				end
			end
		end)
	else
		if DashConnection then
			local character = LocalPlayer.Character
			if character then
				character:SetAttribute("DashLength", 1)
				character:SetAttribute("DashLengthAir", 1)
			end
			task.cancel(DashConnection)
			DashConnection = nil
		end
	end
end
if _G.DashLengthEnabled then
	ManageDashLength()
end

local lavaConnection = nil

local function CheckAndDestroyLava(v)
	if not v then
		return
	end
	local name = v.Name
	if name == "Lava" then
		pcall(function()
			v:Destroy()
		end)
	elseif name == "LavaParts" then
		local parent = v.Parent
		if parent then
			local pName = parent.Name
			if pName == "CircleIsland" or pName == "GhostShipInterior" then
				local grandParent = parent.Parent
				if grandParent and grandParent.Name == "Map" then
					pcall(function()
						v:Destroy()
					end)
				end
			end
		end
	end
end

local function StartRemoveLava()
	pcall(function()
		for i, v in pairs(_RJ.Workspace:GetDescendants()) do
			CheckAndDestroyLava(v)
		end
		for i, v in pairs(_RJ.ReplicatedStorage:GetDescendants()) do
			CheckAndDestroyLava(v)
		end
	end)
end

local function StopRemoveLava()
	if lavaConnection then
		lavaConnection:Disconnect()
		lavaConnection = nil
	end
end

local function DoRemoveFog()
	pcall(function()
		local lightingService = game:GetService("Lighting")
		if lightingService:FindFirstChild("LightingLayers") then
			lightingService.LightingLayers:Destroy()
		end
		if lightingService:FindFirstChild("Sky") then
			lightingService.Sky:Destroy()
		end
		lightingService.FogEnd = 9000000000
	end)
end

if _G.RemoveLava then
	StartRemoveLava()
end
if _G.RemoveFog then
	DoRemoveFog()
end

local walkOnWaterConn = nil
local function StartWalkOnWater()
	if walkOnWaterConn then
		return
	end
	walkOnWaterConn = task.spawn(function()
		while task.wait(0.2) do
			if not _G.WalkOnWater then
				break
			end
			pcall(function()
				local waterBase = _RJ.Workspace:FindFirstChild("Map") and _RJ.Workspace.Map:FindFirstChild("WaterBase-Plane")
				if waterBase then
					waterBase.Size = Vector3.new(1000, 112, 1000)
				end
			end)
		end
	end)
end

local function StopWalkOnWater()
	_G.WalkOnWater = false
	pcall(function()
		local waterBase = _RJ.Workspace:FindFirstChild("Map") and _RJ.Workspace.Map:FindFirstChild("WaterBase-Plane")
		if waterBase then
			waterBase.Size = Vector3.new(1000, 80, 1000)
		end
	end)
end

if _G.WalkOnWater then
	StartWalkOnWater()
end

local waterRemoverConn = nil

local function WaterRemoveTick()
	pcall(function()
		local map = _RJ.Workspace:FindFirstChild("Map")
		local waterBase = map and map:FindFirstChild("WaterBase-Plane")
		if waterBase then
			waterBase:Destroy()
		end
	end)
end

local function StartRemoveWater()
	if waterRemoverConn then
		return
	end
	WaterRemoveTick()
	waterRemoverConn = task.spawn(function()
		while _G.RemoveWater do
			task.wait(5)
			if not _G.RemoveWater then
				break
			end
			WaterRemoveTick()
		end
		waterRemoverConn = nil
	end)
end

local function StopRemoveWater()
	_G.RemoveWater = false
end

if _G.RemoveWater then
	StartRemoveWater()
end

local CLICK_JUMP_DISTANCE = 300
local clickJumpConn = nil

local function ClickJumpDo()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end

	local cam = _RJ.Workspace.CurrentCamera
	if not cam then
		return
	end

	local ok, ray = pcall(function()
		return cam:ViewportPointToRay(_RJ.UIS:GetMouseLocation().X, _RJ.UIS:GetMouseLocation().Y)
	end)
	if not ok or not ray then
		return
	end

	local dir = ray.Direction
	if dir.Magnitude < 0.0001 then
		return
	end
	dir = dir.Unit

	pcall(function()
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end)

	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.AssemblyAngularVelocity = Vector3.zero
	hrp.CFrame = CFrame.new(hrp.Position + dir * CLICK_JUMP_DISTANCE)
end

local function StartClickJump()
	if clickJumpConn then
		return
	end
	clickJumpConn = _RJ.UIS.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end
		if not _G.ClickJump then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		pcall(ClickJumpDo)
	end)
end

local function StopClickJump()
	if clickJumpConn then
		clickJumpConn:Disconnect()
		clickJumpConn = nil
	end
end

if _G.ClickJump then
	StartClickJump()
end

local BRING_RANGE = 500
local BRING_FEET_OFFSET = 17
local BRING_OWNER_CHECK_DIST = 300

local bringMobsConnection = nil
local bringMobsCache = {}
local _RunService = _RJ.RunService
local _Workspace = _RJ.Workspace

local function GetBringMobsParts(enemy)
	local c = bringMobsCache[enemy]
	if c and c.hum and c.hum.Parent and c.root and c.root.Parent then
		return c
	end
	local hum = enemy:FindFirstChildOfClass("Humanoid")
	local root = enemy:FindFirstChild("HumanoidRootPart")
	if not hum or not root then
		bringMobsCache[enemy] = nil
		return nil
	end
	c = { hum = hum, root = root, collideCleared = false }
	bringMobsCache[enemy] = c
	return c
end

local function BringMobsIsOwner(root)
	local characters = _Workspace:FindFirstChild("Characters")
	if not characters then
		return true
	end
	for _, other in ipairs(characters:GetChildren()) do
		if other.Name ~= LocalPlayer.Name then
			local otherRoot = other:FindFirstChild("HumanoidRootPart")
			if otherRoot and (otherRoot.Position - root.Position).Magnitude <= BRING_OWNER_CHECK_DIST then
				return false
			end
		end
	end
	return true
end

local function BringMobsClearCollide(enemy, c)
	if c.collideCleared then
		return
	end
	for _, part in ipairs(enemy:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			part.CanCollide = false
		end
	end
	c.collideCleared = true
end

local function BringMobsFreeze(c)
	pcall(function()
		c.hum.WalkSpeed = 0
	end)
	pcall(function()
		c.hum.JumpPower = 0
	end)
	pcall(function()
		c.hum.JumpHeight = 0
	end)
	pcall(function()
		c.hum.UseJumpPower = true
	end)
end

local function StartBringMobs()
	if bringMobsConnection then
		return
	end

	bringMobsConnection = _RunService.Heartbeat:Connect(function()
		if not _G.BringMobs then
			return
		end

		pcall(function()
			local char = LocalPlayer.Character
			if not char then
				return
			end

			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hrp then
				return
			end

			local hum = char:FindFirstChild("Humanoid")
			if not hum or hum.Health <= 0 then
				return
			end

			if sethiddenproperty then
				sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
			end

			local feet = hrp.Position - Vector3.new(0, BRING_FEET_OFFSET, 0)
			local enemies = _Workspace:FindFirstChild("Enemies")
			if not enemies then
				return
			end

			local enemyList = enemies:GetChildren()

			for i = 1, #enemyList do
				local enemy = enemyList[i]
				if enemy:IsA("Model") then
					local c = GetBringMobsParts(enemy)
					if c and c.hum.Health > 0 then
						local distance = (c.root.Position - feet).Magnitude

						if distance <= BRING_RANGE then
							BringMobsClearCollide(enemy, c)
							BringMobsFreeze(c)

							if distance > 0.5 and BringMobsIsOwner(c.root) then
								c.root.CFrame = CFrame.new(feet)
							end
						end
					end
				end
			end
		end)
	end)
end

local function StopBringMobs()
	_G.BringMobs = false

	if bringMobsConnection then
		bringMobsConnection:Disconnect()
		bringMobsConnection = nil
	end
	bringMobsCache = {}
end

if _G.BringMobs then
	StartBringMobs()
end

_RJ.FRZ[_RJ.L("杂项")]:Slider({
	Title = _RJ.L("视角缩放距离"),
	Value = {
		Min = 1,
		Max = 10000,
		Default = _G.currentZoom or 128,
	},
	Callback = function(value)
		_G.currentZoom = value
		ApplyCameraZoom()
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("冲刺无冷却"),
	Value = _G.DodgeNoCooldown,
	Callback = function(v)
		_G.DodgeNoCooldown = v
		if v then
			DodgeNoCooldown()
		end
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("冲刺距离修改开关"),
	Value = _G.DashLengthEnabled,
	Callback = function(state)
		_G.DashLengthEnabled = state
		ManageDashLength()
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Slider({
	Title = _RJ.L("冲刺距离"),
	Value = {
		Min = 20,
		Max = 300,
		Default = _G.DashLength or 50,
	},
	Callback = function(value)
		_G.DashLength = value
		if _G.DashLengthEnabled then
			ManageDashLength()
		end
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Button({
	Title = _RJ.L("减画质"),
	Icon = "monitor",
	Callback = function()
		pcall(function()
			for _, descendant in pairs(game:GetDescendants()) do
				if
					descendant:IsA("Part")
					or descendant:IsA("Union")
					or descendant:IsA("CornerWedgePart")
					or descendant:IsA("TrussPart")
				then
					descendant.Material = "Plastic"
					descendant.Reflectance = 0
				elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
					descendant.Transparency = 1
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
					descendant.Lifetime = NumberRange.new(0)
				elseif descendant:IsA("Explosion") then
					descendant.BlastPressure = 1
					descendant.BlastRadius = 1
				elseif descendant:IsA("Fire") or descendant:IsA("SpotLight") or descendant:IsA("Smoke") then
					descendant.Enabled = false
				end
			end
		end)
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("移除岩浆 (需重进恢复)"),
	Value = _RJ.ConfigGet("RemoveLava"),
	Callback = _RJ.Bind("RemoveLava", { Start = StartRemoveLava, Stop = StopRemoveLava }),
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("移除雾 (需重进恢复)"),
	Value = _RJ.ConfigGet("RemoveFog"),
	Callback = _RJ.Bind("RemoveFog", function(v)
		if v then
			DoRemoveFog()
		end
	end),
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("水上行走"),
	Value = _RJ.ConfigGet("WalkOnWater"),
	Callback = _RJ.Bind("WalkOnWater", { Start = StartWalkOnWater, Stop = StopWalkOnWater }),
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("删除水面"),
	Value = _RJ.ConfigGet("RemoveWater"),
	Callback = _RJ.Bind("RemoveWater", { Start = StartRemoveWater, Stop = StopRemoveWater }),
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("解帧数限制 (仅电脑)"),
	Value = false,
	Callback = function(v)
		if v and setfpscap then
			setfpscap(999)
		end
	end,
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("左键位移"),
	Value = _RJ.ConfigGet("ClickJump"),
	Callback = _RJ.Bind("ClickJump", { Start = StartClickJump, Stop = StopClickJump }),
})

_RJ.FRZ[_RJ.L("杂项")]:Toggle({
	Title = _RJ.L("聚怪"),
	Value = _RJ.ConfigGet("BringMobs") or false,
	Callback = _RJ.Bind("BringMobs", { Start = StartBringMobs, Stop = StopBringMobs }),
})

_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("重置数据"),
	Icon = "refresh-cw",
	Callback = function()
		local args = {
			"BlackbeardReward",
			"Refund",
			"2",
		}
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})
_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("重置种族"),
	Icon = "shuffle",
	Callback = function()
		local args = {
			"BlackbeardReward",
			"Reroll",
			"2",
		}
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})
_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("切换海盗"),
	Icon = "anchor",
	Callback = function()
		local args = {
			"SetTeam",
			"Pirates",
		}
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})
_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("切换海军"),
	Icon = "shield",
	Callback = function()
		local args = {
			"SetTeam",
			"Marines",
		}
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})
_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("更换吸血鬼"),
	Icon = "moon",
	Callback = function()
		local args = { "Ectoplasm", "Change", 4 }
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})
_RJ.FRZ[_RJ.L("商店")]:Button({
	Title = _RJ.L("更换机器人"),
	Icon = "cpu",
	Callback = function()
		local args = { "CyborgTrainer", "Buy" }
		game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer(unpack(args))
	end,
})

local DISCORD_INVITE_URL = "https://discord.gg/frozy"
local DiscordCard = _RJ.FRZ[_RJ.L("公告")]:Paragraph({
	Title = "Frozy Hub",
	Desc = _RJ.L("请加入我们的服务器") .. "\n" .. DISCORD_INVITE_URL,
	Thumbnail = "",
	ThumbnailSize = 120,
	Buttons = {
		{
			Title = _RJ.L("复制 Discord 邀请链接"),
			Callback = function()
				local writers = {
					setclipboard,
					toclipboard,
					writeclipboard,
					type(syn) == "table" and syn.write_clipboard or nil,
				}
				for _, writer in ipairs(writers) do
					if type(writer) == "function" then
						if select(1, pcall(writer, DISCORD_INVITE_URL)) then
							break
						end
					end
				end
				WindUI:Notify({
					Type = "Success",
					Title = "Frozy Hub",
					Content = _RJ.L("已复制 Discord 链接"),
					Duration = 3,
				})
			end,
		},
	},
})
do
	local thumb = DiscordCard and DiscordCard.UIElements.Thumbnail
	if thumb then
		thumb.BackgroundColor3 = Color3.fromRGB(8, 9, 12)
		thumb.BackgroundTransparency = 0
	end
	task.spawn(function()
		local ok, mod = pcall(function()
			return loadstring(game:HttpGet("https://rjr-loader.top/script/icon"))()
		end)
		if ok and type(mod) == "table" and type(mod.Mount) == "function" and thumb and thumb.Parent then
			pcall(mod.Mount, thumb)
		end
	end)
end
pcall(function()
end)

_RJ.FRZ[_RJ.L("服务器")]:Button({
	Title = _RJ.L("重进服务器"),
	Callback = function()
		local args = {
			"teleport",
			game.JobId,
		}
		game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
	end,
})

local function FormatNumber(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local left, num, right = s:match("^([^%d]*%d)(%d*)(.-)$")
	return left .. (num:reverse():gsub("(%d%d%d)", "%1,"):reverse()) .. right
end

local function ApplyPlayerRange(label)
	_G.HopPlayerRange = label
	local minPlayers, maxPlayers = label:match("(%d+)%-(%d+)")
	if minPlayers and maxPlayers then
		_G.HopMinPlayers = tonumber(minPlayers)
		_G.HopMaxPlayers = tonumber(maxPlayers)
		return
	end
	_G.HopMinPlayers = 1
	_G.HopMaxPlayers = 12
end

local function ApplyBountyRange(label)
	_G.HopBountyRange = label
	local minOnly = label:match("大于([%d%.]+[Mm]?)")
	if minOnly then
		local num, unit = minOnly:match("([%d%.]+)([Mm]?)")
		local value = tonumber(num) or 0
		if unit and unit:lower() == "m" then
			value = value * 1000000
		end
		_G.HopMinBounty = value + 1
		_G.HopMaxBounty = 999999999
		return
	end
	_G.HopMinBounty = 0
	_G.HopMaxBounty = 999999999
end

local function ParseServerInfo(text)
	if type(text) ~= "string" or text == "" then
		return nil
	end
	local region = text:match("Region:%s*(.-)%s*%-%s*Players:")
	local cur, max = text:match("Players:%s*(%d+)%s*/%s*(%d+)")
	local bt = text:match("Bounty:%s*([%d,]+)")
	if not cur or not max or not bt then
		return nil
	end
	local bounty = tonumber((bt:gsub(",", "")))
	if not bounty then
		return nil
	end
	return { Region = region or "Unknown", Players = tonumber(cur), MaxPlayers = tonumber(max), Bounty = bounty }
end

local function IsServerAllowed(info)
	if not info then
		return false
	end
	if info.Players < _G.HopMinPlayers or info.Players > _G.HopMaxPlayers then
		return false
	end
	if info.Bounty < _G.HopMinBounty or info.Bounty > _G.HopMaxBounty then
		return false
	end
	return true
end

ApplyPlayerRange(_G.HopPlayerRange)
ApplyBountyRange(_G.HopBountyRange)

local ServerHopCache = { List = nil, Fetching = false }

local function FetchServerList(timeout)
	local browser = _RJ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
	if not browser then
		return nil
	end
	local servers = {}
	local pending = 0
	for page = 1, 100 do
		pending = pending + 1
		task.delay(page * 0.02, function()
			local ok, result = pcall(function()
				return browser:InvokeServer(page)
			end)
			if not ok then
				local tries = 0
				repeat
					task.wait(0.5)
					tries = tries + 1
					ok, result = pcall(function()
						return browser:InvokeServer(page)
					end)
				until ok or tries >= 2
			end
			if ok and type(result) == "table" then
				for job, info in pairs(result) do
					if type(info) == "table" then
						servers[job] = {
							Region = tostring(info.Region or "Unknown"),
							Count = tonumber(info.Count) or 0,
							Bounty = tonumber(info.Bounty) or 0,
						}
					end
				end
			end
			pending = pending - 1
		end)
	end
	local deadline = tick() + (timeout or 20)
	while pending > 0 and tick() < deadline do
		task.wait(0.1)
	end
	return servers
end

local function GetServerList()
	if ServerHopCache.List then
		return ServerHopCache.List
	end
	if ServerHopCache.Fetching then
		local deadline = tick() + 25
		while ServerHopCache.Fetching and tick() < deadline do
			task.wait(0.1)
		end
		return ServerHopCache.List
	end
	ServerHopCache.Fetching = true
	local ok, servers = pcall(FetchServerList, 20)
	ServerHopCache.Fetching = false
	if ok and type(servers) == "table" and next(servers) ~= nil then
		ServerHopCache.List = servers
	end
	return ServerHopCache.List
end

local function MatchServerInfo(info)
	if not info then
		return false
	end
	local regionFilter = tostring(_G.ServerRegion or ""):lower()
	if regionFilter ~= "" then
		local region = tostring(info.Region or ""):lower()
		if not region:find(regionFilter, 1, true) then
			return false
		end
	end
	local count = tonumber(info.Count) or 0
	if count < _G.HopMinPlayers or count > _G.HopMaxPlayers then
		return false
	end
	local bounty = tonumber(info.Bounty) or 0
	if bounty < _G.HopMinBounty or bounty > _G.HopMaxBounty then
		return false
	end
	return true
end

local LegacyPublicCache = { At = 0, Ids = nil }
local function GetLegacyPublicIds()
	if LegacyPublicCache.Ids and tick() - LegacyPublicCache.At < 60 then
		return LegacyPublicCache.Ids
	end
	local ids, count = {}, 0
	for _, order in ipairs({ "Asc", "Desc" }) do
		local cursor = nil
		for _ = 1, 8 do
			local url = ("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=%s&limit=100"):format(tostring(game.PlaceId), order)
			if cursor then
				url = url .. "&cursor=" .. cursor
			end
			local body
			for attempt = 1, 3 do
				local ok, res = pcall(function()
					return game:HttpGet(url)
				end)
				if ok and type(res) == "string" and res ~= "" then
					body = res
					break
				end
				task.wait(1.5 * attempt)
			end
			if not body then
				break
			end
			local ok2, data = pcall(function()
				return game:GetService("HttpService"):JSONDecode(body)
			end)
			if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then
				break
			end
			for _, srv in ipairs(data.data) do
				if type(srv.id) == "string" then
					if ids[srv.id] == nil then
						count = count + 1
					end
					ids[srv.id] = true
				end
			end
			local nextCursor = data.nextPageCursor
			if type(nextCursor) ~= "string" or nextCursor == "" then
				break
			end
			cursor = nextCursor
			task.wait(0.5)
		end
	end
	if count == 0 then
		if LegacyPublicCache.Ids and tick() - LegacyPublicCache.At < 600 then
			return LegacyPublicCache.Ids
		end
		return nil
	end
	LegacyPublicCache = { At = tick(), Ids = ids }
	return ids
end

local function PickServer(servers)
	if type(servers) ~= "table" then
		return nil
	end
	local currentJob = game.JobId
	local publicIds = GetLegacyPublicIds()
	if not publicIds then
		return nil -- keine Public-Liste: lieber nicht hoppen als auf einen Private Server
	end
	local matches = {}
	for job, info in pairs(servers) do
		if job ~= currentJob and publicIds[job] and MatchServerInfo(info) then
			table.insert(matches, {
				Job = job,
				Region = info.Region,
				Count = info.Count,
				Bounty = info.Bounty,
			})
		end
	end
	if #matches == 0 then
		return nil
	end
	return matches[math.random(1, #matches)]
end

local function LegacyServerHop()
	local PlayerGui = LocalPlayer.PlayerGui
	if not PlayerGui:FindFirstChild("ServerBrowser") then
		return false
	end

	PlayerGui.ServerBrowser.Enabled = true
	task.wait(0.1)

	local Filters = PlayerGui.ServerBrowser.Frame:FindFirstChild("Filters")
	local SearchRegion = Filters and Filters:FindFirstChild("SearchRegion")
	local TextBox = SearchRegion and SearchRegion:FindFirstChild("TextBox")
	if not TextBox then
		return false
	end

	TextBox.Text = _G.ServerRegion

	local Full = Filters and Filters:FindFirstChild("Full")
	local FullCheck = Full and Full:FindFirstChild("Check")
	if FullCheck then
		FullCheck.Text = "\226\156\148\239\184\143"
		task.wait(0.1)
	end

	local ScrollingFrame = PlayerGui.ServerBrowser.Frame.ScrollingFrame
	local FakeScroll = PlayerGui.ServerBrowser.Frame.FakeScroll
	local Inside = FakeScroll.Inside

	task.spawn(function()
		while getgenv().IsServerHopping do
			ScrollingFrame.CanvasPosition = Vector2.new(0, math.random(100, 7000))
			task.wait(0.3)
		end
	end)

	task.wait()

	local currentJobId = game.JobId
	local ServerBrowserRemote = _RJ.ReplicatedStorage:WaitForChild("__ServerBrowser")
	local passes = 0

	while getgenv().IsServerHopping and passes < 6 do
		passes = passes + 1
		for _, template in ipairs(Inside:GetChildren()) do
			if template.Name == "Template" then
				local joinButton = template:FindFirstChild("Join")
				local textLabel = template:FindFirstChild("TextLabel")
				local info = textLabel and ParseServerInfo(textLabel.Text)

				if joinButton and info and IsServerAllowed(info) then
					local job = joinButton:GetAttribute("Job")
					if job and tostring(job):find("-", 1, true) then
						job = tostring(job)
						local legacyIds = GetLegacyPublicIds()
						if job ~= currentJobId and legacyIds and legacyIds[job] then
							WindUI:Notify({
								Title = _RJ.L("匹配到服务器"),
								Content = _RJ.L("地区: ")
									.. tostring(info.Region)
									.. "\n"
									.. _RJ.L("人数: ")
									.. info.Players
									.. "/"
									.. info.MaxPlayers
									.. "\n"
									.. _RJ.L("赏金: ")
									.. FormatNumber(info.Bounty),
								Icon = "wind",
								Duration = 5,
							})

							local success = pcall(function()
								ServerBrowserRemote:InvokeServer("teleport", job)
							end)
							if not success then
								pcall(function()
									ServerBrowserRemote:InvokeServer("teleport", job)
								end)
							end
							task.wait(0.3)
							return true
						end
					end
				end
			end
		end
		task.wait(3)
	end
	return false
end

_RJ.FRZ[_RJ.L("服务器")]:Dropdown({
	Title = _RJ.L("选择服务器区域"),
	Desc = _RJ.L("跳服时搜索的服务器区域"),
	Values = { "Oregon", "Florida", "Texas", "California", "Hong Kong", "Germany", "Brazil", "Singapore" },
	Value = _G.ServerRegion,
	Callback = function(v)
		_G.ServerRegion = v
		_RJ.SaveConfiguration()
		WindUI:Notify({ Title = _RJ.L("区域设置"), Content = _RJ.L("已切换为: ") .. v, Duration = 2 })
	end,
})

_RJ.FRZ[_RJ.L("服务器")]:Dropdown({
	Title = _RJ.L("选择人数"),
	Desc = _RJ.L("跳服时过滤人数范围"),
	Values = { "1-12", "3-12", "5-12", "7-12", "9-12" },
	Value = _G.HopPlayerRange,
	Callback = function(v)
		ApplyPlayerRange(v)
		_RJ.SaveConfiguration()
		WindUI:Notify({
			Title = _RJ.L("人数设置"),
			Content = v .. " (" .. _G.HopMinPlayers .. "-" .. _G.HopMaxPlayers .. ")",
			Duration = 2,
		})
	end,
})

_RJ.FRZ[_RJ.L("服务器")]:Dropdown({
	Title = _RJ.L("选择赏金"),
	Desc = _RJ.L("跳服时过滤赏金范围"),
	Values = { "大于3m", "大于5m", "大于10m", "大于15m", "大于25m", "大于35m", "大于50m" },
	Value = _G.HopBountyRange,
	Callback = function(v)
		ApplyBountyRange(v)
		_RJ.SaveConfiguration()
		WindUI:Notify({
			Title = _RJ.L("赏金设置"),
			Content = v .. " (" .. FormatNumber(_G.HopMinBounty) .. " - " .. FormatNumber(_G.HopMaxBounty) .. ")",
			Duration = 2,
		})
	end,
})

_RJ.FRZ[_RJ.L("服务器")]:Button({
	Title = _RJ.L("跳服"),
	Icon = "wind",
	Callback = function()
		if getgenv().IsServerHopping == true then
			return
		end

		getgenv().IsServerHopping = true
		getgenv().ShuttingDown = true

		WindUI:Notify({
			Title = _RJ.L("自动跳服"),
			Content = _RJ.L("准备跳服...") .. "\n\n" .. _RJ.L("设置区域为: ") .. _G.ServerRegion .. "\n" .. _RJ.L(
				"人数: "
			) .. _G.HopPlayerRange .. "\n" .. _RJ.L("赏金: ") .. _G.HopBountyRange,
			Icon = "wind",
			Duration = 10,
		})

		task.spawn(function()
			local servers = GetServerList()
			local total = 0
			if type(servers) == "table" then
				for _ in pairs(servers) do
					total = total + 1
				end
			end

			local target = PickServer(servers)

			if not target then
				if total > 0 then
					getgenv().IsServerHopping = false
					WindUI:Notify({
						Title = _RJ.L("自动跳服"),
						Content = _RJ.L("未找到匹配的服务器"),
						Icon = "wind",
						Duration = 10,
					})
					return
				end

				if LegacyServerHop() then
					return
				end

				getgenv().IsServerHopping = false
				WindUI:Notify({
					Title = _RJ.L("自动跳服"),
					Content = _RJ.L("跳服失败") .. "\n\n" .. _RJ.L("请重新加入游戏"),
					Icon = "wind",
					Duration = 10,
				})
				return
			end

			WindUI:Notify({
				Title = _RJ.L("匹配到服务器"),
				Content = _RJ.L("地区: ")
					.. tostring(target.Region)
					.. "\n"
					.. _RJ.L("人数: ")
					.. target.Count
					.. "/"
					.. _RJ.Players.MaxPlayers
					.. "\n"
					.. _RJ.L("赏金: ")
					.. FormatNumber(target.Bounty),
				Icon = "wind",
				Duration = 5,
			})

			local browser = _RJ.ReplicatedStorage:FindFirstChild("__ServerBrowser")
			local ok = false
			if browser then
				ok = pcall(function()
					browser:InvokeServer("teleport", target.Job)
				end)
			end
			if not ok then
				getgenv().IsServerHopping = false
				WindUI:Notify({
					Title = _RJ.L("自动跳服"),
					Content = _RJ.L("跳服失败") .. "\n\n" .. _RJ.L("请重新加入游戏"),
					Icon = "wind",
					Duration = 10,
				})
				return
			end
			task.wait(0.3)
		end)
	end,
})

_RJ.FRZ[_RJ.L("服务器")]:Paragraph({
	Title = _RJ.L("服务器id"),
	Desc = game.JobId,
	Buttons = {
		{
			Title = "Copy",
			Callback = function()
				setclipboard(game.JobId)
				WindUI:Notify({ Title = _RJ.L("复制成功"), Content = _RJ.L("已复制当前服务器ID"), Duration = 2 })
			end,
		},
	},
})

_RJ.FRZ[_RJ.L("服务器")]:Input({
	Title = _RJ.L("输入服务器id"),
	Value = _G.JobId,
	Callback = function(value)
		_G.JobId = value
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("服务器")]:Button({
	Title = _RJ.L("加入服务器 id"),
	Callback = function()
		if not _G.JobId or _G.JobId == "" then
			WindUI:Notify({ Title = _RJ.L("操作失败"), Content = _RJ.L("请先输入服务器ID"), Duration = 2 })
			return
		end
		local args = {
			"teleport",
			_G.JobId,
		}
		pcall(function()
			game:GetService("ReplicatedStorage"):WaitForChild("__ServerBrowser"):InvokeServer(unpack(args))
		end)
	end,
})

local currentThemeName = WindUI:GetCurrentTheme()
local availableThemes = WindUI:GetThemes()
local themeList = {}
for themeName, _ in pairs(availableThemes) do
	table.insert(themeList, themeName)
end

_RJ.FRZ[_RJ.L("设置")]:Keybind({
	Title = _RJ.L("窗口切换键"),
	Desc = _RJ.L("切换窗口显示状态"),
	Value = "G",
	Callback = function(v)
		Window:SetToggleKey(Enum.KeyCode[v])
	end,
})

local function GetPlayerList()
	local playerList = {}
	for _, player in pairs(_RJ.Players:GetPlayers()) do
		if player ~= LocalPlayer then
			table.insert(playerList, player.Name)
		end
	end
	table.sort(playerList)
	return playerList
end

local function SetCollide()
	local character = LocalPlayer.Character
	if not character then
		return
	end
	for _, v in ipairs(character:GetChildren()) do
		if v:IsA("BasePart") then
			v.CanCollide = false
			v.CanTouch = true
			v.CanQuery = true
		end
	end
end

local function SetNoCollide()
	local character = LocalPlayer.Character
	if not character then
		return
	end
	for _, v in ipairs(character:GetChildren()) do
		if v:IsA("BasePart") then
			v.CanCollide = false
			v.CanTouch = true
			v.CanQuery = true
		end
	end
end

local ActiveTween = nil

local function GetTweenSpeed()
	local v = tonumber(_G.TweenSpeed)
	if not v then
		return 180
	end
	if v < 0 then
		v = 0
	end
	if v > 500 then
		v = 500
	end
	return v
end

local function topos(Pos, Speed)
	if not LocalPlayer or not LocalPlayer.Character then
		return
	end
	local HRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local Humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
	if not HRP or not Humanoid then
		return
	end

	HRP.AssemblyLinearVelocity = Vector3.zero
	HRP.AssemblyAngularVelocity = Vector3.zero
	Humanoid:ChangeState(Enum.HumanoidStateType.Physics)

	local Distance = (Pos.Position - HRP.Position).Magnitude

	Speed = tonumber(Speed) or 300
	if Speed < 1 then
		Speed = 1
	end

	if ActiveTween then
		ActiveTween:Cancel()
	end

	ActiveTween = game:GetService("TweenService")
		:Create(HRP, TweenInfo.new(Distance / Speed, Enum.EasingStyle.Linear), { CFrame = Pos })

	local isActive = true
	task.spawn(function()
		while isActive and ActiveTween and ActiveTween.PlaybackState == Enum.PlaybackState.Playing do
			SetNoCollide()
			task.wait(0.001)
		end
	end)

	ActiveTween:Play()

	ActiveTween.Completed:Connect(function()
		isActive = false
		if Humanoid then
			SetCollide()
			Humanoid:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)

	task.delay(0.05, function()
		if Humanoid then
			Humanoid:ChangeState(Enum.HumanoidStateType.Running)
		end
	end)
end

local function StopTween()
	if ActiveTween then
		ActiveTween:Cancel()
		ActiveTween = nil
	end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		local bodyClip = LocalPlayer.Character.HumanoidRootPart:FindFirstChild("BodyClip")
		if bodyClip then
			bodyClip:Destroy()
		end
	end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Highlight") then
		LocalPlayer.Character.Highlight:Destroy()
	end
end

local function validateOffset(val)
	local num = tonumber(val)
	if not num then
		return 0
	end
	return math.clamp(num, -3000, 3000)
end

local PlayerDropdown = _RJ.FRZ[_RJ.L("传送")]:Dropdown({
	Title = _RJ.L("选择目标玩家"),
	Values = GetPlayerList(),
	Value = _G.SelectPly,
	Callback = function(selectedValue)
		if selectedValue and selectedValue ~= "" then
			_G.SelectPly = selectedValue
			WindUI:Notify({
				Title = _RJ.L("选择目标玩家"),
				Content = _RJ.L("已设置为") .. selectedValue,
				Duration = 2,
			})
		else
			_G.SelectPly = ""
		end
	end,
})

_RJ.FRZ[_RJ.L("传送")]:Button({
	Title = _RJ.L("刷新玩家列表"),
	Callback = function()
		local newPlayerList = GetPlayerList()
		if PlayerDropdown and PlayerDropdown.Refresh then
			PlayerDropdown:Refresh(newPlayerList, true)
		end
		if _G.SelectPly ~= "" and PlayerDropdown and PlayerDropdown.SetValue then
			for _, name in ipairs(newPlayerList) do
				if name == _G.SelectPly then
					pcall(function()
						PlayerDropdown:SetValue(_G.SelectPly)
					end)
					break
				end
			end
		end
		WindUI:Notify({ Title = _RJ.L("刷新玩家列表"), Content = _RJ.L("加载完成"), Duration = 2 })
	end,
})

_RJ.FRZ[_RJ.L("传送")]:Toggle({
	Title = _RJ.L("观战玩家"),
	Value = _G.SpectatePlys,
	Callback = function(value)
		_G.SpectatePlys = value
		if value and _G.SelectPly == "" then
			WindUI:Notify({ Title = _RJ.L("操作失败"), Content = _RJ.L("请先选择目标玩家"), Duration = 2 })
			_G.SpectatePlys = false
			return
		end
		task.spawn(function()
			local Camera = workspace.CurrentCamera
			repeat
				task.wait(0.1)
				local TargetPlr = _RJ.Players:FindFirstChild(_G.SelectPly)
				if
					not TargetPlr
					or not TargetPlr.Character
					or not TargetPlr.Character:FindFirstChildOfClass("Humanoid")
				then
					WindUI:Notify({
						Title = _RJ.L("观战中断"),
						Content = _RJ.L("目标玩家不存在/角色消失"),
						Duration = 2,
					})
					_G.SpectatePlys = false
					break
				end
				Camera.CameraSubject = TargetPlr.Character.Humanoid
			until _G.SpectatePlys == false
			if LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = LocalPlayer.Character.Humanoid
				WindUI:Notify({ Title = _RJ.L("观战结束"), Content = _RJ.L("已恢复本地视角"), Duration = 2 })
			end
		end)
	end,
})

local TeleportPlyConnection

_RJ.FRZ[_RJ.L("传送")]:Toggle({
	Title = _RJ.L("平滑传送至玩家"),
	Value = _G.TeleportPly,
	Callback = function(value)
		_G.TeleportPly = value
		if value and _G.SelectPly == "" then
			WindUI:Notify({ Title = _RJ.L("操作失败"), Content = _RJ.L("请先选择目标玩家"), Duration = 2 })
			_G.TeleportPly = false
			return
		end

		if TeleportPlyConnection then
			TeleportPlyConnection:Disconnect()
			TeleportPlyConnection = nil
		end

		if value then
			WindUI:Notify({
				Title = _RJ.L("传送开启"),
				Content = _RJ.L("已开始传送玩家（偏移X:")
					.. _G.TeleportOffsetX
					.. " Y:"
					.. _G.TeleportOffsetY
					.. " Z:"
					.. _G.TeleportOffsetZ
					.. "）",
				Duration = 2,
			})

			TeleportPlyConnection = _RJ.RunService.Stepped:Connect(function()
				if not _G.TeleportPly then
					if TeleportPlyConnection then
						TeleportPlyConnection:Disconnect()
						TeleportPlyConnection = nil
					end
					return
				end

				local TargetPlr = _RJ.Players:FindFirstChild(_G.SelectPly)
				if
					not TargetPlr
					or not TargetPlr.Character
					or not TargetPlr.Character:FindFirstChild("HumanoidRootPart")
				then
					return
				end

				local targetCFrame = TargetPlr.Character.HumanoidRootPart.CFrame
					+ Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)
				topos(targetCFrame, GetTweenSpeed())
			end)
		else
			if TeleportPlyConnection then
				TeleportPlyConnection:Disconnect()
				TeleportPlyConnection = nil
			end
			StopTween()
			WindUI:Notify({ Title = _RJ.L("传送关闭"), Content = _RJ.L("已停止传送目标玩家"), Duration = 2 })
		end
	end,
})

local function DirectTeleport(pos)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp or not pos then
		return false
	end

	SetNoCollide()
	pcall(function()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(pos)
	end)

	task.spawn(function()
		task.wait(0.1)
		pcall(function()
			_RJ.ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", pos)
		end)
	end)

	return true
end

local Sea3Islands = {
	["Castle On The Sea"] = { Pos = Vector3.new(-4999.45, 314.56, -3010.54), SpawnId = "SeaCastle" },
	["Port Town"] = { Pos = Vector3.new(-378.27, 20.66, 5537.93), SpawnId = "Default" },
	["Hydra"] = { Pos = Vector3.new(5404.45, 1004.13, 506.21), SpawnId = "Hydra1" },
	["Hydra2"] = { Pos = Vector3.new(3496.55, 51.37, 1873.13), SpawnId = "Hydra2" },
	["Great Tree"] = { Pos = Vector3.new(2148.34, 21.76, -6652.35), SpawnId = "GreatTree" },
	["Floating Turtle"] = { Pos = Vector3.new(-11352.54, 331.77, -10368.93), SpawnId = "PineappleTown" },
	["Mansion"] = { Pos = Vector3.new(-12592.93, 336.96, -7470.36), SpawnId = "BigMansion" },
	["Haunted Castle"] = { Pos = Vector3.new(-9625.31, 141.37, 5393.04), SpawnId = "HauntedCastle" },
	["Sea Of Treats"] = { Pos = Vector3.new(-2145.42, 37.84, -11895.08), SpawnId = "Loaf" },
	["Tiki Outpost"] = { Pos = Vector3.new(-16228.08, 9.11, 446.06), SpawnId = "Tiki" },
}

local TeleportLocations = {}
if _RJ.World2 then
	TeleportLocations = {
		["豪宅"] = Vector3.new(-390, 332, 673),
		["天鹅房间"] = Vector3.new(2285, 15, 905),
		["鬼船"] = Vector3.new(923, 126, 32852),
		["僵尸岛"] = Vector3.new(-6509, 83, -133),
	}
elseif _RJ.World3 then
	TeleportLocations = {
		["海洋城堡"] = Sea3Islands["Castle On The Sea"].Pos,
		["海龟豪宅"] = Sea3Islands["Floating Turtle"].Pos,
		["司法"] = Vector3.new(-5096.48, 316.43, -3177.91),
		["九头蛇"] = Sea3Islands["Hydra"].Pos,
	}
end

local IslandsLoaded = false

local AddLoDTag
do
	local CollectionService = game:GetService("CollectionService")
	AddLoDTag = function(part)
		if typeof(part.AddTag) == "function" then
			local ok = pcall(function()
				part:AddTag("LoDPosition")
			end)
			if ok then
				return true
			end
		end
		if typeof(part.SetAttribute) == "function" then
			local ok = pcall(function()
				part:SetAttribute("LoDPosition", true)
			end)
			if ok then
				return true
			end
		end
		return pcall(function()
			CollectionService:AddTag(part, "LoDPosition")
		end)
	end
end

local function LoadAllIslands()
	if IslandsLoaded or not _RJ.World3 then
		return
	end
	IslandsLoaded = true
	task.spawn(function()
		local camera = workspace.CurrentCamera
		for _, data in pairs(Sea3Islands) do
			pcall(function()
				local part = Instance.new("Part")
				part.Name = "FROZY_LoD_" .. tostring(data.SpawnId)
				part.Anchored = true
				part.Transparency = 1
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.Size = Vector3.zero
				part.CFrame = CFrame.new(data.Pos)
				AddLoDTag(part)
				part.Parent = camera or workspace
			end)
			task.wait(0.4)
		end
	end)
end

LoadAllIslands()

local ChaseAPI = { Start = nil, Stop = nil, HotkeyTarget = nil }

do
	local ChaseCFG = {
		snapDist = 70,
		snapInterval = 0.01,
		predictLead = 0.18,
		sampleInterval = 0.08,
	}

	local ChaseActive = nil
	local ChaseConn = nil
	local ChaseLastSnap = 0
	local ChaseSample = nil

	local function ChaseStop()
		if ChaseConn then
			ChaseConn:Disconnect()
			ChaseConn = nil
		end
		StopTween()
		ChaseActive = nil
		ChaseSample = nil
	end

	local function ChaseStart(mode)
		ChaseStop()
		ChaseActive = mode
		ChaseConn = _RJ.RunService.Stepped:Connect(function()
			if not ChaseActive then
				return
			end
			local myChar = LocalPlayer.Character
			local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
			if not myHRP or not myHum or myHum.Health <= 0 then
				return
			end

			local tH = nil
			if ChaseActive == "player" then
				local tPlr = _RJ.Players:FindFirstChild(_G.SelectPly)
				tH = tPlr and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
			elseif ChaseActive == "hotkey" then
				local tPlr = ChaseAPI.HotkeyTarget
				tH = tPlr and tPlr.Parent and tPlr.Character and tPlr.Character:FindFirstChild("HumanoidRootPart")
			elseif ChaseActive == "nearest" then
				local bestDist = math.huge
				for _, p in ipairs(_RJ.Players:GetPlayers()) do
					if p ~= LocalPlayer then
						local c = p.Character
						local h = c and c:FindFirstChild("HumanoidRootPart")
						local hum = c and c:FindFirstChildOfClass("Humanoid")
						if h and hum and hum.Health > 0 then
							local d = (h.Position - myHRP.Position).Magnitude
							if d < bestDist then
								bestDist, tH = d, h
							end
						end
					end
				end
			end
			if not tH then
				return
			end

			local targetPos = tH.Position
			local myPos = myHRP.Position
			local dist = (myPos - targetPos).Magnitude

			local vel = Vector3.zero
			local now = tick()
			if ChaseSample then
				local dt = now - ChaseSample.t
				if dt > 0 and dt < 1 and (targetPos - ChaseSample.pos).Magnitude <= 500 then
					vel = (targetPos - ChaseSample.pos) / dt
				end
			end
			if not ChaseSample or now - ChaseSample.t >= ChaseCFG.sampleInterval then
				ChaseSample = { pos = targetPos, t = now }
			end

			local off = Vector3.new(_G.TeleportOffsetX, _G.TeleportOffsetY, _G.TeleportOffsetZ)

			if dist <= ChaseCFG.snapDist then
				StopTween()
				myHRP.AssemblyLinearVelocity = Vector3.zero
				if now - ChaseLastSnap >= ChaseCFG.snapInterval then
					ChaseLastSnap = now
					pcall(function()
						myHRP.CFrame = tH.CFrame + vel * ChaseCFG.predictLead + off
					end)
				end
			else
				topos(tH.CFrame + off, GetTweenSpeed())
			end
		end)
	end

	ChaseAPI.Start = ChaseStart
	ChaseAPI.Stop = ChaseStop

	local Lock2Toggle = _RJ.FRZ[_RJ.L("传送")]:Toggle({
		Title = _RJ.L("锁人2"),
		Value = _G.Lock2,
		Callback = function(value)
			_G.Lock2 = value
			if value then
				if _G.SelectPly == "" then
					WindUI:Notify({ Title = _RJ.L("操作失败"), Content = _RJ.L("请先选择目标玩家"), Duration = 2 })
					_G.Lock2 = false
					return
				end
				_G.TweenNearest = false
				ChaseStart("player")
				WindUI:Notify({
					Title = _RJ.L("锁人2开启"),
					Content = _RJ.L("平滑追踪目标，近距离自动锁定"),
					Duration = 2,
				})
			else
				ChaseStop()
				WindUI:Notify({ Title = _RJ.L("锁人2关闭"), Content = _RJ.L("已停止锁定目标"), Duration = 2 })
			end
			_RJ.SaveConfiguration()
		end,
	})

	local NearestToggle = _RJ.FRZ[_RJ.L("传送")]:Toggle({
		Title = _RJ.L("传送至最近玩家"),
		Value = _G.TweenNearest,
		Callback = function(value)
			_G.TweenNearest = value
			if value then
				_G.Lock2 = false
				ChaseStart("nearest")
				WindUI:Notify({
					Title = _RJ.L("最近玩家传送开启"),
					Content = _RJ.L("平滑追踪最近的玩家"),
					Duration = 2,
				})
			else
				ChaseStop()
				WindUI:Notify({
					Title = _RJ.L("最近玩家传送关闭"),
					Content = _RJ.L("已停止锁定目标"),
					Duration = 2,
				})
			end
			_RJ.SaveConfiguration()
		end,
	})

	pcall(function()
		if Lock2Toggle.Unlock then
			Lock2Toggle:Unlock()
		end
		if NearestToggle.Unlock then
			NearestToggle:Unlock()
		end
	end)

	if _G.Lock2 and _G.SelectPly ~= "" then
		ChaseStart("player")
	elseif _G.TweenNearest then
		ChaseStart("nearest")
	end
end

_RJ.FRZ[_RJ.L("传送")]:Slider({
	Title = _RJ.L("统一传送速度"),
	Value = {
		Min = 0,
		Max = 500,
		Default = _RJ.ConfigGet("TweenSpeed") or 180,
	},
	Callback = _RJ.Bind("TweenSpeed"),
})

_RJ.FRZ[_RJ.L("传送")]:Divider()

for name, pos in pairs(TeleportLocations) do
	_RJ.FRZ[_RJ.L("传送")]:Button({
		Title = _RJ.L(name),
		Icon = "map",
		Callback = function()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				if DirectTeleport(pos) then
					WindUI:Notify({
						Title = _RJ.L("快捷传送点"),
						Content = _RJ.L("已设置为 ") .. name,
						Duration = 2,
					})
				end
			end
		end,
	})
end

_RJ.FRZ[_RJ.L("传送")]:Input({
	Title = _RJ.L("X轴偏移"),
	Value = tostring(_G.TeleportOffsetX),
	Placeholder = "-3000 - 3000",
	Callback = function(inputVal)
		_G.TeleportOffsetX = validateOffset(inputVal)
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("传送")]:Input({
	Title = _RJ.L("Y轴偏移"),
	Value = tostring(_G.TeleportOffsetY),
	Placeholder = "-3000 - 3000",
	Callback = function(inputVal)
		_G.TeleportOffsetY = validateOffset(inputVal)
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("传送")]:Input({
	Title = _RJ.L("Z轴偏移"),
	Value = tostring(_G.TeleportOffsetZ),
	Placeholder = "-3000 - 3000",
	Callback = function(inputVal)
		_G.TeleportOffsetZ = validateOffset(inputVal)
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("设置")]:Dropdown({
	Title = _RJ.L("选择主题"),
	Values = themeList,
	Value = _G.Theme,
	Callback = function(v)
		_G.Theme = v
		WindUI:SetTheme(v)
	end,
})

_RJ.FRZ[_RJ.L("设置")]:Button({
	Title = _RJ.L("保存配置"),
	Callback = function()
		_RJ.SaveConfig(true)
		WindUI:Notify({ Title = _RJ.L("保存配置"), Content = _RJ.L("加载完成"), Duration = 2 })
	end,
})

_RJ.FRZ[_RJ.L("设置")]:Button({
	Title = _RJ.L("加载配置"),
	Callback = function()
		_RJ.LoadConfig()
		WindUI:Notify({ Title = _RJ.L("加载配置"), Content = _RJ.L("加载完成"), Duration = 2 })
	end,
})

local function IsAlive(character)
	if not character then
		return false
	end
	local hum = character:FindFirstChildOfClass("Humanoid")
	return hum ~= nil and hum.Health > 0
end

local c = Drawing.new("Circle")
c.Visible = false
c.Color = Color3.fromRGB(255, 0, 0)
c.Radius = 150
c.Thickness = 2
c.Filled = false

local Line = Drawing.new("Line")
Line.Thickness = 2
Line.Color = Color3.fromRGB(255, 0, 0)
Line.Transparency = 1
Line.Visible = false

if _G.SilentAimShowFOV then
	c.Visible = true
end
if _G.SilentAimFOV then
	c.Radius = _G.SilentAimFOV
end

task.spawn(function()
	_RJ.RunService.RenderStepped:Connect(function()
		if not c.Visible then
			return
		end

		local p
		if _G.FOVMode == "屏幕中心" then
			local v = workspace.CurrentCamera.ViewportSize
			p = Vector2.new(v.X / 2, v.Y / 2)
		else
			p = _RJ.UIS:GetMouseLocation()
			if p.X <= 0 or p.Y <= 0 then
				local v = workspace.CurrentCamera.ViewportSize
				p = Vector2.new(v.X / 2, v.Y / 2)
			end
		end
		c.Position = p
	end)
end)

local currentSilentAimTarget = nil

local function IsSilentAimAlly(player)
	local main = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("Main")
	local frame = main
		and main:FindFirstChild("Allies")
		and main.Allies:FindFirstChild("Container")
		and main.Allies.Container:FindFirstChild("Allies")
		and main.Allies.Container.Allies:FindFirstChild("ScrollingFrame")
		and main.Allies.Container.Allies.ScrollingFrame:FindFirstChild("Frame")
	if not frame then
		return false
	end
	return frame:FindFirstChild(player.Name) ~= nil
end

local function IsSilentAimEnemy(player)
	if not player or player == LocalPlayer then
		return false
	end
	if IsSilentAimAlly(player) then
		return false
	end
	local myTeam, targetTeam = LocalPlayer.Team, player.Team
	if myTeam and targetTeam and myTeam.Name == "Marines" and targetTeam.Name == "Marines" then
		return false
	end
	return true
end

local function GetSilentAimOrigin()
	local p = _RJ.UIS:GetMouseLocation()
	if _G.FOVMode == "屏幕中心" or p.X <= 0 or p.Y <= 0 then
		local v = workspace.CurrentCamera.ViewportSize
		return Vector2.new(v.X / 2, v.Y / 2)
	end
	return p
end

local SafeZonePositions = {
	World1 = {
		{ pos = Vector3.new(-3000, 250, 2057), radius = 700 },
		{ pos = Vector3.new(1101, 16, 1446), radius = 400 },
	},
	World2 = {
		{ pos = Vector3.new(-12, 29, 2840), radius = 200 },
		{ pos = Vector3.new(-376, 149, 307), radius = 150 },
		{ pos = Vector3.new(-6437, 306, -4730), radius = 150 },
	},
	World3 = {
		{ pos = Vector3.new(-338, 21, 5539), radius = 200 },
		{ pos = Vector3.new(-12550, 337, -7506), radius = 400 },
		{ pos = Vector3.new(-5046, 315, -2993), radius = 300 },
		{ pos = Vector3.new(-16228, 9, 443), radius = 300 },
		{ pos = Vector3.new(28695, 14959, -81), radius = 10000 },
		{ pos = Vector3.new(9637, -1989, 9618), radius = 10000 },
	},
}

local function GetSafeZones()
	if _RJ.World1 then
		return SafeZonePositions.World1
	end
	if _RJ.World2 then
		return SafeZonePositions.World2
	end
	if _RJ.World3 then
		return SafeZonePositions.World3
	end
	return nil
end

local function IsInSafeZone(plr)
	if not plr or not plr.Character then
		return false
	end

	if plr:GetAttribute("SafeZone") == true or plr:GetAttribute("InSafeZone") == true then
		return true
	end

	local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return false
	end

	local zones = GetSafeZones()
	if not zones then
		return false
	end

	local pos = hrp.Position
	for _, zone in ipairs(zones) do
		if (pos - zone.pos).Magnitude <= zone.radius then
			return true
		end
	end
	return false
end

local function PassSilentAimSafeZone(player)
	if not _G.SilentAimExcludeSafeZone then
		return true
	end
	return not IsInSafeZone(player)
end

local function GetClosestTargetToMouse()
	local method = _G.SilentAimMethod or "鼠标最近的玩家"

	if method == "选择玩家" then
		if not _G.SilentAimTargetPlayers then
			return nil
		end
		local name = _G.SilentAimSelectedPlayer
		if not name or name == "" then
			return nil
		end
		local player = _RJ.Players:FindFirstChild(name)
		if not player or player == LocalPlayer then
			return nil
		end
		if _G.SilentAimTeamCheck and not IsSilentAimEnemy(player) then
			return nil
		end
		if _G.SilentAimExcludePVP and player:GetAttribute("PvpDisabled") == true then
			return nil
		end
		if not PassSilentAimSafeZone(player) then
			return nil
		end
		local character = player.Character
		if not IsAlive(character) then
			return nil
		end
		return character:FindFirstChild(_G.SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
	end

	if method == "最近的玩家" then
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then
			return nil
		end
		local closest, shortest = nil, math.huge
		local myPos = myRoot.Position

		local function checkNearest(character)
			if not IsAlive(character) then
				return
			end
			local part = character:FindFirstChild(_G.SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
			if not part then
				return
			end
			local d = (part.Position - myPos).Magnitude
			if d < shortest then
				closest, shortest = part, d
			end
		end

		if _G.SilentAimTargetPlayers then
			for _, player in ipairs(_RJ.Players:GetPlayers()) do
				if player ~= LocalPlayer then
					if
						(not _G.SilentAimTeamCheck or IsSilentAimEnemy(player))
						and not (_G.SilentAimExcludePVP and player:GetAttribute("PvpDisabled") == true)
						and PassSilentAimSafeZone(player)
					then
						checkNearest(player.Character)
					end
				end
			end
		end
		if _G.SilentAimTargetMobs and workspace:FindFirstChild("Enemies") then
			for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
				checkNearest(enemy)
			end
		end
		return closest
	end

	local origin = GetSilentAimOrigin()
	local closest, shortest = nil, math.huge

	local function check(character)
		if not IsAlive(character) then
			return
		end
		local part = character:FindFirstChild(_G.SilentAimPart) or character:FindFirstChild("HumanoidRootPart")
		if not part then
			return
		end
		local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
		if onScreen then
			local dist = (Vector2.new(pos.X, pos.Y) - origin).Magnitude
			if dist <= _G.SilentAimFOV and dist < shortest then
				closest, shortest = part, dist
			end
		end
	end

	if _G.SilentAimTargetPlayers then
		for _, player in ipairs(_RJ.Players:GetPlayers()) do
			if player ~= LocalPlayer then
				if
					(not _G.SilentAimTeamCheck or IsSilentAimEnemy(player))
					and not (_G.SilentAimExcludePVP and player:GetAttribute("PvpDisabled") == true)
					and PassSilentAimSafeZone(player)
				then
					check(player.Character)
				end
			end
		end
	end
	if _G.SilentAimTargetMobs and workspace:FindFirstChild("Enemies") then
		for _, enemy in ipairs(workspace.Enemies:GetChildren()) do
			check(enemy)
		end
	end
	return closest
end

local MouseModuleInstance = _RJ.ReplicatedStorage:FindFirstChild("Mouse")
local MouseModule = nil
if MouseModuleInstance then
	pcall(function()
		MouseModule = require(MouseModuleInstance)
	end)
end
if MouseModule and typeof(MouseModule) == "table" then
	pcall(function()
		local realStore = { Hit = rawget(MouseModule, "Hit"), Target = rawget(MouseModule, "Target") }
		local mmt = getrawmetatable(MouseModule)
		if mmt then
			setreadonly(mmt, false)
		else
			mmt = {}
			setmetatable(MouseModule, mmt)
		end
		rawset(MouseModule, "Hit", nil)
		rawset(MouseModule, "Target", nil)
		mmt.__index = function(self, key)
			if key == "Hit" then
				if _G.SilentAimSkill and _RJ.IsCurrentSkillEnabled() and currentSilentAimTarget then
					return CFrame.new(currentSilentAimTarget.Position)
				end
				return realStore.Hit
			elseif key == "Target" then
				if _G.SilentAimSkill and _RJ.IsCurrentSkillEnabled() and currentSilentAimTarget then
					return currentSilentAimTarget
				end
				return realStore.Target
			end
		end
		mmt.__newindex = function(self, key, value)
			if key == "Hit" or key == "Target" then
				realStore[key] = value
			else
				rawset(self, key, value)
			end
		end
		setreadonly(mmt, true)
	end)
end

local mouse = LocalPlayer:GetMouse()
local oldIndex
pcall(function()
	oldIndex = hookmetamethod(game, "__index", function(self, key)
		if not _G.SilentAimM1R or self ~= mouse then
			return oldIndex(self, key)
		end
		if not currentSilentAimTarget or not _RJ.IsCurrentSkillEnabled() or checkcaller() then
			return oldIndex(self, key)
		end
		local tp = currentSilentAimTarget.Position
		local cp = workspace.CurrentCamera.CFrame.Position
		if key == "Hit" then
			return CFrame.new(tp)
		elseif key == "Target" then
			return currentSilentAimTarget
		elseif key == "UnitRay" then
			return Ray.new(cp, (tp - cp).Unit)
		elseif key == "Origin" then
			return cp
		elseif key == "Direction" then
			return (tp - cp).Unit
		end
		return oldIndex(self, key)
	end)
end)

_RJ.RunService.RenderStepped:Connect(function()
	if not _G.SilentAimM1R and not _G.SilentAimSkill and not _G.SilentAimShowLine then
		currentSilentAimTarget = nil
		Line.Visible = false
		return
	end

	local p = _RJ.UIS:GetMouseLocation()
	if _G.FOVMode == "屏幕中心" or p.X <= 0 or p.Y <= 0 then
		local v = workspace.CurrentCamera.ViewportSize
		p = Vector2.new(v.X / 2, v.Y / 2)
	end

	if _G.SilentAimM1R or _G.SilentAimSkill then
		currentSilentAimTarget = GetClosestTargetToMouse()
	else
		currentSilentAimTarget = nil
	end

	if _G.SilentAimShowLine and currentSilentAimTarget then
		local pos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(currentSilentAimTarget.Position)
		if onScreen then
			Line.Visible = true
			Line.From = p
			Line.To = Vector2.new(pos.X, pos.Y)
		else
			Line.Visible = false
		end
	else
		Line.Visible = false
	end
end)

local LockHotkey = {
	gui = nil,
	panel = nil,
	title = nil,
	status = nil,
	info = nil,
	btn = nil,
	conns = {},
	conn = nil,
	active = false,
	target = nil,
	distance = 0,
	uiTick = 0,
}

local function GetLockHotkeyName()
	local hotkey = _G.LockHotkeyKey or "H"
	if type(hotkey) ~= "string" then
		hotkey = "H"
	end
	hotkey = tostring(hotkey):upper()
	if hotkey == "" or hotkey == "NONE" then
		hotkey = "H"
	end
	return hotkey
end

local function DestroyLockHotkeyGui()
	for _, conn in pairs(LockHotkey.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(LockHotkey.conns)
	if LockHotkey.gui then
		pcall(function()
			LockHotkey.gui:Destroy()
		end)
	end
	LockHotkey.gui = nil
	LockHotkey.panel = nil
	LockHotkey.title = nil
	LockHotkey.status = nil
	LockHotkey.info = nil
	LockHotkey.btn = nil
end

local function LockHotkeyUpdateUI()
	local status = LockHotkey.status
	local info = LockHotkey.info
	local btn = LockHotkey.btn
	local title = LockHotkey.title
	if not status or not info or not btn then
		return
	end
	local hotkeyText = GetLockHotkeyName()
	if title then
		title.Text = _RJ.L("快捷锁人")
	end
	if LockHotkey.active and LockHotkey.target then
		status.Text = _RJ.L("正在锁人: ") .. LockHotkey.target.Name
		status.TextColor3 = Color3.fromRGB(90, 255, 140)
		info.Text = _RJ.L("距离: ")
			.. math.floor(LockHotkey.distance)
			.. _RJ.L("米")
			.. "  |  "
			.. _RJ.L("快捷键: ")
			.. hotkeyText
		btn.Text = _RJ.L("解除锁定")
		btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
	elseif LockHotkey.active then
		status.Text = _RJ.L("正在锁人...")
		status.TextColor3 = Color3.fromRGB(255, 200, 70)
		info.Text = _RJ.L("快捷键: ") .. hotkeyText
		btn.Text = _RJ.L("解除锁定")
		btn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
	else
		status.Text = _RJ.L("未锁定")
		status.TextColor3 = Color3.fromRGB(255, 95, 95)
		info.Text = _RJ.L("快捷键: ") .. hotkeyText .. "  |  " .. _RJ.L("按下按键开始锁定")
		btn.Text = _RJ.L("开始锁定")
		btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
	end
end

local function LockHotkeyStopLoop()
	LockHotkey.active = false
	ChaseAPI.HotkeyTarget = nil
	if ChaseAPI.Stop then
		ChaseAPI.Stop()
	end
	StopTween()
	LockHotkey.target = nil
	LockHotkey.distance = 0
	LockHotkeyUpdateUI()
end

local function LockHotkeyStartLoop()
	if LockHotkey.active then
		return
	end

	local firstTarget = GetClosestTargetToMouse()
	local targetPlayer = nil
	if firstTarget then
		local tc = firstTarget.Parent
		if tc and tc:IsA("Model") then
			targetPlayer = _RJ.Players:GetPlayerFromCharacter(tc)
		end
	end
	if not targetPlayer then
		WindUI:Notify({ Title = _RJ.L("快捷锁人"), Content = _RJ.L("请先选择目标玩家"), Duration = 1.5 })
		return
	end

	LockHotkey.target = targetPlayer
	LockHotkey.active = true
	LockHotkey.uiTick = 0
	LockHotkeyUpdateUI()

	ChaseAPI.HotkeyTarget = targetPlayer
	ChaseAPI.Start("hotkey")

	task.spawn(function()
		while LockHotkey.active do
			task.wait(0.1)
			local tPlayer = LockHotkey.target
			if not tPlayer or not tPlayer.Parent or not tPlayer.Character then
				LockHotkeyStopLoop()
				break
			end
			local tHum = tPlayer.Character:FindFirstChildOfClass("Humanoid")
			local tHRP = tPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not tHRP or (tHum and tHum.Health <= 0) then
				LockHotkeyStopLoop()
				break
			end
			local myChar = LocalPlayer.Character
			local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
			if myHRP then
				LockHotkey.distance = (tHRP.Position - myHRP.Position).Magnitude
			end
			LockHotkeyUpdateUI()
		end
	end)
end

local function CreateLockHotkeyGui()
	DestroyLockHotkeyGui()

	local parentGui
	pcall(function()
		if gethui then
			parentGui = gethui()
		end
	end)
	if not parentGui then
		pcall(function()
			parentGui = game:GetService("CoreGui")
		end)
	end
	if not parentGui then
		parentGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
	end

	local sgui = Instance.new("ScreenGui")
	sgui.Name = "LockHotkeyGui"
	sgui.ResetOnSpawn = false
	sgui.IgnoreGuiInset = true
	sgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sgui.DisplayOrder = 999
	sgui.Parent = parentGui
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(sgui)
		elseif protect_gui then
			protect_gui(sgui)
		end
	end)

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0, 1)
	panel.Position = UDim2.new(0, 14, 1, -18)
	panel.Size = UDim2.new(0, 250, 0, 112)
	panel.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	panel.BackgroundTransparency = 0.12
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Parent = sgui

	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0, 10)
	panelCorner.Parent = panel

	local panelStroke = Instance.new("UIStroke")
	panelStroke.Color = Color3.fromRGB(255, 150, 55)
	panelStroke.Thickness = 1.2
	panelStroke.Transparency = 0.15
	panelStroke.Parent = panel

	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, 0, 0, 28)
	titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	titleBar.BackgroundTransparency = 0.15
	titleBar.BorderSizePixel = 0
	titleBar.Active = true
	titleBar.Parent = panel

	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 10)
	titleCorner.Parent = titleBar

	local titleFix = Instance.new("Frame")
	titleFix.Size = UDim2.new(1, 0, 0, 12)
	titleFix.Position = UDim2.new(0, 0, 1, -12)
	titleFix.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	titleFix.BackgroundTransparency = 0.15
	titleFix.BorderSizePixel = 0
	titleFix.Parent = titleBar

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -12, 1, 0)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(255, 190, 95)
	title.Text = _RJ.L("快捷锁人")
	title.Parent = titleBar

	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.BackgroundTransparency = 1
	status.Position = UDim2.new(0, 12, 0, 36)
	status.Size = UDim2.new(1, -24, 0, 20)
	status.Font = Enum.Font.GothamBold
	status.TextSize = 14
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.TextColor3 = Color3.fromRGB(255, 95, 95)
	status.Text = _RJ.L("未锁定")
	status.Parent = panel

	local info = Instance.new("TextLabel")
	info.Name = "Info"
	info.BackgroundTransparency = 1
	info.Position = UDim2.new(0, 12, 0, 56)
	info.Size = UDim2.new(1, -24, 0, 16)
	info.Font = Enum.Font.Gotham
	info.TextSize = 12
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.TextColor3 = Color3.fromRGB(190, 190, 200)
	info.Text = ""
	info.Parent = panel

	local btn = Instance.new("TextButton")
	btn.Name = "ToggleBtn"
	btn.Position = UDim2.new(0, 12, 1, -32)
	btn.Size = UDim2.new(1, -24, 0, 24)
	btn.BackgroundColor3 = Color3.fromRGB(45, 120, 70)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = true
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = _RJ.L("开始锁定")
	btn.Parent = panel

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	LockHotkey.gui = sgui
	LockHotkey.panel = panel
	LockHotkey.title = title
	LockHotkey.status = status
	LockHotkey.info = info
	LockHotkey.btn = btn

	LockHotkey.conns.btn = btn.MouseButton1Click:Connect(function()
		if LockHotkey.active then
			LockHotkeyStopLoop()
		else
			LockHotkeyStartLoop()
		end
	end)

	local dragging = false
	local dragStart = Vector2.zero
	local startPos = UDim2.new()
	LockHotkey.conns.dragBegin = titleBar.InputBegan:Connect(function(input)
		if
			input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		dragging = true
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startPos = panel.Position
		local ended
		ended = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if ended then
					ended:Disconnect()
				end
			end
		end)
	end)
	LockHotkey.conns.dragMove = _RJ.UIS.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if
			input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch
		then
			return
		end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		panel.Position =
			UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end)

	LockHotkeyUpdateUI()
end

local function StartLockHotkey()
	if not LockHotkey.gui or not LockHotkey.gui.Parent then
		CreateLockHotkeyGui()
	else
		LockHotkeyUpdateUI()
	end

	if LockHotkey.conn then
		return
	end
	LockHotkey.conn = _RJ.UIS.InputBegan:Connect(function(input)
		if not _G.LockHotkey then
			return
		end
		if _RJ.UIS:GetFocusedTextBox() then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if input.KeyCode.Name:upper() ~= GetLockHotkeyName() then
			return
		end
		if LockHotkey.active then
			LockHotkeyStopLoop()
		else
			LockHotkeyStartLoop()
		end
	end)
end

local function StopLockHotkey()
	LockHotkeyStopLoop()
	if LockHotkey.conn then
		LockHotkey.conn:Disconnect()
		LockHotkey.conn = nil
	end
	DestroyLockHotkeyGui()
end

_RJ.FRZ[_RJ.L("绘制")]:Divider()
do
	local FOVSection = _RJ.FRZ[_RJ.L("绘制")]:Section({ Title = _RJ.L("自瞄范围设置") })

	FOVSection:Toggle({
		Title = _RJ.L("显示 FOV 范围"),
		Value = _G.SilentAimShowFOV,
		Callback = function(v)
			c.Visible = v
			_G.SilentAimShowFOV = v
			_RJ.SaveConfiguration()
		end,
	})

	FOVSection:Dropdown({
		Title = _RJ.L("FOV 位置"),
		Values = { "跟随鼠标", "屏幕中心" },
		Value = _G.FOVMode,
		Callback = function(v)
			_G.FOVMode = v
			_G.SilentAimFOVMode = v
			_RJ.SaveConfiguration()
		end,
	})

	FOVSection:Slider({
		Title = _RJ.L("FOV 半径大小"),
		Value = {
			Min = 10,
			Max = 1500,
			Default = _G.SilentAimFOV or 150,
		},
		Callback = function(value)
			c.Radius = value
			_G.SilentAimFOV = value
			_RJ.SaveConfiguration()
		end,
	})

	FOVSection:Colorpicker({
		Title = _RJ.L("FOV 范围颜色"),
		Default = Color3.fromRGB(255, 0, 0),
		Callback = function(v)
			c.Color = v
		end,
	})

	_RJ.FRZ[_RJ.L("绘制")]:Divider()

	local AimSection = _RJ.FRZ[_RJ.L("绘制")]:Section({ Title = _RJ.L("自瞄设置") })

	AimSection:Toggle({
		Title = _RJ.L("M1 R 自瞄"),
		Value = _RJ.ConfigGet("SilentAimM1R"),
		Callback = _RJ.Bind("SilentAimM1R"),
	})

	AimSection:Toggle({
		Title = _RJ.L("技能自瞄"),
		Value = _RJ.ConfigGet("SilentAimSkill"),
		Callback = _RJ.Bind("SilentAimSkill"),
	})

	AimSection:Dropdown({
		Title = _RJ.L("指定技能自瞄"),
		Values = { "Z", "X", "C", "V", "F" },
		Value = _RJ.ConfigGet("SilentAimSkills"),
		Multi = true,
		Callback = _RJ.Bind("SilentAimSkills"),
	})

	AimSection:Dropdown({
		Title = _RJ.L("静默瞄准方法"),
		Values = { "鼠标最近的玩家", "最近的玩家", "选择玩家" },
		Value = _RJ.ConfigGet("SilentAimMethod") or "鼠标最近的玩家",
		Callback = _RJ.Bind("SilentAimMethod"),
	})

	AimSection:Toggle({
		Title = _RJ.L("瞄准玩家"),
		Value = _RJ.ConfigGet("SilentAimTargetPlayers"),
		Callback = _RJ.Bind("SilentAimTargetPlayers"),
	})

	AimSection:Toggle({
		Title = _RJ.L("瞄准 NPC"),
		Value = _RJ.ConfigGet("SilentAimTargetMobs"),
		Callback = _RJ.Bind("SilentAimTargetMobs"),
	})

	AimSection:Toggle({
		Title = _RJ.L("团队检测"),
		Value = _RJ.ConfigGet("SilentAimTeamCheck"),
		Callback = _RJ.Bind("SilentAimTeamCheck"),
	})

	AimSection:Toggle({
		Title = _RJ.L("排除未开启pvp"),
		Value = _RJ.ConfigGet("SilentAimExcludePVP"),
		Callback = _RJ.Bind("SilentAimExcludePVP"),
	})

	AimSection:Toggle({
		Title = _RJ.L("排除安全区"),
		Value = _RJ.ConfigGet("SilentAimExcludeSafeZone"),
		Callback = _RJ.Bind("SilentAimExcludeSafeZone"),
	})

	AimSection:Toggle({
		Title = _RJ.L("显示锁定红线"),
		Value = _RJ.ConfigGet("SilentAimShowLine"),
		Callback = _RJ.Bind("SilentAimShowLine"),
	})

	AimSection:Dropdown({
		Title = _RJ.L("瞄准部位"),
		Values = { "HumanoidRootPart", "Head", "Torso", "UpperTorso", "LowerTorso" },
		Value = _RJ.ConfigGet("SilentAimPart"),
		Callback = _RJ.Bind("SilentAimPart"),
	})

	_RJ.FRZ[_RJ.L("绘制")]:Divider()

	local SilentAimPlayerDropdown = _RJ.FRZ[_RJ.L("绘制")]:Dropdown({
		Title = _RJ.L("选择瞄准玩家"),
		Values = GetPlayerList(),
		Value = _G.SilentAimSelectedPlayer,
		Callback = function(v)
			_G.SilentAimSelectedPlayer = v or ""
			_RJ.SaveConfiguration()
		end,
	})

	_RJ.FRZ[_RJ.L("绘制")]:Button({
		Title = _RJ.L("刷新玩家列表"),
		Callback = function()
			local newPlayerList = GetPlayerList()
			if SilentAimPlayerDropdown and SilentAimPlayerDropdown.Refresh then
				SilentAimPlayerDropdown:Refresh(newPlayerList, true)
			end
			if _G.SilentAimSelectedPlayer ~= "" and SilentAimPlayerDropdown and SilentAimPlayerDropdown.SetValue then
				for _, name in ipairs(newPlayerList) do
					if name == _G.SilentAimSelectedPlayer then
						pcall(function()
							SilentAimPlayerDropdown:SetValue(_G.SilentAimSelectedPlayer)
						end)
						break
					end
				end
			end
		end,
	})
end

_RJ.FRZ[_RJ.L("绘制")]:Toggle({
	Title = _RJ.L("快捷键锁人"),
	Value = _G.LockHotkey,
	Callback = function(v)
		_G.LockHotkey = v
		if v then
			StartLockHotkey()
		else
			StopLockHotkey()
		end
		_RJ.SaveConfiguration()
	end,
})

_RJ.FRZ[_RJ.L("绘制")]:Keybind({
	Title = _RJ.L("锁人快捷键"),
	Value = _G.LockHotkeyKey or "H",
	Callback = function(v)
		_G.LockHotkeyKey = v
		LockHotkeyUpdateUI()
		_RJ.SaveConfiguration()
	end,
})

if _G.LockHotkey then
	StartLockHotkey()
end

_RJ.FRZ[_RJ.L("绘制")]:Divider()

do
	local autoSoruConn = nil

	local function soruTo(targetPosition)
		local Character = LocalPlayer.Character
		if not Character then
			return
		end

		local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
		local Humanoid = Character:FindFirstChild("Humanoid")
		if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then
			return
		end

		local startCFrame = HumanoidRootPart.CFrame
		local finalCFrame = (startCFrame - startCFrame.Position)
			+ targetPosition
			+ Vector3.new(0, HumanoidRootPart.Size.Y * 1.5, 0)

		_RJ.ReplicatedStorage.Remotes.CommE:FireServer(
			"Soru",
			startCFrame,
			finalCFrame,
			workspace:GetServerTimeNow(),
			math.random(1, 999999999)
		)
	end

	local function soruToClosestPlayer()
		local closestPlayer, shortestDistance = nil, math.huge
		local Character = LocalPlayer.Character
		local myRoot = Character and Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then
			return
		end
		local myPos = myRoot.Position

		for _, player in pairs(_RJ.Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local otherChar = player.Character
				local otherHum = otherChar and otherChar:FindFirstChild("Humanoid")
				local otherRoot = otherChar and otherChar:FindFirstChild("HumanoidRootPart")
				if otherHum and otherRoot and otherHum.Health > 0 then
					local distance = (otherRoot.Position - myPos).Magnitude
					if distance < shortestDistance then
						shortestDistance = distance
						closestPlayer = player
					end
				end
			end
		end

		local targetChar = closestPlayer and closestPlayer.Character
		local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
		if targetRoot then
			soruTo((targetRoot.CFrame * CFrame.new(0, 0, 3)).Position)
		end
	end

	local function startAutoSoru()
		if autoSoruConn then
			return
		end
		autoSoruConn = task.spawn(function()
			while _G.AutoSoru do
				pcall(soruToClosestPlayer)
				task.wait(1)
			end
			autoSoruConn = nil
		end)
	end

	local function stopAutoSoru()
		_G.AutoSoru = false
		autoSoruConn = nil
	end

	_RJ.FRZ[_RJ.L("绘制")]:Toggle({
		Title = _RJ.L("自动瞬步"),
		Desc = "",
		Value = _G.AutoSoru,
		Callback = function(v)
			_G.AutoSoru = v
			if v then
				startAutoSoru()
			else
				stopAutoSoru()
			end
			_RJ.SaveConfiguration()
		end,
	})

	if _G.AutoSoru then
		startAutoSoru()
	end
end

task.defer(function()
	_RJ.SaveConfig(true)
	WindUI:Notify({ Title = _RJ.L("保存配置"), Content = _RJ.L("自动保存已开启"), Duration = 3 })
end)
end

_FZ.FrozyState = { Enabled = false, Loaded = false, Toggles = {}, SuspendSave = true, ABSnapshot = {} }
do
    local FS = _FZ.FrozyState
    FS.Notify = function(text)
        pcall(function() WindUI:Notify({ Title = "Frozy Hub", Content = text, Duration = 4 }) end)
    end
    -- everything the Auto Bounty side switches off while Frozy Hub is on
    local ABFeatureKeys = { "AutoBounty", "FPSBoost", "WaterWalk", "FastAttack", "FruitM1", "Dragonstorm",
        "VoidFruitM1", "AutoEnablePVP", "AutoHaki", "AutoKen", "AutoV3", "AutoSoru", "AutoFlee", "ESP" }

    local function ForceABOff(remember)
        local changed = false
        for _, key in ipairs(ABFeatureKeys) do
            if Settings[key] == true then
                if remember then FS.ABSnapshot[key] = true end
                Settings[key] = false
                if UI[key] then SetWidgetValue(UI[key], "toggle", false) end
                changed = true
            end
        end
        return changed
    end

    local function ResumeAB()
        for key in pairs(FS.ABSnapshot) do
            Settings[key] = true
            if UI[key] then SetWidgetValue(UI[key], "toggle", true) end
        end
        FS.ABSnapshot = {}
    end

    function _FZ.FrozyDisable()
        if not FS.Enabled then return end
        FS.Enabled = false
        FS.SuspendSave = true
        for _, rec in ipairs(FS.Toggles) do
            rec.Was = rec.State
            if rec.State then
                pcall(rec.Callback, false)
                if rec.Element then pcall(function() rec.Element:Set(false) end) end
                rec.State = false
            end
        end
        ResumeAB()
        FS.Notify("Frozy Hub disabled. Auto Bounty is active again.")
    end

    function _FZ.FrozyEnable()
        if FS.Enabled then return end
        FS.ABSnapshot = {}
        ForceABOff(true)
        FS.Enabled = true
        if not FS.Loaded then
            FS.Loaded = true
            FS.SuspendSave = false
            local ok, err = pcall(_FZ.LoadFrozyTabs, WindUI, Window, FS.Host, FS)
            if not ok then
                FS.Loaded = false
                FS.Enabled = false
                FS.SuspendSave = true
                ResumeAB()
                FS.Notify("Frozy Hub failed to load: " .. tostring(err):sub(1, 90))
                if FS.ControlToggle then pcall(function() FS.ControlToggle:Set(false) end) end
                return
            end
        else
            FS.SuspendSave = false
            for _, rec in ipairs(FS.Toggles) do
                if rec.Was then
                    rec.Was = false
                    if rec.Element then pcall(function() rec.Element:Set(true) end) end
                    if not rec.State then
                        rec.State = true
                        pcall(rec.Callback, true)
                    end
                end
            end
        end
        FS.Notify("Frozy Hub enabled. Auto Bounty is switched off.")
    end

    local okSec, sec = pcall(function() return Window:Section({ Title = "Frozy Hub" }) end)
    FS.Host = (okSec and type(sec) == "table" and type(sec.Tab) == "function") and sec or Window
    local ControlTab = FS.Host:Tab({ Title = (FS.Host == Window) and "Frozy Control" or "Control" })
    FS.ControlToggle = ControlTab:Toggle({
        Title = "Enable Frozy Hub",
        Desc = "On: Frozy Hub runs and Auto Bounty is switched off. Off: every Frozy function is disabled and Auto Bounty works again.",
        Value = false,
        Callback = function(value)
            if value then _FZ.FrozyEnable() else _FZ.FrozyDisable() end
        end
    })

    -- Auto Bounty functions cannot be turned on while Frozy Hub is enabled
    task.spawn(function()
        while true do
            task.wait(0.5)
            if FS.Enabled and ForceABOff(false) then
                FS.Notify("Auto Bounty is off while Frozy Hub is enabled. Disable Frozy Hub first.")
            end
        end
    end)
end

if getgenv then getgenv().AutoBountyMainReady = true end

-- Optional external loader (closed source, off by default because it can crash mobile executors).
-- Enable with: getgenv().FrozyExternalLoader = true
if getgenv and getgenv().FrozyExternalLoader == true then
    task.spawn(function()
        local okExt, errExt = pcall(function()
            loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/a46598a31275499e3b441f1d7e521439.lua"))()
        end)
        if not okExt then warn("[Auto Bounty] external loader failed: " .. tostring(errExt)) end
    end)
end
