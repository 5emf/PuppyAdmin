-- KeyframeSequence converter test: lua5.4 tools/test_keyframes.lua PuppyAdmin.lua
-- sequenceFrames must keep parent poses (R6 Torso) whose Weight is 0 but whose CFrame moves,
-- carry placeholders (Weight 0, identity) from the last keyframe, and count what it kept.
local path = arg[1] or "PuppyAdmin.lua"
local src = assert(io.open(path)):read("a")
local a = assert(src:find("local function sequenceFrames(seq)", 1, true))
local b = assert(src:find("\nend\n", a, true))
local chunk = src:sub(a, b + 4) .. "\nreturn sequenceFrames"
local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end
local function CF(...) local c = { ... }; return { c = c, GetComponents = function(self) return table.unpack(self.c) end } end
local ID = CF(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
local function pose(name, weight, cf, kids)
    return { Name = name, Weight = weight, CFrame = cf, IsA = function(_, c) return c == "Pose" end, GetSubPoses = function() return kids or {} end }
end
local function kf(t, top) return { Time = t, GetPoses = function() return { top } end } end
local bend = CF(0, 0.2, 0, 1, 0, 0, 0, 0.9, -0.43, 0, 0.43, 0.9)
local arm = CF(0, 0, 0, 0.9, -0.43, 0, 0.43, 0.9, 0, 0, 0, 1)
-- frame 0: torso Weight 0 but bent (exporter style); frame 1: torso placeholder, only the arm keyed
local seq = { GetKeyframes = function() return {
    kf(1, pose("HumanoidRootPart", 0, ID, { pose("Torso", 0, ID, { pose("Left Arm", 1, arm) }) })),
    kf(0, pose("HumanoidRootPart", 0, ID, { pose("Torso", 0, bend, { pose("Left Arm", 1, ID) }) })),
} end }
local sequenceFrames = assert(load(chunk, "sequenceFrames", "t", setmetatable({}, { __index = _G })))()
local frames, kept = sequenceFrames(seq)
check(#frames == 2 and frames[1].Time == 0, "keyframes sorted by time")
check(frames[1].Data.Torso == bend, "a Weight-0 torso that moves is kept (it was dropped before)")
check(frames[2].Data.Torso == bend, "a Weight-0 identity placeholder carries the last torso pose")
check(frames[1].Data.HumanoidRootPart == nil, "the identity HumanoidRootPart placeholder is left out")
check(frames[2].Data["Left Arm"] == arm, "weighted poses are kept as before")
check(kept == 1, "counts the Weight-0 poses it kept")
print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
