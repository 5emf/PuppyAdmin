-- Trolls test: lua5.4 tools/test_trolls.lua PuppyAdmin.lua
-- Two channels: Puppy Admin (via Moderation.troll, free, lands on Puppy Admin users) and Novoline
-- (via its Plus client). The receiver T.perform runs effects on the local character. Plus/cooldown
-- gates and Force are Novoline's and surfaced honestly.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("-- Trolls on Novoline users (`UIAPI.Trolls`", 1, true))
local b = assert(src:find("-- Evade movement (`UIAPI.Evade`", a, true))
local block = src:sub(a, b - 1)

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end

local me = { UserId = 1, Name = "Me", DisplayName = "Me" }
local victim = { UserId = 20, Name = "NovoGuy", DisplayName = "Novo Guy" }
local plain = { UserId = 40, Name = "Plain", DisplayName = "Plain" }
local players = { me, victim, plain }
local notes = {}
local sent = {}
local plus = { canUse = true, cd = {} }
plus.client = function() return { can_use_commands = function() return plus.canUse end, cooldowns = plus.cd } end
plus.canFire = function(name) return plus.canUse and (tonumber(plus.cd[name]) or 0) <= 0 and (tonumber(plus.cd.global) or 0) <= 0 end
plus.cdLeft = function(name) return name == "global" and (tonumber(plus.cd.global) or 0) or (tonumber(plus.cd[name]) or 0) end
plus.fire = function(uid, name, payload) sent[#sent + 1] = { uid = uid, name = name } end
local genv = {}
local Cfg = { trollFreeze = 10, trollChannel = "pa", allowTrolls = true }
local H, cmds, cmdDocs, ALIASES, cleanups = {}, {}, {}, {}, {}
local ScriptUsers = { novo = { [20] = { user_id = 20 } }, novoClient = function() return genv.nametags_client end }
-- Moderation stub: records troll writes, provides bringSelf + nameOf
local modWrites = {}
local Moderation = {}
Moderation.troll = function(uids, name) modWrites[#modWrites + 1] = { uids = uids, name = name }; return true, name .. " sent to " .. #uids end
Moderation.bringSelf = function(e) Moderation.brought = e.to; return true end
Moderation.nameOf = function(uid) return "Owner" .. tostring(uid) end
-- a fake character for the receiver
local char = { kids = {} }
local root = { Anchored = false, Position = { X = 0, Y = 0, Z = 0 }, CFrame = "cf" }
local hum = { WalkSpeed = 16, JumpPower = 50, JumpHeight = 7, PlatformStand = false, CameraOffset = "zero", Health = 100 }
char.FindFirstChildOfClass = function(_, c) if c == "Humanoid" then return hum end end
char.FindFirstChild = function(_, n) if n == "HumanoidRootPart" then return root end end
me.Character = char
local destroyed = {}
local function inst(cl) local o = { ClassName = cl, kids = {} }; o.Destroy = function(self) destroyed[#destroyed + 1] = cl; self.Parent = nil end; return o end
local stepFns = {}
local env = setmetatable({
    UIAPI = { ScriptUsers = ScriptUsers, togglePanel = function(k) TOGGLED = k end }, H = H, cmds = cmds, cmdDocs = cmdDocs, ALIASES = ALIASES,
    cleanups = cleanups, plr = me, Players = { GetPlayers = function() return players end },
    Moderation = Moderation, getgenv = function() return genv end, note = function(_, m) notes[#notes + 1] = m end, RED = 1, LIGHT = 2,
    Cfg = Cfg, cfgSave = function() end, CoreGui = { Name = "CoreGui" },
    resolveTargets = function(t) t = tostring(t or ""); if t == "" then return {} end
        for _, p in ipairs(players) do if p.Name:lower() == t:lower() then return { p } end end return {} end,
    Instance = { new = inst },
    make = function(cl, props, parent) local o = inst(cl); for k, v in pairs(props or {}) do o[k] = v end; o.Parent = parent; return o end,
    RunService = { RenderStepped = { Connect = function(_, fn) stepFns[#stepFns + 1] = fn; return { Disconnect = function() end } end } },
    Color3 = setmetatable({ new = function() return {} end, fromRGB = function() return {} end }, {}),
    Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end, zero = "zero" },
    CFrame = setmetatable({ new = function() return setmetatable({}, { __mul = function() return "cf2" end }) end,
        Angles = function() return {} end }, {}),
    ColorSequence = { new = function() return {} end }, NumberSequence = { new = function() return {} end }, NumberRange = { new = function() return {} end },
    UDim2 = { fromScale = function() return {} end, new = function() return {} end, fromOffset = function() return {} end },
    UDim = { new = function() return {} end },
    Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    os = setmetatable({ clock = function() return CLOCK or 0 end }, { __index = os }),
    task = { spawn = function(fn, ...) fn(...) end, defer = function(fn) fn() end, wait = function() end },
    math = setmetatable({ clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end }, { __index = math }),
    table = setmetatable({}, { __index = table }),
}, { __index = _G })
assert(load(block, "trolls", "t", env))()
local T = env.UIAPI.Trolls

check(#T.CMDS == 8 and T.byName("freeze").name == "freeze" and not T.byName("bang"), "the 8 trolls, no bang")

-- Puppy Admin channel (default): writes a Moderation troll entry
Cfg.trollChannel = "pa"
local ok, msg = T.sendMany({ 20, 40 }, "freeze")
check(ok and #modWrites == 1 and #modWrites[1].uids == 2 and modWrites[1].name == "Freeze", "PA channel writes a Moderation troll for every target")
T.sendTo("Plain", "flip", "pa")
check(modWrites[2] and modWrites[2].uids[1] == 40 and modWrites[2].name == "Flip", "sendTo pa resolves the player")

-- Novoline channel
genv._nv_plus = plus
genv.nametags_client = { send_command_request = function() end, can_use_commands = function() return true end, cooldowns = {} }
Cfg.trollChannel = "novo"
ok = T.sendMany({ 20 }, "weed", "novo")
check(ok and #sent == 1 and sent[1].name == "weed", "Novoline channel fires through the client")
ok, msg = T.sendMany({ 40 }, "weed", "novo")
check(not ok and msg:find("not showing", 1, true), "Novoline channel refuses non-Novoline players")

-- the receiver: perform runs effects on the local character
CLOCK = 100
T.perform("freeze", "Griefer", { seconds = 5 })
check(root.Anchored == true and hum.WalkSpeed == 0, "freeze anchors you and stops walking")
check(notes[#notes]:find("Griefer", 1, true) and notes[#notes]:find("Freeze", 1, true), "the victim is told who and what")
CLOCK = 200 -- past the 5 s
for _, fn in ipairs(stepFns) do pcall(fn) end
check(root.Anchored == false and hum.WalkSpeed == 16, "freeze restores after its time")
T.perform("flip", "x")
check(hum.PlatformStand == true, "flip sets PlatformStand")
T.perform("bring", "x", { to = 20 })
check(Moderation.brought == 20, "bring teleports you to the sender")
check(T.perform("notathing") == false, "an unknown troll does nothing")

-- opt-out is honoured by the enforce path (documented); perform itself always runs when called
-- commands: troll = PA, nvtroll = Novoline
modWrites = {}; sent = {}
Cfg.trollChannel = "pa"
env.H.troll({ "Plain", "drunk" })
check(#modWrites == 1 and modWrites[1].name == "Drunk" and modWrites[1].uids[1] == 40, "H.troll uses the Puppy Admin channel")
env.H.nvtroll({ "NovoGuy", "spasm" })
check(#sent == 1 and sent[1].name == "spasm", "H.nvtroll uses the Novoline channel")
env.H.trolls()
check(TOGGLED == "trolls", "trolls opens the window")
check(ALIASES.nvtrolls == "trolls" and ALIASES.patroll == "troll" and cmdDocs.troll and cmdDocs.nvtroll, "commands + aliases")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
