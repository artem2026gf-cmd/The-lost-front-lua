local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Repository = "https://raw.githubusercontent.com/Ali-lov3/Obsidian-UiLibs/refs/heads/main/"
local Library = loadstring(game:HttpGet(Repository .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(Repository .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(Repository .. "addons/SaveManager.lua"))()

local TeamRegistry, LastSearch = nil, 0
local function getTeamRegistry()
    if TeamRegistry and type(TeamRegistry.players) == "table" then return TeamRegistry end
    if os.clock() - LastSearch < 2 then return nil end
    LastSearch = os.clock()
    if type(filtergc) ~= "function" then return nil end
    local s, r = pcall(filtergc, "table", {Keys = {"isFriendly", "getclient", "getEnemyTeam", "getPlayer", "players"}}, true)
    if not s or type(r) ~= "table" or type(r.players) ~= "table" then return nil end
    TeamRegistry = r
    return r
end
local function isTeammate(p)
    local r = getTeamRegistry()
    if r then local cd, pd = r.players[LocalPlayer], r.players[p] if cd and pd and cd.team and pd.team then return cd.team == pd.team end end
    return false
end

local S = {
    PE=true,PB=true,PN=false,PD=false,PT=false,TP="Bottom",PMD=2500,ST=false,BT=1,
    EC=Color3.fromRGB(255,255,255),TC=Color3.fromRGB(0,255,0),
    DE=true,DB=true,DN=false,DTe=false,DD=false,DTr=false,DRA=true,DTc=true,SOD=false,DMD=2500,
    FC=Color3.fromRGB(80,180,255),DEC=Color3.fromRGB(255,90,70),UC=Color3.fromRGB(255,210,70),
    RAR=70,RAS=11,NF=false,FB=false,
    SAE=false,SAT=true,SAV=true,SAH=100,SAPart="Head",SAFOV=150
}

local SilentTarget = nil
local SARandom = Random.new()
local LastSA = 0
local OrigCalc = nil
local FOVCircle = nil
pcall(function()
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Visible = false
    FOVCircle.Filled = false
    FOVCircle.NumSides = 72
    FOVCircle.Radius = S.SAFOV
    FOVCircle.Thickness = 1
    FOVCircle.Transparency = 0.8
    FOVCircle.Color = Color3.fromRGB(255,255,255)
    FOVCircle.ZIndex = 99
end)

local font = Drawing.Fonts and (Drawing.Fonts.Plex or Drawing.Fonts.UI) or 2
local function nd(k,p) local o=Drawing.new(k) for kk,vv in pairs(p) do o[kk]=vv end return o end
local function ga(m) if not m or not m:IsA("Model") then return nil end return m.PrimaryPart or m:FindFirstChild("hitbox") or m:FindFirstChild("AimPoint") or m:FindFirstChildWhichIsA("BasePart",true) end

local oFE,oFS=Lighting.FogEnd,Lighting.FogStart
local oBr,oCT,oAm,oOAm=Lighting.Brightness,Lighting.ClockTime,Lighting.Ambient,Lighting.OutdoorAmbient
local savedAt=nil
local function NF(v) if v then savedAt=Lighting:FindFirstChildOfClass("Atmosphere") Lighting.FogEnd=9999 Lighting.FogStart=9999 if savedAt then savedAt.Parent=nil end else Lighting.FogEnd=oFE Lighting.FogStart=oFS if savedAt then savedAt.Parent=Lighting end end end
local function FB(v) if v then Lighting.Brightness=2 Lighting.ClockTime=14 Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1) else Lighting.Brightness=oBr Lighting.ClockTime=oCT Lighting.Ambient=oAm Lighting.OutdoorAmbient=oOAm end end
local function DT() for _,o in pairs(Workspace:GetDescendants()) do if o:IsA("BasePart") or o:IsA("Model") then local n=o.Name:lower() if n:find("tree") or n:find("wood") or n:find("plant") or n:find("bush") or n:find("branch") then o:Destroy() end end end end

local pC={}
local function cP(t) pC[t.UserId]={P=t,B=nd("Square",{Visible=false,Filled=false,Thickness=S.BT,Color=S.EC,Transparency=1}),N=nd("Text",{Visible=false,Center=true,Outline=true,OutlineColor=Color3.new(0,0,0),Color=S.EC,Size=13,Font=font,Transparency=1}),D=nd("Text",{Visible=false,Center=true,Outline=true,OutlineColor=Color3.new(0,0,0),Color=S.EC,Size=12,Font=font,Transparency=1}),T=nd("Line",{Visible=false,Thickness=1,Color=S.EC,Transparency=1})} end
local function hP(d) d.B.Visible=false d.N.Visible=false d.D.Visible=false d.T.Visible=false end
local function uP()
    local lr=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not lr then return end
    for _,d in pairs(pC) do
        local c=d.P.Character
        if S.PE and c then
            local h,r,hu=c:FindFirstChild("Head"),c:FindFirstChild("HumanoidRootPart"),c:FindFirstChildOfClass("Humanoid")
            if h and r and hu and hu.Health>0 then
                local dist=(r.Position-lr.Position).Magnitude
                if dist>S.PMD then hP(d) else
                    local tm=isTeammate(d.P)
                    if tm and not S.ST then hP(d) else
                        local hp=Camera:WorldToViewportPoint(h.Position+Vector3.new(0,0.5,0))
                        local rp=Camera:WorldToViewportPoint(r.Position-Vector3.new(0,3,0))
                        if hp.Z>0 and rp.Z>0 then
                            local bh=math.abs(rp.Y-hp.Y) local bw=bh/2 local bx,by=hp.X-bw/2,hp.Y
                            local col=tm and S.TC or S.EC
                            if S.PB then d.B.Visible=true d.B.Size=Vector2.new(bw,bh) d.B.Position=Vector2.new(bx,by) d.B.Color=col d.B.Thickness=S.BT else d.B.Visible=false end
                            if S.PT then d.T.Visible=true d.T.From=S.TP=="Bottom" and Vector2.new(Camera.ViewportSize.X*0.5,Camera.ViewportSize.Y) or Vector2.new(Camera.ViewportSize.X*0.5,0) d.T.To=S.TP=="Bottom" and Vector2.new(bx+bw/2,by+bh) or Vector2.new(bx+bw/2,by) d.T.Color=col else d.T.Visible=false end
                            if S.PN then d.N.Visible=true d.N.Text=d.P.Name d.N.Position=Vector2.new(hp.X,by-15) d.N.Color=col else d.N.Visible=false end
                            if S.PD then d.D.Visible=true d.D.Text=string.format("[%dm]",math.floor(dist+0.5)) d.D.Position=Vector2.new(hp.X,by+bh+5) d.D.Color=col else d.D.Visible=false end
                        else hP(d) end
                    end
                end
            else hP(d) end
        else hP(d) end
    end
end

local dC={}
local function lD(m) if not m or not m:IsA("Model") then return false end local o,t=m:GetAttribute("player"),m:GetAttribute("throttle") if type(o)~="string" or o=="" or t==nil then return false end local pr=m:FindFirstChild("propellers") local pp=m.PrimaryPart local ra=pp and pp:FindFirstChild("RootAttachment") return pr~=nil or ra~=nil end
local function rD(m) if dC[m] or not lD(m) then return end dC[m]={M=m,B=nd("Square",{Visible=false,Filled=false,Thickness=2,Color=S.UC,Transparency=1}),N=nd("Text",{Visible=false,Center=true,Outline=true,OutlineColor=Color3.new(0,0,0),Color=S.UC,Size=12,Font=font,Transparency=1}),T=nd("Line",{Visible=false,Thickness=1,Color=S.UC,Transparency=1}),A1=nd("Line",{Visible=false,Thickness=2,Color=S.UC,Transparency=1}),A2=nd("Line",{Visible=false,Thickness=2,Color=S.UC,Transparency=1})} end
local function hD(d) d.B.Visible=false d.N.Visible=false d.T.Visible=false d.A1.Visible=false d.A2.Visible=false end
local function rRA(d,a,c)
    local rel=Camera.CFrame:PointToObjectSpace(a.Position)
    if not S.DRA or rel.Z<=0 then d.A1.Visible=false d.A2.Visible=false return end
    local dir=Vector2.new(rel.X,-rel.Y) if dir.Magnitude<0.001 then dir=Vector2.new(1,0) else dir=dir.Unit end
    local perp=Vector2.new(-dir.Y,dir.X) local cen=Camera.ViewportSize*0.5
    local ac=cen+dir*S.RAR local tip=ac+dir*S.RAS local back=ac-dir*S.RAS*0.65 local wing=S.RAS*0.8
    d.A1.Visible=true d.A1.From=back+perp*wing d.A1.To=tip d.A1.Color=c
    d.A2.Visible=true d.A2.From=back-perp*wing d.A2.To=tip d.A2.Color=c
end
local function uD()
    local lr=LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not lr then return end
    for _,d in pairs(dC) do
        if S.DE and d.M and d.M.Parent then
            local a=ga(d.M)
            if a then
                local on,op=d.M:GetAttribute("player"),Players:FindFirstChild(d.M:GetAttribute("player"))
                local dist=(a.Position-lr.Position).Magnitude
                if (op==LocalPlayer and not S.SOD) or dist>S.DMD then hD(d) else
                    local c=S.UC if op==nil then c=S.UC elseif S.DTc and isTeammate(op) then c=S.FC else c=S.DEC end
                    local sp=Camera:WorldToViewportPoint(a.Position)
                    if sp.Z>0 then
                        if S.DB then d.B.Visible=true d.B.Size=Vector2.new(20,20) d.B.Position=Vector2.new(sp.X-10,sp.Y-10) d.B.Color=c else d.B.Visible=false end
                        local pieces={}
                        if S.DN then table.insert(pieces,on or "Drone") end
                        if S.DTe and op then local r=getTeamRegistry() if r then local cd,pd=r.players[LocalPlayer],r.players[op] if cd and pd and cd.team and pd.team then table.insert(pieces,"["..tostring(pd.team).."]") end end end
                        if S.DD then table.insert(pieces,string.format("[%dm]",math.floor(dist+0.5))) end
                        if #pieces>0 then d.N.Visible=true d.N.Text=table.concat(pieces," ") d.N.Position=Vector2.new(sp.X,sp.Y-18) d.N.Color=c else d.N.Visible=false end
                        if S.DTr then d.T.Visible=true d.T.From=Vector2.new(Camera.ViewportSize.X*0.5,Camera.ViewportSize.Y) d.T.To=Vector2.new(sp.X,sp.Y) d.T.Color=c else d.T.Visible=false end
                        d.A1.Visible=false d.A2.Visible=false
                    else d.B.Visible=false d.N.Visible=false d.T.Visible=false rRA(d,a,c) end
                end
            else hD(d) end
        else hD(d) end
    end
end
local function dD() local c local s,r=pcall(function() return Workspace:QueryDescendants("Model[$player], Model[$throttle], Model:has(#propellers)") end) if s and type(r)=="table" then c=r else c={} for _,d in ipairs(Workspace:GetDescendants()) do if d:IsA("Model") then table.insert(c,d) end end end for _,m in pairs(c) do rD(m) end end

-- SILENT AIM
local function getSAPart(p)
    local c=p and p.Character if not c then return nil end
    local names={S.SAPart,"Head","UpperTorso","Torso","HumanoidRootPart"}
    if S.SAPart=="Random" then names={"Head","UpperTorso","Torso","HumanoidRootPart","LowerTorso"} for i=#names,2,-1 do local j=SARandom:NextInteger(1,i) names[i],names[j]=names[j],names[i] end end
    for _,n in ipairs(names) do local pt=c:FindFirstChild(n) if pt and pt:IsA("BasePart") then return pt end end
    return ga(c)
end

local function getDronePart(m)
    if not m or not m:IsA("Model") then return nil end
    local hb=m:FindFirstChild("hitbox") if hb and hb:IsA("BasePart") then return hb end
    local ap=m:FindFirstChild("AimPoint") if ap and ap:IsA("BasePart") then return ap end
    return ga(m)
end

local function isVisible(container,part,cam)
    if not S.SAV then return true end
    if not container or not part or not cam then return false end
    local ex={cam} if LocalPlayer.Character then table.insert(ex,LocalPlayer.Character) end
    local pr=RaycastParams.new() pr.FilterType=Enum.RaycastFilterType.Exclude pr.FilterDescendantsInstances=ex pr.IgnoreWater=true
    local res=Workspace:Raycast(cam.CFrame.Position,part.Position-cam.CFrame.Position,pr)
    return res==nil or res.Instance:IsDescendantOf(container)
end

local function uSA(cam)
    if FOVCircle then FOVCircle.Position=cam.ViewportSize*0.5 FOVCircle.Radius=S.SAFOV FOVCircle.Visible=S.SAE FOVCircle.Color=SilentTarget and Color3.fromRGB(80,255,140) or Color3.fromRGB(255,255,255) end
    if not S.SAE then SilentTarget=nil return end
    if os.clock()-LastSA<0.05 then return end
    LastSA=os.clock() local bt=nil local bd=S.SAFOV local cen=cam.ViewportSize*0.5
    
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LocalPlayer then
            local char=p.Character local hum=char and char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health>0 then
                if not S.SAT or not isTeammate(p) then
                    local pt=getSAPart(p)
                    if pt then
                        local sp,os_=cam:WorldToViewportPoint(pt.Position)
                        if os_ and sp.Z>0 then local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude if sd<=bd and isVisible(char,pt,cam) then bd=sd bt=p end end
                    end
                end
            end
        end
    end
    
    for m in pairs(dC) do
        if m and m.Parent then
            local pt=getDronePart(m)
            if pt then
                local sp,os_=cam:WorldToViewportPoint(pt.Position)
                if os_ and sp.Z>0 then
                    local sd=(Vector2.new(sp.X,sp.Y)-cen).Magnitude
                    if sd<=bd then
                        local op=Players:FindFirstChild(m:GetAttribute("player"))
                        local eligible=true
                        if S.SAT and op and isTeammate(op) then eligible=false end
                        if eligible then bd=sd bt=m end
                    end
                end
            end
        end
    end
    
    SilentTarget=bt
end

local function getSAPoint(origin,speed)
    if not SilentTarget then return nil end
    if S.SAH<100 and SARandom:NextNumber(0,100)>S.SAH then return nil end
    
    local pt
    if type(SilentTarget)=="userdata" and SilentTarget:IsA("Model") then
        pt=getDronePart(SilentTarget)
    else
        pt=getSAPart(SilentTarget)
    end
    
    if not pt then return nil end
    local ap=pt.Position local ps=type(speed)=="number" and math.abs(speed) or 1000
    if ps>0 then local tt=(ap-origin).Magnitude/ps ap=ap+pt.AssemblyLinearVelocity*tt end
    return ap
end

local function installSA()
    if OrigCalc then return true end
    if type(filtergc)~="function" or type(hookfunction)~="function" then return false end
    local s,proj=pcall(filtergc,"table",{Keys={"object","raycast","calculateDirection","makeSpread","init","providers","new"}},true)
    if not s or type(proj)~="table" or type(proj.calculateDirection)~="function" then return false end
    local rep=function(origin,camCF,...)
        local res=OrigCalc(origin,camCF,...)
        if S.SAE and typeof(origin)=="Vector3" and typeof(camCF)=="CFrame" and type(res)=="table" then
            local cam=Workspace.CurrentCamera local la=ga(LocalPlayer.Character)
            if (cam and (origin-cam.CFrame.Position).Magnitude<=25) or (la and (origin-la.Position).Magnitude<=30) then
                local spd=1000 if typeof(res.castDirection)=="Vector3" then spd=res.castDirection.Magnitude end if spd<=0 then spd=1000 end
                local ok,ap=pcall(getSAPoint,origin,spd)
                if ok and ap then local md=ap-origin local cd=ap-camCF.Position if md.Magnitude>0 and cd.Magnitude>0 then res.position=ap res.direction=md.Unit res.rayDirection=cd.Unit res.castDirection=res.rayDirection*spd end end
            end
        end
        return res
    end
    local hk=type(newcclosure)=="function" and newcclosure(rep) or rep
    local hs,orig=pcall(hookfunction,proj.calculateDirection,hk)
    if not hs or type(orig)~="function" then return false end
    OrigCalc=orig return true
end

for _,p in pairs(Players:GetPlayers()) do if p~=LocalPlayer then cP(p) end end
Players.PlayerAdded:Connect(function(p) if p~=LocalPlayer then cP(p) end end)
Players.PlayerRemoving:Connect(function(p) if pC[p.UserId] then pC[p.UserId].B:Remove() pC[p.UserId].N:Remove() pC[p.UserId].D:Remove() pC[p.UserId].T:Remove() pC[p.UserId]=nil end end)
RunService.RenderStepped:Connect(function() uP() dD() uD() uSA(Camera) end)
task.spawn(function() task.wait(2) installSA() end)

local Window=Library:CreateWindow({Title="The Lost Front",Center=true,AutoShow=true,TabPadding=8,MenuFadeTime=0.2})
local Tabs={Visuals=Window:AddTab("Visuals","eye"),Aim=Window:AddTab("Aim","crosshair"),World=Window:AddTab("World","wrench"),Settings=Window:AddTab("Settings","settings")}

local PG=Tabs.Visuals:AddLeftGroupbox("Player ESP")
PG:AddToggle("PE",{Text="Enabled",Default=true,Callback=function(v)S.PE=v if not v then for _,d in pairs(pC) do hP(d) end end end})
PG:AddToggle("PB",{Text="Boxes",Default=true,Callback=function(v)S.PB=v end})
PG:AddToggle("PN",{Text="Names",Default=false,Callback=function(v)S.PN=v end})
PG:AddToggle("PD",{Text="Distance",Default=false,Callback=function(v)S.PD=v end})
PG:AddToggle("PT",{Text="Tracers",Default=false,Callback=function(v)S.PT=v end})
PG:AddDropdown("TP",{Values={"Bottom","Top"},Default="Bottom",Multi=false,Text="Tracer position",Callback=function(v)S.TP=v end})
PG:AddToggle("ST",{Text="Show teammates",Default=false,Callback=function(v)S.ST=v end})
PG:AddSlider("BT",{Text="Box thickness",Default=1,Min=1,Max=3,Rounding=0,Callback=function(v)S.BT=v end})
PG:AddLabel("Enemy color"):AddColorPicker("EC",{Default=Color3.fromRGB(255,255,255),Title="Enemy color",Callback=function(v)S.EC=v end})
PG:AddLabel("Teammate color"):AddColorPicker("TC",{Default=Color3.fromRGB(0,255,0),Title="Teammate color",Callback=function(v)S.TC=v end})
PG:AddSlider("PMD",{Text="Max distance",Default=2500,Min=100,Max=5000,Rounding=0,Suffix=" studs",Callback=function(v)S.PMD=v end})

local DG=Tabs.Visuals:AddRightGroupbox("Drone ESP")
DG:AddToggle("DE",{Text="Enabled",Default=true,Callback=function(v)S.DE=v if not v then for _,d in pairs(dC) do hD(d) end end end})
DG:AddToggle("DB",{Text="Boxes",Default=true,Callback=function(v)S.DB=v end})
DG:AddToggle("DN",{Text="Names",Default=false,Callback=function(v)S.DN=v end})
DG:AddToggle("DTe",{Text="Teams",Default=false,Callback=function(v)S.DTe=v end})
DG:AddToggle("DD",{Text="Distance",Default=false,Callback=function(v)S.DD=v end})
DG:AddToggle("DTr",{Text="Tracers",Default=false,Callback=function(v)S.DTr=v end})
DG:AddToggle("DRA",{Text="Rear arrows",Default=true,Callback=function(v)S.DRA=v end})
DG:AddToggle("DTc",{Text="Team check",Default=true,Callback=function(v)S.DTc=v end})
DG:AddToggle("SOD",{Text="Show own drone",Default=false,Callback=function(v)S.SOD=v end})
DG:AddSlider("DMD",{Text="Max distance",Default=2500,Min=100,Max=5000,Rounding=0,Suffix=" studs",Callback=function(v)S.DMD=v end})
DG:AddSlider("RAR",{Text="Rear arrow radius",Default=70,Min=30,Max=180,Rounding=0,Suffix=" px",Callback=function(v)S.RAR=v end})
DG:AddSlider("RAS",{Text="Rear arrow size",Default=11,Min=6,Max=24,Rounding=0,Suffix=" px",Callback=function(v)S.RAS=v end})
DG:AddLabel("My team color"):AddColorPicker("FC",{Default=Color3.fromRGB(80,180,255),Title="My team color",Callback=function(v)S.FC=v end})
DG:AddLabel("Enemy color"):AddColorPicker("DEC",{Default=Color3.fromRGB(255,90,70),Title="Enemy color",Callback=function(v)S.DEC=v end})
DG:AddLabel("Unknown color"):AddColorPicker("UC",{Default=Color3.fromRGB(255,210,70),Title="Unknown color",Callback=function(v)S.UC=v end})

local AG=Tabs.Aim:AddLeftGroupbox("Silent Aim")
AG:AddToggle("SAE",{Text="Enabled",Default=false,Callback=function(v)S.SAE=v end})
AG:AddToggle("SAT",{Text="Team check",Default=true,Callback=function(v)S.SAT=v end})
AG:AddToggle("SAV",{Text="Visibility check",Default=true,Callback=function(v)S.SAV=v end})
AG:AddSlider("SAH",{Text="Hit chance",Default=100,Min=0,Max=100,Rounding=0,Suffix="%",Callback=function(v)S.SAH=v end})
AG:AddDropdown("SAPart",{Values={"Head","UpperTorso","Torso","HumanoidRootPart","Random"},Default="Head",Multi=false,Text="Hit part",Callback=function(v)S.SAPart=v end})
AG:AddSlider("SAFOV",{Text="FOV radius",Default=150,Min=20,Max=500,Rounding=0,Suffix=" px",Callback=function(v)S.SAFOV=v end})

local WG=Tabs.World:AddLeftGroupbox("World")
WG:AddToggle("NF",{Text="No fog",Default=false,Callback=function(v)S.NF=v NF(v) end})
WG:AddToggle("FB",{Text="Full bright",Default=false,Callback=function(v)S.FB=v FB(v) end})
WG:AddButton({Text="Delete trees",Func=function() DT() end})

local SG=Tabs.Settings:AddLeftGroupbox("Menu")
SG:AddButton({Text="Unload",Func=function() Library:Unload() end})

Library:SetWatermark("The Lost Front | SWILL")
