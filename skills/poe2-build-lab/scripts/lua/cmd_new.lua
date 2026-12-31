dofile(ARGS[3])
CONFIG = { enemyIsBoss = "Pinnacle" }
dofile(ARGS[1])          -- the plan; it may replace CONFIG and set MAIN
SetConfig(CONFIG)
Check()
local xml = assert(B:SaveDB("build")) local f = assert(io.open(ARGS[2], "wb")) f:write(xml) f:close()
P("saved", ARGS[2])
