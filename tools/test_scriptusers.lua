-- Script users test: lua5.4 tools/test_scriptusers.lua PuppyAdmin.lua
-- AK's global user list and rank file, Novoline's tag client rows, the tags shown, the switches.
local src = io.open(arg[1]):read("a")
local a = assert(src:find("-- Script users (`UIAPI.ScriptUsers`", 1, true))
local b = assert(src:find("-- Trolls on Novoline users (`UIAPI.Trolls`", a, true))
local block = src:sub(a, b - 1)

local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m) if not c then fails = fails + 1 end end
local function signal() local s = {}; function s:Connect() return { Disconnect = function() end } end; return s end

local JOB = "job-here"
local function P(id, name) return { UserId = id, Name = name, DisplayName = name, Character = nil } end
local me, ak1, ak2, nv, both, nobody = P(1, "Me"), P(10, "Akfan"), P(11, "BossMan"), P(20, "Novo"), P(30, "Both"), P(40, "Plain")
local players = { me, ak1, ak2, nv, both, nobody }
local web = {}
local requests = {}
local genv = {}
local Cfg = { scriptUsers = {} }
local H, cmds, cmdDocs, ALIASES = {}, {}, {}, {}
local env = setmetatable({
    UIAPI = { togglePanel = function(k) UIAPI_TOGGLED = k end }, H = H, cmds = cmds, cmdDocs = cmdDocs, ALIASES = ALIASES,
    conns = {}, cleanups = {}, Cfg = Cfg, cfgSave = function() end, plr = me,
    Players = { GetPlayers = function() return players end, PlayerRemoving = signal() },
    game = { JobId = JOB, HttpGet = function(_, url) return web[url] end },
    request = function(o) requests[#requests + 1] = o.Url; if web[o.Url] then return { StatusCode = 200, Body = web[o.Url] } end return { StatusCode = 404 } end,
    HttpService = { JSONDecode = function(_, t) local f = load("return " .. t); if not f then error("bad") end return f() end },
    getgenv = function() return genv end,
    Color3 = { fromRGB = function() return {} end, new = function() return {} end },
    note = function() end, RED = 1, LIGHT = 2,
    task = { spawn = function() end, defer = function() end, wait = function() end },
    Instance = { new = function(c) return { ClassName = c, Destroy = function(self) self.Parent = nil; self.destroyed = true end } end },
    make = function(c, props, parent) local o = { ClassName = c }; for k, v in pairs(props or {}) do o[k] = v end; o.Parent = parent; return o end,
    Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }, UDim2 = { fromOffset = function(x, y) return { x, y } end, fromScale = function() return {} end },
    UDim = { new = function() return {} end },
    Enum = setmetatable({}, { __index = function(_, k) return setmetatable({}, { __index = function(_, v) return k .. "." .. v end }) end }),
    CoreGui = { Name = "CoreGui" },
    table = setmetatable({ find = function(t, v) for i, x in ipairs(t) do if x == v then return i end end end }, { __index = table }),
}, { __index = _G })
assert(load(block, "scriptusers", "t", env))()
local S = env.UIAPI.ScriptUsers
check(S.opt("on") and S.opt("ak") and S.opt("tags") and S.opt("novo") and not S.opt("novoLoad"), "defaults: on/ak/tags/novo on, novoLoad (loading their client) off")

-- pure parts
local here, n = S.parseAk({ servers = { ["123"] = { [JOB] = { 10, "11", 30 }, other = { 99 } }, ["place 456"] = { x = { [77] = true } } } }, JOB)
check(here[10] and here[11] and here[30] and not here[99] and n == 3, "AK's list: the users of this server (" .. tostring(n) .. " servers listed)")
local here2 = S.parseAk({ servers = { p = { [JOB] = { ["12"] = true, ["13"] = true } } } }, JOB)
check(here2[12] and here2[13], "AK's list as a set of ids")
check(S.parseAk({ nope = 1 }, JOB) == nil and S.parseAk(nil, JOB) == nil, "a broken answer is not an empty server")
local order = S.parseOrder('local d = { tagOrder = { "OWNER", \'STAFF\', "VIP" }, RankData = { OWNER = { emoji = "x" } } } return d')
check(order[1] == "OWNER" and order[2] == "STAFF" and order[3] == "VIP" and #order == 3, "rank order read from the text, not run")
local ranks = S.parseRanks({ VIP = { "BossMan", "akfan" }, OWNER = { "bossman" }, ZETA = { "Other" } }, order)
check(ranks.bossman == "OWNER" and ranks.akfan == "VIP" and ranks.other == "ZETA", "highest rank wins, names lower-cased")
local rows = S.parseNovo({ { user_id = 20, job_id = JOB }, { user_id = "30", job_id = JOB, tag = "Cool" }, { user_id = 50, job_id = "elsewhere" } }, JOB)
check(rows[20] and rows[30] and not rows[50], "Novoline rows: only this server")

-- fetching AK through fakes
local function lua(t) return t end
web[S.AK_USERS] = '{ servers = { ["1"] = { ["' .. JOB .. '"] = { 10, 11, 30 } } } }'
web[S.AK_TAGS] = '{ OWNER = { "bossman" } }'
web[S.AK_DATA] = 'return { tagOrder = { "OWNER" } }'
S.refreshAk()
check(S.ak[10] and S.ak[11] and S.status.ak:find("3 here", 1, true), "AK users here: " .. S.status.ak)
check(S.akRanks.bossman == "OWNER", "AK ranks loaded")
for _, u in ipairs(requests) do check(u ~= S.NOVO_CLIENT, "nothing loads Novoline's client by itself") end
web[S.AK_USERS] = nil
S.refreshAk()
check(S.status.ak:find("could not read", 1, true) and S.ak[10], "AK down: says so, keeps the last list")

-- Novoline: no client -> nothing; a running client -> its users
S.refreshNovo()
check(next(S.novo) == nil and S.status.novo:find("not running", 1, true), "no Novoline client: says to run Novoline or load it")
genv.nametags_client = { get_active_users = function(all) return { { user_id = 20, job_id = JOB }, { user_id = 30, job_id = JOB, tag = "Cool" }, { user_id = 1, job_id = JOB } } end }
S.refreshNovo()
check(S.novo[20] and S.novo[30] and not S.novo[1], "Novoline users from its running client, not yourself")

-- labels
local l = S.labels(ak2)
check(#l == 1 and l[1].kind == "ak" and l[1].text == "OWNER", "AK rank as the tag")
l = S.labels(ak1)
check(l[1].text == "AK USER", "AK user without a rank: AK USER")
l = S.labels(both)
check(#l == 2 and l[1].text == "AK USER" and l[2].text == "Cool", "both scripts: two tags (Novoline's own tag text when it has one)")
check(#S.labels(nobody) == 0 and S.labels(nv)[1].text == "NOVOLINE", "plain player: none; Novoline: NOVOLINE")

-- tags above heads
local head = { Name = "Head" }
ak2.Character = { FindFirstChild = function(_, n) if n == "Head" then return head end end }
S.paintTag(ak2)
local t = S.tags[11]
check(t and t.gui.Adornee == head and t.gui.Parent and t.gui.Parent.Name == "CoreGui" and t.gui.Name == "PuppyScriptTag", "a tag on the head")
S.paintTag(ak2)
check(S.tags[11] == t, "painting again keeps the same tag")
Cfg.scriptUsers.tags = false
S.paintTag(ak2)
check(S.tags[11] == nil and t.gui.destroyed, "tags off: removed")
Cfg.scriptUsers.tags = nil

-- switches
S.set("ak", false)
S.refreshAk()
check(next(S.ak) == nil and S.status.ak == "off", "AK off: list cleared")
check(type(H.scriptusers) == "function" and ALIASES.admincheck == "scriptusers" and cmdDocs.scriptusers, "command scriptusers (alias admincheck)")

print(fails == 0 and "ALL OK" or (fails .. " FAILED"))
os.exit(fails == 0 and 0 or 1)
