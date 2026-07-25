local ESX = exports['es_extended']:getSharedObject()

function loadClothes()
    local data = LoadResourceFile(GetCurrentResourceName(), "outfits.json")
    if data then
        return json.decode(data)
    else
        return {}
    end
end

function saveClothes(data)
    SaveResourceFile(GetCurrentResourceName(), "outfits.json", json.encode(data, {indent = true}), -1)
end

local Clothes = loadClothes()

ESX.RegisterServerCallback("prrp_jobclothing:getJobData", function(source, cb, jobName)
    local xPlayer = ESX.GetPlayerFromId(source)
    local locker = Config.JobLockers[jobName]
    if xPlayer.job.name == jobName and xPlayer.job.grade >= locker.bossRank then
        cb({isBoss = true})
    else
        cb({isBoss = false})
    end
end)

RegisterServerEvent("prrp_jobclothing:saveClothing")
AddEventHandler("prrp_jobclothing:saveClothing", function(jobName, label, skin, gender)
    Clothes[jobName] = Clothes[jobName] or {}

    local exists = false
    for i, outfit in ipairs(Clothes[jobName]) do
        if outfit.label == label and outfit.gender == gender then
            Clothes[jobName][i].skin = skin
            exists = true
            break
        end
    end

    if not exists then
        table.insert(Clothes[jobName], {
            label = label,
            skin = skin,
            gender = gender
        })
    end

    saveClothes(Clothes)
end)

ESX.RegisterServerCallback("prrp_jobclothing:getSavedClothing", function(source, cb, jobName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.job.name ~= jobName then return cb({}) end
    cb(Clothes[jobName] or {})
end)

RegisterServerEvent("prrp_jobclothing:deleteClothing")
AddEventHandler("prrp_jobclothing:deleteClothing", function(jobName, label, gender)
    local xPlayer = ESX.GetPlayerFromId(source)
    local locker = Config.JobLockers[jobName]
    if not xPlayer or xPlayer.job.name ~= jobName or xPlayer.job.grade < locker.bossRank then return end
    if not Clothes[jobName] then return end

    for i = #Clothes[jobName], 1, -1 do
        local outfit = Clothes[jobName][i]
        if outfit.label == label and outfit.gender == gender then
            table.remove(Clothes[jobName], i)
            saveClothes(Clothes)
            break
        end
    end
end)

RegisterServerEvent("prrp_jobclothing:renameClothing")
AddEventHandler("prrp_jobclothing:renameClothing", function(jobName, oldLabel, newLabel, gender)
    local xPlayer = ESX.GetPlayerFromId(source)
    local locker = Config.JobLockers[jobName]
    if not xPlayer or xPlayer.job.name ~= jobName or xPlayer.job.grade < locker.bossRank then return end
    if not Clothes[jobName] then return end

    for i, outfit in ipairs(Clothes[jobName]) do
        if outfit.label == oldLabel and outfit.gender == gender then
            Clothes[jobName][i].label = newLabel
            saveClothes(Clothes)
            break
        end
    end
end)
