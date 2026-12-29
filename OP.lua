local library = {}
local utility = {}
local shared = {
drawings = {},
connections = {},
hidden_connections = {},
pointers = {},
theme = {
inline = Color3.fromRGB(6, 6, 6),
dark = Color3.fromRGB(24, 24, 24),
text = Color3.fromRGB(255, 255, 255),
section = Color3.fromRGB(150, 150, 150),
accent = Color3.fromRGB(0, 102, 255)
},
accents = {},
moveKeys = {
["Movement"] = {
["T"] = "Up",
["G"] = "Down"
},
["Action"] = {
["Return"] = "Enter",
["F"] = "Left",
["H"] = "Right"
}
},
allowedKeyCodes = {"Q","W","E","R","T","Y","U","I","O","P","A","S","D","F","G","H","J","K","L","Z","X","C","V","B","N","M","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Zero","Insert","Tab","Home","End","LeftAlt","LeftControl","LeftShift","RightAlt","RightControl","RightShift","CapsLock","Return","Up","Down","Left","Right"},
allowedInputTypes = {"MouseButton1","MouseButton2","MouseButton3"},
shortenedInputs = {["MouseButton1"] = "MB1", ["MouseButton2"] = "MB2", ["MouseButton3"] = "MB3", ["Insert"] = "Ins", ["LeftAlt"] = "LAlt", ["LeftControl"] = "LCtrl", ["LeftShift"] = "LShift", ["RightAlt"] = "RAlt", ["RightControl"] = "RCtrl", ["RightShift"] = "RShift", ["CapsLock"] = "Caps"},
colors = {Color3.fromRGB(255, 0, 0), Color3.fromRGB(255, 100, 0), Color3.fromRGB(255, 200, 0), Color3.fromRGB(210, 255, 0), Color3.fromRGB(110, 255, 0), Color3.fromRGB(10, 255, 0), Color3.fromRGB(0, 255, 90), Color3.fromRGB(0, 255, 190), Color3.fromRGB(0, 220, 255), Color3.fromRGB(0, 120, 255), Color3.fromRGB(0, 20, 255), Color3.fromRGB(80, 0, 255), Color3.fromRGB(180, 0, 255), Color3.fromRGB(255, 0, 230), Color3.fromRGB(255, 0, 130), Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0)},
toggleKey = {Enum.KeyCode.RightShift, true}
}
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local plrs = game:GetService("Players")
local ws = game:GetService("Workspace")
local plr = plrs.LocalPlayer
do
function utility:Create(instanceType, instanceProperties)
local instance = Drawing.new(instanceType)
local parent
if instanceProperties["Parent"] or instanceProperties["parent"] then
parent = instanceProperties["Parent"] or instanceProperties["parent"]
instanceProperties["parent"] = nil
instanceProperties["Parent"] = nil
end
for property, value in pairs(instanceProperties) do
if property and value then
if property == "Size" or property == "Size" then
if instanceType == "Text" then
instance.Size = value
else
local xSize = (value.X.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).X) + value.X.Offset
local ySize = (value.Y.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).Y) + value.Y.Offset
instance.Size = Vector2.new(xSize, ySize)
end
elseif property == "Position" or property == "position" then
if instanceType == "Text" then
local xPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).X) + (value.X.Scale * ((typeof(parent.Size) == "number" and parent.TextBounds) or parent.Size).X)) + value.X.Offset
local yPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).Y) + (value.Y.Scale * ((typeof(parent.Size) == "number" and parent.TextBounds) or parent.Size).Y)) + value.Y.Offset
instance.Position = Vector2.new(xPosition, yPosition)
else
local xPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).X) + value.X.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).X) + value.X.Offset
local yPosition = ((((parent and parent.Position) or Vector2.new(0, 0)).Y) + value.Y.Scale * ((parent and parent.Size) or ws.CurrentCamera.ViewportSize).Y) + value.Y.Offset
instance.Position = Vector2.new(xPosition, yPosition)
end
elseif property == "Color" or property == "color" then
if typeof(value) == "string" then
instance["Color"] = shared.theme[value]
if value == "accent" then
shared.accents[#shared.accents + 1] = instance
end
else
instance[property] = value
end
else
instance[property] = value
end
end
end
shared.drawings[#shared.drawings + 1] = instance
return instance
end
function utility:Update(instance, instanceProperty, instanceValue, instanceParent)
if instanceProperty == "Size" or instanceProperty == "Size" then
local xSize = (instanceValue.X.Scale * ((instanceParent and instanceParent.Size) or ws.CurrentCamera.ViewportSize).X) + instanceValue.X.Offset
local ySize = (instanceValue.Y.Scale * ((instanceParent and instanceParent.Size) or ws.CurrentCamera.ViewportSize).Y) + instanceValue.Y.Offset
instance.Size = Vector2.new(xSize, ySize)
elseif instanceProperty == "Position" or instanceProperty == "position" then
local xPosition = ((((instanceParent and instanceParent.Position) or Vector2.new(0, 0)).X) + (instanceValue.X.Scale * ((typeof(instanceParent.Size) == "number" and instanceParent.TextBounds) or instanceParent.Size).X)) + instanceValue.X.Offset
local yPosition = ((((instanceParent and instanceParent.Position) or Vector2.new(0, 0)).Y) + (instanceValue.Y.Scale * ((typeof(instanceParent.Size) == "number" and instanceParent.TextBounds) or instanceParent.Size).Y)) + instanceValue.Y.Offset
instance.Position = Vector2.new(xPosition, yPosition)
elseif instanceProperty == "Color" or instanceProperty == "color" then
if typeof(instanceValue) == "string" then
instance.Color = shared.theme[instanceValue]
if instanceValue == "accent" then
shared.accents[#shared.accents + 1] = instance
else
if table.find(shared.accents, instance) then
table.remove(shared.accents, table.find(shared.accents, instance))
end
end
else
instance.Color = instanceValue
end
end
end
function utility:Connection(connectionType, connectionCallback)
local connection = connectionType:Connect(connectionCallback)
shared.connections[#shared.connections + 1] = connection
return connection
end
function utility:RemoveConnection(connection)
for index, con in pairs(shared.connections) do
if con == connection then
shared.connections[index] = nil
con:Disconnect()
end
end
for index, con in pairs(shared.hidden_connections) do
if con == connection then
shared.hidden_connections[index] = nil
con:Disconnect()
end
end
end
function utility:Lerp(instance, instanceTo, instanceTime)
local currentTime = 0
local currentIndex = {}
local connection
for i,v in pairs(instanceTo) do
currentIndex[i] = instance[i]
end
local function lerp()
for i,v in pairs(instanceTo) do
instance[i] = ((v - currentIndex[i]) * currentTime / instanceTime) + currentIndex[i]
end
end
connection = rs.RenderStepped:Connect(function(delta)
if currentTime < instanceTime then
currentTime = currentTime + delta
lerp()
else
connection:Disconnect()
end
end)
end
function utility:Unload()
for i,v in pairs(shared.drawings) do
v:Remove()
end
for i,v in pairs(shared.connections) do
v:Disconnect()
end
shared.drawings = nil
shared.connections = nil
shared = nil
utility = nil
library = nil
end
function utility:Toggle()
shared.toggleKey[2] = not shared.toggleKey[2]
for index, drawing in pairs(shared.drawings) do
local ok, mt = pcall(getmetatable, drawing)
if ok and mt and mt.__type == "Text" then
utility:Lerp(drawing, {Transparency = shared.toggleKey[2] and 0 or 1}, 0.15)
else
utility:Lerp(drawing, {Transparency = shared.toggleKey[2] and 0 or 1}, 0.25)
end
end
end
function utility:ChangeAccent(accentColor)
shared.theme.accent = accentColor
for index, drawing in pairs(shared.accents) do
drawing.Color = shared.theme.accent
end
end
end
do
function library:Window(windowProperties)
local window = {
current = nil,
currentindex = 1,
content = {},
pages = {}
}
local windowProperties = windowProperties or {}
local windowName = windowProperties.name or windowProperties.Name or "New Window"
function window:Movement(moveAction, moveDirection)
if #window.content == 0 then return end
window.currentindex = math.clamp(window.currentindex, 1, #window.content)
if moveAction == "Movement" then
window.content[window.currentindex]:Turn(false)
if window.content[moveDirection == "Down" and window.currentindex + 1 or window.currentindex - 1] then
window.currentindex = moveDirection == "Down" and window.currentindex + 1 or window.currentindex - 1
else
window.currentindex = moveDirection == "Down" and 1 or #window.content
end
window.content[window.currentindex]:Turn(true)
else
window.content[window.currentindex]:Action(moveDirection)
end
end
function window:ChangeKeys(keyType, moveDirection, newKey)
for i,v in pairs(shared.moveKeys[keyType]) do
if tostring(v) == tostring(moveDirection) then
shared.moveKeys[keyType][i] = nil
shared.moveKeys[keyType][newKey] = moveDirection
end
end
end
local windowFrame = utility:Create("Square", {
Visible = true,
Filled = true,
Thickness = 0,
Color = shared.theme.inline,
Size = UDim2.new(0, 280, 0, 19),
Position = UDim2.new(0, 50, 0, 80)
})
local windowInline = utility:Create("Square", {
Parent = windowFrame,
Visible = true,
Filled = true,
Thickness = 0,
Color = shared.theme.dark,
Size = UDim2.new(1, -2, 1, -4),
Position = UDim2.new(0, 1, 0, 3)
})
local windowAccent = utility:Create("Square", {
Parent = windowFrame,
Visible = true,
Filled = true,
Thickness = 0,
Color = "accent",
Size = UDim2.new(1, 0, 0, 2),
Position = UDim2.new(0, 0, 0, 0)
})
local windowText = utility:Create("Text", {
Parent = windowAccent,
Visible = true,
Text = windowName,
Center = true,
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13,
Position = UDim2.new(0.5, 0, 0, 3)
})
utility:Connection(uis.InputBegan, function(Input)
if shared.toggleKey[2] and Input.KeyCode then
if shared.moveKeys["Movement"][Input.KeyCode.Name] then
window:Movement("Movement", shared.moveKeys["Movement"][Input.KeyCode.Name])
elseif shared.moveKeys["Action"][Input.KeyCode.Name] then
window:Movement("Action", shared.moveKeys["Action"][Input.KeyCode.Name])
end
end
if Input.KeyCode and Input.KeyCode == shared.toggleKey[1] then
utility:Toggle()
end
end)
function window:ChangeName(newName)
windowText.Text = newName
end
function window:Refresh()
window.content = {}
local contentCount = 0
for index, page in pairs(window.pages) do
page:Position(19 + (contentCount * 17))
window.content[#window.content + 1] = page
contentCount = contentCount + 1
if page.open then
for index, section in pairs(page.sections) do
section:Position(19 + (contentCount * 17))
contentCount = contentCount + 1
for index, content in pairs(section.content) do
content:Position(19 + (contentCount * 17))
if not content.noaction then
window.content[#window.content + 1] = content
end
contentCount = contentCount + 1
end
end
end
end
utility:Update(windowFrame, "Size", UDim2.new(0, 280, 0, 23 + (contentCount * 17)))
utility:Update(windowInline, "Size", UDim2.new(1, -2, 1, -4), windowFrame)
window.currentindex = math.clamp(window.currentindex, 1, math.max(#window.content, 1))
end
function window:Page(pageProperties)
local page = {open = false, sections = {}}
local pageProperties = pageProperties or {}
local pageName = pageProperties.name or pageProperties.Name or "New Page"
local pageText = utility:Create("Text", {
Parent = windowFrame,
Visible = true,
Text = "[+] "..pageName,
Outline = true,
Font = 2,
Color = (#window.content == 0 and shared.theme.accent or shared.theme.text),
Size = 13,
Position = UDim2.new(0, 5, 0, 19 + ((#window.content) * 17))
})
function page:Turn(state)
if state then
utility:Update(pageText, "Color", "accent")
else
utility:Update(pageText, "Color", "text")
end
end
function page:Position(yAxis)
utility:Update(page.text, "Position", UDim2.new(0, 5, 0, yAxis), windowFrame)
end
function page:Open(state, externalOpen)
if not externalOpen then
local ind = 0
for index, other_page in pairs(window.pages) do
if other_page == page then
ind = index
else
if other_page.open then
other_page:Open(false, true)
end
end
end
window.currentindex = ind
end
page.open = state
pageText.Text = (page.open and "[-] " or "[+] ") .. pageName
for index, section in pairs(page.sections) do
section:Open(page.open)
end
window:Refresh()
end
function page:Action(action)
if action == "Enter" then
page:Open(not page.open)
elseif action == "Right" and not page.open then
page:Open(true)
elseif action == "Left" and page.open then
page:Open(false)
end
end
function page:Section(sectionProperties)
local section = {content = {}}
local sectionProperties = sectionProperties or {}
local sectionName = sectionProperties.name or sectionProperties.Name or "New Section"
local sectionText = utility:Create("Text", {
Visible = false,
Text = "["..sectionName.."]",
Outline = true,
Font = 2,
Color = shared.theme.section,
Size = 13
})
function section:Open(state)
section.text.Visible = state
for index, content in pairs(section.content) do
content:Open(state)
end
end
function section:Position(yAxis)
utility:Update(section.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function section:Label(labelProperties)
local label = {noaction = true}
local labelProperties = labelProperties or {}
local labelName = labelProperties.name or labelProperties.Name or "New Label"
local labelText = utility:Create("Text", {
Visible = false,
Text = labelName,
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function label:Turn(state)
if state then
utility:Update(label.text, "Color", "accent")
else
utility:Update(label.text, "Color", "text")
end
end
function label:Position(yAxis)
utility:Update(label.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function label:Open(state)
label.text.Visible = state
end
function label:Action(action)
end
label.name = labelName
label.text = labelText
section.content[#section.content + 1] = label
return label
end
function section:Button(buttonProperties)
local button = {}
local buttonProperties = buttonProperties or {}
local buttonName = buttonProperties.name or buttonProperties.Name or "New Toggle"
local buttonCallback = buttonProperties.callback or buttonProperties.Callback or buttonProperties.CallBack or buttonProperties.callBack or function() end
local buttonText = utility:Create("Text", {
Visible = false,
Text = buttonName,
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function button:Turn(state)
if state then
utility:Update(button.text, "Color", "accent")
else
utility:Update(button.text, "Color", "text")
end
end
function button:Position(yAxis)
utility:Update(button.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function button:Open(state)
button.text.Visible = state
end
function button:Action(action)
button.text.Text = "<"..buttonName..">"
buttonCallback()
task.wait(0.2)
button.text.Text = buttonName
end
button.name = buttonName
button.text = buttonText
section.content[#section.content + 1] = button
return button
end
function section:Toggle(toggleProperties)
local toggle = {}
local toggleProperties = toggleProperties or {}
local toggleName = toggleProperties.name or toggleProperties.Name or "New Toggle"
local toggleDefault = toggleProperties.default or toggleProperties.Default or toggleProperties.def or toggleProperties.Def or false
local togglePointer = toggleProperties.pointer or toggleProperties.Pointer or toggleProperties.flag or toggleProperties.Flag or nil
local toggleCallback = toggleProperties.callback or toggleProperties.Callback or toggleProperties.CallBack or toggleProperties.callBack or function() end
local toggleText = utility:Create("Text", {
Visible = false,
Text = toggleName .. " -> " .. (toggleDefault and "ON" or "OFF"),
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function toggle:Turn(state)
if state then
utility:Update(toggle.text, "Color", "accent")
else
utility:Update(toggle.text, "Color", "text")
end
end
function toggle:Position(yAxis)
utility:Update(toggle.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function toggle:Open(state)
toggle.text.Visible = state
end
function toggle:Action(action)
toggle.current = not toggle.current
toggle.text.Text = toggle.name .. " -> " .. (toggle.current and "ON" or "OFF")
toggleCallback(toggle.current)
end
toggle.name = toggleName
toggle.text = toggleText
toggle.current = toggleDefault
section.content[#section.content + 1] = toggle
if togglePointer then
local pointer = {}
function pointer:Get()
return toggle.current
end
function pointer:Set(value)
if typeof(value) == "boolean" then
toggle.current = value
toggle.text.Text = toggle.name .. " -> " .. (toggle.current and "ON" or "OFF")
toggleCallback(toggle.current)
end
end
shared.pointers[togglePointer] = pointer
end
return toggle
end
function section:Slider(sliderProperties)
local slider = {}
local sliderProperties = sliderProperties or {}
local sliderName = sliderProperties.name or sliderProperties.Name or "New Toggle"
local sliderDefault = sliderProperties.default or sliderProperties.Default or sliderProperties.def or sliderProperties.Def or 1
local sliderMax = sliderProperties.max or sliderProperties.Max or sliderProperties.maximum or sliderProperties.Maximum or 10
local sliderMin = sliderProperties.min or sliderProperties.Min or sliderProperties.minimum or sliderProperties.Minimum or 1
local sliderTick = sliderProperties.tick or sliderProperties.Tick or sliderProperties.decimals or sliderProperties.Decimals or 1
local sliderPointer = sliderProperties.pointer or sliderProperties.Pointer or sliderProperties.flag or sliderProperties.Flag or nil
local sliderCallback = sliderProperties.callback or sliderProperties.Callback or sliderProperties.CallBack or sliderProperties.callBack or function() end
local sliderText = utility:Create("Text", {
Visible = false,
Text = sliderName .. " -> " .. "<" .. tostring(sliderDefault) .. "/" .. tostring(sliderMax) .. ">",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function slider:Turn(state)
if state then
utility:Update(slider.text, "Color", "accent")
else
utility:Update(slider.text, "Color", "text")
end
end
function slider:Position(yAxis)
utility:Update(slider.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function slider:Open(state)
slider.text.Visible = state
end
function slider:Action(action)
slider.current = math.clamp(action == "Left" and (slider.current - slider.tick) or (slider.current + slider.tick), slider.min, slider.max)
slider.text.Text = sliderName .. " -> " .. "<" .. tostring(slider.current) .. "/" .. tostring(slider.max) .. ">"
sliderCallback(slider.current)
end
slider.name = sliderName
slider.text = sliderText
slider.current = sliderDefault
slider.max = sliderMax
slider.min = sliderMin
slider.tick = sliderTick
section.content[#section.content + 1] = slider
if sliderPointer then
local pointer = {}
function pointer:Get()
return slider.current
end
function pointer:Set(value)
if typeof(value) == "number" then
slider.current = value
slider.text.Text = sliderName .. " -> " .. "<" .. tostring(slider.current) .. "/" .. tostring(slider.max) .. ">"
sliderCallback(slider.current)
end
end
shared.pointers[sliderPointer] = pointer
end
return slider
end
function section:List(listProperties)
local list = {}
local listProperties = listProperties or {}
local listName = listProperties.name or listProperties.Name or "New Toggle"
local listEnter = listProperties.enter or listProperties.Enter or listProperties.comfirm or listProperties.Comfirm or false
local listDefault = listProperties.default or listProperties.Default or listProperties.def or listProperties.Def or 1
local listOptions = listProperties.options or listProperties.Options or {"Option 1", "Option 2", "Option 3"}
local listPointer = listProperties.pointer or listProperties.Pointer or listProperties.flag or listProperties.Flag or nil
local listCallback = listProperties.callback or listProperties.Callback or listProperties.CallBack or listProperties.callBack or function() end
local listText = utility:Create("Text", {
Visible = false,
Text = listName .. " -> " .. "<" .. tostring(listOptions[listDefault]) .. ">",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function list:Turn(state)
if state then
utility:Update(list.text, "Color", "accent")
else
utility:Update(list.text, "Color", "text")
end
end
function list:Position(yAxis)
utility:Update(list.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function list:Open(state)
list.text.Visible = state
end
function list:Action(action)
if (listEnter and action == "Enter") then
listCallback(list.options[list.current])
else
list.current = ((list.options[action == "Left" and list.current - 1 or list.current + 1]) and (action == "Left" and list.current - 1 or list.current + 1)) or (action == "Left" and #list.options or 1)
list.text.Text = listName .. " -> " .. "<" .. tostring(list.options[list.current]) .. ">"
if not listEnter then
listCallback(list.options[list.current])
end
end
end
if listPointer then
local pointer = {}
function pointer:Get(cfg)
if cfg then
return list.current
else
return list.options[list.current]
end
end
function pointer:Set(value)
if typeof(value) == "number" and list.options[value] then
list.current = value
list.text.Text = listName .. " -> " .. "<" .. tostring(list.options[list.current]) .. ">"
if not listEnter then
listCallback(list.options[list.current])
end
end
end
shared.pointers[listPointer] = pointer
end
list.name = listName
list.text = listText
list.current = listDefault
list.options = listOptions
section.content[#section.content + 1] = list
return list
end
function section:MultiList(multiListProperties)
local multiList = {}
local multiListProperties = multiListProperties or {}
local multiListName = multiListProperties.name or multiListProperties.Name or "New Toggle"
local multiListDefault = multiListProperties.default or multiListProperties.Default or multiListProperties.def or multiListProperties.Def or 1
local multiListOptions = multiListProperties.options or multiListProperties.Options or {{"Option 1", false}, {"Option 2", false}, {"Option 3", false}}
local multiListPointer = multiListProperties.pointer or multiListProperties.Pointer or multiListProperties.flag or multiListProperties.Flag or nil
local multiListCallback = multiListProperties.callback or multiListProperties.Callback or multiListProperties.CallBack or multiListProperties.callBack or function() end
local multiListText = utility:Create("Text", {
Visible = false,
Text = multiListName .. " -> " .. "<" .. (multiListOptions[multiListDefault] and (tostring(multiListOptions[multiListDefault][1]) .. ":" .. ((multiListOptions[multiListDefault][2]) and "ON" or "OFF")) or "Nil") .. ">",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function multiList:Turn(state)
if state then
utility:Update(multiList.text, "Color", "accent")
else
utility:Update(multiList.text, "Color", "text")
end
end
function multiList:Position(yAxis)
utility:Update(multiList.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function multiList:Open(state)
multiList.text.Visible = state
end
function multiList:Action(action)
if action == "Enter" then
multiList.options[multiList.current][2] = not multiList.options[multiList.current][2]
multiList.text.Text = multiList.name .. " -> " .. "<" .. tostring(multiList.options[multiList.current][1]) .. ":" .. (multiList.options[multiList.current][2] and "ON" or "OFF") .. ">"
multiListCallback(multiList.options)
else
multiList.current = ((multiList.options[action == "Left" and multiList.current - 1 or multiList.current + 1]) and (action == "Left" and multiList.current - 1 or multiList.current + 1)) or (action == "Left" and #multiList.options or 1)
multiList.text.Text = multiList.name .. " -> " .. "<" .. tostring(multiList.options[multiList.current][1]) .. ":" .. (multiList.options[multiList.current][2] and "ON" or "OFF") .. ">"
multiListCallback(multiList.options)
end
end
if multiListPointer then
local pointer = {}
function pointer:Get()
return multiList.options
end
function pointer:Set(value)
if typeof(value) == "table" and value[multiList.current] then
multiList.options = value
multiList.text.Text = multiList.name .. " -> " .. "<" .. tostring(multiList.options[multiList.current][1]) .. ":" .. (multiList.options[multiList.current][2] and "ON" or "OFF") .. ">"
multiListCallback(multiList.options)
end
end
shared.pointers[multiListPointer] = pointer
end
multiList.name = multiListName
multiList.text = multiListText
multiList.current = multiListDefault
multiList.options = multiListOptions
section.content[#section.content + 1] = multiList
return multiList
end
function section:PlayerList(playerListProperties)
local playerList = {}
local playerListProperties = playerListProperties or {}
local playerListName = playerListProperties.name or playerListProperties.Name or "New Toggle"
local playerListEnter = playerListProperties.enter or playerListProperties.Enter or playerListProperties.comfirm or playerListProperties.Comfirm or false
local playerListCallback = playerListProperties.callback or playerListProperties.Callback or playerListProperties.CallBack or playerListProperties.callBack or function() end
local playerListOptions = {}
for index, player in pairs(plrs:GetPlayers()) do
if player ~= plr then
playerListOptions[#playerListOptions + 1] = player
end
end
utility:Connection(plrs.PlayerAdded, function(player)
if player ~= plr then
if not table.find(playerList.options, player) then
playerList.options[#playerList.options + 1] = player
end
if #playerList.options == 1 then
playerList.current = 1
playerList.text.Text = playerList.name .. " -> " .. "<" .. tostring(playerList.options[playerList.current].Name) .. ">"
if not playerListEnter then
playerListCallback(tostring(playerList.options[playerList.current]))
end
end
end
end)
utility:Connection(plrs.PlayerRemoving, function(player)
if player ~= plr then
local index = table.find(playerList.options, player)
local current = playerList.current
local current_plr = playerList.options[current]
if index then
table.remove(playerList.options, index)
end
if playerList.current > #playerList.options then
playerList.current = math.max(#playerList.options, 1)
end
if #playerList.options == 0 then
playerList.text.Text = playerList.name .. " -> " .. "<Nil>"
else
local oldCurrent = playerList.current
if index and playerList.options[playerList.current] ~= current_plr and table.find(playerList.options, current_plr) then
playerList.current = table.find(playerList.options, current_plr)
end
playerList.text.Text = playerList.name .. " -> " .. "<" .. tostring(playerList.options[playerList.current].Name) .. ">"
if not playerListEnter then
if oldCurrent ~= playerList.current then
playerListCallback(tostring(playerList.options[playerList.current]))
end
end
end
end
end)
local playerListText = utility:Create("Text", {
Visible = false,
Text = playerListName .. " -> " .. "<" .. (#playerListOptions >= 1 and tostring(playerListOptions[1].Name) or "Nil") .. ">",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function playerList:Turn(state)
if state then
utility:Update(playerList.text, "Color", "accent")
else
utility:Update(playerList.text, "Color", "text")
end
end
function playerList:Position(yAxis)
utility:Update(playerList.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function playerList:Open(state)
playerList.text.Visible = state
end
function playerList:Action(action)
if (playerListEnter and action == "Enter") then
if #playerList.options >= 1 then
playerListCallback(tostring(playerList.options[playerList.current]))
end
else
if #playerList.options >= 1 then
local oldCurrent = playerList.current
playerList.current = ((playerList.options[action == "Left" and playerList.current - 1 or playerList.current + 1]) and (action == "Left" and playerList.current - 1 or playerList.current + 1)) or (action == "Left" and #playerList.options or 1)
playerList.text.Text = playerList.name .. " -> " .. "<" .. tostring(playerList.options[playerList.current].Name) .. ">"
if not playerListEnter then
if oldCurrent ~= playerList.current then
playerListCallback(tostring(playerList.options[playerList.current]))
end
end
end
end
end
playerList.name = playerListName
playerList.text = playerListText
playerList.current = 1
playerList.options = playerListOptions
section.content[#section.content + 1] = playerList
return playerList
end
function section:Keybind(keybindProperties)
local keybind = {}
local keybindProperties = keybindProperties or {}
local keybindName = keybindProperties.name or keybindProperties.Name or "New Toggle"
local keybindDefault = keybindProperties.default or keybindProperties.Default or keybindProperties.def or keybindProperties.Def or Enum.KeyCode.B
local keybindInputs = keybindProperties.inputs or keybindProperties.Inputs or true
local keybindPointer = keybindProperties.pointer or keybindProperties.Pointer or keybindProperties.flag or keybindProperties.Flag or nil
local keybindCallback = keybindProperties.callback or keybindProperties.Callback or keybindProperties.CallBack or keybindProperties.callBack or function() end
function keybind:Shorten(string)
for i,v in pairs(shared.shortenedInputs) do
string = string.gsub(string, i, v)
end
return string
end
function keybind:Change(input)
input = input or "..."
local inputTable = {}
if input.EnumType then
if input.EnumType == Enum.KeyCode or input.EnumType == Enum.UserInputType then
if table.find(shared.allowedKeyCodes, input.Name) or table.find(shared.allowedInputTypes, input.Name) then
inputTable = {input.EnumType == Enum.KeyCode and "KeyCode" or "UserInputType", input.Name}
keybind.current = inputTable
keybind.text.Text = keybindName .. " -> " .. "<" .. (#keybind.current > 0 and keybind:Shorten(keybind.current[2]) or "...") .. ">"
return true
end
end
end
return false
end
local keybindText = utility:Create("Text", {
Visible = false,
Text = keybindName .. " -> " .. "<" .. "..." .. ">",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
function keybind:Turn(state)
if state then
utility:Update(keybind.text, "Color", "accent")
else
utility:Update(keybind.text, "Color", "text")
end
end
function keybind:Position(yAxis)
utility:Update(keybind.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
end
function keybind:Open(state)
keybind.text.Visible = state
end
function keybind:Action(action)
if not keybind.selecting then
keybind.text.Text = keybindName .. " -> " .. "<" .. "..." .. ">"
keybind.selecting = true
local connection
connection = utility:Connection(uis.InputBegan, function(Input)
if connection then
local inputProcessed = keybind:Change(Input.KeyCode.Name ~= "Unknown" and Input.KeyCode or (keybind.inputs and Input.UserInputType))
if inputProcessed then
task.wait()
keybind.selecting = false
utility:RemoveConnection(connection)
keybindCallback(Enum[keybind.current[1]][keybind.current[2]])
end
end
end)
end
end
if keybindPointer then
local pointer = {}
function pointer:Get(cfg)
if cfg then
return keybind.current
else
return Enum[keybind.current[1]][keybind.current[2]]
end
end
function pointer:Set(value)
if typeof(value) == "table" and value[1] and value[2] then
local inputProcessed = keybind:Change(Enum[value[1]][value[2]])
if inputProcessed then
keybindCallback(Enum[keybind.current[1]][keybind.current[2]])
end
end
end
shared.pointers[keybindPointer] = pointer
end
keybind.name = keybindName
keybind.text = keybindText
keybind.current = {}
keybind.inputs = keybindInputs
keybind.selecting = false
keybind:Change(keybindDefault)
section.content[#section.content + 1] = keybind
return keybind
end
function section:ColorList(colorListProperties)
local colorList = {}
local colorListProperties = colorListProperties or {}
local colorListName = colorListProperties.name or colorListProperties.Name or "New Toggle"
local colorListDefault = colorListProperties.default or colorListProperties.Default or colorListProperties.def or colorListProperties.Def or 1
local colorListPointer = colorListProperties.pointer or colorListProperties.Pointer or colorListProperties.flag or colorListProperties.Flag or nil
local colorListCallback = colorListProperties.callback or colorListProperties.Callback or colorListProperties.CallBack or colorListProperties.callBack or function() end
local colorListText = utility:Create("Text", {
Visible = false,
Text = colorListName .. " -> " .. "<   >",
Outline = true,
Font = 2,
Color = shared.theme.text,
Size = 13
})
local colorListColor = utility:Create("Square", {
Visible = false,
Filled = true,
Thickness = 0,
Color = shared.colors[colorListDefault],
Size = UDim2.new(0, 17, 0, 9),
})
function colorList:Turn(state)
if state then
utility:Update(colorList.text, "Color", "accent")
else
utility:Update(colorList.text, "Color", "text")
end
end
function colorList:Position(yAxis)
utility:Update(colorList.text, "Position", UDim2.new(0, 22, 0, yAxis), windowFrame)
utility:Update(colorList.color, "Position", UDim2.new(0, 22 + colorList.text.TextBounds.X - 26, 0, yAxis + 3), windowFrame)
end
function colorList:Open(state)
colorList.text.Visible = state
colorList.color.Visible = state
end
function colorList:Action(action)
colorList.current = ((colorList.options[action == "Left" and colorList.current - 1 or colorList.current + 1]) and (action == "Left" and colorList.current - 1 or colorList.current + 1)) or (action == "Left" and #colorList.options or 1)
colorList.text.Text = colorListName .. " -> " .. "<   >"
colorList.color.Color = colorList.options[colorList.current]
colorListCallback(colorList.options[colorList.current])
end
if colorListPointer then
local pointer = {}
function pointer:Get(cfg)
if cfg then
return colorList.current
else
return colorList.options[colorList.current]
end
end
function pointer:Set(value)
if typeof(value) == "number" then
colorList.current = value
colorList.text.Text = colorListName .. " -> " .. "<   >"
colorList.color.Color = colorList.options[colorList.current]
colorListCallback(colorList.options[colorList.current])
end
end
shared.pointers[colorListPointer] = pointer
end
colorList.name = colorListName
colorList.text = colorListText
colorList.color = colorListColor
colorList.current = colorListDefault
colorList.options = shared.colors
section.content[#section.content + 1] = colorList
return colorList
end
section.name = sectionName
section.text = sectionText
page.sections[#page.sections + 1] = section
return section
end
page.name = pageName
page.text = pageText
window.pages[#window.pages + 1] = page
window:Refresh()
return page
end
return window
end
end

-- ============================================================
-- [Ryzex] GHOST MENU - Philly Bike Life (placeId 80987343239517)
-- executor: Xeno v1.4.0 | Drawing-only overlay, zero ScreenGui,
-- zero adornee instances, pcall-guarded, IsAdmin gate for tamper.
-- ============================================================
if not Drawing then
    warn("[Ryzex:ghost] executor has no Drawing API")
    return
end
if getgenv().RyzexGhostUnload then pcall(getgenv().RyzexGhostUnload) end

local PlayersSvc = game:GetService("Players")
local RunSvc = game:GetService("RunService")
local UISSvc = game:GetService("UserInputService")
local TweenSvc = game:GetService("TweenService")
local LP = PlayersSvc.LocalPlayer

local State = {
    esp = false, maxDist = 800, espColor = shared.colors[6],
    tracer = true, healthBar = true, showName = true, showDist = true,
    aim = false, aimAlways = false, aimBindType = "UserInputType", aimBindName = "MouseButton2",
    fov = 120, smooth = 12, maxDeg = 5, deadzone = 0.8, pred = 0,
    aimTarget = "Head", wallCheck = false,
    admin = false, origIsAdmin = LP:GetAttribute("IsAdmin"),
    speedOn = false, speed = 24, jumpOn = false, jump = 50,
    infJump = false, fly = false, flySpeed = 90,
    noclip = false, antiVoid = false, collide = {},
    farm = false, farmTP = true, farmRadius = 250, farmDelay = 0.25,
    click = false, clickInterval = 0.06,
    remoteLog = false, logMax = 8,
}

local bin = {}
local function keep(c)
    if c then bin[#bin + 1] = c end
    return c
end

-- ---------- helpers ----------
local function getChar()
    local c = LP.Character
    if not c then return nil end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hrp and hum then return c, hrp, hum end
    return nil
end

-- FFA-safe: only skip when LP really has a non-neutral team
local function isTeammate(p)
    if LP.Team == nil or LP.Neutral then return false end
    return p.Team == LP.Team and p.Neutral ~= true
end

local function applyAdminFlag(on)
    local ok, err = pcall(function()
        LP:SetAttribute("IsAdmin", on and true or nil)
    end)
    if not ok then warn("[Ryzex:ghost] IsAdmin " .. tostring(err)) end
end

local function applyMove()
    local _, _, hum = getChar()
    if not hum then return end
    pcall(function()
        if State.speedOn then
            hum.WalkSpeed = State.speed
            local cm = hum:FindFirstChildOfClass("ControllerManager")
            if cm then cm.BaseMoveSpeed = State.speed end
        end
        if State.jumpOn then
            if hum.UseJumpPower then hum.JumpPower = State.jump else hum.JumpHeight = State.jump end
        end
    end)
end

-- ---------- ESP (Drawing only) ----------
local espPool = {}
local function makeEsp()
    local t = { ok = false }
    local ok, err = pcall(function()
        t.box = Drawing.new("Square")
        t.box.Filled = false
        t.box.Thickness = 1
        t.box.Color = State.espColor
        t.box.Visible = false

        t.hbg = Drawing.new("Square")
        t.hbg.Filled = true
        t.hbg.Thickness = 0
        t.hbg.Color = Color3.fromRGB(12, 12, 12)
        t.hbg.Visible = false

        t.hfill = Drawing.new("Square")
        t.hfill.Filled = true
        t.hfill.Thickness = 0
        t.hfill.Color = Color3.fromRGB(0, 255, 120)
        t.hfill.Visible = false

        t.name = Drawing.new("Text")
        t.name.Size = 13
        t.name.Center = true
        t.name.Outline = true
        t.name.Color = Color3.fromRGB(255, 255, 255)
        t.name.Visible = false

        t.dist = Drawing.new("Text")
        t.dist.Size = 12
        t.dist.Center = true
        t.dist.Outline = true
        t.dist.Color = Color3.fromRGB(200, 200, 200)
        t.dist.Visible = false

        t.tracer = Drawing.new("Line")
        t.tracer.Thickness = 1
        t.tracer.Color = State.espColor
        t.tracer.Visible = false

        t.ok = true
    end)
    if not ok then warn("[Ryzex:esp] " .. tostring(err)) end
    return t
end

local function hideEsp(e)
    pcall(function()
        e.box.Visible = false
        e.hbg.Visible = false
        e.hfill.Visible = false
        e.name.Visible = false
        e.dist.Visible = false
        e.tracer.Visible = false
    end)
end

local function hideAllEsp()
    for _, e in pairs(espPool) do hideEsp(e) end
end

local function renderEsp()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local camPos = cam.CFrame.Position
    local alive = {}

    for _, p in ipairs(PlayersSvc:GetPlayers()) do
        if p ~= LP and not isTeammate(p) then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            if hum and hrp and head and hum.Health > 0 then
                local dist = (hrp.Position - camPos).Magnitude
                if dist <= State.maxDist then
                    local topP, topOn = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.55, 0))
                    local botP, botOn = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.9, 0))
                    if topOn and botOn and topP.Z > 0 and botP.Z > 0 then
                        local e = espPool[p]
                        if not e then
                            e = makeEsp()
                            espPool[p] = e
                        end
                        if e.ok then
                            alive[p] = true
                            local h = math.abs(botP.Y - topP.Y)
                            if h < 10 then h = 10 end
                            local w = h * 0.55
                            local x = topP.X - w * 0.5
                            local y = topP.Y

                            pcall(function()
                                e.box.Size = Vector2.new(w, h)
                                e.box.Position = Vector2.new(x, y)
                                e.box.Color = State.espColor
                                e.box.Visible = true

                                if State.healthBar then
                                    local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                                    e.hbg.Size = Vector2.new(3, h)
                                    e.hbg.Position = Vector2.new(x - 6, y)
                                    e.hbg.Visible = true
                                    e.hfill.Size = Vector2.new(3, h * frac)
                                    e.hfill.Position = Vector2.new(x - 6, y + h * (1 - frac))
                                    e.hfill.Visible = true
                                else
                                    e.hbg.Visible = false
                                    e.hfill.Visible = false
                                end

                                e.name.Text = p.Name
                                e.name.Position = Vector2.new(x + w * 0.5, y - 16)
                                e.name.Visible = State.showName

                                e.dist.Text = string.format("%d studs", math.floor(dist))
                                e.dist.Position = Vector2.new(x + w * 0.5, y + h + 2)
                                e.dist.Visible = State.showDist

                                e.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                                e.tracer.To = Vector2.new(x + w * 0.5, y + h)
                                e.tracer.Color = State.espColor
                                e.tracer.Visible = State.tracer
                            end)
                        end
                    end
                end
            end
        end
    end

    for p, e in pairs(espPool) do
        if not alive[p] then hideEsp(e) end
    end
end

keep(PlayersSvc.PlayerRemoving:Connect(function(p)
    local e = espPool[p]
    if e then
        hideEsp(e)
        pcall(function()
            e.box:Remove(); e.hbg:Remove(); e.hfill:Remove()
            e.name:Remove(); e.dist:Remove(); e.tracer:Remove()
        end)
        espPool[p] = nil
    end
end))

-- ---------- Aim ----------
local fovCircle
local function ensureFov()
    if fovCircle then return fovCircle end
    local ok, obj = pcall(function() return Drawing.new("Circle") end)
    if ok and obj then
        obj.Filled = false
        obj.Thickness = 1
        obj.NumSides = 48
        obj.Color = State.espColor
        obj.Visible = false
        fovCircle = obj
    end
    return fovCircle
end

local function isAimHeld()
    if not State.aim then return false end
    if State.aimAlways then return true end
    local ok, res = pcall(function()
        if State.aimBindType == "UserInputType" then
            return UISSvc:IsMouseButtonPressed(Enum.UserInputType[State.aimBindName])
        end
        return UISSvc:IsKeyDown(Enum.KeyCode[State.aimBindName])
    end)
    return ok and res == true
end

local function rayClear(camPos, part, char)
    if not State.wallCheck then return true end
    local ok, res = pcall(function()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local flt = { char }
        if LP.Character then table.insert(flt, LP.Character) end
        if workspace.CurrentCamera then table.insert(flt, workspace.CurrentCamera) end
        params.FilterDescendantsInstances = flt
        return workspace:Raycast(camPos, part.Position - camPos, params)
    end)
    if not ok then return true end
    return res == nil
end

local function findTarget(cam, vp)
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local camPos = cam.CFrame.Position
    local bestPart, bestOff
    for _, p in ipairs(PlayersSvc:GetPlayers()) do
        if p ~= LP and not isTeammate(p) then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and (char:FindFirstChild(State.aimTarget) or char:FindFirstChild("Head"))
            if hum and part and hum.Health > 0 then
                local pos, on = cam:WorldToViewportPoint(part.Position)
                if on and pos.Z > 0 then
                    local off = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if off <= State.fov and (not bestOff or off < bestOff) then
                        if rayClear(camPos, part, char) then
                            bestOff = off
                            bestPart = part
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

-- cap: never exceed 6 deg/frame, deadzone 0.8 deg -> keeps ClientHealth
-- snaps/lock/body counters at zero
local function onAim(dt)
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local fc = ensureFov()
    if fc then
        fc.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
        fc.Radius = State.fov
        fc.Color = State.espColor
        fc.Visible = State.aim
    end
    if not isAimHeld() then return end
    local part = findTarget(cam, vp)
    if not part then return end

    local camCF = cam.CFrame
    local camPos = camCF.Position
    local targetPos = part.Position
    if State.pred > 0 then
        local okv, vel = pcall(function() return part.AssemblyLinearVelocity end)
        if okv and typeof(vel) == "Vector3" then
            local d = (targetPos - camPos).Magnitude
            targetPos = targetPos + vel * (d / State.pred)
        end
    end

    local look = CFrame.lookAt(camPos, targetPos)
    local curDir = camCF.LookVector
    local desDir = look.LookVector
    local ang = math.deg(math.acos(math.clamp(curDir:Dot(desDir), -1, 1)))
    if ang <= State.deadzone then return end

    local alpha = 1 - math.exp(-State.smooth * dt)
    local newCF = camCF:Lerp(look, alpha)
    local newDir = newCF.LookVector
    local ang2 = math.deg(math.acos(math.clamp(curDir:Dot(newDir), -1, 1)))
    local cap = math.min(State.maxDeg, 6)
    if ang2 > cap and ang2 > 0 then
        newCF = camCF:Lerp(look, cap / ang2)
    end
    cam.CFrame = newCF
end

-- ---------- movement ----------
local function teleportTo(pos)
    local char, hrp, hum = getChar()
    if not hrp or not pos then return end
    pcall(function() if hum then hum.Sit = false end end)
    task.wait(0.05)
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
    pcall(function() hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end)
end

local POI = {
    { name = "Spawn",      pos = Vector3.new(264, 9, 556) },
    { name = "Plaza",      pos = Vector3.new(567, 22, -13) },
    { name = "Market",     pos = Vector3.new(-598, 43, -661) },
    { name = "Bank",       pos = Vector3.new(-492, 71, 151) },
    { name = "Hospital",   pos = Vector3.new(-207, 42, 123) },
    { name = "Armory",     pos = Vector3.new(119, 28, -89) },
    { name = "Cargo",      pos = Vector3.new(895, 20, 505) },
    { name = "Mansion",    pos = Vector3.new(933, 39, -1307) },
    { name = "Warehouses", pos = Vector3.new(993, 20, 1216) },
    { name = "Threads",    pos = Vector3.new(-199, 37, -342) },
    { name = "Apts",       pos = Vector3.new(945, 30, -453) },
}

local function resolvePoi(name, fallback)
    local ok, pos = pcall(function()
        local hd = workspace:FindFirstChild("HoodMap")
        local zone = hd and hd:FindFirstChild(name)
        if zone and zone:IsA("Model") then
            return zone:GetPivot().Position
        end
        return nil
    end)
    if ok and typeof(pos) == "Vector3" then return pos end
    return fallback
end

local function restoreCollide()
    for part in pairs(State.collide) do
        pcall(function()
            if part and part.Parent then part.CanCollide = true end
        end)
    end
    State.collide = {}
end

keep(RunSvc.Stepped:Connect(function()
    if not State.noclip then return end
    local char = LP.Character
    if not char then return end
    for _, v in ipairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            pcall(function()
                if v.CanCollide then
                    State.collide[v] = true
                    v.CanCollide = false
                end
            end)
        end
    end
end))

keep(RunSvc.RenderStepped:Connect(function(dt)
    if not State.fly then return end
    local _, hrp = getChar()
    if not hrp then return end
    local cam = workspace.CurrentCamera
    local dir = Vector3.new(0, 0, 0)
    if cam then
        local cf = cam.CFrame
        if UISSvc:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
        if UISSvc:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
        if UISSvc:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
        if UISSvc:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
    end
    if UISSvc:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UISSvc:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
    pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
    if dir.Magnitude > 0.01 then
        pcall(function()
            hrp.CFrame = hrp.CFrame + dir.Unit * State.flySpeed * dt
        end)
    end
end))

keep(UISSvc.JumpRequest:Connect(function()
    if not State.infJump then return end
    local _, _, hum = getChar()
    if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
end))

keep(LP.CharacterAdded:Connect(function()
    task.wait(0.3)
    State.collide = {}
    applyMove()
end))

-- anti-void + speed reapply loop
task.spawn(function()
    while true do
        task.wait(0.45 + math.random() * 0.2)
        pcall(function()
            if State.speedOn or State.jumpOn then applyMove() end
            if State.antiVoid then
                local _, hrp = getChar()
                if hrp and hrp.Position.Y < -30 then
                    teleportTo(resolvePoi("Spawn", Vector3.new(264, 9, 556)))
                end
            end
        end)
    end
end)

-- ---------- auto farm / prompts ----------
local promptCache = {}
local lastPromptScan = 0

local function promptPos(p)
    local par = p.Parent
    if not par then return nil end
    local ok, pos = pcall(function() return par.Position end)
    if ok and typeof(pos) == "Vector3" then return pos end
    local ok2, wpos = pcall(function() return par.WorldPosition end)
    if ok2 and typeof(wpos) == "Vector3" then return wpos end
    local ok3, piv = pcall(function() return par:GetPivot().Position end)
    if ok3 and typeof(piv) == "Vector3" then return piv end
    return nil
end

local function scanPrompts()
    promptCache = {}
    pcall(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local pos = promptPos(d)
                if pos then
                    promptCache[#promptCache + 1] = { prompt = d, pos = pos }
                end
            end
        end
    end)
    lastPromptScan = os.clock()
    return #promptCache
end

task.spawn(function()
    while true do
        task.wait(State.farmDelay + math.random() * 0.15)
        if State.farm then
            pcall(function()
                local _, hrp = getChar()
                if not hrp then return end
                if os.clock() - lastPromptScan > 4 or #promptCache == 0 then
                    scanPrompts()
                end
                local best, bestD
                for _, entry in ipairs(promptCache) do
                    local pr = entry.prompt
                    if pr and pr.Parent and pr.Enabled then
                        local d = (entry.pos - hrp.Position).Magnitude
                        if d <= State.farmRadius and (not bestD or d < bestD) then
                            bestD = d
                            best = entry
                        end
                    end
                end
                if best then
                    if State.farmTP and bestD > 8 then
                        teleportTo(best.pos)
                        task.wait(0.12 + math.random() * 0.1)
                    end
                    if type(fireproximityprompt) == "function" then
                        pcall(fireproximityprompt, best.prompt)
                    else
                        pcall(function()
                            best.prompt:InputHoldBegin()
                            task.wait(0.2)
                            best.prompt:InputHoldEnd()
                        end)
                    end
                end
            end)
        end
    end
end)

-- ---------- auto click ----------
task.spawn(function()
    while true do
        task.wait(State.clickInterval)
        if State.click then
            pcall(function()
                if type(mouse1click) == "function" then
                    mouse1click()
                else
                    local VIM = game:GetService("VirtualInputManager")
                    VIM:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                    task.wait(0.02)
                    VIM:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                end
            end)
        end
    end
end)

-- ---------- remote logger (incoming, hookfunction only) ----------
-- NOTE: Xeno has no hookmetamethod -> we cannot wrap __namecall.
-- We hook the game's own OnClientEvent closures instead; hooks stay
-- installed as pass-through after toggling off (no recursion risk).
local logLines = {}
local logDrawings = {}
local hookedFns = {}

local function ser(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 40 then return '"' .. string.sub(v, 1, 40) .. '..."' end
        return '"' .. v .. '"'
    elseif t == "number" or t == "boolean" or t == "nil" then
        return tostring(v)
    elseif t == "Instance" then
        local ok, nm = pcall(function() return v.Name end)
        return ok and nm or "Instance"
    elseif t == "table" then
        if depth >= 1 then return "{...}" end
        local parts = {}
        local n = 0
        for k in pairs(v) do
            n = n + 1
            if n > 6 then break end
            parts[#parts + 1] = tostring(k)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return t
end

local function refreshLogDrawings()
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
    local x = vp.X - 470
    for i = 1, State.logMax do
        local d = logDrawings[i]
        if not d then
            local ok, obj = pcall(function() return Drawing.new("Text") end)
            if ok and obj then
                obj.Size = 13
                obj.Color = Color3.fromRGB(0, 255, 180)
                obj.Outline = true
                obj.Visible = false
                obj.Text = ""
                logDrawings[i] = obj
                d = obj
            end
        end
        if d then
            local line = logLines[i]
            d.Visible = State.remoteLog and line ~= nil
            d.Text = line or ""
            d.Position = Vector2.new(x, 130 + (i - 1) * 15)
        end
    end
end

local function pushLog(name, args)
    local parts = {}
    local n = math.min(#args, 5)
    for i = 1, n do
        parts[#parts + 1] = ser(args[i])
    end
    local line = name .. "(" .. table.concat(parts, ", ") .. ")"
    table.insert(logLines, 1, line)
    while #logLines > State.logMax do
        table.remove(logLines)
    end
    refreshLogDrawings()
end

local function attachRemoteLog()
    if type(getconnections) ~= "function" or type(hookfunction) ~= "function" then
        warn("[Ryzex:ghost] executor missing getconnections/hookfunction")
        return
    end
    local rsNode = game:GetService("ReplicatedStorage")
    local count = 0
    local okAll = pcall(function()
        for _, d in ipairs(rsNode:GetDescendants()) do
            if d:IsA("RemoteEvent") and count < 120 then
                local ok, conns = pcall(getconnections, d.OnClientEvent)
                if ok and type(conns) == "table" then
                    for _, c in ipairs(conns) do
                        local fn = c.Function
                        if type(fn) == "function" and not hookedFns[fn] then
                            local okh, old = pcall(hookfunction, fn, newcclosure(function(...)
                                local args = table.pack(...)
                                if State.remoteLog then
                                    pcall(pushLog, d.Name, args)
                                end
                                return old(table.unpack(args, 1, args.n))
                            end))
                            if okh then
                                hookedFns[fn] = true
                                count = count + 1
                            end
                        end
                    end
                end
            end
        end
    end)
    if not okAll then warn("[Ryzex:ghost] remote log hook failed") end
    warn("[Ryzex:ghost] remote log hooks: " .. tostring(count))
end

-- ---------- render binding ----------
pcall(function()
    RunSvc:BindToRenderStep("RyzexGhostAim", Enum.RenderPriority.Camera.Value + 1, onAim)
end)
pcall(function()
    RunSvc:BindToRenderStep("RyzexGhostEsp", Enum.RenderPriority.Camera.Value + 2, function()
        if State.esp then pcall(renderEsp) end
    end)
end)

-- ---------- menu ----------
local window = library:Window({ Name = "Ryzex Ghost" })

-- ESP page
local espPage = window:Page({ Name = "ESP" })
local espSec = espPage:Section({ Name = "Overlay" })
espSec:Toggle({ Name = "ESP", Default = false, Pointer = "espOn", Callback = function(on)
    State.esp = on
    if not on then hideAllEsp() end
end })
espSec:Toggle({ Name = "Tracer", Default = true, Callback = function(on) State.tracer = on; if not on then hideAllEsp() end end })
espSec:Toggle({ Name = "Health Bar", Default = true, Callback = function(on) State.healthBar = on; if not on then hideAllEsp() end end })
espSec:Toggle({ Name = "Name", Default = true, Callback = function(on) State.showName = on; if not on then hideAllEsp() end end })
espSec:Toggle({ Name = "Distance", Default = true, Callback = function(on) State.showDist = on; if not on then hideAllEsp() end end })
espSec:Slider({ Name = "Max Dist", Default = 800, Min = 100, Max = 3000, Tick = 50, Callback = function(v) State.maxDist = v end })
espSec:ColorList({ Name = "ESP Color", Default = 6, Callback = function(c) State.espColor = c end })
espSec:Label({ Name = "Drawing only - no Highlight / BillboardGui" })

-- AIM page
local aimPage = window:Page({ Name = "AIM" })
local aimSec = aimPage:Section({ Name = "Aimbot" })
local aimBind
aimBind = aimSec:Keybind({ Name = "Aim Hold", Default = Enum.UserInputType.MouseButton2, Callback = function(k)
    local cur = aimBind.current
    if cur and cur[1] and cur[2] then
        State.aimBindType = cur[1]
        State.aimBindName = cur[2]
    end
end })
do
    local cur = aimBind.current
    if cur and cur[1] and cur[2] then
        State.aimBindType = cur[1]
        State.aimBindName = cur[2]
    end
end
aimSec:Toggle({ Name = "Aimbot", Default = false, Callback = function(on) State.aim = on end })
aimSec:Toggle({ Name = "Aim Always", Default = false, Callback = function(on) State.aimAlways = on end })
aimSec:Slider({ Name = "FOV", Default = 120, Min = 20, Max = 600, Tick = 10, Callback = function(v) State.fov = v end })
aimSec:Slider({ Name = "Smooth", Default = 12, Min = 1, Max = 30, Tick = 1, Callback = function(v) State.smooth = v end })
aimSec:Slider({ Name = "Max Deg", Default = 5, Min = 1, Max = 6, Tick = 1, Callback = function(v) State.maxDeg = v end })
aimSec:Slider({ Name = "Deadzone", Default = 0.8, Min = 0.2, Max = 2.0, Tick = 0.2, Callback = function(v) State.deadzone = v end })
aimSec:List({ Name = "Target", Options = { "Head", "HumanoidRootPart" }, Default = 1, Callback = function(o) State.aimTarget = o end })
aimSec:Slider({ Name = "Predict", Default = 0, Min = 0, Max = 3000, Tick = 100, Callback = function(v) State.pred = v end })
aimSec:Toggle({ Name = "Wall Check", Default = false, Callback = function(on) State.wallCheck = on end })
aimSec:Label({ Name = "Max Deg cap = 6 | deadzone 0.8 = AC-safe" })

-- MOVE page
local movePage = window:Page({ Name = "MOVE" })
local moveSec = movePage:Section({ Name = "Movement" })
moveSec:Toggle({ Name = "IsAdmin Patch", Default = false, Callback = function(on)
    State.admin = on
    applyAdminFlag(on)
end })
moveSec:Toggle({ Name = "Speed", Default = false, Callback = function(on)
    State.speedOn = on
    applyMove()
end })
moveSec:Slider({ Name = "Speed Value", Default = 24, Min = 16, Max = 120, Tick = 2, Callback = function(v)
    State.speed = v
    applyMove()
end })
moveSec:Toggle({ Name = "Jump Boost", Default = false, Callback = function(on)
    State.jumpOn = on
    if not on then
        local _, _, hum = getChar()
        if hum then pcall(function()
            if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
        end) end
    end
    applyMove()
end })
moveSec:Slider({ Name = "Jump Value", Default = 50, Min = 50, Max = 400, Tick = 10, Callback = function(v)
    State.jump = v
    applyMove()
end })
moveSec:Toggle({ Name = "Infinite Jump", Default = false, Callback = function(on) State.infJump = on end })
moveSec:Toggle({ Name = "Fly (CFrame)", Default = false, Callback = function(on) State.fly = on end })
moveSec:Slider({ Name = "Fly Speed", Default = 90, Min = 20, Max = 300, Tick = 10, Callback = function(v) State.flySpeed = v end })
moveSec:Toggle({ Name = "Noclip", Default = false, Callback = function(on)
    State.noclip = on
    if not on then restoreCollide() end
end })
moveSec:Toggle({ Name = "Anti Void", Default = false, Callback = function(on) State.antiVoid = on end })

local tpSec = movePage:Section({ Name = "Teleport" })
local poiList
poiList = tpSec:List({ Name = "POI", Options = { "Spawn", "Plaza", "Market", "Bank", "Hospital", "Armory", "Cargo", "Mansion", "Warehouses", "Threads", "Apts" }, Default = 1 })
tpSec:Button({ Name = "TP POI", Callback = function()
    local name = poiList.options[poiList.current]
    for _, item in ipairs(POI) do
        if item.name == name then
            teleportTo(resolvePoi(name, item.pos))
            return
        end
    end
end })
tpSec:Button({ Name = "TP Spawn", Callback = function()
    teleportTo(resolvePoi("Spawn", Vector3.new(264, 9, 556)))
end })
tpSec:Button({ Name = "TP Cursor", Callback = function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local ok, res = pcall(function()
        local m = UISSvc:GetMouseLocation()
        local ray = cam:ViewportPointToRay(m.X, m.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local flt = { cam }
        if LP.Character then table.insert(flt, LP.Character) end
        params.FilterDescendantsInstances = flt
        return workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
    end)
    if ok and res then teleportTo(res.Position) end
end })

-- FARM page
local farmPage = window:Page({ Name = "FARM" })
local farmSec = farmPage:Section({ Name = "Auto" })
farmSec:Toggle({ Name = "Auto Farm", Default = false, Callback = function(on) State.farm = on end })
farmSec:Toggle({ Name = "TP To Prompt", Default = true, Callback = function(on) State.farmTP = on end })
farmSec:Slider({ Name = "Farm Radius", Default = 250, Min = 20, Max = 2000, Tick = 20, Callback = function(v) State.farmRadius = v end })
farmSec:Slider({ Name = "Farm Delay", Default = 0.25, Min = 0.15, Max = 2.0, Tick = 0.05, Callback = function(v) State.farmDelay = v end })
farmSec:Button({ Name = "Rescan Prompts", Callback = function()
    local n = scanPrompts()
    warn("[Ryzex:farm] prompts = " .. tostring(n))
end })
farmSec:Toggle({ Name = "Auto Click", Default = false, Callback = function(on) State.click = on end })
farmSec:Slider({ Name = "Click Interval", Default = 0.06, Min = 0.02, Max = 0.5, Tick = 0.02, Callback = function(v) State.clickInterval = v end })
farmSec:Label({ Name = "Uses fireproximityprompt on real prompts" })

-- UTIL page
local utilPage = window:Page({ Name = "UTIL" })
local utilSec = utilPage:Section({ Name = "Debug" })
utilSec:Toggle({ Name = "Remote Log", Default = false, Callback = function(on)
    State.remoteLog = on
    if on and next(hookedFns) == nil then attachRemoteLog() end
    refreshLogDrawings()
end })
utilSec:Slider({ Name = "Log Lines", Default = 8, Min = 2, Max = 16, Tick = 1, Callback = function(v)
    State.logMax = v
    refreshLogDrawings()
end })
utilSec:Button({ Name = "Clear Log", Callback = function()
    logLines = {}
    refreshLogDrawings()
end })
utilSec:Label({ Name = "T/G move  F/H change  Return enter" })
utilSec:Label({ Name = "RightShift hide  |  IsAdmin on before Speed" })

espPage:Open(true)

-- ---------- unload ----------
getgenv().RyzexGhostUnload = function()
    pcall(function()
        RunSvc:UnbindFromRenderStep("RyzexGhostAim")
        RunSvc:UnbindFromRenderStep("RyzexGhostEsp")
    end)
    pcall(restoreCollide)
    pcall(applyAdminFlag, false)
    pcall(function()
        if State.origIsAdmin ~= nil then LP:SetAttribute("IsAdmin", State.origIsAdmin) end
    end)
    pcall(function()
        local _, _, hum = getChar()
        if hum then
            hum.WalkSpeed = 16
            if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
        end
    end)
    for _, e in pairs(espPool) do
        pcall(function()
            e.box:Remove(); e.hbg:Remove(); e.hfill:Remove()
            e.name:Remove(); e.dist:Remove(); e.tracer:Remove()
        end)
    end
    espPool = {}
    pcall(function() if fovCircle then fovCircle:Remove() end end)
    for _, d in pairs(logDrawings) do
        pcall(function() d:Remove() end)
    end
    logDrawings = {}
    for _, c in ipairs(bin) do
        pcall(function() c:Disconnect() end)
    end
    bin = {}
    pcall(function() utility:Unload() end)
    getgenv().RyzexGhostUnload = nil
end
