local ind = {l = false, r = false}
local seatbelt = false

exports("setSeatBelt", function(toggle)
	seatbelt = toggle
	SendNUIMessage({ seatbelt = seatbelt })
end)

Citizen.CreateThread(function()
	local timer = 2000
	while true do
		Wait(timer)
		local ped = PlayerPedId()

		if not IsPedInAnyVehicle(ped, false) then
			SendNUIMessage({showhud = false})
			SendNUIMessage({showfuel = false})
			timer = 2000
			goto continue
		end

		local vehicle = GetVehiclePedIsIn(ped, false)
		if not DoesEntityExist(vehicle) then
			SendNUIMessage({showhud = false})
			SendNUIMessage({showfuel = false})
			timer = 2000
			goto continue
		end

		timer = 50
		local carSpeed = math.ceil(GetEntitySpeed(vehicle) * 3.6)
		local _, feuPosition, feuRoute = GetVehicleLightsState(vehicle)
		local lowBeams = feuPosition == 1 or feuRoute == 1
		local highBeams = feuPosition == 1 and feuRoute == 1
		local fuel = math.floor(exports['disco_fuel']:GetFuel(vehicle))

		SendNUIMessage({
			showhud = true,
			speed = carSpeed,
			feuPosition = lowBeams,
			feuRoute = highBeams
		})
		SendNUIMessage({
			showfuel = true,
			fuel = fuel
		})
		::continue::
	end
end)

local enableCruise = false

local function ToggleCruise()
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped, false) then
		local vehicle = GetVehiclePedIsIn(ped, false)
		if DoesEntityExist(vehicle) and GetPedInVehicleSeat(vehicle, -1) == ped then
			local speed = GetEntitySpeed(vehicle)
			local Max = GetVehicleMaxSpeed(GetEntityModel(vehicle))

			if not enableCruise then
				SetEntityMaxSpeed(vehicle, speed)
				enableCruise = true
				SendNUIMessage({ cruise = true })
			else
				SetEntityMaxSpeed(vehicle, Max)
				enableCruise = false
				SendNUIMessage({ cruise = false })
			end
		end
	end
end

local function ToggleLeftIndicator()
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped, false) then
		local vehicle = GetVehiclePedIsIn(ped, false)
		if DoesEntityExist(vehicle) then
			ind.r = not ind.r
			SetVehicleIndicatorLights(vehicle, 1, ind.r)

			local vehIndicator = GetVehicleIndicatorLights(vehicle)
			SendNUIMessage({
				vehIndicator = vehIndicator,
				clignotantGauche = (vehIndicator == 1 or vehIndicator == 3),
				clignotantDroite = (vehIndicator == 2 or vehIndicator == 3)
			})
		end
	end
end

local function ToggleRightIndicator()
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped, false) then
		local vehicle = GetVehiclePedIsIn(ped, false)
		if DoesEntityExist(vehicle) then
			ind.l = not ind.l
			SetVehicleIndicatorLights(vehicle, 0, ind.l)

			local vehIndicator = GetVehicleIndicatorLights(vehicle)
			SendNUIMessage({
				vehIndicator = vehIndicator,
				clignotantGauche = (vehIndicator == 1 or vehIndicator == 3),
				clignotantDroite = (vehIndicator == 2 or vehIndicator == 3)
			})
		end
	end
end

RegisterCommand('toggleRightIndicator', ToggleRightIndicator, false)
RegisterCommand('toggleLeftIndicator', ToggleLeftIndicator, false)
RegisterCommand('toggleCruise', ToggleCruise, false)

RegisterKeyMapping('toggleRightIndicator', 'Toggle Right Indicator', 'keyboard', 'RIGHT')
RegisterKeyMapping('toggleLeftIndicator', 'Toggle Left Indicator', 'keyboard', 'LEFT')
RegisterKeyMapping('toggleCruise', 'Toggle Cruise Control', 'keyboard', 'CAPSLOCK')

