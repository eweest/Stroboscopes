function _()
    (""):Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()
end
script_name("Stroboscopes")
local showText = false -- показывать ли надпись STROBOSCOPES на экране. ƒа/Ќет - true/false
require "lib.moonloader"
local encoding = require 'encoding'
encoding.default = 'CP1251'
u8 = encoding.UTF8
local inicfg = require 'inicfg'
local strobs = inicfg.load(nil, "strobs")
local customstrobs = inicfg.load(nil, "customstrobs")
local imgui = require 'imgui'
imgui.ToggleButton = require('imgui_addons').ToggleButton
local window = imgui.ImBool(false)
if strobs == nil then
	strobs = {
		main = {
			waitstatic = 120,
			strobstype = 0,
			textmove = 0,
		}
	}
	inicfg.save(strobs, "strobs")
	strobs = inicfg.load(nil, "strobs")
end
if customstrobs == nil then
	customstrobs = {}
	customstrobs2 = {}
else
	customstrobs2 = {}
	for i, val in pairs(customstrobs) do
		if val[2] then
			table.insert(customstrobs2, {imgui.ImInt(val[1]),imgui.ImInt(val[2])})
		else
			table.insert(customstrobs2, {imgui.ImInt(val[1])})
		end
	end
end
function main()
	if not isCleoLoaded() or not isSampfuncsLoaded() or not isSampLoaded() then return end
	while not isSampAvailable() do wait(100) end
	waitstatic = imgui.ImInt(strobs.main.waitstatic)
	strobstype = imgui.ImInt(strobs.main.strobstype)
	strobsmove = imgui.ImInt(strobs.main.textmove)
	waitdefolt = imgui.ImInt(50)
	sampRegisterChatCommand("strobes", function()
		window.v = not window.v
	end)
	if strobsmove.v >= 0 then
		strobtext = ""
		for i = 0, strobsmove.v do wait(1)
			strobtext = strobtext.."~n~"
		end
	end	
	lua_thread.create(strobe)
	lua_thread.create(strobeText)
	while true do wait(1)
		imgui.Process = window.v
		if isCharInAnyCars(playerPed) then
			local car = storeCarCharIsInNoSave(PLAYER_PED)
			local driverPed = getDriverOfCar(car)
			if isKeyDown(VK_RMENU) and isKeyCheckAvailable() and driverPed == PLAYER_PED then
				state = not state
				switchCarSiren(car, state)
				while isKeyDown(VK_RMENU) do wait(0) end
			end
		end
	end
end
function isCharInAnyCars(ped)
	if isCharInAnyCar(ped) and not isCharInAnyBoat(ped) and not isCharInAnyHeli(ped) and not isCharInAnyPlane(ped) and not isCharOnAnyBike(ped) then return true 
	else return false end
end
function stroboscopes(adress, ptr, _1, _2, _3, _4) -- функци€ стробоскопов
	if not isCharInAnyCars(playerPed) then return end
	if not isCarSirenOn(storeCarCharIsInNoSave(PLAYER_PED)) then
		forceCarLights(storeCarCharIsInNoSave(PLAYER_PED), 0)
		callMethod(7086336, ptr, 2, 0, 1, 3)
		callMethod(7086336, ptr, 2, 0, 0, 0)
		callMethod(7086336, ptr, 2, 0, 1, 0)
		markCarAsNoLongerNeeded(storeCarCharIsInNoSave(PLAYER_PED)) 
		return
	end

	callMethod(adress, ptr, _1, _2, _3, _4)
end
function strobeText() -- надпись STROBOSCOPES
	local sequence = true
	while true do wait(1)
		if isCharInAnyCars(playerPed) and strobsmove.v > 0 then
		
			local car = storeCarCharIsInNoSave(PLAYER_PED)
			local driverPed = getDriverOfCar(car)
			
			if isCarSirenOn(car) and PLAYER_PED == driverPed then
				
				if sequence then printStyledString(strobtext..'~b~STROB~w~OS~r~COPES', 1000, 4)
				else printStyledString(strobtext..'~r~STROB~w~OS~b~COPES', 1000, 4) end
				
				sequence = not sequence
				wait(950)
				
			end
		end
	end
end

function strobe() -- главый скрипт
	while true do wait(1)
		if isCharInAnyCars(playerPed) then
			local car = storeCarCharIsInNoSave(PLAYER_PED)
			local driverPed = getDriverOfCar(car)
			if isCarSirenOn(car) and PLAYER_PED == driverPed then
				local ptr = getCarPointer(car) + 1440
				forceCarLights(car, 2)
				--wait(50)
				stroboscopes(7086336, ptr, 2, 0, 1, 3)
				while isCarSirenOn(car) do wait(1)
					if strobstype.v == 0 then
						wait(waitstatic.v)
						stroboscopes(7086336, ptr, 2, 0, 0, 0)
						stroboscopes(7086336, ptr, 2, 0, 1, 1)
						wait(waitstatic.v)
						stroboscopes(7086336, ptr, 2, 0, 0, 1)
						stroboscopes(7086336, ptr, 2, 0, 1, 0)
						if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
					elseif strobstype.v == 1 then
						for i = 1, 12 do
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
						end
						if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
						for i = 1, 6 do
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 3)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
							wait(300)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
						end		
						if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
						for i = 1, 3 do
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 1, 3)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(60)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(60)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(350)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(60)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(50)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							wait(50)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(100)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							wait(100)
							stroboscopes(7086336, ptr, 2, 0, 0, 1)
							stroboscopes(7086336, ptr, 2, 0, 1, 0)
							wait(80)
							stroboscopes(7086336, ptr, 2, 0, 1, 1)
							stroboscopes(7086336, ptr, 2, 0, 0, 0)
							if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
						end
						if not isCarSirenOn(car) or not isCharInAnyCars(playerPed) then break end
					elseif strobstype.v == 2 then
						for i, val in pairs(customstrobs2) do
							if val[2] then
								stroboscopes(7086336, ptr, 2, 0, val[1].v, val[2].v)
							else
								wait(val[1].v)
							end
						end
					end
				end
			end
		end
	end
end
function apply_custom_style2()
    imgui.SwitchContext()
    local style = imgui.GetStyle()
    local colors = style.Colors
    local clr = imgui.Col
    local ImVec4 = imgui.ImVec4
	local ImVec2 = imgui.ImVec2
	style.WindowRounding = 8
	style.WindowTitleAlign = imgui.ImVec2(0.5, 0.5)
	style.ChildWindowRounding = 1.5
	style.FrameRounding = 3.0
	style.ItemSpacing = imgui.ImVec2(3.0, 2.0)
	style.ScrollbarSize = 3.0
	style.ScrollbarRounding = 0
	style.GrabMinSize = 1.0
	style.GrabRounding = 1.0
	-- style.Alpha =
	style.ButtonTextAlign = imgui.ImVec2(0.5, 0.5)
	style.WindowPadding = imgui.ImVec2(4.0, 4.0)
	-- style.WindowMinSize =
	style.FramePadding = imgui.ImVec2(2.5, 3.5)
	style.FrameRounding 			   = 3.0
	style.WindowTitleAlign 			   = imgui.ImVec2(0.5, 0.5)
	colors[clr.Text]                   = imgui.ImColor(255, 140, 0, 236):GetVec4() 
    colors[clr.WindowBg]               = ImVec4(0.0, 0.0, 0.0, 0.98)
    colors[clr.FrameBg]                = ImVec4(0.3, 0.3, 0.3, 0.87)
    colors[clr.FrameBgHovered]         = ImVec4(0.4, 0.4, 0.4, 1.00)
    colors[clr.FrameBgActive]          = ImVec4(0.3, 0.3, 0.3, 0.87)
    colors[clr.TitleBg]                = imgui.ImColor(41, 41, 41, 255):GetVec4()
    colors[clr.TitleBgActive]          = imgui.ImColor(41, 41, 41, 255):GetVec4()
    colors[clr.MenuBarBg]              = ImVec4(0.62, 0.31, 0.00, 1.00)
    colors[clr.CheckMark]              = ImVec4(1.00, 0.49, 0.00, 1.00)
    colors[clr.Button]                 = imgui.ImColor(41, 41, 41, 255):GetVec4()
    colors[clr.ButtonHovered]          = ImVec4(0.83, 0.46, 0.10, 0.60)
    colors[clr.ButtonActive]           = imgui.ImColor(255, 140, 0, 236):GetVec4() 
    colors[clr.Header]                 = ImVec4(0.49, 0.24, 0.00, 1.00)
    colors[clr.HeaderHovered]          = ImVec4(0.70, 0.35, 0.01, 1.00)
    colors[clr.HeaderActive]           = ImVec4(1.00, 0.49, 0.00, 1.00)
    colors[clr.CloseButton]            = colors[clr.FrameBg]
    colors[clr.CloseButtonHovered]     = colors[clr.FrameBgHovered]
    colors[clr.CloseButtonActive]      = colors[clr.FrameBgActive]
end
apply_custom_style2()
function imgui.OnDrawFrame()
	local iScreenWidth, iScreenHeight = getScreenResolution()
	imgui.SetNextWindowPos(imgui.ImVec2(iScreenWidth / 2, iScreenHeight / 2), imgui.Cond.FirstUseEver, imgui.ImVec2(0.5, 0.5))
	imgui.SetNextWindowSize(imgui.ImVec2(400, 300), imgui.Cond.FirstUseEver)
	imgui.Begin("Stroboscopes", window,imgui.WindowFlags.NoCollapse + imgui.WindowFlags.NoResize + imgui.WindowFlags.NoScrollbar + imgui.WindowFlags.AlwaysAutoResize)
		imgui.Text(u8("Ќадпись на экране"))
		imgui.SameLine(304)
		imgui.PushItemWidth(100)
		if imgui.SliderInt(u8"##cldbu", strobsmove, 0, 30) then
			if strobsmove.v >= 0 then
				strobtext = ""
				for i = 0, strobsmove.v do
					strobtext = strobtext.."~n~"
				end
			end	
			strobs.main.textmove = strobsmove.v
			inicfg.save(strobs, "strobs")
		end
		imgui.Text(u8("¬ариант стробоскопов"))
		imgui.SameLine(304)
		imgui.PushItemWidth(100)
		if imgui.Combo(u8'##99', strobstype, {u8("ѕростой"), u8("ƒинамика"), u8(" астомный")}, 3) then
			strobs.main.strobstype = strobstype.v
			inicfg.save(strobs, "strobs")
		end
		if strobstype.v == 0 then
			imgui.Text(u8("«адержка между миганием"))
			imgui.SameLine(304)
			imgui.PushItemWidth(100)
			if imgui.SliderInt(u8"##тип", waitstatic, 0, 1000) then 
				strobs.main.waitstatic = waitstatic.v
				inicfg.save(strobs, "strobs")
			end
		end
		if strobstype.v == 2 then
				imgui.BeginChild("inputs2", imgui.ImVec2(199, 25), true)
					if imgui.Button(u8("ƒобавить фару"),imgui.ImVec2(195, 0)) then
						table.insert(customstrobs, {0,0})
						table.insert(customstrobs2, {imgui.ImInt(0),imgui.ImInt(0)})
						inicfg.save(customstrobs, "customstrobs")
					end
				imgui.EndChild()
				imgui.SameLine()
				imgui.BeginChild("inputs221", imgui.ImVec2(199, 25), true)
					if imgui.Button(u8("ƒобавить задержку"),imgui.ImVec2(145, 0)) then
						local wite = waitdefolt.v
						table.insert(customstrobs, {wite})
						table.insert(customstrobs2, {imgui.ImInt(wite)})
						inicfg.save(customstrobs, "customstrobs")
					end
					imgui.SameLine()
					imgui.PushItemWidth(50)
					if imgui.InputInt("##in2put2", waitdefolt, 0, -1) then end
				imgui.EndChild()
				imgui.BeginChild("inputs32", imgui.ImVec2(400, 270), true)
					for i, val in pairs(customstrobs2) do
						if val[2] then
							imgui.PushItemWidth(150)
							if imgui.Combo(u8'##99'..i, val[1], {u8("Ћева€"), u8("ѕрава€")}, 2) then
								customstrobs[i][1] = val[1].v
								inicfg.save(customstrobs, "customstrobs")
							end
							imgui.PushItemWidth(150)
							imgui.SameLine()
							if imgui.Combo(u8'##92'..i, val[2], {u8("¬ключить"), u8("¬ыключить")}, 2) then
								customstrobs[i][2] = val[2].v
								inicfg.save(customstrobs, "customstrobs")
							end
						else
							imgui.PushItemWidth(301)
							if imgui.SliderInt(u8"##тип"..i, val[1], 0, 1000) then 
								customstrobs[i][1] = val[1].v
								inicfg.save(customstrobs, "customstrobs")
							end
						end
						imgui.SameLine()
						if imgui.Button(u8("”далить##"..i),imgui.ImVec2(87, 0)) then
							table.remove(customstrobs,i)
							table.remove(customstrobs2,i)
							inicfg.save(customstrobs, "customstrobs")
						end
					end
			imgui.EndChild()
		end
	imgui.End()
end
function isKeyCheckAvailable()
  if not isSampfuncsLoaded() then
    return not isPauseMenuActive()
  end
  local result = not isSampfuncsConsoleActive() and not isPauseMenuActive()
  if isSampLoaded() and isSampAvailable() then
    result = result and not sampIsChatInputActive() and not sampIsDialogActive()
  end
  return result
end
function _()
   (""):Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()():Ж()
end
return 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69, 69