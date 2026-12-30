-- NEXUS HUB | Premium diagnostics for a Roblox experience you control
-- Client-side developer UI. No exploit, opponent tracking or aim assistance.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RS = game:GetService('RunService')
local TS = game:GetService('TweenService')
local me = Players.LocalPlayer
if not me then return end
local pg = me:WaitForChild('PlayerGui')
if _G.NexusCleanup then pcall(_G.NexusCleanup) end
local previous = pg:FindFirstChild('NEXUS_DEV_GUI')
if previous then previous:Destroy() end
local connections, tweens, skeletonItems = {}, {}, {}
local active = true
local settings = {Particles=true, Skeleton=false, Transparency=0.08}
local function listen(c) table.insert(connections,c); return c end
local function round(obj, radius)
 local c = Instance.new('UICorner'); c.CornerRadius=UDim.new(0,radius or 9); c.Parent=obj
end
local function make(class,parent,props)
 local obj=Instance.new(class)
 for k,v in pairs(props) do obj[k]=v end
 obj.Parent=parent
 return obj
end
local gui=make('ScreenGui',pg,{Name='NEXUS_DEV_GUI',ResetOnSpawn=false,DisplayOrder=80,ZIndexBehavior=Enum.ZIndexBehavior.Global})
local main=make('Frame',gui,{Name='Main',Size=UDim2.fromOffset(720,470),Position=UDim2.new(.5,-360,.5,-235),BackgroundColor3=Color3.fromRGB(10,15,28),BorderSizePixel=0,ClipsDescendants=true})
round(main,14)
local background=make('Frame',main,{Size=UDim2.new(1,-172,1,0),Position=UDim2.fromOffset(172,0),BackgroundColor3=Color3.fromRGB(13,25,45),BorderSizePixel=0,ClipsDescendants=true})
local dots={}
for i=1,20 do
 local dot=make('Frame',background,{Size=UDim2.fromOffset(4,4),Position=UDim2.new((i*37%100)/100,0,1,0),BackgroundColor3=Color3.fromRGB(48,146,240),BorderSizePixel=0,BackgroundTransparency=.25})
 round(dot,5); table.insert(dots,dot)
 local tw=TS:Create(dot,TweenInfo.new(5+i%6,Enum.EasingStyle.Linear,Enum.EasingDirection.Out,-1,false,i%7*.3),{Position=UDim2.new((i*43%100)/100,0,-.1,0),BackgroundTransparency=.8})
 tw:Play(); table.insert(tweens,tw)
end
local sidebar=make('Frame',main,{Size=UDim2.new(0,172,1,0),BackgroundColor3=Color3.fromRGB(16,26,45),BorderSizePixel=0,ZIndex=10})
local function label(parent,value,size,pos,fontSize)
 return make('TextLabel',parent,{Text=value,Size=size,Position=pos,BackgroundTransparency=1,TextColor3=Color3.fromRGB(229,239,255),Font=Enum.Font.Gotham,TextSize=fontSize or 14,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})
end
local title=label(sidebar,'NEXUS',UDim2.fromOffset(145,42),UDim2.fromOffset(20,22),26)
title.Font=Enum.Font.GothamBold
label(sidebar,'DEV / DIAGNOSTICA',UDim2.fromOffset(150,24),UDim2.fromOffset(20,63),11)
local panel=make('Frame',main,{Position=UDim2.fromOffset(182,15),Size=UDim2.new(1,-195,1,-30),BackgroundColor3=Color3.fromRGB(19,30,49),BackgroundTransparency=settings.Transparency,BorderSizePixel=0,ZIndex=11})
round(panel,12)
local stroke=make('UIStroke',panel,{Color=Color3.fromRGB(60,135,240),Transparency=.7,Thickness=1})
local pages,nav={},{}
local function page(name)
 local p=make('ScrollingFrame',panel,{Name=name,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,Visible=false,ZIndex=12})
 make('UIListLayout',p,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
 make('UIPadding',p,{PaddingTop=UDim.new(0,15),PaddingLeft=UDim.new(0,13),PaddingRight=UDim.new(0,14),PaddingBottom=UDim.new(0,15)})
 pages[name]=p;return p
end
local function card(parent,height,order)
 local f=make('Frame',parent,{Size=UDim2.new(1,-8,0,height),BackgroundColor3=Color3.fromRGB(27,41,65),BorderSizePixel=0,LayoutOrder=order or 1,ZIndex=13})
 round(f,10);return f
end
local function button(parent,value,pos,size)
 local b=make('TextButton',parent,{Text=value,Position=pos,Size=size,BackgroundColor3=Color3.fromRGB(37,74,137),TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=14,BorderSizePixel=0,ZIndex=18})
 round(b,9);return b
end
local function header(p,value)
 local t=label(p,value,UDim2.new(1,-10,0,32),UDim2.new(),19);t.LayoutOrder=0;t.Font=Enum.Font.GothamBold
end
local home=page('Home');header(home,'NEXUS | Developer Tools')
local welcome=card(home,115,1)
label(welcome,'Menu Premium animato',UDim2.new(1,-25,0,35),UDim2.fromOffset(15,15),18)
label(welcome,'F12: mostra/nascondi | Trascina il titolo',UDim2.new(1,-25,0,30),UDim2.fromOffset(15,57),13)
local diag=page('Diagnostica');header(diag,'Stato dei personaggi')
local summary=card(diag,70,1)
local summaryText=label(summary,'Caricamento...',UDim2.new(1,-20,1,-12),UDim2.fromOffset(10,6),13)
summaryText.TextYAlignment=Enum.TextYAlignment.Top
local detail=card(diag,260,2)
local details=make('ScrollingFrame',detail,{Size=UDim2.new(1,-16,1,-16),Position=UDim2.fromOffset(8,8),BackgroundTransparency=1,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,ZIndex=15})
make('UIListLayout',details,{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder})
local opts=page('Impostazioni');header(opts,'Impostazioni')
local function toggle(key,caption,order)
 local row=card(opts,60,order)
 label(row,caption,UDim2.new(1,-145,1,0),UDim2.fromOffset(15,0),15)
 local b=button(row,'',UDim2.new(1,-112,.5,-18),UDim2.fromOffset(95,36))
 local function sync()
  b.Text=settings[key] and 'ON' or 'OFF'
  b.BackgroundColor3=settings[key] and Color3.fromRGB(42,119,231) or Color3.fromRGB(62,74,93)
 end
 sync()
 listen(b.MouseButton1Click:Connect(function() settings[key]=not settings[key];sync() end))
end
toggle('Particles','Particelle animate',1)
toggle('Skeleton','Scheletro del mio avatar',2)
local row=card(opts,66,3)
label(row,'Trasparenza',UDim2.fromOffset(200,30),UDim2.fromOffset(15,3),15)
local value=label(row,'',UDim2.fromOffset(130,24),UDim2.fromOffset(15,35),13)
local minus=button(row,'-',UDim2.new(1,-105,0,16),UDim2.fromOffset(40,34))
local plus=button(row,'+',UDim2.new(1,-55,0,16),UDim2.fromOffset(40,34))
local function refreshTransparency()
 value.Text=string.format('%.1f',settings.Transparency)
 panel.BackgroundTransparency=settings.Transparency
end
listen(minus.MouseButton1Click:Connect(function()settings.Transparency=math.max(0,math.floor((settings.Transparency-.1)*10+.5)/10);refreshTransparency()end))
listen(plus.MouseButton1Click:Connect(function()settings.Transparency=math.min(.7,math.floor((settings.Transparency+.1)*10+.5)/10);refreshTransparency()end))
refreshTransparency()
local tabs={'Home','Diagnostica','Impostazioni'}
local function selectPage(name)
 for n,p in pairs(pages) do p.Visible=(n==name) end
 for n,b in pairs(nav) do b.BackgroundColor3=(n==name) and Color3.fromRGB(39,111,225) or Color3.fromRGB(31,47,76) end
end
for i,name in ipairs(tabs) do
 local b=button(sidebar,name,UDim2.fromOffset(16,119+(i-1)*57),UDim2.fromOffset(140,43));nav[name]=b
 listen(b.MouseButton1Click:Connect(function()selectPage(name)end))
end
selectPage('Home')
local dragging,startInput,startPosition=false,nil,nil
listen(title.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true;startInput=input.Position;startPosition=main.Position end
end))
listen(UIS.InputChanged:Connect(function(input)
 if dragging and input.UserInputType==Enum.UserInputType.MouseMovement then
  local d=input.Position-startInput
  main.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+d.X,startPosition.Y.Scale,startPosition.Y.Offset+d.Y)
 end
end))
listen(UIS.InputEnded:Connect(function(input)if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end))
local visible=true
listen(UIS.InputBegan:Connect(function(input,processed)
 if not processed and input.KeyCode==Enum.KeyCode.F12 then
  visible=not visible;main.Visible=visible
 end
end))
local function clearSkeleton()
 for _,item in ipairs(skeletonItems) do if item.Parent then item:Destroy() end end
 table.clear(skeletonItems)
end
local skeletonCharacter=nil
local function buildSelfSkeleton(ch)
 clearSkeleton()
 local humanoid=ch:FindFirstChildOfClass('Humanoid')
 if not humanoid then return end
 -- Uses existing Motor6D joints rather than assuming an R6 or R15 part list.
 for _,joint in ipairs(ch:GetDescendants()) do
  if joint:IsA('Motor6D') and joint.Part0 and joint.Part1 then
   local a=make('Attachment',joint.Part0,{Name='NexusDebugA',CFrame=joint.C0})
   local b=make('Attachment',joint.Part1,{Name='NexusDebugB',CFrame=joint.C1})
   local beam=make('Beam',ch,{Name='NexusDebugBone',Attachment0=a,Attachment1=b,FaceCamera=true,Width0=.06,Width1=.06,Color=ColorSequence.new(Color3.fromRGB(80,190,255))})
   table.insert(skeletonItems,a);table.insert(skeletonItems,b);table.insert(skeletonItems,beam)
  end
 end
end
local elapsed=0
listen(RS.Heartbeat:Connect(function(dt)
 if not active then return end
 elapsed+=dt
 if elapsed<.5 then return end
 elapsed=0
 for _,dot in ipairs(dots) do dot.Visible=settings.Particles end
 local ch=me.Character
 if not settings.Skeleton or not ch then
  if skeletonCharacter then clearSkeleton();skeletonCharacter=nil end
 elseif skeletonCharacter~=ch then
  buildSelfSkeleton(ch);skeletonCharacter=ch
 end
 for _,child in ipairs(details:GetChildren()) do if child:IsA('TextLabel') then child:Destroy() end end
 local total,models,heads,humanoids=0,0,0,0
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me then
   total+=1
   local model=p.Character
   local state='READY'
   if not model then state='CHARACTER_MISSING'
   elseif not model:IsDescendantOf(workspace) then state='NOT_IN_WORKSPACE'
   else
    models+=1
    if model:FindFirstChild('Head') then heads+=1 else state='HEAD_MISSING' end
    if model:FindFirstChildOfClass('Humanoid') then humanoids+=1 else state=state..' / HUMANOID_MISSING' end
   end
   local item=label(details,p.DisplayName..' (@'..p.Name..') : '..state,UDim2.new(1,-10,0,26),UDim2.new(),12)
   item.LayoutOrder=total
  end
 end
 summaryText.Text=string.format('Giocatori: %d | Modelli: %d\nTeste: %d | Humanoid: %d',total,models,heads,humanoids)
end))
_G.NexusCleanup=function()
 if not active then return end
 active=false
 clearSkeleton()
 for _,c in ipairs(connections) do if c.Connected then c:Disconnect() end end
 for _,tw in ipairs(tweens) do tw:Cancel() end
 gui:Destroy()
end
print('NEXUS DEV PREMIUM READY')
