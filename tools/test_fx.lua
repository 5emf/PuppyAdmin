-- AK Admin / Novoline extras test: lua5.4 tools/test_fx.lua PuppyAdmin.lua
-- Runs the UIAPI.Fx block with fake services: shaders on / off (the game's lighting comes back),
-- the VC booster (Audio API route and the old voice chat fallback), rewind (record, step back,
-- the history cap), animation bundles (wear, custom, back to your own), the shift lock button.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("-- AK Admin / Novoline extras (`UIAPI.Fx`", 1, true))
local b = assert(src:find("-- Script users (`UIAPI.ScriptUsers`", a, true))
local block = src:sub(a, b - 1)

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end

-- Luau refuses a line that starts with "(" right after a statement (ambiguous call): every
-- top-level "(function()" block must start with ";"
do
    local prev, bad = "", {}
    local n = 0
    for line in (src .. "\n"):gmatch("(.-)\n") do
        n = n + 1
        if line:sub(1, 1) == "(" and prev:match("%)%s*$") then bad[#bad + 1] = n end
        if line:match("%S") and not line:match("^%s*%-%-") then prev = line end
    end
    check(#bad == 0, "no ambiguous \"(\" at the start of a line (Luau parse error)" .. (#bad > 0 and (": line " .. table.concat(bad, ", ")) or ""))
end

local function signal()
    local s = { fns = {} }
    function s:Connect(fn) local c = { fn = fn }; table.insert(s.fns, c); function c:Disconnect() c.dead = true end; return c end
    function s:Fire(...) for _, c in ipairs(s.fns) do if not c.dead then c.fn(...) end end end
    return s
end

-- a tiny instance tree
local Inst = {}
Inst.__index = Inst
local function new(class, props)
    local o = setmetatable({ ClassName = class, Name = class, children = {} }, Inst)
    for k, v in pairs(props or {}) do o[k] = v end
    return o
end
function Inst:FindFirstChild(n) for _, c in ipairs(self.children) do if c.Name == n then return c end end end
function Inst:FindFirstChildOfClass(cl) for _, c in ipairs(self.children) do if c.ClassName == cl then return c end end end
function Inst:FindFirstChildWhichIsA(cl, deep)
    for _, c in ipairs(self.children) do
        if c.ClassName == cl then return c end
        if deep then local f = c:FindFirstChildWhichIsA(cl, true); if f then return f end end
    end
end
function Inst:GetChildren() return self.children end
function Inst:IsA(cl) return self.ClassName == cl end
function Inst:Destroy()
    if self.Parent then for i, c in ipairs(self.Parent.children) do if c == self then table.remove(self.Parent.children, i) break end end end
    self.Parent = nil
end
local function parent(o, p) o.Parent = p; table.insert(p.children, o); return o end
local Instance = { new = function(class) local o = new(class); return setmetatable(o, { __index = Inst, __newindex = function(t, k, v)
    if k == "Parent" and v then rawset(t, "Parent", v); table.insert(v.children, t) else rawset(t, k, v) end end }) end }

local Lighting = new("Lighting", { Brightness = 1, ClockTime = 14, ShadowSoftness = 0.2, ExposureCompensation = 0, FogColor = "fog0",
    FogEnd = 100000, FogStart = 0, Ambient = "amb0", OutdoorAmbient = "out0", ColorShift_Bottom = "b0", ColorShift_Top = "t0" })
local gameAtmo = parent(new("Atmosphere", { Density = 0.3, Haze = 0, Glare = 0, Offset = 0, Color = "c0", Decay = "d0" }), Lighting)

local Heartbeat = signal()
local held = {}
local UIS = { InputBegan = signal(), IsKeyDown = function(_, kc) return held[kc] == true end, GetFocusedTextBox = function() return nil end }

-- players: Bob uses the Audio API (has an AudioDeviceInput), Old has the old voice chat
local me = new("Player", { Name = "me", DisplayName = "Me", UserId = 1, CharacterAdded = signal() })
local playerGui = parent(new("PlayerGui"), me)
local bob = new("Player", { Name = "bob", DisplayName = "Bob", UserId = 2 })
local bobInput = parent(new("AudioDeviceInput", { Volume = 1 }), bob)
local old = new("Player", { Name = "old", DisplayName = "Old", UserId = 3, VoiceChatVolume = 10 })
local notes = {}
local cfgSaves = 0
local Cfg = { shaders = {}, vcGain = 3, rewindKey = "R", rewindSeconds = 60, animBundle = "", animCustom = {},
    shiftlockButton = "auto", shiftlockButtonPos = {} }
local H, cmds, cmdDocs, ALIASES, conns, cleanups = {}, {}, {}, {}, {}, {}
local UIAPI = {}
UIAPI.panels = {}
UIAPI.togglePanel = function(k) UIAPI.toggled = k end
UIAPI.Mobile = { on = function() return UIAPI.touch end }
UIAPI.Extra = { isOn = function() return false end }
local function V3(x, y, z) return { X = x, Y = y, Z = z } end
local env = setmetatable({
    UIAPI = UIAPI, H = H, cmds = cmds, cmdDocs = cmdDocs, ALIASES = ALIASES, conns = conns, cleanups = cleanups, Cfg = Cfg,
    cfgSave = function() cfgSaves = cfgSaves + 1 end, plr = me, Instance = Instance,
    Players = { GetPlayers = function() return { me, bob, old } end, PlayerRemoving = signal() },
    RunService = { Heartbeat = Heartbeat }, UserInputService = UIS,
    game = { GetService = function(_, n) if n == "Lighting" then return Lighting end return { SubscribePause = function() end } end },
    Color3 = { fromRGB = function(r, g, b) return string.format("rgb(%d,%d,%d)", r, g, b) end, new = function() return "white" end },
    Vector3 = { new = V3, zero = V3(0, 0, 0) },
    Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    note = function(t, m) notes[#notes + 1] = m end, RED = "red", LIGHT = "light",
    PAL = setmetatable({}, { __index = function(_, k) return k end }),
    resolveTargets = function(t) if t == "bob" then return { bob } end return {} end,
    task = { spawn = function(fn, ...) fn(...) end, delay = function(_, fn) fn() end, defer = function(fn) fn() end, wait = function() end },
    parentGui = function() end,
    math = setmetatable({ clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end }, { __index = math }),
    table = setmetatable({ find = function(t, v) for i, x in ipairs(t) do if x == v then return i end end end }, { __index = table }),
}, { __index = _G })
assert(load(block, "fx", "t", env))()
local F = UIAPI.Fx

-- shaders
H.shaders({ "on" })
check(Lighting.ClockTime == 6.7 and Lighting.Brightness == 2.14 and Lighting.FogEnd == 1000, "shaders on: Novoline's lighting")
check(Lighting:FindFirstChild("PuppyShaderBloom") and Lighting:FindFirstChild("PuppyShaderColor") and Lighting:FindFirstChild("PuppyShaderBlur")
    and Lighting:FindFirstChild("PuppyShaderSunRays"), "bloom, colour, blur and sun rays added")
check(gameAtmo.Density == 0.25 and gameAtmo.Haze == 1.5, "the game's atmosphere gets the shader values")
check(Cfg.shaders.on == true and cfgSaves > 0, "the choice is saved")
Cfg.shaders.blur = 10; F.shaderApply()
check(Lighting:FindFirstChild("PuppyShaderBlur").Size == 10, "a slider value changes the effect")
H.shaders({ "off" })
check(Lighting.ClockTime == 14 and Lighting.Brightness == 1 and Lighting.FogEnd == 100000 and Lighting.Ambient == "amb0", "off: the game's lighting is back")
check(gameAtmo.Density == 0.3 and gameAtmo.Haze == 0 and gameAtmo.Parent == Lighting, "off: the game's atmosphere is back")
check(not Lighting:FindFirstChild("PuppyShaderBloom") and not Lighting:FindFirstChild("PuppyShaderBlur"), "off: the effects are removed")

-- VC booster
local n, noApi = F.vcSet({ me, bob, old }, true)
check(n == 2 and not noApi, "boost: Bob (Audio API) and Old (old voice chat), not yourself")
local e = F.vc.boost[2]
check(e and e.fader and e.fader.Volume == 3 and bobInput.Volume == 3 and e.folder.Parent == playerGui, "Bob: through a fader at 3x to your speakers")
check(F.vc.boost[3].mode == "playback" and old.VoiceChatVolume == 30, "Old: VoiceChatVolume raised instead")
Cfg.vcGain = 1.5; F.vcApplyGain()
check(e.fader.Volume == 1.5 and old.VoiceChatVolume == 15, "the volume slider applies to everyone boosted")
F.vcSet({ bob, old }, false)
check(bobInput.Volume == 1 and e.folder.Parent == nil and old.VoiceChatVolume == 10 and next(F.vc.boost) == nil, "stop: volumes back, the fader removed")

-- rewind
local root = { CFrame = nil, AssemblyLinearVelocity = "v" }
local hum = { Health = 100, GetPlayingAnimationTracks = function() return {} end }
local animate = { Disabled = false }
local CFmt = {}
local function CF(x) return setmetatable({ x = x }, CFmt) end
CFmt.__index = { Lerp = function(self, other, t) return CF(self.x + (other.x - self.x) * t) end }
root.CFrame = CF(0)
local char = { FindFirstChild = function(_, n) if n == "HumanoidRootPart" then return root elseif n == "Animate" then return animate end end,
    FindFirstChildOfClass = function(_, c) if c == "Humanoid" then return hum end end }
Cfg.rewindSeconds = 5
for i = 1, 400 do root.CFrame = CF(i); F.rwStep(char) end
check(#F.rw.history == 300, "history keeps " .. Cfg.rewindSeconds .. " s (300 frames)")
held["KeyCode.R"] = true
check(F.rwStep(char) == "back" and root.CFrame.x == 400 + (400 - 400) * 0.5 and animate.Disabled == true, "holding R steps back, the Animate script waits")
F.rwStep(char); F.rwStep(char)
check(root.CFrame.x < 400 and #F.rw.history == 297, "each frame goes one snapshot back")
held["KeyCode.R"] = nil
check(F.rwStep(char) == "record" and animate.Disabled == false, "letting go: recording again, animations run")
F.rw.holding = true
check(F.rwStep(char) == "back", "the phone button rewinds too")
F.rw.holding = false
F.rwSet(true)
check(F.rw.conn ~= nil and #F.rw.history == 0, "rewind on: a fresh history")
F.rwSet(false)
check(F.rw.conn == nil, "rewind off")

-- animation bundles
check(F.findBundle("robot")[1] == "Robot" and F.findBundle("NINJA")[1] == "Ninja" and F.findBundle("zzz") == nil, "bundles are found by name")
check(#F.BUNDLES >= 30, "Novoline's bundle list (" .. #F.BUNDLES .. ")")
local animScript = new("Animate", { Disabled = false, Parent = "char" })
for _, st in ipairs({ "idle", "walk", "run", "jump" }) do
    local folder = parent(new("StringValue", { Name = st }), animScript)
    parent(new("Animation", { Name = st .. "Anim", AnimationId = "rbxassetid://own-" .. st }), folder)
end
local stopped = 0
local bhum = { GetPlayingAnimationTracks = function() return { { Stop = function() stopped = stopped + 1 end } } end }
local bchar = { FindFirstChild = function(_, n) if n == "Animate" then return animScript end end,
    FindFirstChildOfClass = function(_, c) if c == "Humanoid" then return bhum end end }
me.Character = bchar
local ok = F.wearNamed("robot")
local robot = F.findBundle("robot")
check(ok and animScript:FindFirstChild("walk").children[1].AnimationId == "rbxassetid://" .. robot.walk and Cfg.animBundle == "Robot", "Robot: walk animation replaced, remembered")
check(stopped == 1 and animScript.Disabled == false, "the Animate script restarts")
Cfg.animCustom = { idle = 111 }
F.wearNamed("custom")
check(animScript:FindFirstChild("idle").children[1].AnimationId == "rbxassetid://111"
    and animScript:FindFirstChild("walk").children[1].AnimationId == "rbxassetid://own-walk", "custom: your ids, the rest your own")
H.animbundle({ "reset" })
check(animScript:FindFirstChild("run").children[1].AnimationId == "rbxassetid://own-run" and Cfg.animBundle == "", "reset: your own animations back")

-- catalog bundles
check(F.stateOf("Robot Idle") == "idle" and F.stateOf("Ninja Walk") == "walk" and F.stateOf("Levitation Climb") == "climb"
    and F.stateOf("Toy Falling") == "fall" and F.stateOf("Runner Shirt") == nil and F.stateOf("Swimsuit") == nil, "bundle part names -> states")
local resolvedIds = {}
local cb, n = F.bundleFromParts("Robo", { { id = "11", name = "Robo Idle", type = "Asset" }, { id = "12", name = "Robo Run", type = "Asset" },
    { id = "13", name = "Robo Body", type = "UserOutfit" }, { id = "14", name = "Robo Walk", type = "" } },
    function(id) resolvedIds[#resolvedIds + 1] = id; return "rbxassetid://9" .. id end)
check(cb and n == 3 and cb[1] == "Robo" and cb.idle == "rbxassetid://911" and cb.walk == "rbxassetid://914" and cb.jump == nil, "a catalog bundle's animations")
check(#resolvedIds == 3, "the outfit part is skipped")
F.wearBundle(cb)
check(animScript:FindFirstChild("run").children[1].AnimationId == "rbxassetid://912"
    and animScript:FindFirstChild("jump").children[1].AnimationId == "rbxassetid://own-jump", "catalog ids worn as they are, the rest your own")
Cfg.animBundleIds = cb; Cfg.animBundle = "Robo"
check(F.currentBundle() == cb, "a catalog bundle comes back after a respawn")
Cfg.animBundle = "Ninja"
check(F.currentBundle()[1] == "Ninja", "a pack too")
Cfg.animBundle = ""

-- shift lock button
UIAPI.touch = false
Cfg.shiftlockButton = "auto"
check(F.slButtonWanted() == false, "auto: no button on a PC")
UIAPI.touch = true
check(F.slButtonWanted() == true, "auto: a button on a phone")
Cfg.shiftlockButton = "off"
check(F.slButtonWanted() == false, "off: never")

-- commands
for _, c in ipairs({ "shaders", "vcbooster", "rewind", "animbundle", "shiftlockbutton", "allowshiftlock", "freecamspeed", "fcgoto" }) do
    check(type(H[c]) == "function" and cmdDocs[c] ~= nil, "command " .. c)
end
check(ALIASES.reverse == "rewind" and ALIASES.ab == "animbundle" and ALIASES.vcboost == "vcbooster", "aliases (reverse, ab, vcboost)")
H.rewind({})
check(UIAPI.toggled == "rewind", "rewind opens its window")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
