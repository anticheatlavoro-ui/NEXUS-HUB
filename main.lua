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
local S={Aim=false,VisibleCheck=true,FOV=180,Smooth=.25,Particles=true,ESP=false,Skeleton=false,Names=true,Distance=true,Health=true,BoxESP=true}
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
local esp=page('ESP')
text(esp,'ESP / Test autorizzati',UDim2.new(),UDim2.new(1,-10,0,35),19).LayoutOrder=0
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
local function espToggle(key,caption,order)
 local row=card(esp,56,order)
 text(row,caption,UDim2.fromOffset(14,0),UDim2.new(1,-140,1,0),15)
 local b=button(row,'',UDim2.new(1,-111,.5,-18),UDim2.fromOffset(95,36))
 local function refresh()
  b.Text=S[key] and 'ON' or 'OFF'
  b.BackgroundColor3=S[key] and Color3.fromRGB(38,117,233) or Color3.fromRGB(53,65,85)
 end
 listen(b.MouseButton1Click:Connect(function()S[key]=not S[key];refresh()end))
 refresh()
end
for i,item in ipairs({{'ESP','ESP'},{'Box','BoxESP'},{'Skeleton','Skeleton'},{'Names','Names'},{'Distance','Distance'},{'Health','Health'}}) do
 espToggle(item[2],item[1],i)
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
for i,name in ipairs({'Home','ESP','Aim','Diagnostica'}) do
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
-- Visual debugging for opted-in test participants only.
local marks={}
local function clearMark(player)
 local m=marks[player]
 if not m then return end
 for _,obj in ipairs(m.objects) do if obj.Parent then obj:Destroy() end end
 marks[player]=nil
end
local function createSkeleton(model,m)
 local joints=0
 for _,joint in ipairs(model:GetDescendants()) do
  if joint:IsA('Motor6D') and joint.Part0 and joint.Part1 then
   local a=new('Attachment',joint.Part0,{Name='NexusDebugJoint0',CFrame=joint.C0})
   local b=new('Attachment',joint.Part1,{Name='NexusDebugJoint1',CFrame=joint.C1})
   local beam=new('Beam',model,{Name='NexusDebugBone',Attachment0=a,Attachment1=b,FaceCamera=true,Width0=.09,Width1=.09,Color=ColorSequence.new(Color3.fromRGB(70,180,255))})
   table.insert(m.objects,a);table.insert(m.objects,b);table.insert(m.objects,beam)
   table.insert(m.beams,beam)
   joints+=1
  end
 end
 m.jointCount=joints
end
local function updateESP()
 for _,player in ipairs(Players:GetPlayers()) do
  if player~=me then
   local model=player.Character
   local hum=model and model:FindFirstChildOfClass('Humanoid')
   local head=model and model:FindFirstChild('Head')
   local valid=S.ESP and player:GetAttribute('NexusDebugOptIn')==true
    and model and model:IsDescendantOf(workspace) and head and head:IsA('BasePart')
    and hum and hum.Health>0
   if not valid then
    clearMark(player)
   else
    local m=marks[player]
    if not m or m.model~=model then
     clearMark(player)
     m={model=model,objects={},beams={}}
     m.highlight=new('Highlight',model,{Adornee=model,FillColor=Color3.fromRGB(70,180,255),OutlineColor=Color3.fromRGB(70,180,255),FillTransparency=.8,DepthMode=Enum.HighlightDepthMode.Occluded})
     table.insert(m.objects,m.highlight)
     m.billboard=new('BillboardGui',gui,{Adornee=head,Size=UDim2.fromOffset(220,65),StudsOffsetWorldSpace=Vector3.new(0,2.5,0),AlwaysOnTop=false})
     table.insert(m.objects,m.billboard)
     m.label=new('TextLabel',m.billboard,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,TextColor3=Color3.fromRGB(90,190,255),TextSize=14,Font=Enum.Font.GothamBold,TextStrokeTransparency=.2})
     createSkeleton(model,m)
     marks[player]=m
    end
    m.highlight.Enabled=S.BoxESP
    for _,beam in ipairs(m.beams) do beam.Enabled=S.Skeleton end
    local parts={}
    if S.Names then table.insert(parts,player.DisplayName) end
    if S.Health then table.insert(parts,'HP '..math.ceil(hum.Health)) end
    if S.Distance then
     local root=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
     if root then table.insert(parts,math.floor((root.Position-head.Position).Magnitude)..' studs') end
    end
    m.label.Text=table.concat(parts,' | ')
    m.billboard.Enabled=#parts>0
   end
  end
 end
 for player in pairs(marks) do if player.Parent~=Players then clearMark(player) end end
end
listen(Players.PlayerRemoving:Connect(clearMark))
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
 local ok,err=pcall(updateESP)
 if not ok then warn('NEXUS ESP debug:',err) end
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
 for player in pairs(marks) do clearMark(player) end
 for _,c in ipairs(conns) do if c.Connected then c:Disconnect() end end
 for _,t in ipairs(tw) do t:Cancel() end
 gui:Destroy()
end
print('NEXUS SAFE TRAINING VISIBLE CHECK READY')
