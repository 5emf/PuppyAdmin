-- Teleport tool test: lua5.4 tools/test_tptool.lua PuppyAdmin.lua
-- Runs the UIAPI.TpTool block with a fake world: a tap on a phone, a click on PC, the sky,
-- R6 / R15 standing height, facing kept, respawn, removal.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("UIAPI.TpTool = {", 1, true))
local b = assert(src:find("-- rejoin kicks you first on a solo server", a, true))
local block = src:sub(a, b - 1)

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end

local function signal()
    local s = { fns = {} }
    function s:Connect(fn) local c = { fn = fn }; table.insert(s.fns, c); function c:Disconnect() c.dead = true end; return c end
    function s:Fire(...) for _, c in ipairs(s.fns) do if not c.dead then c.fn(...) end end end
    return s
end

-- vectors and a CFrame made of a position and a "rotation" tag
local V3mt = {}
local function V3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3mt) end
V3mt.__add = function(p, q) return V3(p.X + q.X, p.Y + q.Y, p.Z + q.Z) end
V3mt.__mul = function(p, k) return V3(p.X * k, p.Y * k, p.Z * k) end
V3mt.__index = function(v, k) if k == "Unit" then return v end end
local CFmt = {}
local function CF(pos, rot) return setmetatable({ Position = pos, rot = rot }, CFmt) end
CFmt.__sub = function(cf, v) return CF(V3(cf.Position.X - v.X, cf.Position.Y - v.Y, cf.Position.Z - v.Z), cf.rot) end
CFmt.__add = function(cf, v) return CF(cf.Position + v, cf.rot) end

local notes = {}
local Players = {}
local backpack = { ClassName = "Backpack", children = {} }
local char, hum, root
local function newChar(rig)
    hum = { HipHeight = rig == "R6" and 0 or 2, RigType = "HumanoidRigType." .. rig }
    root = { Size = V3(2, 2, 1), CFrame = CF(V3(0, 5, 0), "facing-east"), AssemblyLinearVelocity = V3(9, 9, 9) }
    char = {
        FindFirstChild = function(_, n) if n == "HumanoidRootPart" then return root end end,
        FindFirstChildOfClass = function(_, c) if c == "Humanoid" then return hum end end,
    }
    return char
end
local plr = {
    Character = newChar("R15"), CharacterAdded = signal(),
    FindFirstChildOfClass = function(_, c) if c == "Backpack" then return backpack end end,
}
local UIS = { InputBegan = signal(), TouchEnabled = true, KeyboardEnabled = false,
    GetMouseLocation = function() return { X = 500, Y = 300 } end }
local rays = {}
local cam = {
    ScreenPointToRay = function(_, x, y) rays[#rays + 1] = "screen"; return { Origin = V3(x, 100, y), Direction = V3(0, -1, 0) } end,
    ViewportPointToRay = function(_, x, y) rays[#rays + 1] = "viewport"; return { Origin = V3(x, 100, y), Direction = V3(0, -1, 0) } end,
}
local sky = false
local lastFilter
local workspace = {
    CurrentCamera = cam,
    Raycast = function(_, origin, dir, params)
        lastFilter = params.FilterDescendantsInstances
        if sky then return nil end
        return { Position = V3(origin.X, 10, origin.Z) }     -- the ground is at y = 10
    end,
}
local tools = {}
local Instance = { new = function(class)
    local t = { ClassName = class, Activated = signal(), destroyed = false }
    function t:Destroy() self.destroyed = true; self.Parent = nil end
    tools[#tools + 1] = t
    return t
end }
local cleanups = {}
local delayed = {}
local env = setmetatable({
    UIAPI = {}, plr = plr, workspace = workspace, UserInputService = UIS, Instance = Instance,
    Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    RaycastParams = { new = function() return {} end },
    Vector3 = { new = V3, zero = V3(0, 0, 0) },
    note = function(t, m) notes[#notes + 1] = m end, RED = "red", LIGHT = "light",
    cleanups = cleanups, H = {},
    task = { delay = function(_, fn) delayed[#delayed + 1] = fn end },
    os = { clock = function() return CLOCK end },
}, { __index = _G })
CLOCK = 100
assert(load(block, "tptool", "t", env))()
local T = env.UIAPI.TpTool
local H = env.H

H.tptool()
local tool = tools[1]
check(tool and tool.Parent == backpack and tool.Name == "Teleport" and tool.RequiresHandle == false and tool.CanBeDropped == false,
    "tool in the backpack, no handle, cannot be dropped")
check(notes[#notes]:find("tap", 1, true) ~= nil, "a phone is told to tap")

-- a tap on a phone: the tap's own point (screen coordinates), your body skipped
UIS.InputBegan:Fire({ UserInputType = "UserInputType.Touch", Position = { X = 40, Y = 70 } })
tool.Activated:Fire()
check(rays[#rays] == "screen", "touch: the ray goes through the tap point")
check(root.CFrame.Position.X == 40 and root.CFrame.Position.Z == 70, "landed where the tap was")
check(math.abs(root.CFrame.Position.Y - (10 + 2 + 1 + 0.1)) < 1e-9, "R15: standing on the ground (hip height + half the root)")
check(root.CFrame.rot == "facing-east", "still facing the same way")
check(root.AssemblyLinearVelocity.X == 0, "no leftover speed")
check(lastFilter[1] == char, "your own body is skipped")

-- later, a mouse click: the tap is old, the mouse is used
CLOCK = CLOCK + 5
tool.Activated:Fire()
check(rays[#rays] == "viewport" and root.CFrame.Position.X == 500, "PC: the mouse point")

-- the sky: nothing happens, with a message
sky = true
local before = root.CFrame.Position
tool.Activated:Fire()
check(root.CFrame.Position == before and notes[#notes]:find("sky", 1, true) ~= nil, "tapping the sky does not move you")
sky = false

-- R6 stands 3 studs up (legs)
plr.Character = newChar("R6")
tool.Activated:Fire()
check(math.abs(root.CFrame.Position.Y - (10 + 1 + 2 + 0.1)) < 1e-9, "R6: standing on its legs")

-- respawn: the backpack is emptied, the tool comes back
plr.CharacterAdded:Fire()
for _, fn in ipairs(delayed) do fn() end
check(#tools == 2 and tools[1].destroyed and tools[2].Parent == backpack, "after a respawn there is a new tool")

-- untptool removes it and stops coming back
H.untptool()
check(tools[2].destroyed and T.tool == nil and T.wanted == false, "untptool removes it")
plr.CharacterAdded:Fire()
delayed = {}
check(#tools == 2, "and it does not come back")

-- stopping Puppy Admin removes it too
H.tptool()
for _, fn in ipairs(cleanups) do fn() end
check(tools[3].destroyed, "removed when Puppy Admin stops")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
