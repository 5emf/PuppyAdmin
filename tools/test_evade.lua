-- Evade movement test: lua5.4 tools/test_evade.lua PuppyAdmin.lua
-- Pure maths (speed cap, frame-rate independent friction, jump build, trimps, move direction
-- without NaN), a physics step on a fake character, the pause rules, and that turning it off puts
-- WalkSpeed / gravity / FOV / camera back.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("-- Evade movement (`UIAPI.Evade`", 1, true))
local b = assert(src:find("-- Reanim R6 retarget (`UIAPI.Retarget`", a, true))
local block = src:sub(a, b - 1)

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end
local function near(x, y, e) return math.abs(x - y) <= (e or 1e-6) end

local V3mt = {}
local function V3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3mt) end
V3mt.__index = function(v, k) if k == "Magnitude" then return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end end
local function signal() local s = { fns = {} }
    function s:Connect(fn) local c = { fn = fn }; table.insert(s.fns, c); function c:Disconnect() c.dead = true end; return c end
    function s:Fire(...) for _, c in ipairs(s.fns) do if not c.dead then c.fn(...) end end end
    return s end

local keys = {}
local hum = { Health = 100, HipHeight = 2, RigType = "HumanoidRigType.R15", WalkSpeed = 16, JumpPower = 50, Sit = false, PlatformStand = false, FloorMaterial = "Plastic",
    CameraOffset = V3(0, 0, 0), MoveDirection = V3(0, 0, 0), Jumping = signal(), ChangeState = function() end }
local root = { Anchored = false, AssemblyLinearVelocity = V3(0, 0, 0), Position = V3(0, 3, 0), Parent = true,
    CFrame = { LookVector = V3(0, 0, -1), RightVector = V3(1, 0, 0) }, GetChildren = function() return {} end }
local char = { FindFirstChildOfClass = function(_, c) if c == "Humanoid" then return hum end end,
    FindFirstChild = function(_, n) if n == "HumanoidRootPart" then return root end end }
local function node(name, kids) local n = { Name = name, kids = kids or {} }
    function n:FindFirstChild(k) return self.kids[k] end; function n:IsA(c) return c == self.cls end; return n end
local boundKeys = node("BoundKeys"); boundKeys.cls = "StringValue"; boundKeys.Value = "LeftShift,RightShift"
local playerScripts = node("PlayerScripts", { PlayerModule = node("PlayerModule", { CameraModule = node("CameraModule",
    { MouseLockController = node("MouseLockController", { BoundKeys = boundKeys }) }) }) })
local plr = { Character = char, CharacterAdded = signal(), FindFirstChild = function(_, n) if n == "PlayerScripts" and HAS_PS ~= false then return playerScripts end end }
local cam = { FieldOfView = 70, CFrame = setmetatable({ LookVector = V3(0, 0, -1), RightVector = V3(1, 0, 0) }, { __mul = function(l) return l end }) }
local hb = signal()
local bound = {}
local workspace = { Gravity = 196.2, CurrentCamera = cam, Raycast = function() return RAYHIT end }
local Cfg = { evade = {} }
WROTE, LINKED = {}, {}
local function kfs(name) return { Name = name, IsA = function(_, c) return c == "KeyframeSequence" end, GetDescendants = function() return {} end } end
local H, cmds, cmdDocs, ALIASES, cleanups, conns = {}, {}, {}, {}, {}, {}
local env = setmetatable({
    UIAPI = { togglePanel = function(k) TOGGLED = k end, Extra = { isOn = function(k) if k == "shiftlock" then return PA_SL == true end return FREECAM and k == "freecam" end,
        shiftlockSet = function(on) PA_SL = on end } },
    H = H, cmds = cmds, cmdDocs = cmdDocs, ALIASES = ALIASES, cleanups = cleanups, conns = conns, Cfg = Cfg, cfgSave = function() end,
    plr = plr, workspace = workspace, note = function() end, LIGHT = 1, RED = 2, pupApi = function() return REANIM end,
    RunService = { Heartbeat = hb, BindToRenderStep = function(_, n, _, fn) bound[n] = fn end, UnbindFromRenderStep = function(_, n) bound[n] = nil end },
    UserInputService = { IsKeyDown = function(_, kc) return keys[kc] == true end, GetFocusedTextBox = function() return nil end,
        InputBegan = signal(), InputEnded = signal() },
    Vector3 = { new = V3, zero = V3(0, 0, 0) },
    CFrame = { Angles = function() return {} end },
    RaycastParams = { new = function() return {} end },
    Enum = setmetatable({ Material = { Air = "Air" }, RenderPriority = { Camera = { Value = 200 } } }, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    task = { defer = function(fn) fn() end, spawn = function(fn, ...) fn(...) end, delay = function(_, fn) DELAYED = fn end },
    Instance = { new = function(cl) return { ClassName = cl, Destroy = function(self) self.Parent = nil end } end },
    make = function(cl, props, parent) local o = { ClassName = cl, InputBegan = signal(), InputEnded = signal() }
        for k, v in pairs(props or {}) do o[k] = v end; o.Parent = parent; return o end,
    corner = function() end, CoreGui = { Name = "CoreGui" },
    UDim2 = { fromOffset = function() return {} end, new = function() return {} end, fromScale = function() return {} end },
    Color3 = { new = function() return {} end },
    -- pack animations
    game = { GetObjects = function(_, url) LOADED_URL = url; return PACK_OBJS or {} end,
        GetService = function(_, n) if n == "KeyframeSequenceProvider" then return { RegisterKeyframeSequence = function(_, s) return "rbxassetid://local-" .. s.Name end } end end },
    findKeyframeSequence = function(id) return LINKED[id] end,
    sequenceFrames = function(seq) return { { Time = 0, Data = {} }, { Time = 1, Data = {} } } end,
    encodeFrames = function(name) return "return {" .. name .. "}" end,
    writefile = function(p, src) WROTE[p] = src end, isfolder = function() return true end, makefolder = function() end,
    typeof = function(v) if getmetatable(v) == V3mt then return "Vector3" end return type(v) == "table" and v.IsInstance and "Instance" or type(v) end,
    math = setmetatable({ clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end }, { __index = math }),
}, { __index = _G })
assert(load(block, "evade", "t", env))()
local V = env.UIAPI.Evade
local c = V.cfg()

-- pure maths
check(c.cap == 120 and c.groundFriction == 0.94 and c.trimpPower == 2.2, "defaults from the original script (cap lowered to 120)")
check(V.maxSpeed(c, false, false, 0) == 72 and V.maxSpeed(c, true, false, 0) == 120 and V.maxSpeed(c, false, true, 0) == 36, "speed caps: walk 72, sprint capped 120, crouch 36")
check(V.maxSpeed(c, false, false, 30) == 102, "jump build raises the cap")
check(near(V.friction(c, true, false, 1 / 60), 0.94) and near(V.friction(c, true, false, 1 / 30), 0.94 ^ 2), "friction per 60 fps frame, scaled by dt")
local vx60 = 50
for _ = 1, 60 do vx60 = vx60 * V.friction(c, true, false, 1 / 60) end
local vx30 = 50
for _ = 1, 30 do vx30 = vx30 * V.friction(c, true, false, 1 / 30) end
check(near(vx60, vx30, 1e-9), "same slowdown per second at 60 and 30 fps (the original lost more at high fps)")
local nx, nz = V.integrate(c, 0, 0, 0, -1, true, false, false, 0, 1 / 60)
check(nz < 0 and near(nx, 0), "accelerates along the move direction")
local fx, fz = V.integrate(c, 0, -500, 0, 0, true, false, false, 0, 1 / 60)
check(near(math.sqrt(fx * fx + fz * fz), 72, 1e-6), "never faster than the cap")
check(V.onJump(c, 0) == 6 and V.onJump(c, 118) == 120 and V.drain(c, 10, 1) == 0 and near(V.drain(c, 30, 0.5), 21), "jump build: +6, capped, drains 18/s")
check(near(V.jumpBoost(c, 0), 1.18) and near(V.jumpBoost(c, 120), 1.22), "jump boost 1.18 to 1.22 with the build")
local vy, tx, tz, hit = V.trimp(c, 0, -60, 0, 0, 0.5, 0.5)
check(hit and near(vy, 60 * 0.5 * 2.2), "slope trimp launches up by speed")
vy, tx, tz, hit = V.trimp(c, 0, -10, 0, 0, 0.5, 0.5)
check(not hit and vy == 0, "too slow: no trimp")
vy, tx, tz, hit = V.trimp(c, 0, -60, 0, 0, 0, 1)
check(hit and vy > 0 and tz > -60, "wall ahead: kick up and away")
local mx, mz = V.moveDir(0, 0, 1, 0, 1, 0)
check(mx == 0 and mz == 0, "looking straight down: no NaN, no movement")
mx, mz = V.moveDir(0, -1, 1, 0, 1, 1)
check(near(math.sqrt(mx * mx + mz * mz), 1), "diagonal input is normalised")
check(not V.finite(0 / 0) and not V.finite(math.huge) and V.finite(1, 2), "NaN / inf are refused")

-- slide maths
check(V.canSlide(c, 50, true, 10, 0) and not V.canSlide(c, 30, true, 10, 0) and not V.canSlide(c, 50, false, 10, 0)
    and not V.canSlide(c, 50, true, 10, 11), "slide needs speed, ground and the cooldown over")
check(near(V.slideCapFor(c, 60), 75) and V.slideCapFor(c, 200) == 200, "slide raises the cap by the boost, never over the cap")
check(V.slideCapStep(80, 0.9, 50) == 72 and V.slideCapStep(52, 0.9, 50) == nil and V.slideCapStep(nil, 0.9, 50) == nil, "the slide cap fades back to normal")
check(V.hipFor(c, 2, true, false) == 2 - 1.2 and near(V.hipFor(c, 2, false, true), 0.2) and V.hipFor(c, 2, false, false) == 2
    and V.hipFor(c, 1, false, true) == 0.1, "body drop: crouch 1.2, slide 1.8, never below 0.1")
local sx, sz = V.integrate(c, 0, -70, 0, 0, true, false, true, 0, 1 / 60, 80, 0.995)
check(near(math.sqrt(sx * sx + sz * sz), 70 * 0.995, 1e-6), "while sliding: the crouch cap is lifted, slide friction used")

-- turning it on saves and changes, physics moves the root, off restores
V.set(true)
check(V.on and hum.WalkSpeed == 90 and bound.PuppyEvadeCam ~= nil and #hb.fns > 0, "on: walk speed 90, camera hook, heartbeat")
keys["KeyCode.W"] = true
hb:Fire(1 / 60)
check(root.AssemblyLinearVelocity.Z < 0 and V.status == nil, "W drives the root forward (others see your root)")
check(workspace.Gravity <= 196.2 and workspace.Gravity >= 190, "gravity eases to 190")
hum.Jumping:Fire(true)
check(V.built == 6, "a jump builds speed")
RAYHIT = { Normal = V3(0, 0.5, 0.5) }
root.AssemblyLinearVelocity = V3(0, 0, -80)
hb:Fire(1 / 60)
check(root.AssemblyLinearVelocity.Y > 5 and V.trimping and workspace.Gravity == 130, "slope ahead at speed: trimp, low gravity")
RAYHIT = nil
bound.PuppyEvadeCam(1 / 60)
check(cam.FieldOfView > 70, "FOV widens with speed")
-- pauses
FREECAM = true; hb:Fire(1 / 60); check(V.status == "freecam", "pauses during freecam"); FREECAM = false
Cfg.evade.reanim = false
REANIM = { is_reanimated = function() return true end }; hb:Fire(1 / 60); check(V.status == "reanimated", "switch off: pauses while reanimated"); REANIM = nil
Cfg.evade.reanim = nil
local filtered
workspace.Raycast = function(_, _, _, rp) filtered = rp.FilterDescendantsInstances; return nil end
local realBody = { IsInstance = true }
REANIM = { is_reanimated = function() return true end, get_real_character = function() return realBody end }
hb:Fire(1 / 60); check(V.status == nil, "default: keeps running while reanimated (drives the clone)")
check(filtered and filtered[1] == char and filtered[2] == realBody, "trimp rays skip the clone and the real body it drags")
REANIM = nil; workspace.Raycast = function() return RAYHIT end
hum.PlatformStand = true; hb:Fire(1 / 60); check(V.status ~= nil, "pauses while fly / platform stand"); hum.PlatformStand = false
local nanV = V3(0 / 0, 0, 0)
root.AssemblyLinearVelocity = nanV
hb:Fire(1 / 60)
check(root.AssemblyLinearVelocity == nanV, "a NaN result is never written to the root")
root.AssemblyLinearVelocity = V3(0, 0, 0)
-- slide: crouch while running fast on the ground
root.AssemblyLinearVelocity = V3(0, 0, -60)
hum.FloorMaterial = "Plastic"
V.crouchDown()
check(V.slideUntil ~= nil and near(root.AssemblyLinearVelocity.Z, -75), "crouch at speed starts a slide with a boost")
hb:Fire(1 / 60)
check(V.sliding and math.abs(root.AssemblyLinearVelocity.Z) > 60, "the slide keeps you faster than the crouch cap")
check(hum.HipHeight < 2, "R15: the body drops while sliding (others see it)")
local again = V.slideReady
V.crouchUp(); V.crouchDown()
check(V.slideReady == again, "no second slide during the cooldown")
V.crouchUp()
V.slideUntil = 0 -- slide over
for _ = 1, 120 do hb:Fire(1 / 60) end
check(near(hum.HipHeight, 2, 1e-3) and not V.sliding, "standing again: hip height back")
hum.HipHeight = 5 -- the hipheight command while standing
hb:Fire(1 / 60)
check(hum.HipHeight == 5, "standing: never overrides the hipheight command")
hum.HipHeight = 2
V.crouchDown(); hb:Fire(1 / 60)
V.set(false)
check(hum.HipHeight == 2, "off while crouched: hip height put back")
V.set(true); V.set(false)
check(not V.on and hum.WalkSpeed == 16 and workspace.Gravity == 196.2 and cam.FieldOfView == 70 and bound.PuppyEvadeCam == nil, "off: walk speed, gravity, FOV, camera hook put back")
check(Cfg.evade.on == false, "the choice is saved")
-- shift lock moves to Left Ctrl while on (Roblox's BoundKeys), back when off
V.set(true)
check(boundKeys.Value == "LeftControl" and V.slMode == "roblox", "on: Roblox's shift lock key becomes LeftControl")
V.set(false)
check(boundKeys.Value == "LeftShift,RightShift" and V.slMode == nil, "off: Roblox's shift lock keys put back")
-- a game with its own camera: Left Ctrl toggles Puppy Admin's shift lock instead
HAS_PS = false
V.set(true)
check(V.slMode == "puppy", "no BoundKeys: falls back to Puppy Admin's shift lock")
env.UserInputService.InputBegan:Fire({ KeyCode = { Name = "LeftControl" } }, false)
check(PA_SL == true, "Left Ctrl turns Puppy Admin's shift lock on")
env.UserInputService.InputBegan:Fire({ KeyCode = { Name = "LeftControl" } }, false)
check(PA_SL == false, "and off again")
V.set(false); HAS_PS = nil

-- pack animations: slots, guessing, loading, playback (local Animator and through reanim)
check(V.animSlot(false, 10, 0) == "jump" and V.animSlot(false, -5, 0) == "fall", "air: jump rising, fall dropping")
check(V.animSlot(true, 0, 30, false, true) == "slide" and V.animSlot(true, 0, 1, true) == "crouch" and V.animSlot(true, 0, 10, true) == "crouchwalk", "slide / crouch / crouch walk")
check(V.animSlot(true, 0, 10, false, false, true) == "sprint" and V.animSlot(true, 0, 10) == "walk" and V.animSlot(true, 0, 0) == "idle", "sprint / walk / idle")
check(V.guessSlot("Slide") == "slide" and V.guessSlot("CrouchWalk") == "crouchwalk" and V.guessSlot("Crouch Idle") == "crouch"
    and V.guessSlot("Sprint") == "sprint" and V.guessSlot("Run") == "sprint" and V.guessSlot("Walk") == "walk" and V.guessSlot("Jump") == "jump"
    and V.guessSlot("Falling") == "fall" and V.guessSlot("Idle") == "idle" and V.guessSlot("Emote1") == nil, "slots guessed from the pack's own names")
local m = V.autoMap({ walk = "Mine", run = nil, idle = false }, { "Walk", "Idle", "Slide" })
check(m.walk == "Mine" and m.idle == false and m.slide == "Slide", "auto map never overrides a choice (false = game's own)")
local pk = { { name = "Run" }, { name = "Crouch" } }
check(V.slotEntry({ sprint = "Run" }, pk, "walk").name == "Run" and V.slotEntry({ crouch = "Crouch" }, pk, "slide").name == "Crouch"
    and V.slotEntry({ walk = false, sprint = "Run" }, pk, "walk") == nil, "slot fallbacks, false = none")
check(V.animRate(c, "walk", 25) == 0.5 and V.animRate(c, "sprint", 500) == 3 and V.animRate(c, "jump", 80) == 1, "moving slots follow speed (0.4 to 3)")
check(V.cleanName("a/b:c", {}) == "abc" and V.cleanName("", {}) == "Animation", "file-safe names")
local used = {}; V.cleanName("Walk", used); check(V.cleanName("Walk", used) == "Walk 2", "duplicate names get a number")
-- movers on the root: rotation-only and idle ones are not fly (reanim's ShiftLockGyro on the clone)
local function mover(cls, props) local o = props or {}; o.ClassName = cls; o.Name = o.Name or cls
    o.IsA = function(_, c) return c == cls or (c == "BodyMover" and cls:sub(1, 4) == "Body") end; return o end
check(not V.flyMover(mover("BodyGyro", { Name = "ShiftLockGyro", MaxTorque = V3(4e5, 4e5, 4e5) })), "reanim's ShiftLockGyro is not fly")
check(not V.flyMover(mover("AlignOrientation")), "rotation-only movers are not fly")
check(not V.flyMover(mover("BodyVelocity", { MaxForce = V3(0, 0, 0) })), "an idle BodyVelocity (zero force) is not fly")
check(not V.flyMover(mover("LinearVelocity", { Enabled = false, MaxForce = 1e9 })), "a disabled LinearVelocity is not fly")
check(V.flyMover(mover("BodyVelocity", { MaxForce = V3(9e9, 9e9, 9e9) })), "a working BodyVelocity is fly")
check(V.flyMover(mover("LinearVelocity", { Enabled = true, MaxForce = 1e9 })), "a working LinearVelocity is fly")
check(not V.flyMover(mover("BodyVelocity", { Name = "PuppyEvade", MaxForce = V3(9e9, 9e9, 9e9) })), "Evade's own mover is ignored")
check(select(2, V.loadPack("")) == "Type an asset id", "no id: refused")
PACK_OBJS = {}; check(select(2, V.loadPack("15516031564")):find("would not load") ~= nil, "empty asset: says so")
local animObj = { Name = "Animation", AnimationId = "rbxassetid://777", Parent = { Name = "Slide" },
    IsA = function(_, c) return c == "Animation" end, GetDescendants = function() return {} end }
LINKED["777"] = kfs("SlideKF")
local model = { Name = "EVADE", IsA = function() return false end, GetDescendants = function() return { kfs("Idle"), kfs("Walk"), kfs("Sprint"), kfs("Jump"), animObj } end }
PACK_OBJS = { model }
local okP, names = V.loadPack("15516031564")
check(okP and LOADED_URL == "rbxassetid://15516031564" and #names == 5, "loads the pack: 4 sequences + 1 Animation followed to its sequence")
check(WROTE["PuppyAdmin/custom/Evade/Idle.lua"] ~= nil and V.pack[1].localId == "rbxassetid://local-Idle", "each saved as a reanim file + registered locally")
check(Cfg.evade.animMap.idle == "Idle" and Cfg.evade.animMap.sprint == "Sprint" and Cfg.evade.animMap.slide == "Slide", "slots filled from the names")
-- a pack whose torso moves through extra joints: folded, saved and registered from the folded frames
env.UIAPI.Retarget = { hasExtra = function(fr) return fr.extra == true end, myC0s = function() return {} end,
    foldExtra = function(fr) return { { Time = 0, Data = { Torso = "folded" } }, { Time = 1, Data = {} } } end,
    buildSequence = function(_, n) return { Name = n .. "-folded" } end }
local sf = env.sequenceFrames
env.sequenceFrames = function(seq) local r = sf(seq); if seq.Name == "Walk" then r.extra = true end; return r end
V.loadPack("15516031564")
local walkE; for _, e in ipairs(V.pack) do if e.name == "Walk" then walkE = e end end
check(walkE and walkE.folded and walkE.frames[1].Data.Torso == "folded" and walkE.localId == "rbxassetid://local-Walk-folded" and V.folded == 1,
    "extra torso joints folded: file and local id built from the folded frames")
env.sequenceFrames = sf; env.UIAPI.Retarget = nil
V.loadPack("15516031564")
-- local playback on the Animator
local loaded, played = {}, {}
local animator = { LoadAnimation = function(_, an) local t = { id = an.AnimationId, speed = 1 }
    function t:Play() played[#played + 1] = self.id; self.playing = true end
    function t:Stop() self.playing = false end
    function t:AdjustSpeed(s) self.speed = s end
    loaded[#loaded + 1] = t; return t end }
hum.FindFirstChildOfClass = function(_, cl) if cl == "Animator" then return animator end end
Cfg.evade.animOn = true
V.set(true)
root.AssemblyLinearVelocity = V3(0, 0, 0); keys["KeyCode.W"] = false
hb:Fire(1 / 60)
check(played[#played] == "rbxassetid://local-Idle" and V.anim.mode == "local", "standing: plays Idle on your Animator")
keys["KeyCode.W"] = true; root.AssemblyLinearVelocity = V3(0, 0, -30)
hb:Fire(1 / 60)
check(played[#played] == "rbxassetid://local-Walk" and loaded[#loaded].speed > 0.4, "moving: Walk, sped by movement")
local before = #played; hb:Fire(1 / 60); check(#played == before, "same slot: not restarted every frame")
-- through reanim
local RS = { reanimSpeed = 1, plays = {}, stops = 0 }
function RS.playAnim(n, path) RS.plays[#RS.plays + 1] = { n, path } end
function RS.stopCurrent() RS.stops = RS.stops + 1 end
_G._pup_reanimState = RS
REANIM = { is_reanimated = function() return true end, get_real_character = function() return nil end }
hb:Fire(1 / 60)
check(V.anim.mode == "reanim" and RS.plays[#RS.plays][1] == "Walk" and RS.plays[#RS.plays][2] == "PuppyAdmin/custom/Evade/Walk.lua",
    "reanimated: the slot's file plays through the engine")
check(not loaded[#loaded].playing, "the local track stops when switching to reanim")
check(RS.reanimSpeed ~= 1 and RS.reanimSpeed >= 0.4, "engine speed follows your speed")
local n0 = #RS.plays; hb:Fire(1 / 60); check(#RS.plays == n0, "engine not restarted every frame")
check(V.animWhy:find("through reanim") ~= nil, "status says it plays through reanim")
V.set(false)
hb:Fire(1 / 60)
check(V.anim.cur == "Walk" and V.animConn ~= nil, "Evade off: the animations keep going on their own loop")
Cfg.evade.animOn = false; V.animEnsure()
check(RS.reanimSpeed == 1 and RS.stops == 1 and V.anim.cur == nil and V.animConn == nil, "animations off: engine speed put back, its own animations back")
REANIM = nil; _G._pup_reanimState = nil; keys["KeyCode.W"] = false
-- without Evade movement at all, speed comes from the root
Cfg.evade.animOn = true; V.animEnsure()
root.AssemblyLinearVelocity = V3(0, 0, 0); hb:Fire(1 / 60)
check(V.anim.mode == "local" and V.anim.cur == "Idle", "Evade off, standing: Idle plays")
root.AssemblyLinearVelocity = V3(0, 0, -20); hb:Fire(1 / 60)
check(V.anim.cur == "Walk", "Evade off, moving: Walk from the root's speed")
-- why nothing plays
Cfg.evade.animMap.walk = false; Cfg.evade.animMap.sprint = false; hb:Fire(1 / 60)
check(V.anim.cur == nil and V.animWhy:find("no animation chosen") ~= nil, "a slot without an animation says so")
Cfg.evade.animMap.walk = "Walk"
V.pack[2].rig = "R6"; V.anim.cur = nil; hb:Fire(1 / 60)
check(V.animWhy:find("R6 animation and your avatar is R15") ~= nil, "rig mismatch is reported")
check(V.rigOf({ { Data = { Torso = 1, ["Left Arm"] = 1 } } }) == "R6" and V.rigOf({ { Data = { UpperTorso = 1, LeftHand = 1 } } }) == "R15"
    and V.rigOf({ { Data = {} } }) == nil, "rig from the posed part names")
Cfg.evade.animOn = false; V.animEnsure(); root.AssemblyLinearVelocity = V3(0, 0, 0)
hum.FindFirstChildOfClass = function() return nil end
-- stopping Puppy Admin turns it off
V.set(true); for _, fn in ipairs(cleanups) do fn() end
check(not V.on and hum.WalkSpeed == 16, "Puppy Admin stopping turns it off")
-- commands
H.evade({}); check(TOGGLED == "evade", "evade opens the window")
H.evade({ "on" }); check(V.on, "evade on"); H.unevade(); check(not V.on, "unevade")
check(ALIASES.momentum == "evade" and cmdDocs.evade and cmdDocs.unevade, "commands + aliases")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
