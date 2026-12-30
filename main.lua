-- NEXUS HUB V3.5 - test autorizzati; personaggi non caricati non sono rilevabili
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local RS=game:GetService('RunService')
local TS=game:GetService('TweenService')
local me=Players.LocalPlayer
local pg=me:WaitForChild('PlayerGui')
if _G.NexusCleanup then pcall(_G.NexusCleanup) end
local old=pg:FindFirstChild('NEXUS_HUB');if old then old:Destroy()end
local S={ESP=false,Aimbot=false,Names=true,Distance=true,Health=false,BoxESP=true,Skeleton=false,TeamCheck=false,Color='Red',FOV=180,Smooth=0.52}
local palette={Red=Color3.fromRGB(255,70,70),Green=Color3.fromRGB(70,240,130),Blue=Color3.fromRGB(70,145,255)}
local conns,marks={},{}
local gui=Instance.new('ScreenGui');gui.Name='NEXUS_HUB';gui.ResetOnSpawn=false;gui.DisplayOrder=60;gui.Parent=pg
local function round(x)local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,9);c.Parent=x end
local function frame(name,size,pos)local f=Instance.new('Frame');f.Name=name;f.Size=size;f.Position=pos;f.BackgroundColor3=Color3.fromRGB(17,20,30);f.BorderSizePixel=0;f.Parent=gui;round(f);return f end
local main=frame('Main',UDim2.fromOffset(300,235),UDim2.new(.5,-150,.5,-118))
local espPanel=frame('ESPSettings',UDim2.fromOffset(265,398),UDim2.new(.5,160,.5,-118));espPanel.Visible=false
local aimPanel=frame('AimSettings',UDim2.fromOffset(265,285),UDim2.new(.5,160,.5,-118));aimPanel.Visible=false
local function label(parent,txt,y,h,size)
 local l=Instance.new('TextLabel');l.Size=UDim2.new(1,-16,0,h);l.Position=UDim2.fromOffset(8,y);l.BackgroundTransparency=1;l.Text=txt;l.TextColor3=Color3.fromRGB(115,185,255);l.TextSize=size or 17;l.Font=Enum.Font.GothamBold;l.Parent=parent;return l
end
local title=label(main,'NEXUS HUB V3.5',8,36,22)
label(main,'F12: mostra/nasconde | trascina il titolo',203,23,11)
label(espPanel,'ESP SETTINGS',8,36,20);label(aimPanel,'AIM SETTINGS',8,36,20)
local function button(parent,txt,y)
 local b=Instance.new('TextButton');b.Size=UDim2.new(1,-28,0,39);b.Position=UDim2.fromOffset(14,y);b.BackgroundColor3=Color3.fromRGB(32,93,225);b.Text=txt;b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=17;b.Parent=parent;round(b)
 local l=Instance.new('TextLabel');l.Name='ButtonLabel';l.Size=UDim2.fromScale(1,1);l.BackgroundTransparency=1;l.Text=txt;l.TextColor3=Color3.new(1,1,1);l.Font=Enum.Font.GothamBold;l.TextSize=17;l.ZIndex=b.ZIndex+1;l.Active=false;l.Selectable=false;l.Parent=b
 table.insert(conns,b:GetPropertyChangedSignal('Text'):Connect(function()l.Text=b.Text end));return b
end
local eb=button(main,'ESP: OFF',52);local ab=button(main,'AIMBOT: OFF',101);local opts=button(main,'IMPOSTAZIONI AIM',150)
local function toggle(parent,name,key,y)
 local b=button(parent,'',y);local function refresh()b.Text=name..(S[key] and ': ON' or ': OFF')end
 refresh();table.insert(conns,b.MouseButton1Click:Connect(function()S[key]=not S[key];refresh()end))
end
toggle(espPanel,'Names','Names',50);toggle(espPanel,'Distance','Distance',96);toggle(espPanel,'Health','Health',142);toggle(espPanel,'Box','BoxESP',188);toggle(espPanel,'Skeleton','Skeleton',234);toggle(espPanel,'Team Check','TeamCheck',280)
local color=button(espPanel,'Color: Red',326);local colors={'Red','Green','Blue'};local ci=1
table.insert(conns,color.MouseButton1Click:Connect(function()ci=ci%3+1;S.Color=colors[ci];color.Text='Color: '..S.Color end))
local fovLabel=label(aimPanel,'FOV: 180 px',48,27,16);local minus=button(aimPanel,'FOV -25',80);local plus=button(aimPanel,'FOV +25',125)
local smoothLabel=label(aimPanel,'Smooth: 0.52',174,26,16);local smooth=button(aimPanel,'Smooth +0.05',210)
local function refresh()fovLabel.Text='FOV: '..S.FOV..' px';smoothLabel.Text=string.format('Smooth: %.2f',S.Smooth)end
table.insert(conns,minus.MouseButton1Click:Connect(function()S.FOV=math.max(25,S.FOV-25);refresh()end))
table.insert(conns,plus.MouseButton1Click:Connect(function()S.FOV=math.min(600,S.FOV+25);refresh()end))
table.insert(conns,smooth.MouseButton1Click:Connect(function()S.Smooth=S.Smooth+.05;if S.Smooth>1 then S.Smooth=.05 end;refresh()end))
table.insert(conns,eb.MouseButton1Click:Connect(function()S.ESP=not S.ESP;eb.Text=S.ESP and 'ESP: ON' or 'ESP: OFF'end))
table.insert(conns,ab.MouseButton1Click:Connect(function()S.Aimbot=not S.Aimbot;ab.Text=S.Aimbot and 'AIMBOT: ON' or 'AIMBOT: OFF'end))
table.insert(conns,eb.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton2 then espPanel.Visible=not espPanel.Visible;aimPanel.Visible=false end end))
table.insert(conns,opts.MouseButton1Click:Connect(function()aimPanel.Visible=not aimPanel.Visible;espPanel.Visible=false end))
local drag=false;local startMouse,startPos
title.Active=true
table.insert(conns,title.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;startMouse=i.Position;startPos=main.Position end end))
table.insert(conns,UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end))
table.insert(conns,UIS.InputChanged:Connect(function(i)
 if drag and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-startMouse;main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y);espPanel.Position=main.Position+UDim2.fromOffset(310,0);aimPanel.Position=espPanel.Position end
end))
local aimHeld=false;local visible=true;local lockedHead=nil
table.insert(conns,UIS.InputBegan:Connect(function(i,processed)
 if i.KeyCode==Enum.KeyCode.F12 then
  if processed then return end
  visible=not visible
  if visible then main.Visible=true;main.BackgroundTransparency=1;TS:Create(main,TweenInfo.new(.2),{BackgroundTransparency=0}):Play()
  else espPanel.Visible=false;aimPanel.Visible=false;local t=TS:Create(main,TweenInfo.new(.2),{BackgroundTransparency=1});t:Play();local c;c=t.Completed:Connect(function()c:Disconnect();if not visible then main.Visible=false end end)end
 elseif i.UserInputType==Enum.UserInputType.MouseButton2 and not processed then aimHeld=true end
end))
table.insert(conns,UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=false;lockedHead=nil end end))
local function eligible(p)
 if p==me then return false end
 return not(S.TeamCheck and not me.Neutral and not p.Neutral and p.Team==me.Team)
end
local function clear(p)
 local m=marks[p];if not m then return end
 if m.h then m.h:Destroy()end;if m.g then m.g:Destroy()end
 if m.skeleton then for _,item in ipairs(m.skeleton)do item:Destroy()end end
 marks[p]=nil
end
local r15={{'Head','UpperTorso'},{'UpperTorso','LowerTorso'},{'UpperTorso','LeftUpperArm'},{'LeftUpperArm','LeftLowerArm'},{'LeftLowerArm','LeftHand'},{'UpperTorso','RightUpperArm'},{'RightUpperArm','RightLowerArm'},{'RightLowerArm','RightHand'},{'LowerTorso','LeftUpperLeg'},{'LeftUpperLeg','LeftLowerLeg'},{'LeftLowerLeg','LeftFoot'},{'LowerTorso','RightUpperLeg'},{'RightUpperLeg','RightLowerLeg'},{'RightLowerLeg','RightFoot'}}
local r6={{'Head','Torso'},{'Torso','Left Arm'},{'Torso','Right Arm'},{'Torso','Left Leg'},{'Torso','Right Leg'}}
local function createSkeleton(ch)
 local items,beams,attachments={},{},{}
 local function attach(part)
  if attachments[part]then return attachments[part]end
  local a=Instance.new('Attachment');a.Name='NexusSkeletonPoint';a.Parent=part;attachments[part]=a;table.insert(items,a);return a
 end
 for _,pair in ipairs(ch:FindFirstChild('UpperTorso')and r15 or r6)do
  local a=ch:FindFirstChild(pair[1]);local b=ch:FindFirstChild(pair[2])
  if a and b and a:IsA('BasePart')and b:IsA('BasePart')then
   local beam=Instance.new('Beam');beam.Name='NexusSkeletonLine';beam.Attachment0=attach(a);beam.Attachment1=attach(b);beam.FaceCamera=true;beam.Width0=.065;beam.Width1=.065;beam.LightEmission=1;beam.Transparency=NumberSequence.new(0);beam.Parent=ch
   table.insert(items,beam);table.insert(beams,beam)
  end
 end
 return items,beams
end
local function updateESP()
 for _,p in ipairs(Players:GetPlayers())do
  local ch=p.Character or workspace:FindFirstChild(p.Name)
  local part=ch and (ch:FindFirstChild('Head')or ch:FindFirstChild('HumanoidRootPart')or ch:FindFirstChild('UpperTorso')or ch:FindFirstChild('Torso')or ch:FindFirstChildWhichIsA('BasePart'))
  local hum=ch and ch:FindFirstChildOfClass('Humanoid')
  if not(S.ESP and eligible(p)and part and (not hum or hum.Health>0))then clear(p)
  else
   local m=marks[p]
   if not m or m.ch~=ch then
    clear(p);m={ch=ch};m.h=Instance.new('Highlight');m.h.Adornee=ch;m.h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;m.h.FillTransparency=.8;m.h.Parent=gui
    m.g=Instance.new('BillboardGui');m.g.Adornee=part;m.g.AlwaysOnTop=true;m.g.Size=UDim2.fromOffset(220,70);m.g.StudsOffsetWorldSpace=Vector3.new(0,2.5,0);m.g.Parent=gui
    m.l=Instance.new('TextLabel');m.l.Size=UDim2.fromScale(1,1);m.l.BackgroundTransparency=1;m.l.TextStrokeTransparency=.2;m.l.Font=Enum.Font.GothamBold;m.l.TextSize=14;m.l.TextWrapped=true;m.l.Parent=m.g
    m.skeleton,m.beams=createSkeleton(ch);m.skeletonParts=0;marks[p]=m
   end
   -- Ricostruisce lo scheletro quando nuove parti dell'avatar vengono caricate.
   local partCount=0
   for _,obj in ipairs(ch:GetChildren())do if obj:IsA('BasePart')then partCount=partCount+1 end end
   if m.skeletonParts~=partCount then
    for _,item in ipairs(m.skeleton or {})do item:Destroy()end
    m.skeleton,m.beams=createSkeleton(ch)
    m.skeletonParts=partCount
   end
   local col=palette[S.Color]or palette.Red;m.h.Enabled=S.BoxESP;m.h.FillColor=col;m.h.OutlineColor=col;m.l.TextColor3=col
   for _,beam in ipairs(m.beams or {})do beam.Enabled=S.Skeleton;beam.Color=ColorSequence.new(col)end
   local info={};if S.Names then table.insert(info,p.DisplayName)end
   local root=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
   if S.Distance and root then table.insert(info,math.floor((part.Position-root.Position).Magnitude)..' studs')end
   if S.Health and hum then table.insert(info,'HP '..math.ceil(hum.Health)..'/'..math.ceil(hum.MaxHealth))end
   m.g.Enabled=#info>0;m.l.Text=table.concat(info,' | ')
  end
 end
end
local elapsed=0
table.insert(conns,RS.Heartbeat:Connect(function(dt)elapsed=elapsed+dt;if elapsed>=.2 then elapsed=0;updateESP()end end))
table.insert(conns,Players.PlayerRemoving:Connect(clear))
-- Bersagli indipendenti dall'ESP: non legge marks o S.ESP.
local function nearest(camera)
 local center=camera.ViewportSize/2
 local best,dist=nil,S.FOV
 for _,p in ipairs(Players:GetPlayers())do
  if eligible(p)then
   local ch=p.Character or workspace:FindFirstChild(p.Name)
   local head=ch and ch:FindFirstChild('Head',true)
   local hum=ch and ch:FindFirstChildOfClass('Humanoid')
   if head and head:IsA('BasePart') and (not hum or hum.Health>0)then
    local pt,on=camera:WorldToViewportPoint(head.Position)
    if on and pt.Z>0 then
     local d=(Vector2.new(pt.X,pt.Y)-center).Magnitude
     if d<dist then best,dist=head,d end
    end
   end
  end
 end
 return best
end
local renderName='NexusHubV3Aim'
RS:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function()
 if not(S.Aimbot and aimHeld)then return end
 local cam=workspace.CurrentCamera;if not cam then return end
 if lockedHead and (not lockedHead.Parent or not lockedHead:IsDescendantOf(workspace))then lockedHead=nil end
 if not lockedHead then lockedHead=nearest(cam)end
 if lockedHead then local desired=CFrame.lookAt(cam.CFrame.Position,lockedHead.Position);cam.CFrame=cam.CFrame:Lerp(desired,math.clamp(S.Smooth,0,1))end
end)
_G.NexusCleanup=function()RS:UnbindFromRenderStep(renderName);for _,c in ipairs(conns)do c:Disconnect()end;for p in pairs(marks)do clear(p)end;gui:Destroy()end
print('NEXUS HUB V3.5 READY')
return S
