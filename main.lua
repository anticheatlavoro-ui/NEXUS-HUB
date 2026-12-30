-- NEXUS HUB V4.8 | UI animata + diagnostica + visualizzazione e mira
-- Per test autorizzati. Non recupera modelli non replicati al client.
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local RS=game:GetService('RunService')
local TS=game:GetService('TweenService')
local me=Players.LocalPlayer
local pg=me:WaitForChild('PlayerGui')
if _G.NexusCleanup then pcall(_G.NexusCleanup) end
local old=pg:FindFirstChild('NEXUS_V4_GUI');if old then old:Destroy() end
local S={ESP=false,Aimbot=false,VisibleCheck=false,Names=true,Distance=true,Health=false,BoxESP=true,Skeleton=false,TeamCheck=false,FOV=180,Smooth=.52,Color='Red',Transparency=0}
local colors={Red=Color3.fromRGB(255,70,70),Green=Color3.fromRGB(70,240,130),Blue=Color3.fromRGB(70,145,255)}
local conns,marks,tweens={},{},{}
local running=true
local gui=Instance.new('ScreenGui');gui.Name='NEXUS_V4_GUI';gui.ResetOnSpawn=false;gui.DisplayOrder=80;gui.ZIndexBehavior=Enum.ZIndexBehavior.Global;gui.Parent=pg
local function corner(x,r)local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,r or 10);c.Parent=x end
local function frame(parent,name,size,pos,color)
 local f=Instance.new('Frame');f.Name=name;f.Size=size;f.Position=pos;f.BackgroundColor3=color;f.BorderSizePixel=0;f.ZIndex=2;f.Parent=parent;corner(f);return f
end
local function text(parent,t,size,pos,px,color)
 local l=Instance.new('TextLabel');l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=t;l.TextColor3=color or Color3.fromRGB(232,241,255);l.TextSize=px or 15;l.Font=Enum.Font.Gotham;l.ZIndex=17;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local function button(parent,t,size,pos)
 local b=Instance.new('TextButton');b.Size=size;b.Position=pos;b.Text=t;b.TextColor3=Color3.fromRGB(239,246,255);b.TextSize=14;b.Font=Enum.Font.GothamBold;b.ZIndex=17;b.BackgroundColor3=Color3.fromRGB(29,43,68);b.BorderSizePixel=0;b.Parent=parent;corner(b,8);return b
end
local main=frame(gui,'Main',UDim2.fromOffset(720,470),UDim2.new(.5,-360,.5,-235),Color3.fromRGB(12,18,31));main.ZIndex=2;main.ClipsDescendants=true
local ambient=frame(main,'AnimatedBackground',UDim2.new(1,-174,1,0),UDim2.fromOffset(174,0),Color3.fromRGB(11,26,45));ambient.ZIndex=3;ambient.ClipsDescendants=true
for i=1,24 do
 local dot=frame(ambient,'Particle'..i,UDim2.fromOffset(i%4==0 and 7 or 4,i%4==0 and 7 or 4),UDim2.new(((i*37)%100)/100,0,1.1,0),Color3.fromRGB(45,150+i%4*20,255));corner(dot,20);dot.ZIndex=4
 local tw=TS:Create(dot,TweenInfo.new(5+i%7,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1,false,(i%8)*.5),{Position=UDim2.new(((i*37+11)%100)/100,0,-.1,0),BackgroundTransparency=.6});tw:Play();table.insert(tweens,tw)
end
local pulse=frame(ambient,'Pulse',UDim2.new(.65,0,0,2),UDim2.new(-.7,0,.6,0),Color3.fromRGB(60,190,255))
pulse.ZIndex=4
local pulseTween=TS:Create(pulse,TweenInfo.new(7,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1),{Position=UDim2.new(1.1,0,.3,0)});pulseTween:Play();table.insert(tweens,pulseTween)
local sidebar=frame(main,'Sidebar',UDim2.new(0,172,1,0),UDim2.new(),Color3.fromRGB(19,27,44));sidebar.ZIndex=12
local title=text(sidebar,'NEXUS',UDim2.fromOffset(140,36),UDim2.fromOffset(20,22),26,Color3.fromRGB(69,146,255));title.Font=Enum.Font.GothamBold;title.ZIndex=17
text(sidebar,'HUB / V4.8 PRO',UDim2.fromOffset(145,22),UDim2.fromOffset(20,61),12)
local content=frame(main,'Content',UDim2.new(1,-190,1,-32),UDim2.fromOffset(180,16),Color3.fromRGB(14,22,38));content.BackgroundTransparency=0;content.ZIndex=12
local pages,nav={},{}
local function page(name)
 local f=Instance.new('ScrollingFrame');f.Name=name;f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.ScrollBarThickness=4;f.AutomaticCanvasSize=Enum.AutomaticSize.Y;f.CanvasSize=UDim2.new();f.Visible=false;f.ZIndex=13;f.Parent=content
 local lay=Instance.new('UIListLayout');lay.Padding=UDim.new(0,9);lay.SortOrder=Enum.SortOrder.LayoutOrder;lay.Parent=f
 local pad=Instance.new('UIPadding');pad.PaddingTop=UDim.new(0,12);pad.PaddingLeft=UDim.new(0,12);pad.PaddingRight=UDim.new(0,14);pad.PaddingBottom=UDim.new(0,12);pad.Parent=f
 pages[name]=f;return f
end
local function header(parent,t)local l=text(parent,t,UDim2.new(1,-15,0,32),UDim2.new(),19);l.Font=Enum.Font.GothamBold;l.LayoutOrder=0 end
local function toggle(parent,name,key)
 local row=frame(parent,key..'Row',UDim2.new(1,-12,0,58),UDim2.new(),Color3.fromRGB(27,39,59))
 row.LayoutOrder=#parent:GetChildren()+1;row.ZIndex=14
 text(row,name,UDim2.new(1,-130,1,0),UDim2.fromOffset(14,0),15)
 -- Toggle completamente ricostruito: fondo statico, testo separato e area cliccabile trasparente.
 local track=Instance.new('Frame');track.Name='ToggleTrack';track.Size=UDim2.fromOffset(98,36);track.Position=UDim2.new(1,-112,.5,-18);track.BorderSizePixel=0;track.ZIndex=18;track.Parent=row;corner(track,9)
 local status=Instance.new('TextLabel');status.Name='Status';status.Size=UDim2.fromScale(1,1);status.BackgroundTransparency=1;status.Font=Enum.Font.GothamBold;status.TextSize=14;status.TextColor3=Color3.fromRGB(255,255,255);status.ZIndex=19;status.Parent=track
 local hit=Instance.new('TextButton');hit.Name='HitArea';hit.Size=UDim2.fromScale(1,1);hit.BackgroundTransparency=1;hit.Text='';hit.AutoButtonColor=false;hit.ZIndex=20;hit.Parent=track
 local function refresh()
  status.Text=S[key] and 'ON' or 'OFF'
  track.BackgroundColor3=S[key] and Color3.fromRGB(38,117,233) or Color3.fromRGB(49,61,79)
 end
 refresh()
 hit.MouseButton1Click:Connect(function()S[key]=not S[key];refresh()end)
end
local function stepper(parent,name,key,step,low,high,fmt)
 local row=frame(parent,key..'Row',UDim2.new(1,-12,0,64),UDim2.new(),Color3.fromRGB(27,39,59));row.LayoutOrder=#parent:GetChildren()+1;row.ZIndex=14
 text(row,name,UDim2.fromOffset(180,28),UDim2.fromOffset(14,5),15)
 local value=text(row,'',UDim2.fromOffset(180,22),UDim2.fromOffset(14,35),13)
 local minus=button(row,'-',UDim2.fromOffset(40,34),UDim2.new(1,-100,0,14))
 local plus=button(row,'+',UDim2.fromOffset(40,34),UDim2.new(1,-51,0,14))
 local function refresh()value.Text=string.format(fmt,S[key]);if key=='Transparency' then content.BackgroundTransparency=S[key] end end
 minus.MouseButton1Click:Connect(function()S[key]=math.clamp(math.floor((S[key]-step)*100+.5)/100,low,high);refresh()end)
 plus.MouseButton1Click:Connect(function()S[key]=math.clamp(math.floor((S[key]+step)*100+.5)/100,low,high);refresh()end)
 refresh()
end
local home=page('Home');header(home,'NEXUS HUB V4.8')
local welcome=frame(home,'Welcome',UDim2.new(1,-12,0,110),UDim2.new(),Color3.fromRGB(26,40,65));welcome.LayoutOrder=1;welcome.ZIndex=14
text(welcome,'Interfaccia animata attiva',UDim2.new(1,-25,0,32),UDim2.fromOffset(16,13),18,Color3.fromRGB(74,158,255))
text(welcome,'F12: mostra/nascondi  |  Trascina NEXUS',UDim2.new(1,-25,0,32),UDim2.fromOffset(16,54),13)
local esp=page('ESP');header(esp,'ESP / Visualizzazione')
for _,x in ipairs({{'ESP','ESP'},{'Box','BoxESP'},{'Skeleton','Skeleton'},{'Names','Names'},{'Distance','Distance'},{'Health','Health'},{'Team Check','TeamCheck'}}) do toggle(esp,x[1],x[2]) end
local color=button(esp,'Colore: Red',UDim2.new(1,-12,0,42),UDim2.new());color.LayoutOrder=100;color.ZIndex=16
local order={'Red','Green','Blue'}
color.MouseButton1Click:Connect(function()local i=table.find(order,S.Color) or 1;S.Color=order[i%3+1];color.Text='Colore: '..S.Color end)
local aim=page('Aim');header(aim,'Mira / Impostazioni')
toggle(aim,'Mira','Aimbot')
toggle(aim,'Visible Check','VisibleCheck')
stepper(aim,'FOV (pixel)','FOV',25,25,600,'%d px')
stepper(aim,'Smoothness','Smooth',.05,.05,1,'%.2f')
local settings=page('Settings');header(settings,'Impostazioni e diagnostica')
stepper(settings,'Trasparenza','Transparency',.1,0,.7,'%.1f')
local diagnostic=frame(settings,'Diagnostics',UDim2.new(1,-12,0,200),UDim2.new(),Color3.fromRGB(27,39,59));diagnostic.LayoutOrder=100;diagnostic.ZIndex=14
local diagnosticText=text(diagnostic,'Diagnostica in attesa...',UDim2.new(1,-20,1,-18),UDim2.fromOffset(10,9),13)
diagnosticText.ZIndex=17;diagnosticText.TextWrapped=true;diagnosticText.TextYAlignment=Enum.TextYAlignment.Top
local tabs={'Home','ESP','Aim','Settings'}
for i,name in ipairs(tabs) do
 local b=button(sidebar,name,UDim2.fromOffset(140,43),UDim2.fromOffset(16,115+(i-1)*56));nav[name]=b
 b.MouseButton1Click:Connect(function()
  for key,p in pairs(pages) do p.Visible=key==name end
  for key,btn in pairs(nav) do btn.BackgroundColor3=key==name and Color3.fromRGB(40,106,230) or Color3.fromRGB(29,43,68) end
 end)
end
pages.Home.Visible=true;nav.Home.BackgroundColor3=Color3.fromRGB(40,106,230)
local dragging=false;local mouseStart,posStart
local function connect(c)table.insert(conns,c);return c end
title.Active=true
connect(title.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true;mouseStart=i.Position;posStart=main.Position end end))
connect(UIS.InputChanged:Connect(function(i)if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-mouseStart;main.Position=UDim2.new(posStart.X.Scale,posStart.X.Offset+d.X,posStart.Y.Scale,posStart.Y.Offset+d.Y) end end))
connect(UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end))
local showing=true;local aimHeld=false;local lockedHead
connect(UIS.InputBegan:Connect(function(i,processed)
 if processed then return end
 if i.KeyCode==Enum.KeyCode.F12 then
  showing=not showing
  if showing then main.Visible=true;main.BackgroundTransparency=1;TS:Create(main,TweenInfo.new(.22),{BackgroundTransparency=0}):Play()
  else local t=TS:Create(main,TweenInfo.new(.2),{BackgroundTransparency=1});t:Play();t.Completed:Once(function()if not showing then main.Visible=false end end) end
 elseif i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=true end
end))
connect(UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=false;lockedHead=nil end end))
local function eligible(p)return p~=me and not(S.TeamCheck and not me.Neutral and not p.Neutral and p.Team==me.Team)end
local function clear(p)
 local m=marks[p];if not m then return end
 if m.highlight then m.highlight:Destroy() end
 if m.billboard then m.billboard:Destroy() end
 for _,v in ipairs(m.items or {}) do v:Destroy() end
 marks[p]=nil
end
local r15={{'Head','UpperTorso'},{'UpperTorso','LowerTorso'},{'UpperTorso','LeftUpperArm'},{'LeftUpperArm','LeftLowerArm'},{'LeftLowerArm','LeftHand'},{'UpperTorso','RightUpperArm'},{'RightUpperArm','RightLowerArm'},{'RightLowerArm','RightHand'},{'LowerTorso','LeftUpperLeg'},{'LeftUpperLeg','LeftLowerLeg'},{'LeftLowerLeg','LeftFoot'},{'LowerTorso','RightUpperLeg'},{'RightUpperLeg','RightLowerLeg'},{'RightLowerLeg','RightFoot'}}
local r6={{'Head','Torso'},{'Torso','Left Arm'},{'Torso','Right Arm'},{'Torso','Left Leg'},{'Torso','Right Leg'}}
local function buildSkeleton(ch)
 local items,beams,attachments={},{},{}
 local function attachment(part)
  if attachments[part] then return attachments[part] end
  local a=Instance.new('Attachment');a.Name='NexusSkeletonPoint';a.Parent=part;attachments[part]=a;table.insert(items,a);return a
 end
 for _,pair in ipairs(ch:FindFirstChild('UpperTorso') and r15 or r6) do
  local a,b=ch:FindFirstChild(pair[1]),ch:FindFirstChild(pair[2])
  if a and b and a:IsA('BasePart') and b:IsA('BasePart') then
   local beam=Instance.new('Beam');beam.Attachment0=attachment(a);beam.Attachment1=attachment(b);beam.FaceCamera=true;beam.Width0=.065;beam.Width1=.065;beam.Parent=ch;table.insert(items,beam);table.insert(beams,beam)
  end
 end
 return items,beams
end
local function getCharacter(player)
    if not player or not player:IsA("Player") then
        return nil, "INVALID_PLAYER"
    end



    local character = player.Character
    if not character then
        return nil, "CHARACTER_MISSING"
    end



    if not character:IsA("Model") then
        return nil, "INVALID_MODEL"
    end



    if not character:IsDescendantOf(workspace) then
        return nil, "NOT_IN_WORKSPACE"
    end



    local root = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")



    if not root and not head then
        return nil, "PARTS_MISSING"
    end



    return character, "READY"
end



local function update()
 local count,loaded,heads,humanoids,created=0,0,0,0,0
 local issues={}
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me then
   count+=1
   local ch=getCharacter(p)
   local head=ch and ch:FindFirstChild('Head')
   local hum=ch and ch:FindFirstChildOfClass('Humanoid')
   if ch then loaded+=1 else if #issues<3 then table.insert(issues,p.DisplayName..': modello assente') end end
   if head then heads+=1 else if ch and #issues<3 then table.insert(issues,p.DisplayName..': testa assente') end end
   if hum then humanoids+=1 end
   local part=ch and (head or ch:FindFirstChild('HumanoidRootPart') or ch:FindFirstChild('UpperTorso') or ch:FindFirstChild('Torso') or ch:FindFirstChildWhichIsA('BasePart'))
   if not(S.ESP and eligible(p) and part and (not hum or hum.Health>0)) then clear(p)
   else
    local m=marks[p]
    if not m or m.ch~=ch then
     clear(p);m={ch=ch,parts={}}
     m.highlight=Instance.new('Highlight');m.highlight.Adornee=ch;m.highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;m.highlight.FillTransparency=.8;m.highlight.Parent=ch
     m.billboard=Instance.new('BillboardGui');m.billboard.Adornee=part;m.billboard.AlwaysOnTop=true;m.billboard.Size=UDim2.fromOffset(220,70);m.billboard.StudsOffsetWorldSpace=Vector3.new(0,2.5,0);m.billboard.Parent=gui
     m.label=Instance.new('TextLabel');m.label.Size=UDim2.fromScale(1,1);m.label.BackgroundTransparency=1;m.label.TextStrokeTransparency=.2;m.label.Font=Enum.Font.GothamBold;m.label.TextSize=14;m.label.Parent=m.billboard
     marks[p]=m
    end
    -- Ricrea lo scheletro se cambia la lista delle parti, non solo il numero.
    local signature={}
    for _,obj in ipairs(ch:GetChildren()) do if obj:IsA('BasePart') then table.insert(signature,obj.Name) end end
    table.sort(signature);local key=table.concat(signature,'|')
    if m.signature~=key then
     for _,obj in ipairs(m.items or {}) do obj:Destroy() end
     m.items,m.beams=buildSkeleton(ch);m.signature=key
    end
    local col=colors[S.Color] or colors.Red
    m.highlight.Enabled=S.BoxESP;m.highlight.FillColor=col;m.highlight.OutlineColor=col;m.label.TextColor3=col
    for _,beam in ipairs(m.beams or {}) do beam.Enabled=S.Skeleton;beam.Color=ColorSequence.new(col) end
    local info={}
    if S.Names then table.insert(info,p.DisplayName) end
    local root=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
    if S.Distance and root then table.insert(info,math.floor((part.Position-root.Position).Magnitude)..' studs') end
    if S.Health and hum then table.insert(info,'HP '..math.ceil(hum.Health)..'/'..math.ceil(hum.MaxHealth)) end
    m.billboard.Enabled=#info>0;m.label.Text=table.concat(info,' | ')
    if m.highlight.Parent and m.highlight.Enabled then created+=1 end
   end
  end
 end
 diagnosticText.Text=string.format('Giocatori: %d  |  Modelli: %d\nTeste: %d  |  Humanoid: %d\nHighlight abilitati: %d\n\n%s',count,loaded,heads,humanoids,created,#issues>0 and table.concat(issues,'\n') or 'Nessuna anomalia rilevata')
end
local elapsed=0
connect(RS.Heartbeat:Connect(function(dt)
 if not running then return end
 elapsed+=dt
 if elapsed>=.25 then
  elapsed=0
  local ok,err=pcall(update)
  if not ok then diagnosticText.Text='Errore diagnostica: '..tostring(err) end
 end
end))
connect(Players.PlayerRemoving:Connect(clear))
local function isTrainingTargetVisible(camera, targetPart)
    if not camera or not targetPart then
        return false
    end

    local targetModel = targetPart:FindFirstAncestorOfClass("Model")

    if not targetModel
        or not targetModel:GetAttribute("NexusTrainingTarget") then
        return false
    end

    local origin = camera.CFrame.Position
    local direction = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = {
        me.Character,
        camera
    }

    local result = workspace:Raycast(origin, direction, params)

    return result ~= nil
        and result.Instance:IsDescendantOf(targetModel)
end
local function nearest(camera)
 local center=camera.ViewportSize/2;local best,dist=nil,S.FOV
 for _,p in ipairs(Players:GetPlayers()) do
  if eligible(p) then
   local ch=getCharacter(p);local head=ch and ch:FindFirstChild('Head');local hum=ch and ch:FindFirstChildOfClass('Humanoid')
   if head and head:IsA('BasePart') and (not hum or hum.Health>0) then
    local pt,on=camera:WorldToViewportPoint(head.Position)
    if on and pt.Z>0 then local d=(Vector2.new(pt.X,pt.Y)-center).Magnitude;if d<dist then best,dist=head,d end end
   end
  end
 end
 return best
end
local renderName='NexusHubV43Aim'
RS:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function()
 if not(S.Aimbot and aimHeld) then return end
 local cam=workspace.CurrentCamera;if not cam then return end
 if lockedHead and (not lockedHead.Parent or not lockedHead:IsDescendantOf(workspace)) then lockedHead=nil end
 if not lockedHead then lockedHead=nearest(cam) end
 if lockedHead then cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position,lockedHead.Position),math.clamp(S.Smooth,0,1)) end
end)
_G.NexusCleanup=function()
 if not running then return end
 running=false
 RS:UnbindFromRenderStep(renderName)
 for _,c in ipairs(conns) do c:Disconnect() end
 for _,tw in ipairs(tweens) do tw:Cancel() end
 for p in pairs(marks) do clear(p) end
 gui:Destroy()
end
print('NEXUS HUB V4.8 SAFE READY')





-- NEXUS UI PREMIUM | Incolla prima dell'ultima istruzione "return S" della V4.8.
-- Modifica soltanto l'aspetto: non sostituisce le funzioni esistenti.
local PREMIUM={accent=Color3.fromRGB(64,150,255),surface=Color3.fromRGB(17,25,43),card=Color3.fromRGB(25,37,59),muted=Color3.fromRGB(151,175,210)}
local function premiumCorner(obj,r)
 local c=obj:FindFirstChildOfClass('UICorner') or Instance.new('UICorner')
 c.CornerRadius=UDim.new(0,r);c.Parent=obj
end
local function premiumStroke(obj,opacity)
 local stroke=obj:FindFirstChild('PremiumStroke') or Instance.new('UIStroke')
 stroke.Name='PremiumStroke';stroke.Color=PREMIUM.accent;stroke.Thickness=1;stroke.Transparency=opacity;stroke.Parent=obj
end
local function premiumGradient(obj,a,b,rotation)
 local grad=obj:FindFirstChild('PremiumGradient') or Instance.new('UIGradient')
 grad.Name='PremiumGradient';grad.Color=ColorSequence.new(a,b);grad.Rotation=rotation or 90;grad.Parent=obj
end
main.BackgroundColor3=Color3.fromRGB(10,15,28)
premiumCorner(main,14);premiumStroke(main,.45)
sidebar.BackgroundColor3=Color3.fromRGB(15,24,43)
premiumGradient(sidebar,Color3.fromRGB(16,29,53),Color3.fromRGB(10,17,31),90)
content.BackgroundColor3=PREMIUM.surface
content.BackgroundTransparency=.12
premiumCorner(content,12);premiumStroke(content,.85)
for _,p in pairs(pages) do
 for _,child in ipairs(p:GetChildren()) do
  if child:IsA('Frame') and child~=ambient then
   child.BackgroundColor3=PREMIUM.card
   premiumCorner(child,10)
   premiumStroke(child,.92)
   child.ClipsDescendants=false
  end
 end
end
for name,navButton in pairs(nav) do
 navButton.AutoButtonColor=false
 navButton.TextColor3=Color3.fromRGB(238,246,255)
 premiumCorner(navButton,10)
 premiumStroke(navButton,.82)
 navButton.MouseEnter:Connect(function()
  if navButton.Parent then TS:Create(navButton,TweenInfo.new(.16),{BackgroundColor3=Color3.fromRGB(43,88,157)}):Play() end
 end)
 navButton.MouseLeave:Connect(function()
  if navButton.Parent then
   local active=pages[name] and pages[name].Visible
   TS:Create(navButton,TweenInfo.new(.16),{BackgroundColor3=active and Color3.fromRGB(40,106,230) or Color3.fromRGB(29,43,68)}):Play()
  end
 end)
end
for _,p in pairs(pages) do
 for _,row in ipairs(p:GetChildren()) do
  if row:IsA('Frame') then
   local track=row:FindFirstChild('ToggleTrack')
   if track then
    premiumCorner(track,11)
    premiumStroke(track,.65)
    local status=track:FindFirstChild('Status')
    if status then status.TextSize=13 end
   end
  end
 end
end
local topLine=Instance.new('Frame')
topLine.Name='PremiumAccentLine';topLine.Size=UDim2.new(1,-194,0,2);topLine.Position=UDim2.fromOffset(183,13)
topLine.BackgroundColor3=PREMIUM.accent;topLine.BackgroundTransparency=.18;topLine.BorderSizePixel=0;topLine.ZIndex=12;topLine.Parent=main
premiumGradient(topLine,Color3.fromRGB(29,110,255),Color3.fromRGB(80,235,255),0)
print('NEXUS PREMIUM UI PATCH READY')
return S
-- NEXUS SAFE TRAINING | single-file Luau developer UI
-- Only players with server-set NexusDebugOptIn=true are valid training participants.
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local Run=game:GetService('RunService')
local Tween=game:GetService('TweenService')
local me=Players.LocalPlayer
if not me then return end
local pg=me:WaitForChild('PlayerGui')
if _G.NexusCleanup then pcall(_G.NexusCleanup) end
local old=pg:FindFirstChild('NEXUS_SAFE_TRAINING')
if old then old:Destroy() end
local S={Aim=false,VisibleCheck=true,FOV=180,Smooth=.25,Particles=true}
local conns,tw={},{}
local running,aimHeld=true,false
local function listen(c)table.insert(conns,c);return c end
local function new(class,parent,props)
 local o=Instance.new(class)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end
local function corner(o,r)new('UICorner',o,{CornerRadius=UDim.new(0,r or 9)})end
local gui=new('ScreenGui',pg,{Name='NEXUS_SAFE_TRAINING',ResetOnSpawn=false,DisplayOrder=80})
local main=new('Frame',gui,{Size=UDim2.fromOffset(720,470),Position=UDim2.new(.5,-360,.5,-235),BackgroundColor3=Color3.fromRGB(10,15,28),BorderSizePixel=0,ClipsDescendants=true})
corner(main,14)
local sidebar=new('Frame',main,{Size=UDim2.new(0,172,1,0),BackgroundColor3=Color3.fromRGB(17,26,45),BorderSizePixel=0})
local content=new('Frame',main,{Position=UDim2.fromOffset(184,16),Size=UDim2.new(1,-199,1,-32),BackgroundColor3=Color3.fromRGB(19,30,49),BorderSizePixel=0})
corner(content,12)
local function text(parent,value,pos,size,fontSize)
 return new('TextLabel',parent,{Text=value,Position=pos,Size=size,BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,243,255),TextSize=fontSize or 14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left})
end
local title=text(sidebar,'NEXUS',UDim2.fromOffset(20,22),UDim2.fromOffset(140,38),25)
title.Font=Enum.Font.GothamBold
text(sidebar,'TRAINING / PREMIUM',UDim2.fromOffset(20,62),UDim2.fromOffset(150,25),11)
local pages,nav={},{}
local function page(name)
 local p=new('ScrollingFrame',content,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false})
 new('UIListLayout',p,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
 new('UIPadding',p,{PaddingTop=UDim.new(0,15),PaddingLeft=UDim.new(0,13),PaddingRight=UDim.new(0,15),PaddingBottom=UDim.new(0,15)})
 pages[name]=p;return p
end
local function card(parent,height,order)
 local c=new('Frame',parent,{Size=UDim2.new(1,-8,0,height),BackgroundColor3=Color3.fromRGB(27,41,65),BorderSizePixel=0,LayoutOrder=order})
 corner(c);return c
end
local function button(parent,value,pos,size)
 local b=new('TextButton',parent,{Text=value,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(37,74,137),TextColor3=Color3.new(1,1,1),TextSize=14,Font=Enum.Font.GothamBold,BorderSizePixel=0})
 corner(b);return b
end
local home=page('Home')
text(home,'NEXUS | Allenamento',UDim2.new(),UDim2.new(1,-10,0,35),20).LayoutOrder=0
local welcome=card(home,125,1)
text(welcome,'Menu Premium animato',UDim2.fromOffset(15,15),UDim2.new(1,-25,0,35),18)
text(welcome,'F12: mostra/nascondi | Trascina NEXUS',UDim2.fromOffset(15,60),UDim2.new(1,-25,0,30),13)
local aim=page('Aim')
text(aim,'Mira / Impostazioni',UDim2.new(),UDim2.new(1,-10,0,35),19).LayoutOrder=0
local function toggle(key,caption,order)
 local row=card(aim,60,order)
 text(row,caption,UDim2.fromOffset(14,0),UDim2.new(1,-140,1,0),15)
 local b=button(row,'',UDim2.new(1,-111,.5,-18),UDim2.fromOffset(95,36))
 local function refresh()
  b.Text=S[key] and 'ON' or 'OFF'
  b.BackgroundColor3=S[key] and Color3.fromRGB(38,117,233) or Color3.fromRGB(53,65,85)
 end
 listen(b.MouseButton1Click:Connect(function()S[key]=not S[key];refresh()end))
 refresh()
end
toggle('Aim','Mira (tasto destro)',1)
toggle('VisibleCheck','Visible Check',2)
local function stepper(key,caption,step,minv,maxv,fmt,order)
 local row=card(aim,65,order)
 text(row,caption,UDim2.fromOffset(14,5),UDim2.fromOffset(190,25),14)
 local val=text(row,'',UDim2.fromOffset(14,35),UDim2.fromOffset(160,22),13)
 local minus=button(row,'-',UDim2.new(1,-105,0,15),UDim2.fromOffset(40,34))
 local plus=button(row,'+',UDim2.new(1,-55,0,15),UDim2.fromOffset(40,34))
 local function refresh()val.Text=string.format(fmt,S[key])end
 listen(minus.MouseButton1Click:Connect(function()S[key]=math.clamp(S[key]-step,minv,maxv);refresh()end))
 listen(plus.MouseButton1Click:Connect(function()S[key]=math.clamp(S[key]+step,minv,maxv);refresh()end))
 refresh()
end
stepper('FOV','FOV (pixel)',25,25,600,'%d px',3)
stepper('Smooth','Smoothness',.05,.05,1,'%.2f',4)
local hint=card(aim,80,5)
text(hint,'Bersagli: partecipanti autorizzati',UDim2.fromOffset(12,6),UDim2.new(1,-22,0,30),12)
text(hint,'Player.NexusDebugOptIn = true (server)',UDim2.fromOffset(12,38),UDim2.new(1,-22,0,30),12)
local diag=page('Diagnostica')
text(diag,'Diagnostica personaggi',UDim2.new(),UDim2.new(1,-10,0,35),19).LayoutOrder=0
local box=card(diag,280,1)
local status=text(box,'In attesa...',UDim2.fromOffset(12,12),UDim2.new(1,-24,1,-24),13)
status.TextYAlignment=Enum.TextYAlignment.Top
status.TextWrapped=true
for i,name in ipairs({'Home','Aim','Diagnostica'}) do
 local b=button(sidebar,name,UDim2.fromOffset(16,117+(i-1)*57),UDim2.fromOffset(140,43))
 nav[name]=b
 listen(b.MouseButton1Click:Connect(function()
  for n,p in pairs(pages) do p.Visible=n==name end
  for n,v in pairs(nav) do v.BackgroundColor3=n==name and Color3.fromRGB(40,106,230) or Color3.fromRGB(37,74,137) end
 end))
end
pages.Home.Visible=true;nav.Home.BackgroundColor3=Color3.fromRGB(40,106,230)
local particles={}
for i=1,18 do
 local dot=new('Frame',content,{Size=UDim2.fromOffset(3,3),Position=UDim2.new((i*31%100)/100,0,1,0),BackgroundColor3=Color3.fromRGB(60,130,240),BackgroundTransparency=.6,BorderSizePixel=0,ZIndex=0})
 corner(dot,4)
 local t=Tween:Create(dot,TweenInfo.new(5+i%6,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1,false,i%5*.3),{Position=UDim2.new((i*43%100)/100,0,-.1,0)})
 t:Play();table.insert(tw,t);table.insert(particles,dot)
end
local dragging=false
local dragStart,oldPos
listen(title.InputBegan:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true;dragStart=i.Position;oldPos=main.Position end
end))
listen(UIS.InputChanged:Connect(function(i)
 if dragging and i.UserInputType==Enum.UserInputType.MouseMovement then
  local d=i.Position-dragStart
  main.Position=UDim2.new(oldPos.X.Scale,oldPos.X.Offset+d.X,oldPos.Y.Scale,oldPos.Y.Offset+d.Y)
 end
end))
listen(UIS.InputEnded:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
 if i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=false end
end))
listen(UIS.InputBegan:Connect(function(i,processed)
 if processed then return end
 if i.KeyCode==Enum.KeyCode.F12 then main.Visible=not main.Visible end
 if i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=true end
end))
local function nearestTrainingTarget(camera)
 local center=camera.ViewportSize/2
 local best,dist=nil,S.FOV
 for _,player in ipairs(Players:GetPlayers()) do
  if player~=me and player:GetAttribute('NexusDebugOptIn')==true then
   local model=player.Character
   local humanoid=model and model:FindFirstChildOfClass('Humanoid')
   local part=model and model:FindFirstChild('Head')
   if part and part:IsA('BasePart') and humanoid and humanoid.Health>0
    and model:IsDescendantOf(workspace) then
    local pt,on=camera:WorldToViewportPoint(part.Position)
    if on and pt.Z>0 then
     local d=(Vector2.new(pt.X,pt.Y)-center).Magnitude
     if d<dist then
      local clear=true
      if S.VisibleCheck then
       local params=RaycastParams.new()
       params.FilterType=Enum.RaycastFilterType.Exclude
       params.FilterDescendantsInstances={me.Character,camera}
       params.IgnoreWater=true
       local hit=workspace:Raycast(camera.CFrame.Position,part.Position-camera.CFrame.Position,params)
       clear=hit~=nil and hit.Instance:IsDescendantOf(model)
      end
      if clear then best,dist=part,d end
     end
    end
   end
  end
 end
 return best
end
local renderName='NexusTrainingAim'
Run:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function()
 if not running or not S.Aim or not aimHeld then return end
 local camera=workspace.CurrentCamera
 if not camera then return end
 local target=nearestTrainingTarget(camera)
 if target then
  camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,target.Position),math.clamp(S.Smooth,0,1))
 end
end)
local elapsed=0
listen(Run.Heartbeat:Connect(function(dt)
 if not running then return end
 elapsed+=dt
 if elapsed<.7 then return end
 elapsed=0
 local total,ready,missing=0,0,0
 local details={}
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me then
   total+=1
   local ch=p.Character
   if ch and ch:IsDescendantOf(workspace) then ready+=1
   else missing+=1; if #details<7 then table.insert(details,p.DisplayName..': '..(ch and 'NOT_IN_WORKSPACE' or 'CHARACTER_MISSING')) end end
  end
 end
 status.Text=string.format('Giocatori: %d | Modelli: %d | Assenti: %d\n\n%s',total,ready,missing,table.concat(details,'\n'))
end))
_G.NexusCleanup=function()
 if not running then return end
 running=false
 Run:UnbindFromRenderStep(renderName)
 for _,c in ipairs(conns) do if c.Connected then c:Disconnect() end end
 for _,t in ipairs(tw) do t:Cancel() end
 gui:Destroy()
end
print('NEXUS SAFE TRAINING VISIBLE CHECK READY')
