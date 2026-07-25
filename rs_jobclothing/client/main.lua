
local ESX = exports['es_extended']:getSharedObject()

local playerJob = nil
local inRange, menuOpen = false, false

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(playerData)
    playerJob = playerData.job.name
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    playerJob = job.name
end)

ESX.TriggerServerCallback('esx:getPlayerData', function(data)
    playerJob = data.job.name
end)

Citizen.CreateThread(function()
    while true do
        local waitTime = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local found = false

        if playerJob then
            for jobName, locker in pairs(Config.JobLockers) do
                if playerJob == jobName then
                    local lockerCoords = vector3(locker.coords.x, locker.coords.y, locker.coords.z)
                    local distance = #(playerCoords - lockerCoords)

                    if distance < 10.0 then
                        found = true
                        waitTime = 0
                        DrawMarker(1, lockerCoords.x, lockerCoords.y, lockerCoords.z-1.0, 0,0,0,0,0,0, 1.0,1.0,0.5, 72,0,192,100, false,true,2,nil,nil,false)
                    end

                    if distance < 2.0 then
                        if not inRange then
                            inRange = true
                            Config.HelpNotify(Config.Texts.OpenHelp)
                        end

                        if IsControlJustReleased(0,38) then
                            TriggerEvent("skinchanger:getSkin", function(skin)
                                local gender = skin.sex
                                OpenClothingMenu(jobName, gender)
                                menuOpen = true
                            end)
                        end
                    else
                        if inRange then
                            inRange = false
                            if menuOpen then CloseClothingMenu() menuOpen=false end
                        end
                    end
                end
            end
        end

        if not found then inRange=false end
        Citizen.Wait(waitTime)
    end
end)

function CloseClothingMenu() ESX.UI.Menu.CloseAll() end

function OpenClothingMenu(jobName, gender)
    ESX.TriggerServerCallback("prrp_jobclothing:getJobData", function(jobData)
        local elements = {}
        if jobData.isBoss then
            table.insert(elements,{label= Config.Texts.OutfitSave, value="save_clothing"})
        end
        table.insert(elements,{label=Config.Texts.OutfitView, value="view_clothing"})

        ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'clothing_menu',{
            title=Config.Texts.Title, align='top-left', elements=elements
        }, function(data, menu)
            if data.current.value=="save_clothing" then SaveClothing(jobName)
            elseif data.current.value=="view_clothing" then ViewClothing(jobName, jobData.isBoss, gender)
            end
        end, function(data,menu) menu.close() end)
    end, jobName)
end

function SaveClothing(jobName)
    ESX.UI.Menu.Open('dialog', GetCurrentResourceName(), 'clothing_label',{title=Config.Texts.OutfitName}, function(data,menu)
        local label = data.value
        if not label or label=="" then 
            Config.Notify(Config.Texts.OutfitInvalidName)
            return 
        end
        menu.close()

        TriggerEvent("skinchanger:getSkin", function(skin)
            local gender = skin.sex
            local allowed= Config.Allowed.items
            local clothing={}
            for _,k in ipairs(allowed) do clothing[k]=skin[k] end

            TriggerServerEvent("prrp_jobclothing:saveClothing", jobName, label, clothing, gender)
            Config.Notify(string.format(Config.Texts.OutfitSaved, label))
        end)
    end, function(_,menu) menu.close() end)
end

function ViewClothing(jobName, isBoss, gender)
    ESX.TriggerServerCallback("prrp_jobclothing:getSavedClothing", function(clothes)
        local elements={}
        for _,clothing in pairs(clothes) do
            if clothing.gender==gender then
                table.insert(elements,{label=clothing.label, value=clothing.label, skin=clothing.skin})
            end
        end

        ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'view_clothing_menu',{
            title="Gespeicherte Kleidung", align='top-left', elements=elements
        }, function(data, menu)
            local selectedLabel = data.current.value
            local selectedSkin = data.current.skin

            if isBoss then
                local options={{label=Config.Texts.Wear, value="wear"},{label=Config.Texts.Rename, value="rename"},{label=Config.Texts.Delete, value="delete"}}
                ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'boss_options',{title=selectedLabel, align='top-left', elements=options}, function(optData,optMenu)
                    if optData.current.value=="wear" then
                        TriggerEvent("skinchanger:getSkin", function(currentSkin)
                            for k,v in pairs(selectedSkin) do currentSkin[k]=v end
                            TriggerEvent("skinchanger:loadSkin", currentSkin)
                        end)
                        Config.Notify(Config.Texts.OutfitEquipped)
                        optMenu.close()
                        menu.close()
                    elseif optData.current.value=="delete" then
                        TriggerServerEvent("prrp_jobclothing:deleteClothing", jobName, selectedLabel, gender)
                        Config.Notify(Config.Texts.OutfitDeleted)
                        optMenu.close()
                        menu.close()
                        Citizen.Wait(50)
                        ViewClothing(jobName, isBoss, gender)
                    elseif optData.current.value=="rename" then
                        ESX.UI.Menu.Open('dialog', GetCurrentResourceName(), 'rename',{title="Neuer Name für Outfit"}, function(renameData, renameMenu)
                            local newLabel=renameData.value
                            if newLabel and newLabel~="" then
                                TriggerServerEvent("prrp_jobclothing:renameClothing", jobName, selectedLabel, newLabel, gender)
                                Config.Notify(string.format(Config.Texts.OutfitRenamed, newLabel))
                                renameMenu.close()
                                menu.close()
                                Citizen.Wait(50)
                                ViewClothing(jobName, isBoss, gender)
                            else
                                Config.Notify(Config.Texts.OutfitInvalidName)
                            end
                        end,function(_,rMenu) rMenu.close() end)
                        optMenu.close()
                    end
                end,function(_,optMenu) optMenu.close() end)
            else
                TriggerEvent("skinchanger:getSkin", function(currentSkin)
                    for k,v in pairs(selectedSkin) do currentSkin[k]=v end
                    TriggerEvent("skinchanger:loadSkin", currentSkin)
                end)
                Config.Notify(Config.Texts.OutfitEquipped)
                menu.close()
            end
        end,function(_,menu) menu.close() end)
    end, jobName)
end
