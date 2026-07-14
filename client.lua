local QBCore = exports['qb-core']:GetCoreObject()
local menuAcik = false

local function OpenBankingUI(isATM)
    if not menuAcik then
        QBCore.Functions.TriggerCallback('ucube-banking:server:getAccountInfo', function(info)
            menuAcik = true
            SetNuiFocus(true, true)
            SendNUIMessage({
                action = "openBank",
                isATM = isATM,
                name = info.name,
                cash = info.cash,
                bank = info.bank
            })
        end)
    end
end

Citizen.CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)

        for _, loc in pairs(Config.BankLocations) do
            local dist = #(pos - loc)
            if dist < 5.0 then
                sleep = 0
                DrawMarker(29, loc.x, loc.y, loc.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 16, 185, 129, 200, false, true, 2, false, nil, nil, false)
                
                if dist < 1.5 then
                    QBCore.Functions.DrawText3D(loc.x, loc.y, loc.z + 0.5, "~g~[E]~w~ Bankaya Gir")
                    if IsControlJustPressed(0, 38) then
                        OpenBankingUI(false) 
                    end
                end
            end
        end

        if not menuAcik then
            for _, atmModel in pairs(Config.ATMModels) do
                local closestATM = GetClosestObjectOfType(pos.x, pos.y, pos.z, 1.5, atmModel, false, false, false)
                if closestATM ~= 0 and closestATM ~= nil then
                    sleep = 0
                    local atmPos = GetEntityCoords(closestATM)
                    QBCore.Functions.DrawText3D(atmPos.x, atmPos.y, atmPos.z + 1.0, "~b~[E]~w~ ATM Kullan")
                    
                    if IsControlJustPressed(0, 38) then
                        OpenBankingUI(true) 
                    end
                end
            end
        end

        Citizen.Wait(sleep)
    end
end)

RegisterNUICallback('close', function(data, cb)
    menuAcik = false
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('action', function(data, cb)
    if data.type == "withdraw" then
        TriggerServerEvent('ucube-banking:server:withdraw', data.amount)
    elseif data.type == "deposit" then
        TriggerServerEvent('ucube-banking:server:deposit', data.amount)
    elseif data.type == "transfer" then
        TriggerServerEvent('ucube-banking:server:transfer', data.targetId, data.amount)
    end
    
    Citizen.Wait(500)
    QBCore.Functions.TriggerCallback('ucube-banking:server:getAccountInfo', function(info)
        SendNUIMessage({
            action = "updateBalances",
            cash = info.cash,
            bank = info.bank
        })
    end)
    cb('ok')
end)