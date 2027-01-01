-- The build lab, run by LuaJIT alone: `pob` and `pob.cmd` beside this file start it.
local ffi = require("ffi")
local WIN = ffi.os == "Windows"
ffi.cdef(WIN and "int _chdir(const char*); char* _getcwd(char*, int);" or "int chdir(const char*); char* getcwd(char*, size_t);")
local C = ffi.C
local function cwd() local b = ffi.new("char[4096]") assert((WIN and C._getcwd or C.getcwd)(b, 4096) ~= nil, "no working folder") return (ffi.string(b):gsub("\\", "/")) end
local function cd(path) assert((WIN and C._chdir or C.chdir)(path) == 0, "cannot open folder " .. path) end
local function slash(path) return WIN and (path:gsub("\\", "/")) or path end
local START = slash(cwd())
local function abs(path) path = slash(path) return (path:match("^/") or path:match("^%a:/")) and path or START .. "/" .. path end
local function exists(path) local f = io.open(path, "rb") if f then f:close() end return f ~= nil end
local function stop(text) io.stderr:write(text, "\n") os.exit(1) end

local HERE = abs(arg[0]):match("^(.*)/[^/]*$")
local WORK = slash(os.getenv("POE2_LAB_DIR") or (os.getenv("LOCALAPPDATA") or os.getenv("HOME") .. "/.local/share") .. "/poe2-build-lab")
local ENGINE = WORK .. "/pob"
local ASK = { summary = true, refunds = true, hits = true, read = true, armour = true, run = true }

local cmd, build, state, rest = arg[1], nil, "", {}
if not ASK[cmd] then stop("usage: pob summary|refunds|hits|read|armour|run -b build.xml [-s state.lua]") end
local i = 2
while arg[i] do
	if arg[i] == "-b" or arg[i] == "--build" then build, i = arg[i + 1], i + 2
	elseif arg[i] == "-s" or arg[i] == "--state" then state, i = arg[i + 1], i + 2
	else rest[#rest + 1], i = arg[i], i + 1 end
end
if not build then stop("Name the build: -b build.xml") end
if not exists(ENGINE .. "/Launch.lua") then stop("No engine yet. Run: pob setup") end
if state ~= "" and not exists(abs(state)) then stop("State file not found: " .. state) end
local script = cmd == "run" and abs(table.remove(rest, 1) or stop("Name the script to run")) or HERE .. "/lua/cmd_" .. cmd .. ".lua"

-- what head.lua, lab.lua and the scripts expect
USERDIR, BUILD, STATE, ARGS = WORK .. "/user/", abs(build), state ~= "" and abs(state) or "", rest
OUT = io.stdout
if WIN then ffi.cdef("int _setmode(int, int);") C._setmode(1, 0x8000) end        -- the same line ends on every system
local print = print
_G.print = function() end                                                       -- PoB prints its own progress
cd(ENGINE)
arg = {}
local ok, err = xpcall(function() dofile(HERE .. "/lua/head.lua") dofile(HERE .. "/lua/lab.lua") dofile(script) end, debug.traceback)
io.stdout:flush()
if not ok then stop("LUA ERROR: " .. tostring(err)) end
