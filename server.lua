local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Functions.CreateCallback('ucube-banking:server:getAccountInfo', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player then
        cb({
            name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
            cash = Player.PlayerData.money['cash'],
            bank = Player.PlayerData.money['bank']
        })
    end
end)

RegisterNetEvent('ucube-banking:server:withdraw', function(amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local withdrawAmount = tonumber(amount)

    if withdrawAmount and withdrawAmount > 0 then
        if Player.PlayerData.money['bank'] >= withdrawAmount then
            Player.Functions.RemoveMoney('bank', withdrawAmount, "bank-withdraw")
            Player.Functions.AddMoney('cash', withdrawAmount, "bank-withdraw")
            TriggerClientEvent('QBCore:Notify', src, "$" .. withdrawAmount .. " çektin.", "success")
        else
            TriggerClientEvent('QBCore:Notify', src, "Bankada yeterli paran yok!", "error")
        end
    end
end)

RegisterNetEvent('ucube-banking:server:deposit', function(amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local depositAmount = tonumber(amount)

    if depositAmount and depositAmount > 0 then
        if Player.PlayerData.money['cash'] >= depositAmount then
            Player.Functions.RemoveMoney('cash', depositAmount, "bank-deposit")
            Player.Functions.AddMoney('bank', depositAmount, "bank-deposit")
            TriggerClientEvent('QBCore:Notify', src, "$" .. depositAmount .. " yatırdın.", "success")
        else
            TriggerClientEvent('QBCore:Notify', src, "Üzerinde o kadar nakit yok!", "error")
        end
    end
end)

RegisterNetEvent('ucube-banking:server:transfer', function(targetId, amount)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    local Target = QBCore.Functions.GetPlayer(tonumber(targetId))
    local transferAmount = tonumber(amount)

    if src == tonumber(targetId) then
        TriggerClientEvent('QBCore:Notify', src, "Kendine para gönderemezsin!", "error")
        return
    end

    if Target and transferAmount and transferAmount > 0 then
        if Player.PlayerData.money['bank'] >= transferAmount then
            Player.Functions.RemoveMoney('bank', transferAmount, "bank-transfer")
            Target.Functions.AddMoney('bank', transferAmount, "bank-transfer")
            
            TriggerClientEvent('QBCore:Notify', src, Target.PlayerData.charinfo.firstname .. " kişisine $" .. transferAmount .. " gönderdin.", "success")
            TriggerClientEvent('QBCore:Notify', Target.PlayerData.source, Player.PlayerData.charinfo.firstname .. " sana $" .. transferAmount .. " gönderdi.", "success")
        else
            TriggerClientEvent('QBCore:Notify', src, "Bankada yeterli paran yok!", "error")
        end
    else
        TriggerClientEvent('QBCore:Notify', src, "Geçerli bir ID veya miktar girmedin!", "error")
    end
end)