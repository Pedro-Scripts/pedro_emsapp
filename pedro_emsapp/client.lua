local ox_target = exports.ox_target

local appLocation = Config.AppLocation

-- Register ox_target box zone at configured location
Citizen.CreateThread(function()
    ox_target:addBoxZone({
        coords = appLocation,
        size = vec3(1.5, 1.5, 1.5),
        rotation = 0,
        debug = false,
        options = {
            {
                name = 'ems_app',
                icon = 'fa-solid fa-ambulance',
                label = 'Apply to EMS',
                onSelect = function()
                    SetNuiFocus(true, true)
                    SendNUIMessage({ action = 'open' })
                end
            }
        }
    })
end)

RegisterNUICallback('submitApplication', function(data, cb)
    TriggerServerEvent('emsapp:submit', data)
    cb('ok')
end)

RegisterNUICallback('close', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNetEvent('emsapp:notify')
AddEventHandler('emsapp:notify', function(msg)
    SetNuiFocus(false, false)
    -- Replace with your preferred notification method, here is a simple chat message:
    TriggerEvent('chat:addMessage', {
        args = { '^2[EMS Application]', msg }
    })
end)
