-- NEXUS HUB V4.1 PRO | Interfaccia animata e funzioni integrate
local Players=game:GetService('Players')
local UIS=game:GetService('UserInputService')
local TweenService=game:GetService('TweenService')
local pg=Players.LocalPlayer:WaitForChild('PlayerGui')
if _G.NexusCleanup then pcall(_G.NexusCleanup) end
local old=pg:FindFirstChild('NEXUS_V4_GUI');if old then old:Destroy()end
local gui=Instance.new('ScreenGui');gui.Name='NEXUS_V4_GUI';gui.ResetOnSpawn=false;gui.DisplayOrder=80;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=pg
local C={bg=Color3.fromRGB(13,17,27),side=Color3.fromRGB(19,25,39),card=Color3.fromRGB(27,35,53),blue=Color3.fromRGB(48,118,255),text=Color3.fromRGB(237,243,255),muted=Color3.fromRGB(145,162,192)}
local state={ESP=false,Aimbot=false,Names=true,Distance=true,Health=false,BoxESP=true,Skeleton=false,TeamCheck=false,FOV=180,Smooth=0.52,Color='Red',Transparency=0}
local onChange=function() end
local function round(obj,r)local c=Instance.new('UICorner');c.CornerRadius=UDim.new(0,r or 10);c.Parent=obj end
local function box(parent,name,size,pos,color)
 local f=Instance.new('Frame');f.Name=name;f.Size=size;f.Position=pos;f.BorderSizePixel=0;f.BackgroundColor3=color;f.ZIndex=6;f.Parent=parent;round(f);return f
end
local function label(parent,text,size,pos,fontSize,color)
 local l=Instance.new('TextLabel');l.ZIndex=8;l.BackgroundTransparency=1;l.Size=size;l.Position=pos;l.Text=text;l.TextColor3=color or C.text;l.TextSize=fontSize or 15;l.Font=Enum.Font.Gotham;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local function click(parent,text,size,pos)
 local b=Instance.new('TextButton');b.ZIndex=7;b.Size=size;b.Position=pos;b.Text=text;b.TextColor3=C.text;b.TextSize=15;b.Font=Enum.Font.GothamBold;b.BackgroundColor3=C.card;b.BorderSizePixel=0;b.Parent=parent;round(b,8)
 local stroke=Instance.new('UIStroke');stroke.Color=C.blue;stroke.Transparency=.7;stroke.Parent=b
 return b
end
local main=box(gui,'Main',UDim2.fromOffset(720,470),UDim2.new(.5,-360,.5,-235),C.bg)
-- Sfondo animato: particelle luminose e fasce mobili dietro le pagine.
local ambient=Instance.new('Frame');ambient.Name='AnimatedBackground';ambient.Size=UDim2.new(1,-180,1,-16);ambient.Position=UDim2.fromOffset(174,8);ambient.BackgroundTransparency=1;ambient.ClipsDescendants=true;ambient.ZIndex=1;ambient.Parent=main
local ambientGradient=Instance.new('UIGradient');ambientGradient.Color=ColorSequence.new(Color3.fromRGB(10,17,31),Color3.fromRGB(12,31,54));ambientGradient.Rotation=25
local ambientBase=Instance.new('Frame');ambientBase.Size=UDim2.fromScale(1,1);ambientBase.BackgroundColor3=Color3.fromRGB(13,21,37);ambientBase.BorderSizePixel=0;ambientBase.ZIndex=1;ambientBase.Parent=ambient;ambientGradient.Parent=ambientBase
local animTweens={}
for i=1,17 do
 local dot=Instance.new('Frame');dot.Name='MovingLight'..i;dot.BorderSizePixel=0;dot.Size=UDim2.fromOffset(i%4==0 and 7 or 4,i%4==0 and 7 or 4);dot.BackgroundColor3=i%3==0 and Color3.fromRGB(82,203,255) or Color3.fromRGB(43,112,248);dot.BackgroundTransparency=.08;dot.ZIndex=2;dot.Position=UDim2.new(((i*37)%100)/100,0,1.1,0);dot.Parent=ambient
 local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(1,0);corner.Parent=dot
 local duration=5+(i%6)*1.3
 local tw=TweenService:Create(dot,TweenInfo.new(duration,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1,false,(i%8)*.55),{Position=UDim2.new(((i*37+13)%100)/100,0,-.12,0),BackgroundTransparency=.45});tw:Play();table.insert(animTweens,tw)
end
local glow=Instance.new('Frame');glow.Name='MovingGlow';glow.BorderSizePixel=0;glow.BackgroundColor3=Color3.fromRGB(28,82,163);glow.BackgroundTransparency=.55;glow.Size=UDim2.new(.35,0,1,0);glow.Position=UDim2.new(-.4,0,0,0);glow.ZIndex=2;glow.Parent=ambient
local glowGradient=Instance.new('UIGradient');glowGradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.25),NumberSequenceKeypoint.new(1,1)});glowGradient.Parent=glow
local glowTween=TweenService:Create(glow,TweenInfo.new(9,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1),{Position=UDim2.new(1.05,0,0,0)});glowTween:Play();table.insert(animTweens,glowTween)
local pulse=Instance.new('Frame');pulse.Name='PulseLine';pulse.BorderSizePixel=0;pulse.BackgroundColor3=Color3.fromRGB(30,170,255);pulse.BackgroundTransparency=.2;pulse.Size=UDim2.new(.75,0,0,2);pulse.Position=UDim2.new(-.8,0,.6,0);pulse.ZIndex=3;pulse.Parent=ambient
local pulseGradient=Instance.new('UIGradient');pulseGradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1)});pulseGradient.Parent=pulse
local pulseTween=TweenService:Create(pulse,TweenInfo.new(6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1),{Position=UDim2.new(1.05,0,.25,0)});pulseTween:Play();table.insert(animTweens,pulseTween)
local sidebar=box(main,'Sidebar',UDim2.new(0,172,1,0),UDim2.new(),C.side);sidebar.ZIndex=5
local title=label(sidebar,'NEXUS',UDim2.fromOffset(145,35),UDim2.fromOffset(20,22),26,C.blue);title.Font=Enum.Font.GothamBold
label(sidebar,'HUB  /  V4 PRO',UDim2.fromOffset(145,22),UDim2.fromOffset(21,59),12,C.muted)
local content=box(main,'Content',UDim2.new(1,-192,1,-35),UDim2.fromOffset(182,18),C.bg);content.BackgroundTransparency=.88;content.ZIndex=3
local pages={};local nav={};local current='Home'
local function page(name)
 local f=Instance.new('ScrollingFrame');f.Name=name;f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.ScrollBarThickness=3;f.ScrollBarImageColor3=C.blue;f.CanvasSize=UDim2.new();f.AutomaticCanvasSize=Enum.AutomaticSize.Y;f.Visible=false;f.ZIndex=5;f.Parent=content
 local layout=Instance.new('UIListLayout');layout.Padding=UDim.new(0,10);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=f
 local pad=Instance.new('UIPadding');pad.PaddingTop=UDim.new(0,8);pad.PaddingLeft=UDim.new(0,8);pad.PaddingRight=UDim.new(0,10);pad.PaddingBottom=UDim.new(0,12);pad.Parent=f
 pages[name]=f;return f
end
local function section(parent,titleText)
 local t=label(parent,titleText,UDim2.new(1,-12,0,30),UDim2.new(),19,C.text);t.Font=Enum.Font.GothamBold;return t
end
local function row(parent,titleText,subtitle,key)
 local f=box(parent,key..'Row',UDim2.new(1,-10,0,60),UDim2.new(),C.card)
 label(f,titleText,UDim2.new(1,-135,0,23),UDim2.fromOffset(14,8),15,C.text)
 label(f,subtitle,UDim2.new(1,-135,0,20),UDim2.fromOffset(14,32),11,C.muted)
 local b=click(f,'',UDim2.fromOffset(95,35),UDim2.new(1,-108,0,12))
 local function refresh()b.Text=state[key] and 'ON' or 'OFF';b.BackgroundColor3=state[key] and C.blue or C.side end
 refresh();b.MouseButton1Click:Connect(function()state[key]=not state[key];refresh();onChange(key,state[key])end)
end
local function stepper(parent,name,key,step,low,high,format)
 local f=box(parent,key..'Row',UDim2.new(1,-10,0,66),UDim2.new(),C.card)
 label(f,name,UDim2.fromOffset(180,25),UDim2.fromOffset(14,8),15,C.text)
 local val=label(f,'',UDim2.fromOffset(130,24),UDim2.fromOffset(14,34),13,C.muted)
 local minus=click(f,'-',UDim2.fromOffset(42,37),UDim2.new(1,-102,0,15));local plus=click(f,'+',UDim2.fromOffset(42,37),UDim2.new(1,-54,0,15))
 local function refresh()val.Text=string.format(format or '%d',state[key])end
 local function change(n)state[key]=math.clamp(math.floor((state[key]+n)*100+.5)/100,low,high);refresh();if key=='Transparency' then main.BackgroundTransparency=state[key] end;onChange(key,state[key])end
 minus.MouseButton1Click:Connect(function()change(-step)end);plus.MouseButton1Click:Connect(function()change(step)end);refresh()
end
local home=page('Home');section(home,'Benvenuto in NEXUS HUB V4')
local info=box(home,'Welcome',UDim2.new(1,-10,0,100),UDim2.new(),C.card)
label(info,'Interfaccia pronta',UDim2.new(1,-28,0,30),UDim2.fromOffset(16,14),19,C.blue)
label(info,'F12 per aprire/chiudere. Trascina il titolo per spostare.',UDim2.new(1,-28,0,40),UDim2.fromOffset(16,48),13,C.muted)
local esp=page('ESP');section(esp,'ESP / Visualizzazione')
row(esp,'ESP','Attivazione generale','ESP');row(esp,'Box','Contorno personaggi','BoxESP');row(esp,'Skeleton','Scheletro R6 / R15','Skeleton');row(esp,'Names','Nomi dei giocatori','Names');row(esp,'Distance','Distanza in stud','Distance');row(esp,'Health','Salute disponibile','Health');row(esp,'Team Check','Filtra i compagni','TeamCheck')
local colorButton=click(esp,'Colore ESP: Red',UDim2.new(1,-10,0,40),UDim2.new())
local colors={'Red','Green','Blue'}
colorButton.MouseButton1Click:Connect(function() local i=table.find(colors,state.Color) or 1;state.Color=colors[i%#colors+1];colorButton.Text='Colore ESP: '..state.Color end)
local aim=page('Aim');section(aim,'Aim / Impostazioni')
row(aim,'Aim','Attivazione generale','Aimbot');stepper(aim,'FOV (pixel)','FOV',25,25,600,'%d px');stepper(aim,'Smoothness','Smooth',.05,.05,1,'%.2f')
local settings=page('Settings');section(settings,'Aspetto e controlli')
stepper(settings,'Trasparenza pannello','Transparency',.1,0,.7,'%.1f')
local reset=click(settings,'Ripristina impostazioni UI',UDim2.new(1,-10,0,45),UDim2.new())
reset.MouseButton1Click:Connect(function()state.Transparency=0;main.BackgroundTransparency=0;onChange('Transparency',0)end)
local names={'Home','ESP','Aim','Settings'}
for i,name in ipairs(names)do
 local b=click(sidebar,name,UDim2.fromOffset(140,43),UDim2.fromOffset(16,115+(i-1)*56));nav[name]=b
 b.MouseButton1Click:Connect(function()
  current=name
  for k,p in pairs(pages)do p.Visible=(k==name)end
  for k,n in pairs(nav)do n.BackgroundColor3=(k==name) and C.blue or C.card;n.TextColor3=C.text end
 end)
end
pages.Home.Visible=true;nav.Home.BackgroundColor3=C.blue
local drag=false;local mouseStart,positionStart
title.Active=true
title.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;mouseStart=i.Position;positionStart=main.Position end end)
UIS.InputChanged:Connect(function(i)if drag and i.UserInputType==Enum.UserInputType.MouseMovement then local d=i.Position-mouseStart;main.Position=UDim2.new(positionStart.X.Scale,positionStart.X.Offset+d.X,positionStart.Y.Scale,positionStart.Y.Offset+d.Y)end end)
UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end end)
local showing=true
UIS.InputBegan:Connect(function(i,processed)
 if processed or i.KeyCode~=Enum.KeyCode.F12 then return end
 showing=not showing
 if showing then main.Visible=true;main.BackgroundTransparency=1;TweenService:Create(main,TweenInfo.new(.22),{BackgroundTransparency=state.Transparency}):Play()
 else local t=TweenService:Create(main,TweenInfo.new(.18),{BackgroundTransparency=1});t:Play();t.Completed:Once(function()if not showing then main.Visible=false end end)end
end)
local RS=game:GetService('RunService')
local me=Players.LocalPlayer
local conns,marks={},{}
local palette={Red=Color3.fromRGB(255,70,70),Green=Color3.fromRGB(70,240,130),Blue=Color3.fromRGB(70,145,255)}
local function eligible(p)
 return p~=me and not(state.TeamCheck and not me.Neutral and not p.Neutral and p.Team==me.Team)
end
local function clear(p)
 local m=marks[p];if not m then return end
 if m.h then m.h:Destroy() end
 if m.g then m.g:Destroy() end
 for _,v in ipairs(m.skeleton or {}) do v:Destroy() end
 marks[p]=nil
end
local r15={{'Head','UpperTorso'},{'UpperTorso','LowerTorso'},{'UpperTorso','LeftUpperArm'},{'LeftUpperArm','LeftLowerArm'},{'LeftLowerArm','LeftHand'},{'UpperTorso','RightUpperArm'},{'RightUpperArm','RightLowerArm'},{'RightLowerArm','RightHand'},{'LowerTorso','LeftUpperLeg'},{'LeftUpperLeg','LeftLowerLeg'},{'LeftLowerLeg','LeftFoot'},{'LowerTorso','RightUpperLeg'},{'RightUpperLeg','RightLowerLeg'},{'RightLowerLeg','RightFoot'}}
local r6={{'Head','Torso'},{'Torso','Left Arm'},{'Torso','Right Arm'},{'Torso','Left Leg'},{'Torso','Right Leg'}}
local function createSkeleton(ch)
 local items,beams,attachments={},{},{}
 local function attach(part)
  if attachments[part] then return attachments[part] end
  local a=Instance.new('Attachment');a.Name='NexusSkeletonPoint';a.Parent=part;attachments[part]=a;table.insert(items,a);return a
 end
 for _,pair in ipairs(ch:FindFirstChild('UpperTorso') and r15 or r6) do
  local a,b=ch:FindFirstChild(pair[1]),ch:FindFirstChild(pair[2])
  if a and b and a:IsA('BasePart') and b:IsA('BasePart') then
   local beam=Instance.new('Beam');beam.Name='NexusSkeletonLine';beam.Attachment0=attach(a);beam.Attachment1=attach(b);beam.FaceCamera=true;beam.Width0=.065;beam.Width1=.065;beam.LightEmission=1;beam.Transparency=NumberSequence.new(0);beam.Parent=ch
   table.insert(items,beam);table.insert(beams,beam)
  end
 end
 return items,beams
end
local function updateESP()
 for _,p in ipairs(Players:GetPlayers()) do
  local ch=p.Character or workspace:FindFirstChild(p.Name)
  local part=ch and (ch:FindFirstChild('Head') or ch:FindFirstChild('HumanoidRootPart') or ch:FindFirstChild('UpperTorso') or ch:FindFirstChild('Torso') or ch:FindFirstChildWhichIsA('BasePart'))
  local hum=ch and ch:FindFirstChildOfClass('Humanoid')
  if not(state.ESP and eligible(p) and part and (not hum or hum.Health>0)) then clear(p)
  else
   local m=marks[p]
   if not m or m.ch~=ch then
    clear(p);m={ch=ch}
    m.h=Instance.new('Highlight');m.h.Adornee=ch;m.h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;m.h.FillTransparency=.8;m.h.Parent=gui
    m.g=Instance.new('BillboardGui');m.g.Adornee=part;m.g.AlwaysOnTop=true;m.g.Size=UDim2.fromOffset(220,70);m.g.StudsOffsetWorldSpace=Vector3.new(0,2.5,0);m.g.Parent=gui
    m.l=Instance.new('TextLabel');m.l.Size=UDim2.fromScale(1,1);m.l.BackgroundTransparency=1;m.l.TextStrokeTransparency=.2;m.l.Font=Enum.Font.GothamBold;m.l.TextSize=14;m.l.TextWrapped=true;m.l.Parent=m.g
    m.skeleton,m.beams=createSkeleton(ch);m.skeletonParts=-1;marks[p]=m
   end
   local count=0
   for _,obj in ipairs(ch:GetChildren()) do if obj:IsA('BasePart') then count=count+1 end end
   if m.skeletonParts~=count then
    for _,item in ipairs(m.skeleton or {}) do item:Destroy() end
    m.skeleton,m.beams=createSkeleton(ch);m.skeletonParts=count
   end
   local col=palette[state.Color] or palette.Red
   m.h.Enabled=state.BoxESP;m.h.FillColor=col;m.h.OutlineColor=col;m.l.TextColor3=col
   for _,beam in ipairs(m.beams or {}) do beam.Enabled=state.Skeleton;beam.Color=ColorSequence.new(col) end
   local info={}
   if state.Names then table.insert(info,p.DisplayName) end
   local root=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
   if state.Distance and root then table.insert(info,math.floor((part.Position-root.Position).Magnitude)..' studs') end
   if state.Health and hum then table.insert(info,'HP '..math.ceil(hum.Health)..'/'..math.ceil(hum.MaxHealth)) end
   m.g.Enabled=#info>0;m.l.Text=table.concat(info,' | ')
  end
 end
end
local elapsed=0
table.insert(conns,RS.Heartbeat:Connect(function(dt)elapsed=elapsed+dt;if elapsed>=.2 then elapsed=0;updateESP() end end))
table.insert(conns,Players.PlayerRemoving:Connect(clear))
local aimHeld=false;local lockedHead=nil
table.insert(conns,UIS.InputBegan:Connect(function(i,processed)
 if not processed and i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=true end
end))
table.insert(conns,UIS.InputEnded:Connect(function(i)
 if i.UserInputType==Enum.UserInputType.MouseButton2 then aimHeld=false;lockedHead=nil end
end))
local function nearest(camera)
 local center=camera.ViewportSize/2;local best,dist=nil,state.FOV
 for _,p in ipairs(Players:GetPlayers()) do
  if eligible(p) then
   local ch=p.Character or workspace:FindFirstChild(p.Name)
   local head=ch and ch:FindFirstChild('Head')
   local hum=ch and ch:FindFirstChildOfClass('Humanoid')
   if head and head:IsA('BasePart') and (not hum or hum.Health>0) then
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
local renderName='NexusHubV4Aim'
RS:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,function()
 if not(state.Aimbot and aimHeld) then return end
 local cam=workspace.CurrentCamera;if not cam then return end
 if lockedHead and (not lockedHead.Parent or not lockedHead:IsDescendantOf(workspace)) then lockedHead=nil end
 if not lockedHead then lockedHead=nearest(cam) end
 if lockedHead then
  local desired=CFrame.lookAt(cam.CFrame.Position,lockedHead.Position)
  cam.CFrame=cam.CFrame:Lerp(desired,math.clamp(state.Smooth,0,1))
 end
end)
_G.NexusCleanup=function()
 RS:UnbindFromRenderStep(renderName)
 for _,c in ipairs(conns) do c:Disconnect() end
 for _,tw in ipairs(animTweens) do tw:Cancel() end
 for p in pairs(marks) do clear(p) end
 gui:Destroy()
end
print('NEXUS HUB V4.2 PRO UI FIX READY')
return state


