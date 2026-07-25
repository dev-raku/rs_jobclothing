local ESX = exports['es_extended']:getSharedObject()
Config = {}

Config.JobLockers = {
    police = { 
        coords = {x = 452.2, y = -993.3, z = 30.6}, 
        bossRank = 3 
    },
    ambulance = { -- jobname
        coords = {x = 301.2, y = -599.3, z = 43.3}, --Coords
        bossRank = 3 --Lowest Rank a Player have Boss Perms. All Ranks Above has also Perms
    }
}

Config.Allowed = { --Which Skin Part should be accepted, you can add or remove some parts like you want it 
    items = { 
        "tshirt_1", "tshirt_2",
        "torso_1",  "torso_2",
        "arms",
        "pants_1",  "pants_2",
        "shoes_1",  "shoes_2",
        "mask_1",   "mask_2",
        "chain_1",  "chain_2",
        "bags_1",   "bags_2"
    }
}

Config.Texts = { --You can change it to your Language, its default translated to German
    Title = "Kleiderschrank",
    OpenHelp = "Drücke ~INPUT_CONTEXT~, um die Garderobe zu öffnen.",
    OutfitSaved = "Outfit gespeichert als: %s",
    OutfitDeleted = "Outfit gelöscht!",
    OutfitRenamed = "Outfit umbenannt zu: %s",
    OutfitInvalidName = "Ungültiger Name!",
    OutfitEquipped = "Kleidung angezogen!",
    OutfitSave = "Kleidung speichern",
    OutfitView = "Kleidung ansehen",
    OutfitName = "Outfitname",
    Delete = "Löschen",
    Rename = "Umbenennen",
    Wear = "Anziehen"

}

-- You can Add your own Notify Triggers Client Sided
Config.Notify = function(msg)
    ESX.ShowNotification(msg)
end

Config.HelpNotify = function(msg)
    ESX.ShowHelpNotification(msg)
end