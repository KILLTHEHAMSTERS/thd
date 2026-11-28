if _G.tfl then _G.tfk=true for _=1,10 do task.wait(.1) end end
_G.tfl=true _G.tfa=false _G.tfk=false _G.tfs="idle"
pcall(setrobloxinput,true)

local p=game:GetService("Players")
local ws=workspace
local rs=game:GetService("RunService")
local lp=p.LocalPlayer
local abil={0x31,0x32,0x33,0x34,0x35}
local tiers={[4]="OH",[3]="BZ",[2]="LK",[1]="N"}

local function tap(k,h)
    if not isrbxactive() then return end
    keypress(k) task.wait(h or .05) keyrelease(k)
end

local function itemName(x)
    local n=x:GetAttribute("ItemName")
    if n then return n end
    for _,c in ipairs(x:GetChildren()) do
        if c.ClassName=="Model" and c.Name~="DroppedItem" then return c.Name end
    end
    return x.Name
end

local function gp()
    local g=ws:FindFirstChild("Game")
    return g and g:FindFirstChild("Players")
end

local function drops()
    local t={}
    for _,c in ipairs(ws:GetChildren()) do if c.Name=="DroppedItem" then t[#t+1]=c end end
    local g=ws:FindFirstChild("Game")
    if g then
        local a=g:FindFirstChild("WorldEventDrops")
        if a then for _,c in ipairs(a:GetChildren()) do if c.Name=="DroppedItem" then t[#t+1]=c end end end
        local b=g:FindFirstChild("SpawnedItems")
        if b then for _,c in ipairs(b:GetChildren()) do if c.Name=="DroppedItem" then t[#t+1]=c end end end
    end
    return t
end

local function me()
    local c=lp.Character
    if not c then return end
    return c:FindFirstChild("HumanoidRootPart"),c:FindFirstChildOfClass("Humanoid")
end

local function alive()
    local r,h=me()
    return r and h and h.Health>0
end

local cache={}
task.spawn(function()
    while not _G.tfk do
        pcall(function()
            local g=lp.PlayerGui and lp.PlayerGui:FindFirstChild("MainHUD")
            local b=g and g:FindFirstChild("OverheadHealthBars")
            local pl=gp()
            if not b or not pl then return end
            local k=b:GetChildren()
            local f={}
            for i=1,#k do
                local x=k[i]
                local n=x.Name
                if n:sub(1,7)=="Turkey_" then
                    local m=pl:FindFirstChild(n)
                    if m then
                        local h=m:FindFirstChild("Humanoid")
                        local r=m:FindFirstChild("HumanoidRootPart")
                        if h and r and h.Health>0 then
                            local l=x:FindFirstChild("NpcName")
                            local t=l and l.Text or ""
                            local rk=1
                            if t:find("Over") and t:find("Heaven") then rk=4
                            elseif t:find("Bizarre") then rk=3
                            elseif t:find("Lucky") then rk=2 end
                            f[#f+1]={m=m,h=h,r=r,k=rk}
                        end
                    end
                end
                if i%10==0 then task.wait() end
            end
            cache=f
        end)
        task.wait(1.5)
    end
end)

local function pick()
    local r=me()
    if not r then return end
    local mp=r.Position
    local best,br,bs=nil,-1,-1/0
    for i=1,#cache do
        local t=cache[i]
        if t.m.Parent and t.h.Health>0 then
            local d=(t.r.Position-mp).Magnitude
            local s=t.k*1e4-d
            if s>bs then best,br,bs=t.m,t.k,s end
        end
    end
    return best,br
end

local function tp(pos,d)
    local r=me()
    if not r then return end
    local o=r.Position-pos
    o=Vector3.new(o.X,0,o.Z)
    if o.Magnitude<.5 then o=Vector3.new(0,0,1) end
    local s=pos+o.Unit*d
    s=Vector3.new(s.X,pos.Y+1,s.Z)
    r.CFrame=CFrame.lookAt(s,Vector3.new(pos.X,s.Y,pos.Z))
end

local function kill(m)
    local h=m:FindFirstChild("Humanoid")
    _G.tfkilling=true
    if not h then _G.tfkilling=false return end
    local last=h.Health
    local lastT=tick()
    local tpT,abT=0,tick()
    local ai=1
    local sw=0
    local r0=m:FindFirstChild("HumanoidRootPart")
    if r0 then pcall(tp,r0.Position,2) end
    local counted=false
    local combo=0
    while _G.tfa and alive() and h.Health>1 and m.Parent
          and not m:GetAttribute("CombatLifeEnded") do
        local r=m:FindFirstChild("HumanoidRootPart")
        if r then pcall(tp,r.Position,2) end
        if combo>=4 then
            _G.tfs="combo reset" task.wait(.2)
            combo=0
            if r then pcall(tp,r.Position,2) end
        end
        local f=isrbxactive()
        local _,mh=me()
        local hr=1
        if mh and mh.MaxHealth and mh.MaxHealth>0 then hr=mh.Health/mh.MaxHealth end
        -- clear stun/grab attributes so M1 isn't locally gated
        local myCh=lp.Character
        if myCh then
            pcall(function()
                if myCh:GetAttribute("Stunned") then myCh:SetAttribute("Stunned",false) end
                if myCh:GetAttribute("PassedOut") then myCh:SetAttribute("PassedOut",false) end
                if myCh:GetAttribute("Gripped") then myCh:SetAttribute("Gripped",false) end
            end)
            for _,n in ipairs({"MobilityLocks","Grab","WeldGrab"}) do
                local c=myCh:FindFirstChild(n)
                if c then pcall(function() c.Parent=nil end) end
            end
        end
        if f then
            pcall(setrobloxinput,true)
            pcall(function() mouse1press() task.wait(.02) mouse1release() end)
            sw=sw+1 combo=combo+1
        end
        if f and hr>=.7 and tick()-abT>2 then
            pcall(tap,abil[ai],.04)
            ai=ai+1
            if ai>#abil then ai=1 end
            abT=tick()
        end
        _G.tfname=m.Name _G.tfhp=h.Health _G.tfmaxhp=h.MaxHealth or h.Health
        _G.tfs="killing "..m.Name.." sw="..sw..(f and "" or " [focus]")
        task.wait(hr<.7 and .08 or .15)
        if h.Health<last then last=h.Health lastT=tick() end
    end
    if (not m.Parent or h.Health<=1 or m:GetAttribute("CombatLifeEnded")) and not counted then
        _G.tfkills=_G.tfkills+1
    end
    _G.tfname="" _G.tfhp=0 _G.tfmaxhp=0
    _G.tfkilling=false
end

local function loot(rank)
    local passes=(rank==4) and 12 or 5
    local lastHP=select(2,me()) and (select(2,me()).Health) or 0
    for a=1,passes do
        if not _G.tfa or not alive() then return end
        local d=drops()
        _G.tfs="loot "..a.."/"..passes..": "..#d
        local got=0
        for _,x in ipairs(d) do
            if not _G.tfa or not alive() then break end
            if x.Parent and x:GetAttribute("ItemName")~="Table Turkey" then
                local an
                for _,q in ipairs(x:GetDescendants()) do
                    if (q.Name=="Root" or q.Name=="Anchor" or q.Name=="Handle") and q:IsA("BasePart") then an=q break end
                end
                if not an then
                    for _,q in ipairs(x:GetDescendants()) do
                        if q:IsA("BasePart") then an=q break end
                    end
                end
                local nm=itemName(x)
                if an then
                    local r=me()
                    if r then
                        r.CFrame=CFrame.new(an.Position.X,an.Position.Y+2,an.Position.Z)
                        task.wait(.06)
                    end
                end
                -- scan for nearby real players; X repel if any within 18 studs
                local me1=me()
                if me1 and isrbxactive() then
                    for _,plr in ipairs(game:GetService("Players"):GetPlayers()) do
                        if plr~=lp then
                            local pc=plr.Character
                            local phrp=pc and pc:FindFirstChild("HumanoidRootPart")
                            if phrp and (phrp.Position-me1.Position).Magnitude<18 then
                                pcall(tap,0x58,.08)
                                break
                            end
                        end
                    end
                end
                -- spam H pickup (fireproximityprompt needs hybrid + spams output)
                for i=1,8 do
                    if not x.Parent then break end
                    if an and me1 then
                        me1.CFrame=CFrame.new(an.Position.X,an.Position.Y+1,an.Position.Z)
                    end
                    if isrbxactive() then
                        pcall(function() keypress(0x48) task.wait(.05) keyrelease(0x48) end)
                    end
                    task.wait(.04)
                end
                if not x.Parent then
                    got=got+1 _G.tfloot=_G.tfloot+1
                    table.insert(_G.tfitems,1,nm)
                    while #_G.tfitems>5 do table.remove(_G.tfitems) end
                end
            end
        end
        _G.tfs="loot "..a.."/"..passes..": "..got.."/"..#d
        if got==#d and #d>0 then break end
        task.wait(.25)
    end
end

task.spawn(function()
    while not _G.tfk do
        if _G.tfa and not _G.tfkilling then
            pcall(function()
                local r=me()
                if not r then return end
                local mp=r.Position
                for _,x in ipairs(drops()) do
                    if _G.tfkilling or not x.Parent then return end
                    if x:GetAttribute("ItemName")~="Table Turkey" then
                        local anchor
                        for _,q in ipairs(x:GetDescendants()) do
                            if q:IsA("BasePart") then anchor=q break end
                        end
                        if anchor and (anchor.Position-mp).Magnitude<15 then
                            local nm=itemName(x)
                            if isrbxactive() then
                                pcall(function() keypress(0x48) task.wait(.3) keyrelease(0x48) end)
                            end
                            if not x.Parent then
                                _G.tfloot=_G.tfloot+1
                                table.insert(_G.tfitems,1,nm)
                                while #_G.tfitems>5 do table.remove(_G.tfitems) end
                            end
                        end
                    end
                end
            end)
        end
        task.wait(4)
    end
end)

-- unstick watchdog: if farm is active but character hasn't moved in 3s, nudge it
task.spawn(function()
    local lastPos,lastT=nil,tick()
    while not _G.tfk do
        if _G.tfa and alive() then
            local r=me()
            if r then
                if lastPos and (r.Position-lastPos).Magnitude<1 then
                    if tick()-lastT>3 then
                        pcall(function() r.CFrame=r.CFrame+Vector3.new(0,4,0) end)
                        task.wait(.2)
                        lastT=tick()
                    end
                else
                    lastT=tick()
                end
                lastPos=r.Position
            end
        else
            lastT=tick() lastPos=nil
        end
        task.wait(.5)
    end
end)

_G.tfkills=0 _G.tfloot=0 _G.tfitems={} _G.tfbind=_G.tfbind or 0x55
_G.tfvis=_G.tfvis~=false
_G.tfx=_G.tfx or 18 _G.tfy=_G.tfy or 18
_G.tfhp=0 _G.tfmaxhp=0 _G.tfname=""
local W,H=290,260
local mouse=lp:GetMouse()
local function mk(t) local d=Drawing.new(t) d.Visible=true return d end
local C_bg=Color3.fromRGB(18,18,24)
local C_tb=Color3.fromRGB(32,32,42)
local C_bd=Color3.fromRGB(70,70,88)
local C_ac=Color3.fromRGB(140,100,220)
local C_tile=Color3.fromRGB(26,26,34)
local C_on=Color3.fromRGB(80,230,120)
local C_off=Color3.fromRGB(240,90,100)
local C_txt=Color3.fromRGB(235,235,245)
local C_mut=Color3.fromRGB(145,145,165)
local C_sub=Color3.fromRGB(195,195,215)

local bg=mk("Square") bg.Filled=true bg.Thickness=0 bg.Color=C_bg
local tb=mk("Square") tb.Filled=true tb.Thickness=0 tb.Color=C_tb
local br=mk("Square") br.Filled=false br.Thickness=1 br.Color=C_bd
local ac=mk("Square") ac.Filled=true ac.Thickness=0 ac.Color=C_ac
local tt=mk("Text") tt.Size=14 tt.Outline=true tt.Font=2 tt.Color=C_txt
local pip=mk("Circle") pip.Radius=5 pip.NumSides=20 pip.Filled=true pip.Thickness=0

local btn=mk("Square") btn.Filled=true btn.Thickness=0
local btnb=mk("Square") btnb.Filled=false btnb.Thickness=1
local btnT=mk("Text") btnT.Size=14 btnT.Outline=true btnT.Font=2 btnT.Center=true

local tileK=mk("Square") tileK.Filled=true tileK.Thickness=0 tileK.Color=C_tile
local tileKb=mk("Square") tileKb.Filled=false tileKb.Thickness=1 tileKb.Color=C_bd
local tileL=mk("Square") tileL.Filled=true tileL.Thickness=0 tileL.Color=C_tile
local tileLb=mk("Square") tileLb.Filled=false tileLb.Thickness=1 tileLb.Color=C_bd
local lblK=mk("Text") lblK.Size=10 lblK.Outline=true lblK.Font=1 lblK.Color=C_mut
local valK=mk("Text") valK.Size=18 valK.Outline=true valK.Font=2 valK.Color=C_txt
local lblL=mk("Text") lblL.Size=10 lblL.Outline=true lblL.Font=1 lblL.Color=C_mut
local valL=mk("Text") valL.Size=18 valL.Outline=true valL.Font=2 valL.Color=C_txt

local targT=mk("Text") targT.Size=11 targT.Outline=true targT.Font=1 targT.Color=C_mut
local hpBg=mk("Square") hpBg.Filled=true hpBg.Thickness=0 hpBg.Color=Color3.fromRGB(40,40,48)
local hpFg=mk("Square") hpFg.Filled=true hpFg.Thickness=0 hpFg.Color=C_ac

local lblI=mk("Text") lblI.Size=10 lblI.Outline=true lblI.Font=1 lblI.Color=C_mut lblI.Text="RECENT LOOT"
local items={}
for i=1,5 do local d=mk("Text") d.Size=11 d.Outline=true d.Font=1 d.Color=C_sub items[i]=d end

local bindBtn=mk("Square") bindBtn.Filled=true bindBtn.Thickness=0 bindBtn.Color=C_tile
local bindBtnB=mk("Square") bindBtnB.Filled=false bindBtnB.Thickness=1 bindBtnB.Color=C_bd
local bindBtnT=mk("Text") bindBtnT.Size=11 bindBtnT.Outline=true bindBtnT.Font=2 bindBtnT.Center=true bindBtnT.Color=C_txt
local bindLbl=mk("Text") bindLbl.Size=10 bindLbl.Outline=true bindLbl.Font=1 bindLbl.Color=C_mut bindLbl.Text="toggle key"

local hint=mk("Text") hint.Size=10 hint.Outline=true hint.Font=1 hint.Color=Color3.fromRGB(110,110,130)

local ui={bg,tb,br,ac,tt,pip,btn,btnb,btnT,tileK,tileKb,tileL,tileLb,lblK,valK,lblL,valL,
    targT,hpBg,hpFg,lblI,bindBtn,bindBtnB,bindBtnT,bindLbl,hint}
for _,d in ipairs(items) do ui[#ui+1]=d end

local function keyName(k)
    if k>=0x41 and k<=0x5A then return string.char(k) end
    if k>=0x30 and k<=0x39 then return string.char(k) end
    if k==0xA1 then return "RShift" end
    if k==0xA0 then return "LShift" end
    if k==0x20 then return "Space" end
    if k==0x2D then return "Insert" end
    if k==0xDD then return "]" end
    if k==0xDB then return "[" end
    if k>=0x70 and k<=0x7B then return "F"..(k-0x6F) end
    return "0x"..string.format("%X",k)
end

local function inside(mx,my,x,y,w,h) return mx>=x and mx<=x+w and my>=y and my<=y+h end
local drag=nil
local mDown=false

local uc
uc=rs.RenderStepped:Connect(function()
    if _G.tfk then for _,d in ipairs(ui) do d:Remove() end uc:Disconnect() return end
    local vis=_G.tfvis
    for _,d in ipairs(ui) do d.Visible=vis end
    if not vis then return end
    local ox,oy=_G.tfx,_G.tfy

    -- window shell
    bg.Position=Vector2.new(ox,oy) bg.Size=Vector2.new(W,H)
    tb.Position=Vector2.new(ox,oy) tb.Size=Vector2.new(W,26)
    br.Position=Vector2.new(ox,oy) br.Size=Vector2.new(W,H)
    ac.Position=Vector2.new(ox,oy) ac.Size=Vector2.new(3,H)
    tt.Position=Vector2.new(ox+12,oy+6) tt.Text=_G.tfbindcap and "turkey farm  [press any key]" or "turkey farm"
    pip.Position=Vector2.new(ox+W-18,oy+13)
    pip.Color=_G.tfa and C_on or C_off

    -- big toggle button
    local btnX,btnY,btnW,btnH=ox+12,oy+38,W-24,34
    btn.Position=Vector2.new(btnX,btnY) btn.Size=Vector2.new(btnW,btnH)
    btnb.Position=Vector2.new(btnX,btnY) btnb.Size=Vector2.new(btnW,btnH)
    btn.Color=_G.tfa and Color3.fromRGB(28,70,40) or Color3.fromRGB(70,30,36)
    btnb.Color=_G.tfa and C_on or C_off
    btnT.Color=_G.tfa and C_on or C_off
    btnT.Text=_G.tfa and "ONLINE" or "OFFLINE"
    btnT.Position=Vector2.new(btnX+btnW/2,btnY+9)

    -- stat tiles
    local tx1,tx2,ty,tw,th=ox+12,ox+12+(W-30)/2+6,oy+82,(W-30)/2,38
    tileK.Position=Vector2.new(tx1,ty) tileK.Size=Vector2.new(tw,th)
    tileKb.Position=Vector2.new(tx1,ty) tileKb.Size=Vector2.new(tw,th)
    tileL.Position=Vector2.new(tx2,ty) tileL.Size=Vector2.new(tw,th)
    tileLb.Position=Vector2.new(tx2,ty) tileLb.Size=Vector2.new(tw,th)
    lblK.Text="KILLS" lblK.Position=Vector2.new(tx1+8,ty+4)
    valK.Text=tostring(_G.tfkills) valK.Position=Vector2.new(tx1+8,ty+16)
    lblL.Text="LOOT" lblL.Position=Vector2.new(tx2+8,ty+4)
    valL.Text=tostring(_G.tfloot) valL.Position=Vector2.new(tx2+8,ty+16)

    -- target + HP bar
    local targ=_G.tfname~="" and (_G.tfname.."  "..math.floor(_G.tfhp).."/"..math.floor(_G.tfmaxhp)) or "idle"
    targT.Text=targ targT.Position=Vector2.new(ox+12,oy+128)
    local hpx,hpy,hpw,hph=ox+12,oy+143,W-24,6
    hpBg.Position=Vector2.new(hpx,hpy) hpBg.Size=Vector2.new(hpw,hph)
    local pct=0
    if _G.tfmaxhp>0 then pct=math.max(0,math.min(1,_G.tfhp/_G.tfmaxhp)) end
    hpFg.Position=Vector2.new(hpx,hpy) hpFg.Size=Vector2.new(hpw*pct,hph)

    -- loot list
    lblI.Position=Vector2.new(ox+12,oy+158)
    for i=1,5 do
        local it=_G.tfitems[i]
        items[i].Text=it and ("- "..it) or ""
        items[i].Position=Vector2.new(ox+16,oy+172+(i-1)*12)
    end

    -- bind button
    local bx,by,bw,bh=ox+12,oy+H-32,80,22
    bindBtn.Position=Vector2.new(bx,by) bindBtn.Size=Vector2.new(bw,bh)
    bindBtnB.Position=Vector2.new(bx,by) bindBtnB.Size=Vector2.new(bw,bh)
    bindBtnT.Text=_G.tfbindcap and "..." or ("["..keyName(_G.tfbind).."]")
    bindBtnT.Position=Vector2.new(bx+bw/2,by+5)
    bindLbl.Position=Vector2.new(bx+bw+8,by+6)
    hint.Text="[RShift] hide ui   drag title to move"
    hint.Position=Vector2.new(ox+12,oy+H-14)

    -- input
    local mx,my=mouse.X,mouse.Y
    local down=ismouse1pressed()
    local click=down and not mDown
    mDown=down
    -- drag
    if down and not drag and inside(mx,my,ox,oy,W,26) then
        drag={dx=mx-ox,dy=my-oy}
    end
    if drag then
        if down then _G.tfx=mx-drag.dx _G.tfy=my-drag.dy
        else drag=nil end
    end
    -- click on big toggle
    if click and inside(mx,my,btnX,btnY,btnW,btnH) and not _G.tfbindcap then
        _G.tfa=not _G.tfa
        _G.tfs=_G.tfa and "running" or "idle"
    end
    -- click on bind button -> enter capture
    if click and inside(mx,my,bx,by,bw,bh) then
        _G.tfbindcap=true
    end
end)

task.spawn(function()
    local lu,lv=0,0
    while not _G.tfk do
        if _G.tfbindcap then
            local scan={0x20,0xA0,0xA1,0xDB,0xDD}
            for k=0x30,0x5A do scan[#scan+1]=k end
            for k=0x70,0x7B do scan[#scan+1]=k end
            local picked
            for _,k in ipairs(scan) do
                if iskeypressed(k) then picked=k break end
            end
            if picked then
                _G.tfbind=picked
                _G.tfbindcap=false
                while iskeypressed(picked) do task.wait(.05) end
                lu=tick()
            end
        else
            if iskeypressed(_G.tfbind) and tick()-lu>.5 and isrbxactive() then
                lu=tick()
                _G.tfa=not _G.tfa
                _G.tfs=_G.tfa and "running" or "idle"
                if notify then pcall(notify,"turkey farm",_G.tfa and "ON" or "OFF",2) end
            end
        end
        if iskeypressed(0xA1) and tick()-lv>.5 then
            lv=tick() _G.tfvis=not _G.tfvis
        end
        task.wait(.06)
    end
end)

task.spawn(function()
    if notify then pcall(notify,"turkey farm","loaded - tap U",3) end
    while not _G.tfk do
        if _G.tfa then
            if not alive() then
                while not _G.tfk and not alive() do _G.tfs="dead" task.wait(.4) end
                task.wait(.8)
            else
                pcall(function()
                    local t,r=pick()
                    if t then
                        _G.tfs=(tiers[r] or "?").." -> "..t.Name
                        local hr=t:FindFirstChild("HumanoidRootPart")
                        local lp=hr and hr.Position
                        kill(t)
                        if _G.tfa and alive() then
                            local t0=tick()
                            while _G.tfa and tick()-t0<(r==4 and 2 or 1) do task.wait(.1) end
                            if lp then loot(r) end
                        end
                    else
                        _G.tfs="no turkey"
                        task.wait(.5)
                    end
                end)
            end
        else task.wait(.2) end
    end
end)
