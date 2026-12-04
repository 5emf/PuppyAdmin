-- Reanimation window test: lua5.4 tools/test_reanim.lua PuppyAdmin.lua
-- Builds buildReanimPanel with stand-in widgets and a fake engine state (_G._pup_reanimState), then
-- presses the controls and checks they call the engine's functions with the right values.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("local function buildReanimPanel(screenGui)", 1, true))
local b = assert(src:find('\n    showTab("Main")\nend\n', a, true))
local chunk = src:sub(a, b + #'\n    showTab("Main")\nend\n' - 1) .. "\nreturn buildReanimPanel\n"

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end

-- stand-in widgets ---------------------------------------------------------------
local made = {}
local function obj(parent, props)
    local o = props or {}
    o.children = {}
    o.Parent = parent
    function o:GetChildren() return self.children end
    function o:Destroy()
        self.dead = true
        if type(self.Parent) == "table" and self.Parent.children then
            for i, c in ipairs(self.Parent.children) do if c == self then table.remove(self.Parent.children, i) break end end
        end
    end
    function o:GetPropertyChangedSignal() return { Connect = function(_, fn) o.onChanged = fn end } end
    o.MouseButton1Click = { Connect = function(_, fn) o.clickHooks = o.clickHooks or {}; table.insert(o.clickHooks, fn) end }
    if type(parent) == "table" and parent.children then table.insert(parent.children, o) end
    table.insert(made, o)
    return setmetatable(o, { __index = function(_, k)   -- any Roblox event: Connect works, nothing fires
        if type(k) == "string" and (k:match("Click$") or k:match("Enter$") or k:match("Leave$") or k:match("Began$")
            or k:match("Ended$") or k:match("Changed$") or k:match("Activated$") or k:match("FocusLost$")
            or k:match("Down$") or k:match("Up$") or k:match("Moved$")) then
            return { Connect = function() return { Disconnect = function() end } end }
        end
    end })
end
local function find(pred) for _, o in ipairs(made) do if not o.dead and pred(o) then return o end end end
local function byText(t) return find(function(o) return o.Text == t end) end

-- a fake engine state: every function records its call -----------------------------------------
local calls = {}
local function rec(name) return function(...) calls[#calls + 1] = { name, ... }; return true end end
local function last(name) for i = #calls, 1, -1 do if calls[i][1] == name then return calls[i] end end end
local rs = {
    reanimActive = true, playBinds = { pause = "None", drive = "LeftAlt", fly = "None" }, speedBinds = {},
    flyParts = { head = true }, poleLimbs = { rightArm = true }, attach = {}, livePose = { RightUpperArm = "pose" },
    liveGroup = "rarm", liveSeg = 1, stateAnims = {}, blendStyle = "smooth", torsoStrength = 1,
    animTime = function() return 1.5, 3 end,
}
for _, n in ipairs({ "setBlend", "animSeek", "animHold", "setHeadTrack", "setHeadMode", "setHeadFree", "setTorso",
    "setTorsoStrength", "setTorsoFree", "setFly", "toggleFlyPart", "setFlySpeed", "setLegs", "setLegsLength", "setLegsWobble",
    "setSpider", "setSpiderHeight", "setSpiderSpan", "setStretch", "setStretchReach", "setStretchFree", "setPoint",
    "togglePole", "poleHere", "setPoleLimbs", "setPoleHeight", "movePole", "setAttach", "clearAttach", "setTrickUnlimited",
    "setBlockClicks", "setSyncDelay", "setPairHost", "toggleLive", "setLiveGroup", "setLiveSeg", "setLiveMirror", "setLiveFull",
    "setLiveKeepAnim", "savePlayBinds", "saveSpeedBinds", "stopCurrent", "toggleRecording", "setPause", "setRewind",
    "setReanimSpeedStep", "setNoclip", "saveStateAnims", "startStateLoop", "setSyncTarget", "startSync", "stopSync" }) do
    rs[n] = rec(n)
end

local notes = {}
local captures = {}
local Vector3 = { zero = "ZERO" }
local env = setmetatable({
    UDim2 = { fromOffset = function(x, y) return { x, y } end, new = function(...) return { ... } end, fromScale = function(x, y) return { x, y } end },
    Color3 = { fromRGB = function(...) return { ... } end, new = function(...) return { ... } end },
    Vector2 = { new = function(...) return { ... } end },
    Font = {},
    UDim = { new = function(...) return { ... } end },
    Vector3 = Vector3,
    Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    PAL = setmetatable({}, { __index = function(_, k) return "PAL." .. k end }),
    RED = "red", LIGHT = "light",
    Cfg = { reanimR6 = true }, cfgSave = function() end,
    make = function(_, props, parent) return obj(parent, props) end,
    corner = function() end,
    stroke = function() return obj(nil, {}) end,
    label = function(parent, props) return obj(parent, props) end,
    uiWindow = function() return obj(nil, { Visible = false }) end,
    uiButton = function(parent, text, _, _, onClick) return obj(parent, { Text = text, click = onClick }) end,
    uiSwitch = function(parent, text, _, _, value, onChange)
        local s = obj(parent, { Text = text, value = value, onChange = onChange, isSwitch = true })
        function s.set(v) s.value = v end
        return s
    end,
    uiSlider = function(parent, text, _, _, o)
        local s = obj(parent, { Text = text, o = o, value = o.value, isSlider = true })
        function s.set(v) s.value = v end
        function s.isDragging() return false end
        return s
    end,
    uiDropdown = function(parent, prefix, _, _, options, index, onSelect)
        local d = obj(parent, { prefix = prefix, options = options, index = index, onSelect = onSelect, button = {} })
        function d.set(i) d.index = i end
        function d.get() return d.index end
        function d.refresh() end
        return d
    end,
    uiBox = function(parent, pos, size, ph) return obj(parent, { Text = "", placeholder = ph }) end,
    scrollBody = function(f)
        local body = obj(f, {})
        local y = 0
        return body, function(h) local at = y; y = y + h; return at end
    end,
    sectionTitle = function(parent, add, text) add(28); obj(parent, { Text = text, isTitle = true }) end,
    note = function(t, m, c) notes[#notes + 1] = m end,
    Pup = { pupL = {}, setActive = function() end, reloadCustom = function() return 0, 0 end, ensure = function() return true end },
    Reanim = { active = true },
    pupApi = function() return nil end,
    pupLoadApi = function() end,
    plr = { Name = "me" },
    resolveTargets = function(t) if t == "Bob" then return { { Name = "Bob", DisplayName = "Bobby", Parent = true } } end return {} end,
    UIAPI = {
        syncFns = {}, capturingKey = false,
        keyCapture = function(button, get, onSet, labelFor) captures[#captures + 1] = { button = button, onSet = onSet, get = get, labelFor = labelFor }; return function() button.Text = labelFor(get()) end end,
    },
    genv = { PuppyAdminActive = true },
    conns = {},
    task = { spawn = function(fn, ...) return fn(...) end, wait = function() end, defer = function(fn) fn() end, delay = function() end },
    typeof = function(v) return type(v) end,
    _G = { _pup_reanimState = rs },
}, { __index = function(_, k)
    local v = _G[k]
    if v == nil then error("missing name in the test: " .. tostring(k), 2) end
    return v
end })
math.clamp = math.clamp or function(v, lo, hi) return math.max(lo, math.min(hi, v)) end
table.find = table.find or function(t, v) for i, x in ipairs(t) do if x == v then return i end end end

local build = assert(load(chunk, "buildReanimPanel", "t", env))()
local ok, err = pcall(build, {})
check(ok, "the window builds" .. (ok and "" or (": " .. tostring(err))))
if not ok then os.exit(1) end

-- open it: the sync loop runs once (task.wait turns it off)
local win = made[1]
env.task.wait = function() win.Visible = false end
win.Visible = true
win.onChanged()
check(true, "opened and synced without errors")

-- tabs
for _, t in ipairs({ "Main", "Library", "States", "Live", "Tricks", "Copy", "Keys" }) do
    check(find(function(o) return o.Text == t and o.click end) ~= nil, "tab " .. t)
end

local function switchNamed(text) return find(function(o) return o.isSwitch and o.Text and o.Text:find(text, 1, true) end) end
local function sliderNamed(text) return find(function(o) return o.isSlider and o.Text and o.Text:find(text, 1, true) end) end
local function press(text) local o = byText(text); assert(o and o.click, "no button " .. text); o.click() end

-- Main: blend style, timeline, hold
local blendDd = find(function(o) return o.options and type(o.options) == "table" and tostring(o.options[2]):find("Snappy", 1, true) end)
blendDd.onSelect(2)
check(last("setBlend") and last("setBlend")[3] == "snappy", "blend style Snappy")
local seek = sliderNamed("Position")
check(seek and math.abs(seek.value - 0.5) < 1e-9, "timeline shows 1.5 of 3 s")
seek.o.onChange(0.25)
check(last("animSeek") and math.abs(last("animSeek")[2] - 0.75) < 1e-9, "timeline seeks to 0.75 s")
check(seek.o.format(0.5) == "1.5 / 3.0s", "timeline label")
switchNamed("Hold the last frame").onChange(true)
check(last("animHold") and last("animHold")[2] == true, "hold last frame")

-- Tricks
local function sw(text, fn, val) switchNamed(text).onChange(val ~= false); local c = last(fn); check(c and c[2] == (val ~= false), text .. " -> " .. fn) end
sw("Look around during animations", "setHeadTrack")
press("Follows the mouse"); check(last("setHeadMode")[2] == "mouse", "head follows the mouse")
sw("Unlock head rotation", "setHeadFree")
sw("Lean and turn with the camera", "setTorso")
press("Strong"); check(last("setTorsoStrength")[2] == 1.5, "torso strength Strong")
sw("Unlock torso rotation", "setTorsoFree")
sw("Fly only the parts you pick", "setFly")
press("L leg"); check(last("toggleFlyPart")[2] == "leftLeg", "fly part L leg")
sliderNamed("Speed (studs").o.onChange(80); check(last("setFlySpeed")[2] == 80, "fly speed")
sw("Stand tall on stretched legs", "setLegs")
sliderNamed("Length").o.onChange(4); check(last("setLegsLength")[2] == 4, "legs length")
sw("Wobbly legs", "setLegsWobble")
sw("Crawl on arched legs", "setSpider")
sliderNamed("Height (how high").o.onChange(1); check(last("setSpiderHeight")[2] == 1, "spider height")
sliderNamed("Reach (how far your legs").o.onChange(5); check(last("setSpiderSpan")[2] == 5, "spider reach")
sw("Hold a click on a surface to grab it", "setStretch")
sliderNamed("Reach").o.onChange(90)
sw("Free reach", "setStretchFree")
sw("Hold a click to point at things", "setPoint")
press("Pole on"); check(last("togglePole") ~= nil, "pole on")
press("Pole here"); check(last("poleHere") ~= nil, "pole here")
press("Place the picked limbs with a click"); check(last("movePole") ~= nil, "place poles")
sw("Unlimited range", "setTrickUnlimited")
sw("Block the game's click menus", "setBlockClicks")

-- attach: needs a player name, then grabs; clicking again lets go
local whoBox = find(function(o) return o.placeholder and o.placeholder:find("hold on to", 1, true) end)
local rArm = find(function(o) return o.Text == "R arm" and o.click and o.Parent and o.Parent.children and #calls >= 0 end)
local attachButtons = {}
for _, o in ipairs(made) do if o.Text == "R arm" and o.click then attachButtons[#attachButtons + 1] = o end end
local attachR = attachButtons[#attachButtons]       -- the last "R arm" is the attach row (fly, pole come first)
attachR.click()
check(notes[#notes] and notes[#notes]:find("hold on to", 1, true), "attach asks who first")
whoBox.Text = "Bob"
attachR.click()
check(last("setAttach") and last("setAttach")[2] == "rightArm" and last("setAttach")[3].Name == "Bob", "right arm grabs Bob")
rs.attach.rightArm = { DisplayName = "Bobby", Parent = true }
attachR.click()
check(last("setAttach")[3] == nil, "clicking again lets go")
press("Let go all"); check(last("clearAttach") ~= nil, "let go all")

-- Copy: sync delay + pair mode
sliderNamed("Sync delay").o.onChange(1.5); check(last("setSyncDelay")[2] == 1.5, "sync delay")
sw("Pair mode", "setPairHost")

-- Live
switchNamed("Live mode (move limbs").onChange(true); check(last("toggleLive") ~= nil, "live mode on")
local groupDd = find(function(o) return o.prefix == "Limb: " end)
groupDd.onSelect(5); check(last("setLiveGroup")[2] == "lleg", "live limb: left leg")
local segDd = find(function(o) return o.prefix == "Part: " end)
local opts = segDd.options()
check(#opts == 3 and opts[3] == "Hand / foot", "R15 arm has three parts")
segDd.onSelect(2); check(last("setLiveSeg")[2] == 2, "live part: lower")
sw("Mirror", "setLiveMirror")
sliderNamed("Follow speed").o.onChange(1.6); check(rs.liveSens == 1.6, "follow speed")
sw("Full rotation", "setLiveFull")
sw("Keep animations", "setLiveKeepAnim")
rs.liveActive = true
press("Reset every limb"); check(rs.livePose.RightUpperArm == "ZERO", "reset every limb")
rs.livePose.LeftUpperLeg = "pose"; rs.liveGroup = "lleg"; rs.liveSeg = 1
press("Reset this limb"); check(rs.livePose.LeftUpperLeg == "ZERO", "reset this limb")

-- Keys: every engine key, keyboard only, saved
local pauseCap
for _, c in ipairs(captures) do
    local lbl = find(function(o) return o.Text == "Pause (tap: toggle, hold: pause)" end)
    if lbl and c.get() == "None" and not pauseCap then pauseCap = c end
end
check(#captures >= 19, "a key button for every engine action (" .. #captures .. ")")
pauseCap.onSet("P")
check(rs.playBinds.pause == "P" and last("savePlayBinds") ~= nil, "Pause key set to P and saved")
pauseCap.onSet("MouseButton2")
check(rs.playBinds.pause == "P" and notes[#notes]:find("keyboard", 1, true), "mouse buttons refused")
pauseCap.onSet("")
check(rs.playBinds.pause == "None", "Backspace clears to None")

-- speed keys: add one, bind it, change its speed, remove it
press("+ Add a speed key")
check(#rs.speedBinds == 1 and rs.speedBinds[1].speed == 20 and last("saveSpeedBinds"), "speed key added (2.0x)")
local spCap = captures[#captures]
spCap.onSet("Z")
check(rs.speedBinds[1].key == "Z", "speed key bound to Z")
local sp = find(function(o) return o.isSlider and o.o and o.o.min == 1 and o.o.max == 30 end)
sp.o.onChange(5)
check(rs.speedBinds[1].speed == 5 and sp.o.format(5) == "0.5x", "speed key speed 0.5x")
press("Remove")
check(#rs.speedBinds == 0, "speed key removed")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
