package.path = "./?.lua;./lua/?.lua;./lua/?/init.lua;"..package.path
package.cpath = "./?.dll;"..package.cpath
arg = arg or {}
local cb = {}
function SetCallback(n,f) cb[n]=f end
function GetCallback(n) return cb[n] end
local mainObject
function SetMainObject(o) mainObject=o end
function RunCallback(n,...) if cb[n] then return cb[n](...) elseif mainObject and mainObject[n] then return mainObject[n](mainObject,...) end end
local ih={} ih.__index=ih
function NewImageHandle() return setmetatable({},ih) end
function ih:Load() self.valid=true end
function ih:Unload() self.valid=false end
function ih:IsValid() return self.valid end
function ih:SetLoadingPriority() end
function ih:ImageSize() return 1,1 end
local nop=function() end
for _,n in ipairs{"RenderInit","SetClearColor","SetDrawLayer","SetViewport","SetBlendMode","SetDrawColor","DrawImage","DrawImageQuad","DrawString","SetWindowTitle","SetCursorPos","ShowCursor","Copy","MakeDir","RemoveDir","SetWorkDir","LaunchSubScript","AbortSubScript","IsSubScriptRunning","ConPrintTable","ConExecute","ConClear","SpawnProcess","OpenURL","SetProfiling","Restart","Exit","TakeScreenshot","SetDPIScaleOverridePercent","SetForeground","ConPrintf"} do _G[n]=nop end
function GetScreenSize() return 1920,1080 end
function GetScreenScale() return 1 end
function GetDPIScaleOverridePercent() return 100 end
function GetDrawColor() return 1,1,1,1 end
function GetDrawLayer() return 0 end
function DrawStringWidth() return 1 end
function DrawStringCursorIndex() return 0 end
function StripEscapes(t) return (t:gsub("%^%d",""):gsub("%^x%x%x%x%x%x%x","")) end
function GetAsyncCount() return 0 end
function NewFileSearch() end
function GetCursorPos() return 0,0 end
function IsKeyDown() return false end
function Paste() end
function Deflate() return "" end
function Inflate() return "" end
function GetTime() return os.clock()*1000 end
function GetScriptPath() return "." end
function GetRuntimePath() return "." end
function GetUserPath() return USERDIR end
function GetWorkDir() return "." end
function GetCloudProvider() return nil end
function LoadModule(f,...) if not f:match("%.lua") then f=f..".lua" end local fn,e=loadfile(f) if not fn then error("LoadModule "..f..": "..tostring(e)) end return fn(...) end
function PCall(f,...) local r={pcall(f,...)} if r[1] then table.remove(r,1) return nil,unpack(r) else return r[2] end end
function PLoadModule(f,...) if not f:match("%.lua") then f=f..".lua" end local fn,e=loadfile(f) if not fn then error("PLoadModule "..f..": "..tostring(e)) end return PCall(fn,...) end
local req=require
-- lua-utf8 ships as a Windows DLL. PoB only uses it to put separators in numbers and to edit text boxes, where plain strings do.
local u8=setmetatable({next=function(s,i,n) i=(i or 0)+(n or 1) if i>=1 and i<=#s then return i,s:byte(i) end end},{__index=string})
function require(n) if n=="lcurl.safe" or n=="lcurl" then return {} end if n=="lua-utf8" and package.config:sub(1,1)=="/" then return u8 end return req(n) end
-- PoB's comparison takes a new sceptre for a two-handed weapon and drops the off hand, though wearing one is right. Only that one word changes.
package.preload["Modules.CalcSetup"]=function(...) local f=assert(io.open("Modules/CalcSetup.lua","rb")) local x=f:read("*a") f:close()
	local a,b=x:find("weaponTypeInfo[override.repItem.base.type] or {}",1,true) if a then x=x:sub(1,b-2).."{ oneHand = true }"..x:sub(b+1) end
	return assert(loadstring(x,"@Modules/CalcSetup.lua"))(...) end
OUT=io.open(OUTFILE,"w")
function P(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end OUT:write(table.concat(t,"\t"),"\n") OUT:flush() end
-- its first line is a "#@" marker for PoB's own window, which the newest LuaJIT refuses
do local f=assert(io.open("Launch.lua","rb")) local x=f:read("*a") f:close() assert(loadstring((x:gsub("^#[^\n]*","")),"@Launch.lua"))() end
mainObject.CheckForUpdate=nop
RunCallback("OnInit")
RunCallback("OnFrame")
if mainObject.promptMsg then P("PROMPT",mainObject.promptMsg) end
function LoadXML(path)
	local f=assert(io.open(path,"rb")) local x=f:read("*a") f:close()
	mainObject.main:SetMode("BUILD",false,"t",x)
	RunCallback("OnFrame")
	if mainObject.promptMsg then P("PROMPT",mainObject.promptMsg) mainObject.promptMsg=nil end
	return mainObject.main.modes["BUILD"]
end
