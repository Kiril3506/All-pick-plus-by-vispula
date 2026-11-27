-- 1. ФИКС ОБНОВЛЕНИЯ: Заплатка для модуля debug (обязательно в самом верху)

if _G.debug == nil or _G.debug.getinfo == nil then

    _G.debug = _G.debug or {}

    _G.debug.traceback = function() return "Traceback disabled" end

    _G.debug.getinfo = function() return { short_src = "unknown" } end

end



require("heroes/innates/innates_support")

require("utils/timers")

require("utils/vector_target")

require("utils/table")

require("utils/dummy_spawn")

require("utils/custom_function") 

require('utils/functions')

require('utils/functions_client')

require("physics")

require("modules/blessings/blessings_manager")
require("firebase_profile")

LinkLuaModifier( "modifier_birzha_invul", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier("modifier_birzha_high_five", "modifiers/modifier_birzha_high_five", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_birzha_high_five_thinker", "modifiers/modifier_birzha_high_five", LUA_MODIFIER_MOTION_NONE)



local ExternalPrecache = require("utils/precache")



if IshakiMode == nil then

    IshakiMode = class({})

    IshakiMode.AkashiPresent = false

    IshakiMode.AkashiEntity = nil 

    IshakiMode.PlayerStats = {}

    IshakiMode.PickedPlayers = {}

end



-- Таблица твоих героев и их HeroID из npc_heroes_custom.txt

local VALID_CUSTOM_HEROES = {

    ["venom"]            = { name = "npc_dota_hero_venom",            id = 184 },

    ["migi"]             = { name = "npc_dota_hero_migi",             id = 169 },

    ["pyramide"]         = { name = "npc_dota_hero_pyramide",         id = 174 },

    ["saitama"]          = { name = "npc_dota_hero_saitama",          id = 180 },

    ["akashi"]           = { name = "npc_dota_hero_akashi",           id = 222 },

    ["accursed_demon"]   = { name = "npc_dota_hero_accursed_demon",   id = 130 },

    ["sword_master"]     = { name = "npc_dota_hero_sword_master",     id = 150 },

    ["Akame"]            = { name = "npc_dota_hero_Akame",            id = 198 },

    ["abyss_sword"]      = { name = "npc_dota_hero_abyss_sword",      id = 201 },

    ["frisk"]            = { name = "npc_dota_hero_frisk",            id = 223 },

    ["polnaref"]         = { name = "npc_dota_hero_polnaref",         id = 192 },

    ["merlin"]           = { name = "npc_dota_hero_merlin",           id = 133 },

    ["megumin"]          = { name = "npc_dota_hero_megumin",          id = 190 },

    ["felix"]            = { name = "npc_dota_hero_felix",            id = 191 },

    ["pump"]             = { name = "npc_dota_hero_pump",             id = 173 },

    ["kelthuzad"]        = { name = "npc_dota_hero_kelthuzad",        id = 185 },

    ["custom_oracle"]    = { name = "npc_dota_hero_custom_oracle",    id = 144 },

    ["kise"]             = { name = "npc_dota_hero_kise",             id = 205 },

    ["aomine"]           = { name = "npc_dota_hero_aomine",           id = 204 },

    ["murasakibara"]     = { name = "npc_dota_hero_murasakibara",     id = 203 },

    ["midorima"]         = { name = "npc_dota_hero_midorima",         id = 182 },

    ["bukin"]            = { name = "npc_dota_hero_bukin",            id = 213 },

    ["bigrussianboss"]   = { name = "npc_dota_hero_bigrussianboss",   id = 214 },

    ["scp192"]           = { name = "npc_dota_hero_scp192",           id = 215 },

    ["versuta"]          = { name = "npc_dota_hero_versuta",          id = 216 },

    ["tereshin"]         = { name = "npc_dota_hero_tereshin",         id = 217 },

    ["papich"]           = { name = "npc_dota_hero_papich",           id = 218 },

    ["vjlink"]           = { name = "npc_dota_hero_vjlink",           id = 219 },

    ["edwardbill"]       = { name = "npc_dota_hero_edwardbill",       id = 220 },

    ["ayano"]            = { name = "npc_dota_hero_ayano",            id = 221 },

    ["navalny"]          = { name = "npc_dota_hero_navalny",          id = 222 },

    ["mum"]              = { name = "npc_dota_hero_mum",              id = 223 },

    ["azazin"]           = { name = "npc_dota_hero_azazin",           id = 224 },

    ["tailer"]           = { name = "npc_dota_hero_tailer",           id = 225 },

    ["kaneki"]           = { name = "npc_dota_hero_kaneki",           id = 226 },

    ["nolik"]            = { name = "npc_dota_hero_nolik",            id = 227 },

    ["klichko"]          = { name = "npc_dota_hero_klichko",          id = 228 },

    ["vernon"]           = { name = "npc_dota_hero_vernon",           id = 229 },

    ["face"]             = { name = "npc_dota_hero_face",             id = 230 },

    ["stone_dwayne"]     = { name = "npc_dota_hero_stone_dwayne",     id = 231 },

    ["kudes"]            = { name = "npc_dota_hero_kudes",            id = 232 },

    ["hovan"]            = { name = "npc_dota_hero_hovan",            id = 233 },

    ["bullet"]           = { name = "npc_dota_hero_bullet",           id = 234 },

    ["abdul"]            = { name = "npc_dota_hero_abdul",            id = 235 },

    ["overlord"]         = { name = "npc_dota_hero_overlord",         id = 236 },

    ["gorshok"]          = { name = "npc_dota_hero_gorshok",          id = 237 },

    ["ruby"]             = { name = "npc_dota_hero_ruby",             id = 238 },

    ["goku"]             = { name = "npc_dota_hero_goku",             id = 239 },

    ["poroshenko"]       = { name = "npc_dota_hero_poroshenko",       id = 240 },

    ["pistoletov"]       = { name = "npc_dota_hero_pistoletov",       id = 241 },

    ["garold"]           = { name = "npc_dota_hero_garold",           id = 242 },

    ["johncena"]         = { name = "npc_dota_hero_johncena",         id = 243 },

    ["valakas"]          = { name = "npc_dota_hero_valakas",          id = 244 },

    ["guts"]             = { name = "npc_dota_hero_guts",             id = 245 },

    ["grem"]             = { name = "npc_dota_hero_grem",             id = 246 },

    ["red21"]            = { name = "npc_dota_hero_red21",            id = 247 },

    ["durov"]            = { name = "npc_dota_hero_durov",            id = 248 },

    ["kadet"]            = { name = "npc_dota_hero_kadet",            id = 249 },

    ["silver"]           = { name = "npc_dota_hero_silver",           id = 250 },

    ["scp173"]           = { name = "npc_dota_hero_scp173",           id = 251 },

    ["gitelman"]         = { name = "npc_dota_hero_gitelman",         id = 252 },

    ["pocik"]            = { name = "npc_dota_hero_pocik",            id = 253 },

    ["hisoka"]           = { name = "npc_dota_hero_hisoka",           id = 254 },

    ["illidan"]          = { name = "npc_dota_hero_illidan",          id = 255 },

    ["ghostface"]         = { name = "npc_dota_hero_ghostface",         id = 128 },

    ["serega_pirat"]      = { name = "npc_dota_hero_serega_pirat",      id = 129 },

    ["kurumi"]            = { name = "npc_dota_hero_kurumi",            id = 131 },

    ["girl"]              = { name = "npc_dota_hero_girl",              id = 132 },

    ["monika"]            = { name = "npc_dota_hero_monika",            id = 134 },

    ["metagame"]          = { name = "npc_dota_hero_metagame",          id = 135 },

    ["sonic"]             = { name = "npc_dota_hero_sonic",             id = 136 },

    ["rin"]               = { name = "npc_dota_hero_rin",               id = 137 },

    ["never"]             = { name = "npc_dota_hero_never",             id = 138 },

    ["sasake"]            = { name = "npc_dota_hero_sasake",            id = 139 },

    ["sobolev"]           = { name = "npc_dota_hero_sobolev",           id = 140 },

    ["van"]               = { name = "npc_dota_hero_van",               id = 141 },

    ["yuno"]              = { name = "npc_dota_hero_yuno",              id = 142 },

    ["haku"]              = { name = "npc_dota_hero_haku",              id = 143 },

    ["horo"]              = { name = "npc_dota_hero_horo",              id = 145 },

    ["golovach"]          = { name = "npc_dota_hero_golovach",          id = 146 },

    ["evrei"]             = { name = "npc_dota_hero_evrei",             id = 147 },

    ["robbie"]            = { name = "npc_dota_hero_robbie",            id = 148 },

    ["rat"]               = { name = "npc_dota_hero_rat",               id = 151 },

    ["rem"]               = { name = "npc_dota_hero_rem",               id = 152 },

    ["knuckles"]          = { name = "npc_dota_hero_knuckles",          id = 153 },

    ["bogdan"]            = { name = "npc_dota_hero_bogdan",            id = 154 },

    ["ranger"]            = { name = "npc_dota_hero_ranger",            id = 155 },

    ["thomas_bebra"]      = { name = "npc_dota_hero_thomas_bebra",      id = 156 },

    ["gachi"]             = { name = "npc_dota_hero_gachi",             id = 157 },

    ["stray"]             = { name = "npc_dota_hero_stray",             id = 158 },

    ["gorin"]             = { name = "npc_dota_hero_gorin",             id = 159 },

    ["jull"]              = { name = "npc_dota_hero_jull",              id = 160 },

    ["zema"]              = { name = "npc_dota_hero_zema",              id = 161 },

    ["ricardo"]           = { name = "npc_dota_hero_ricardo",           id = 162 },

    ["gypsy"]             = { name = "npc_dota_hero_gypsy",             id = 163 },

    ["dio"]               = { name = "npc_dota_hero_dio",               id = 164 },

    ["freddy"]            = { name = "npc_dota_hero_freddy",            id = 165 },

    ["travoman"]          = { name = "npc_dota_hero_travoman",          id = 166 },

    ["train_thomas"]      = { name = "npc_dota_hero_train_thomas",      id = 167 },

    ["pucci"]             = { name = "npc_dota_hero_pucci",             id = 168 },

    ["slidan"]            = { name = "npc_dota_hero_slidan",            id = 193 },

    ["morgenshtern"]      = { name = "npc_dota_hero_morgenshtern",      id = 194 },

    ["druzhko"]           = { name = "npc_dota_hero_druzhko",           id = 195 },

    ["puchkov"]           = { name = "npc_dota_hero_puchkov",           id = 196 },

    ["yakubovich"]        = { name = "npc_dota_hero_yakubovich",        id = 197 },

    ["v1lat"]             = { name = "npc_dota_hero_v1lat",             id = 199 },

    ["homunculus"]        = { name = "npc_dota_hero_homunculus",        id = 200 },

    ["ns"]                = { name = "npc_dota_hero_ns",                id = 202 },

    ["mina"]              = { name = "npc_dota_hero_mina",              id = 206 },

    ["ponasenkov"]        = { name = "npc_dota_hero_ponasenkov",        id = 207 },

    ["kakashi"]           = { name = "npc_dota_hero_kakashi",           id = 209 },

    ["doljan"]            = { name = "npc_dota_hero_doljan",            id = 210 },

    ["ram"]               = { name = "npc_dota_hero_ram",               id = 211 },

    ["aang"]              = { name = "npc_dota_hero_aang",              id = 212 },

    ["sans"]              = { name = "npc_dota_hero_morphling",         id = 11  },

    ["overlord_anime"]    = { name = "npc_dota_hero_rubick",            id = 81  },

    ["kirito"]            = { name = "npc_dota_hero_lone_druid",        id = 73  },

    ["nix_streamer"]      = { name = "npc_dota_hero_visage",            id = 90  },

    ["ashab_tamaev"]      = { name = "npc_dota_hero_chen",              id = 50  },

    ["old_god"]           = { name = "npc_dota_hero_tinker",            id = 40  },

    ["gojo"]              = { name = "npc_dota_hero_disruptor",         id = 85  },

}



function Activate()

    GameRules.IshakiMode = IshakiMode()

    GameRules.IshakiMode:InitGameMode()

end



if IsClient() then

    -- Подключаем функции сразу ко всем клиентским классам героев и юнитов

    local client_classes = { C_DOTA_BaseNPC, C_DOTA_BaseNPC_Hero, C_DOTA_BaseNPC_Creature }



    for _, class in pairs(client_classes) do

        if class then

            function class:HasTalent(talentName)

                if not talentName then return false end

                talentName = string.lower(talentName)

                return self:HasModifier("modifier_birzha_talent_" .. talentName) or self:HasModifier("modifier_" .. talentName)

            end



            function class:FindTalentValue(talentName, key)

                if not talentName then return 0 end

                talentName = string.lower(talentName)

                if self:HasModifier("modifier_birzha_talent_" .. talentName) then

                    return self:GetModifierStackCount("modifier_birzha_talent_" .. talentName, self)

                end

                if self:HasModifier("modifier_" .. talentName) then

                    return self:GetModifierStackCount("modifier_" .. talentName, self)

                end

                return 0

            end



            function class:HasShard()

                return self:HasModifier("modifier_item_aghanims_shard")

            end

        end

    end

end



function Precache(context)

    if type(ExternalPrecache) == "function" then

        ExternalPrecache(context)

    end

    PrecacheResource("model", "models/heroes/oracle/oracle.vmdl", context)

    PrecacheResource("model", "models/heroes/polnaref/chariot.vmdl", context)

    PrecacheResource("model", "models/frisk/frisk.vmdl", context)

    PrecacheResource("model", "models/heroes/lycan/lycan_wolf.vmdl", context)

    PrecacheResource("model", "models/heroes/undying/undying.vmdl", context)

    PrecacheResource("model", "models/heroes/undying/undying_flesh_golem.vmdl", context)

    PrecacheUnitByNameSync("npc_dio_theworld_1", context)

    PrecacheUnitByNameSync("npc_dio_theworld_2", context)

    PrecacheUnitByNameSync("npc_dio_theworld_3", context)

    PrecacheUnitByNameSync("npc_dota_dread_1", context)

    PrecacheUnitByNameSync("npc_dota_xbost_1", context)

    PrecacheUnitByNameSync("npc_dota_inmate_1", context)

    PrecacheUnitByNameSync("npc_boat_1", context)

    PrecacheUnitByNameSync("npc_boat_2", context)

    PrecacheUnitByNameSync("npc_boat_3", context)

    PrecacheUnitByNameSync("npc_freddy_bunny", context)

    PrecacheUnitByNameSync("npc_gorshok_mini_zombie", context)

    PrecacheUnitByNameSync("npc_gorshok_mega_zombie", context)

    PrecacheUnitByNameSync("npc_gorshok_hunt", context)

    PrecacheUnitByNameSync("npc_dota_rat_ratik", context)

    PrecacheUnitByNameSync("npc_dota_puchkov_land_pig", context)

    PrecacheUnitByNameSync("npc_dummy_unit_gyro", context)

    PrecacheUnitByNameSync("travoman_land_mine", context)

    PrecacheUnitByNameSync("travoman_stasis_mine", context)

    PrecacheUnitByNameSync("npc_travoman_remote_mines", context)

    PrecacheUnitByNameSync("npc_dota_travoman_minefield_sign", context)

    PrecacheUnitByNameSync("npc_dota_bubble", context)

    PrecacheUnitByNameSync("npc_dota_blackkish", context)

    PrecacheResource("model", "models/zerkalo.vmdl", context)

    PrecacheUnitByNameSync("npc_dota_zerkalo", context)

    PrecacheResource("model", "models/update_heroes/dio_base/dio_the_world.vmdl", context)

    PrecacheUnitByNameSync("npc_slidan_healing_tower", context)

    PrecacheUnitByNameSync("npc_slidan_default_tower", context)

    PrecacheUnitByNameSync("npc_slidan_fired_tower", context)

    PrecacheResource("model", "models/props_structures/tower_upgrade/tower_upgrade.vmdl", context)

    PrecacheResource("model", "models/props_structures/ancient_caldron001.vmdl", context)

    PrecacheResource("model", "models/props_structures/radiant_statue001.vmdl", context)

    PrecacheResource("particle", "particles/base_attacks/ranged_tower_good.vpcf", context)

    PrecacheResource("model", "models/dio_arcana/dio_the_world_arcana.vmdl", context)

    PrecacheResource("particle", "particles/birzha_actions/jull_radius.vpcf", context)

    PrecacheResource("particle", "particles/range_indicator.vpcf", context)

    PrecacheResource("particle", "particles/ui_mouseactions/custom_range_finder_cone.vpcf", context)

    PrecacheResource("model", "models/development/invisiblebox.vmdl", context)

    PrecacheUnitByNameSync("npc_dummy_unit", context)

end



function IshakiMode:InitGameMode()

    local gameMode = GameRules:GetGameModeEntity()

    if Physics and not Physics.thinkEnt then

        Physics:start()

    end



    gameMode:SetUseDefaultDOTARuneSpawnLogic(true)

    gameMode:SetCustomGameForceHero("")

    

    GameRules:SetHeroRespawnEnabled(true)

    GameRules:SetUseUniversalShopMode(true)
    if self.ExpandShopTriggers then
        self:ExpandShopTriggers()
        Timers:CreateTimer(1.0, function() self:ExpandShopTriggers() end)
        Timers:CreateTimer(5.0, function() self:ExpandShopTriggers() end)
    end

    GameRules:SetSameHeroSelectionEnabled(true)

    GameRules:SetTimeOfDay(0.25)

    gameMode:SetCustomHeroMaxLevel(50)

    gameMode:SetUseCustomHeroLevels(true)

    

    -- Слушатели событий Panorama

    CustomGameEventManager:RegisterListener("player_selected_hero_custom", function(_, keys)

        self:OnPlayerSelectedHeroCustom(keys)

    end)

    CustomGameEventManager:RegisterListener("request_player_profile", function(_, keys)

        self:OnRequestPlayerProfile(keys)

    end)

    CustomGameEventManager:RegisterListener("StartHighFive", function(_, keys)

        local player_id = keys.PlayerID

        if not player_id then return end

        local hero = PlayerResource:GetSelectedHeroEntity(player_id)

        if hero and not hero:IsNull() and hero:IsAlive() then

            if not hero:HasModifier("modifier_birzha_high_five") then

                hero:AddNewModifier(hero, nil, "modifier_birzha_high_five", {duration = 10})

            end

        end

    end)

    CustomGameEventManager:RegisterListener("set_player_tip_settings", function(_, keys)

        local player_id = keys.PlayerID

        if not player_id then return end

        if not IshakiMode.PlayerTipSettings then

            IshakiMode.PlayerTipSettings = {}

        end

        IshakiMode.PlayerTipSettings[player_id] = {

            theme = tostring(keys.theme or "1"),

            phrase = tostring(keys.phrase or "ХВАЛИТ")

        }

    end)

    CustomGameEventManager:RegisterListener("tip_player", function(_, keys)

        local caster = keys.PlayerID or keys.caster

        local target = keys.target

        if caster and target then

            local settings = (IshakiMode.PlayerTipSettings and IshakiMode.PlayerTipSettings[tonumber(caster)]) or {}

            local theme = keys.image or settings.theme or "1"

            local phrase = keys.phrase or settings.phrase or "ХВАЛИТ"

            self:TipPlayer(caster, target, theme, phrase)

        end

    end)

    ListenToGameEvent("dota_player_tipped", function(keys)

        local tipper = keys.tipper_player_id

        local target = keys.target_player_id

        if tipper and target then

            local settings = (IshakiMode.PlayerTipSettings and IshakiMode.PlayerTipSettings[tonumber(tipper)]) or {}

            IshakiMode:TipPlayer(tipper, target, settings.theme or "1", settings.phrase or "ХВАЛИТ")

        end

    end, nil)



    local xp_table = {}

    xp_table[1] = 0

    for i = 2, 50 do

        xp_table[i] = xp_table[i-1] + (i * 100 + 200)

    end

    gameMode:SetCustomXPRequiredToReachNextLevel(xp_table)

    

    gameMode:SetModifyExperienceFilter(function(ctx, filterTable)
        if IshakiMode and IshakiMode.ExperienceFilter then
            return IshakiMode:ExperienceFilter(filterTable)
        end
        return true
    end, self)

    gameMode:SetExecuteOrderFilter(function(ctx, filterTable)
        if IshakiMode and IshakiMode.ExecuteOrderFilter then
            return IshakiMode:ExecuteOrderFilter(filterTable)
        end
        return true
    end, self)

    gameMode:SetThink("GlobalMonitorThink", self, "GlobalMonitor", 1.0)

    

    local mapName = string.lower(GetMapName() or "")

    if string.find(mapName, "1x1") then

        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS, 1)

        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_BADGUYS, 1)

    else

        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_GOODGUYS, 5)

        GameRules:SetCustomGameTeamMaxPlayers(DOTA_TEAM_BADGUYS, 5)

    end

    

    gameMode:SetFreeCourierModeEnabled(true)

    

    self.nextGoldTime = 0

    

    ListenToGameEvent("game_rules_state_change", Dynamic_Wrap(IshakiMode, "OnGameRulesStateChange"), self)

    ListenToGameEvent("npc_spawned", Dynamic_Wrap(IshakiMode, "OnNPCSpawned"), self)

    ListenToGameEvent("entity_killed", Dynamic_Wrap(IshakiMode, "OnEntityKilled"), self)

    ListenToGameEvent("player_chat", Dynamic_Wrap(IshakiMode, "OnPlayerChat"), self)

    ListenToGameEvent("dota_item_purchased", function(keys)

        local player_id = keys.PlayerID

        if not player_id then return end

        local hero = PlayerResource:GetSelectedHeroEntity(player_id)

        if hero and not hero:IsNull() then

            IshakiMode:TransferStashToInventory(hero)

            Timers:CreateTimer(0.04, function()

                IshakiMode:TransferStashToInventory(hero)

            end)

            Timers:CreateTimer(0.15, function()

                IshakiMode:TransferStashToInventory(hero)

            end)

        end

    end, nil)





    Convars:RegisterCommand("custom_cast_command", Dynamic_Wrap(IshakiMode, "OnCustomCastCommand"), "Casts the custom ability", FCVAR_CHEAT)

    BlessingsManager:Init()

end



--------------------------------------------------------------------------------

-- Глобальные функции для поддержки талантов и Aghanim's Shard (Server & Client)

--------------------------------------------------------------------------------



-- 1. Серверные методы для CDOTA_BaseNPC

if IsServer() then

    function CDOTA_BaseNPC:HasTalent(talent_name)

        if not talent_name then return false end

        local talent = self:FindAbilityByName(talent_name)

        if talent and talent:GetLevel() > 0 then

            return true

        end

        return false

    end



    function CDOTA_BaseNPC:FindTalentValue(talent_name, key)

        if not talent_name then return 0 end

        if self:HasTalent(talent_name) then

            local value_name = key or "value"

            local talent = self:FindAbilityByName(talent_name)

            if talent then

                return talent:GetSpecialValueFor(value_name)

            end

        end

        return 0

    end



    function CDOTA_BaseNPC:HasShard()

        return self:HasModifier("modifier_item_aghanims_shard")

    end



    -- Совместимость для IshakiMode

    function IshakiMode:HasTalent(talent_name) return false end

    function IshakiMode:FindTalentValue(talent_name, key) return 0 end

    function IshakiMode:HasShard() return false end

end





-- =========================================================================

-- ОБХОД herolist.txt ("0") НА СТАДИИ ПИКА БЕЗ ЗАГЛУШЕК

-- =========================================================================



function IshakiMode:OnPlayerSelectedHeroCustom(keys)

    local playerID = keys.PlayerID

    local shortHeroName = keys.hero_name



    if not playerID or not PlayerResource:IsValidPlayerID(playerID) then return end

    if not shortHeroName then return end



    if self.PickedPlayers[playerID] then return end



    local heroData = VALID_CUSTOM_HEROES[shortHeroName]

    if not heroData then

        print("[IshakiMode] ОШИБКА: Герой '" .. tostring(shortHeroName) .. "' не найден в VALID_CUSTOM_HEROES!")

        return

    end



    local fullHeroName = heroData.name

    local heroID = DOTAGameManager:GetHeroIDByName(fullHeroName)

    if not heroID or heroID <= 0 then

        heroID = heroData.id

    end



    local player = PlayerResource:GetPlayer(playerID)

    if not player then return end



    self.PickedPlayers[playerID] = filename



    -- 1. МАГИЯ ЗДЕСЬ: Разрешаем этого героя персонально для этого игрока в обход "0" в herolist.txt!

    if heroID and heroID > 0 then

        GameRules:AddHeroToPlayerAvailability(playerID, heroID)

    end



    -- 2. Отправляем клиенту приказ выполнить штатный dota_select_hero по только что открытому герою

    CustomGameEventManager:Send_ServerToPlayer(player, "execute_native_hero_pick", {

        full_hero_name = fullHeroName

    })



    -- 3. Прекешим и проверяем через 0.2 сек: если Дота проглотила dota_select_hero на стадии пика — отлично!

    -- Если из-за кастомного HeroID > 150 или поздней стадии игры нативный пик не сработал —

    -- спавним напрямую через CreateHeroForPlayer (который полностью игнорирует herolist.txt) без всяких заглушек!

    PrecacheUnitByNameAsync(fullHeroName, function()

        Timers:CreateTimer(0.2, function()

            if not PlayerResource:HasSelectedHero(playerID) and not PlayerResource:GetSelectedHeroEntity(playerID) then

                local hero = CreateHeroForPlayer(fullHeroName, player)

                if hero then

                    hero:SetControllableByPlayer(playerID, false)

                    player:SetAssignedHeroEntity(hero)

                    hero:RespawnHero(false, false)



                    -- Переносим курьера игрока к фонтану/герою

                    Timers:CreateTimer(0.1, function()

                        local heroPos = hero:GetAbsOrigin()

                        local couriers = Entities:FindAllByClassname("npc_dota_courier")

                        for _, cr in pairs(couriers) do

                            if cr:GetPlayerOwnerID() == playerID or cr:GetTeamNumber() == hero:GetTeamNumber() then

                                FindClearSpaceForUnit(cr, heroPos, true)

                                cr:SetInitialGoalEntity(nil)

                            end

                        end

                    end)



                    print("[IshakiMode] Герой " .. fullHeroName .. " создан напрямую в обход herolist.txt!")

                end

            end



            CustomGameEventManager:Send_ServerToPlayer(player, "custom_hero_pick_success", {

                hero_name = fullHeroName

            })

        end)

    end, playerID)

end



function IshakiMode:OnGameRulesStateChange()

    local newState = GameRules:State_Get()

    if newState == DOTA_GAMERULES_STATE_HERO_SELECTION or newState == DOTA_GAMERULES_STATE_PRE_GAME then
        if DotaNewFirebase then DotaNewFirebase.LoadAllPlayers() end
    elseif newState == DOTA_GAMERULES_STATE_POST_GAME then
        if DotaNewFirebase then DotaNewFirebase.RecordMatchResult(DotaNewFirebase.lastWinnerTeam) end
    end

    

    -- Если время стадии пика вышло, а кто-то пикнул через CreateHeroForPlayer (в обход herolist.txt),

    -- не даем Доте выдать поверх него рандомного героя

    if newState == DOTA_GAMERULES_STATE_PRE_GAME then

        for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do

            if PlayerResource:IsValidPlayerID(playerID) then

                local hero = PlayerResource:GetSelectedHeroEntity(playerID)

                if hero and not hero:IsNull() then

                    hero:RemoveNoDraw()

                end

            end

        end

    end

end



-- =========================================================================

-- УПРАВЛЕНИЕ ДАННЫМИ ПРОФИЛЯ

-- =========================================================================



function IshakiMode:GetPlayerStats(playerID)

    if not self.PlayerStats then

        self.PlayerStats = {}

    end



    if not self.PlayerStats[playerID] then

        return {

            has_data = false,

            ["5v5"] = {

                title_tag = "5 НА 5",

                mmr = 0,

                rank_name = "Рекрут I",

                rank_icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex",

                wins = 0, losses = 0, current_streak = 0, best_streak = 0,

                top_hero_1 = nil, top_hero_2 = nil, top_hero_3 = nil,

                avg_kda = 0.0, avg_kills = 0.0, avg_deaths = 0.0, avg_assists = 0.0,

                avg_gpm = 0, record_kills = 0, record_damage = 0, record_gold = 0

            },

            ["1v1"] = {

                title_tag = "1 НА 1",

                mmr = 0,

                rank_name = "Рекрут I",

                rank_icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex",

                wins = 0, losses = 0, current_streak = 0, best_streak = 0,

                top_hero_1 = nil, top_hero_2 = nil, top_hero_3 = nil,

                avg_kda = 0.0, avg_kills = 0.0, avg_deaths = 0.0, avg_assists = 0.0,

                avg_gpm = 0, record_kills = 0, record_damage = 0, record_gold = 0

            }

        }

    end



    local stats = self.PlayerStats[playerID]

    stats.has_data = true

    return stats

end



function IshakiMode:OnRequestPlayerProfile(keys)

    local playerID = keys.PlayerID or keys.playerid

    if not playerID then return end



    local player = PlayerResource:GetPlayer(playerID)

    if not player then return end



    local stats = self:GetPlayerStats(playerID)

    CustomGameEventManager:Send_ServerToPlayer(player, "update_player_profile", stats)

    if DotaNewFirebase then DotaNewFirebase.LoadPlayerProfile(playerID, keys.force == 1 or keys.force == true) end

end



function IshakiMode:UpdatePlayerStats(playerID, newStats)

    if not self.PlayerStats then self.PlayerStats = {} end

    if not self.PlayerStats[playerID] then self.PlayerStats[playerID] = {} end



    local stats = self.PlayerStats[playerID]

    stats.has_data = true



    for mode, modeData in pairs(newStats) do

        if not stats[mode] then stats[mode] = {} end

        for k, v in pairs(modeData) do

            stats[mode][k] = v

        end

    end



    local player = PlayerResource:GetPlayer(playerID)

    if player then

        CustomGameEventManager:Send_ServerToPlayer(player, "update_player_profile", stats)

    end

end



-- =========================================================================

-- ИГРОВЫЕ ЦИКЛЫ И СОБЫТИЯ

-- =========================================================================



function IshakiMode:GlobalMonitorThink()
    local heroes = HeroList:GetAllHeroes()

        -- Мгновенная доставка предметов из стэша для всех героев на карте

        for _, h in pairs(heroes) do

            if h and not h:IsNull() and h:IsRealHero() then

                if self.AttachShopTriggerToHero and not h._has_personal_shop_trigger then
                    self:AttachShopTriggerToHero(h)
                end
                self:TransferStashToInventory(h)

            end

        end



    if BlessingsManager then
        BlessingsManager:Think()
    end

    -- Защита от пика Meepo и Tinker ботами на стадии выбора
    local currentGameState = GameRules:State_Get()
    if currentGameState == DOTA_GAMERULES_STATE_HERO_SELECTION or currentGameState == DOTA_GAMERULES_STATE_STRATEGY_TIME or currentGameState == DOTA_GAMERULES_STATE_PRE_GAME then
        for bPid = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
            if PlayerResource:IsValidPlayerID(bPid) and PlayerResource:IsFakeClient(bPid) then
                local botSelected = PlayerResource:GetSelectedHeroName(bPid)
                if botSelected == "npc_dota_hero_meepo" or botSelected == "npc_dota_hero_tinker" then
                    local botPlayer = PlayerResource:GetPlayer(bPid)
                    if botPlayer then
                        local safeBotPool = { "npc_dota_hero_axe", "npc_dota_hero_dragon_knight", "npc_dota_hero_sven", "npc_dota_hero_juggernaut", "npc_dota_hero_sniper", "npc_dota_hero_viper", "npc_dota_hero_drow_ranger", "npc_dota_hero_luna", "npc_dota_hero_crystal_maiden", "npc_dota_hero_lina", "npc_dota_hero_lion", "npc_dota_hero_witch_doctor", "npc_dota_hero_skeleton_king", "npc_dota_hero_tidehunter", "npc_dota_hero_bristleback" }
                        botPlayer:SetSelectedHero(safeBotPool[RandomInt(1, #safeBotPool)])
                    end
                end
            end
        end
    end



    local mapName = string.lower(GetMapName() or "")

    if string.find(mapName, "1x1") and not self.b1v1GameOver then

        if GameRules:State_Get() == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then

            local dotaTime = GameRules:GetDOTATime(false, false)

            if not self.b1v1Warn40 and dotaTime >= 1200 and dotaTime < 1205 then

                self.b1v1Warn40 = true

                GameRules:SendCustomMessage("<font color='#FFFF00'><b>[1x1] Внимание: До окончания матча осталось 5 минут!</b></font>", 0, 0)

            end

            if not self.b1v1Warn44 and dotaTime >= 1440 and dotaTime < 1445 then

                self.b1v1Warn44 = true

                GameRules:SendCustomMessage("<font color='#FFAA00'><b>[1x1] Внимание: До окончания матча осталась 1 минута!</b></font>", 0, 0)

            end

            if dotaTime >= 1500 then

                local goodKills = PlayerResource:GetTeamKills(DOTA_TEAM_GOODGUYS) or 0

                local badKills = PlayerResource:GetTeamKills(DOTA_TEAM_BADGUYS) or 0

                local winner = DOTA_TEAM_GOODGUYS

                local detail = ""

                if badKills > goodKills then

                    winner = DOTA_TEAM_BADGUYS

                    detail = "по убийствам (" .. badKills .. " против " .. goodKills .. ")"

                elseif goodKills > badKills then

                    winner = DOTA_TEAM_GOODGUYS

                    detail = "по убийствам (" .. goodKills .. " против " .. badKills .. ")"

                else

                    local aliveGood = 0

                    local aliveBad = 0

                    for _, tower in pairs(Entities:FindAllByClassname("npc_dota_tower")) do

                        if tower and not tower:IsNull() and tower:IsAlive() then

                            if tower:GetTeamNumber() == DOTA_TEAM_GOODGUYS then

                                aliveGood = aliveGood + 1

                            elseif tower:GetTeamNumber() == DOTA_TEAM_BADGUYS then

                                aliveBad = aliveBad + 1

                            end

                        end

                    end

                    if aliveBad > aliveGood then

                        winner = DOTA_TEAM_BADGUYS

                        detail = "по уцелевшим башням (" .. aliveBad .. " против " .. aliveGood .. ")"

                    elseif aliveGood > aliveBad then

                        winner = DOTA_TEAM_GOODGUYS

                        detail = "по уцелевшим башням (" .. aliveGood .. " против " .. aliveBad .. ")"

                    else

                        local goodNet = 0

                        local badNet = 0

                        for pID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do

                            if PlayerResource:IsValidPlayerID(pID) then

                                local t = PlayerResource:GetTeam(pID)

                                local nw = PlayerResource:GetNetWorth(pID) or 0

                                if t == DOTA_TEAM_GOODGUYS then goodNet = goodNet + nw end

                                if t == DOTA_TEAM_BADGUYS then badNet = badNet + nw end

                            end

                        end

                        if badNet > goodNet then

                            winner = DOTA_TEAM_BADGUYS

                            detail = "по общей стоимости"

                        else

                            winner = DOTA_TEAM_GOODGUYS

                            detail = "по общей стоимости"

                        end

                    end

                end



                local winName = (winner == DOTA_TEAM_GOODGUYS) and "Свет" or "Тьма"

                local reason = "Время матча вышло (45 минут)! Победитель: " .. winName .. " " .. detail

                self:End1v1Match(winner, reason)

            end

        end

    end



    local gameMode = GameRules:GetGameModeEntity()



    local akashi = self.AkashiEntity

    if akashi and akashi:IsNull() then akashi = nil end



    if akashi then

        gameMode:SetMaximumAttackSpeed(900)

        self.AkashiPresent = true

        local team = akashi:GetTeamNumber()

        for _, hero in pairs(heroes) do

            if hero:GetTeamNumber() == team then

                if not hero:HasModifier("modifier_akashi_absolute_command") then

                    local abil = akashi:FindAbilityByName("akashi_absolute_command")

                    if abil then

                        hero:AddNewModifier(akashi, abil, "modifier_akashi_absolute_command", {})

                    end

                end

            end

        end

    else

        gameMode:SetMaximumAttackSpeed(700)

        self.AkashiPresent = false

        for _, h in pairs(heroes) do

            if h:GetUnitName() == "npc_dota_hero_akashi" then

                self.AkashiEntity = h

                break

            end

        end

    end

    return 1.0

end



function IshakiMode:ExperienceFilter(filterTable)

    local hero_index = filterTable["hero_entindex_const"]

    if not hero_index then return true end



function MigiCanCastItem(hero, item_name)

    if not hero or hero:IsNull() then return false end

    

    -- Если взят 25 талант, разрешены любые предметы

    local talent = hero:FindAbilityByName("special_bonus_birzha_migi_7")

    if talent and talent:GetLevel() > 0 then

        return true

    end



    if not item_name then return false end



    -- Каждый том (tome of knowledge, tome of agility, strength, intelligence, luoshu, ability_reset и т.д.)

    if string.find(item_name, "tome") then return true end



    -- Каждый moon предмет (moon shard, moon kaya, moon sange, moon yasha, moon aghanim и т.д.)

    if string.find(item_name, "moon") then return true end



    -- Все виды radiance (radiance, radiance_2, health_radiance, mana_radiance и т.д.)

    if string.find(item_name, "radiance") then return true end



    -- Оба варда (observer, sentry, dispenser)

    if string.find(item_name, "ward") then return true end



    -- Конкретные разрешенные предметы

    local allowed_items = {

        ["item_skull_of_midas"] = true,

        ["item_ledger_of_midas_1"] = true,

        ["item_ledger_of_midas_2"] = true,

        ["item_hand_of_midas"] = true,

        ["item_midas_crown"] = true,

        ["item_midas_crown_1"] = true,

        ["item_midas_crown_2"] = true,

        ["item_midas_armlet"] = true,

        ["item_enchanted_mango"] = true,

        ["item_bottle"] = true,

        ["item_blood_grenade"] = true,

        ["item_dust"] = true,

        ["item_smoke_of_deceit"] = true,

        ["item_power_treads"] = true,

        ["item_ultimate_scepter_2"] = true,

        ["item_ultimate_scepter_roshan"] = true,

        ["item_ultimate_scepter"] = true,

        ["item_wings_of_haste"] = true,

    }



    if allowed_items[item_name] then

        return true

    end



    return false

end



function IshakiMode:AttachShopTriggerToHero(hero)
    if not hero or hero:IsNull() or not hero:IsRealHero() or hero:IsIllusion() then return end
    if hero._has_personal_shop_trigger then return end

    local baseShop = Entities:FindByClassname(nil, "trigger_shop")
    if baseShop then
        local modelName = baseShop:GetModelName()
        if modelName and modelName ~= "" then
            pcall(function()
                local trigger = SpawnEntityFromTableSynchronous("trigger_shop", {
                    origin = hero:GetAbsOrigin(),
                    model = modelName,
                    shoptype = DOTA_SHOP_HOME,
                })
                if trigger then
                    trigger:SetParent(hero, "")
                    hero._has_personal_shop_trigger = true
                end
            end)
        end
    end
end

function IshakiMode:ExpandShopTriggers()
    local shops = Entities:FindAllByClassname("trigger_shop")
    for _, shop in pairs(shops) do
        if shop and not shop:IsNull() then
            pcall(function() shop:SetShopType(DOTA_SHOP_HOME) end)
            pcall(function() shop:SetModelScale(200) end)
            pcall(function() shop:SetCollisionBounds(Vector(-50000, -50000, -50000), Vector(50000, 50000, 50000)) end)
        end
    end
end

function IshakiMode:TransferStashToInventory(hero)
    if not hero or hero:IsNull() or not hero:IsRealHero() then return end

    -- 1. Transfer any items from stash to inventory using TakeItem + AddItem (natively auto-combines recipes!)
    local had_transfer = false
    for stash_slot = 9, 14 do
        local item = hero:GetItemInSlot(stash_slot)
        if item and not item:IsNull() then
            hero:TakeItem(item)
            local added = hero:AddItem(item)
            if not added then
                local bp_placed = false
                for bp_slot = 6, 8 do
                    if not hero:GetItemInSlot(bp_slot) then
                        hero:SwapItems(stash_slot, bp_slot)
                        bp_placed = true
                        break
                    end
                end
                if not bp_placed then
                    hero:AddItem(item)
                end
            end
            had_transfer = true
        end
    end

    -- 2. Force recipe combining in inventory: cycle recipes/components via TakeItem + AddItem to trigger instant crafting!
    for slot = 0, 5 do
        local item = hero:GetItemInSlot(slot)
        if item and not item:IsNull() and not item:IsCombineLocked() then
            local name = item:GetAbilityName()
            if string.find(name, "recipe") then
                hero:TakeItem(item)
                hero:AddItem(item)
            end
        end
    end

    if had_transfer then
        for slot = 0, 5 do
            local item = hero:GetItemInSlot(slot)
            if item and not item:IsNull() and not item:IsCombineLocked() then
                hero:TakeItem(item)
                hero:AddItem(item)
            end
        end
    end
end

function IshakiMode:ExecuteOrderFilter(filterTable)

    -- Мгновенная доставка купленного предмета прямо в инвентарь (магазин на всю карту)

    if filterTable.order_type == DOTA_UNIT_ORDER_PURCHASE_ITEM then

        local pID = filterTable.issuer_player_id_const

        if pID and pID >= 0 then

            local hero = PlayerResource:GetSelectedHeroEntity(pID)

            if hero and not hero:IsNull() then

                Timers:CreateTimer(0.04, function()

                    IshakiMode:TransferStashToInventory(hero)

                end)

                Timers:CreateTimer(0.15, function()

                    IshakiMode:TransferStashToInventory(hero)

                end)

            end

        end

    end





    -- Проверка использования предметов для Миги в союзнике

    if filterTable.units and filterTable.entindex_ability then

        local unit = EntIndexToHScript(filterTable.units["0"])

        if unit and not unit:IsNull() and unit:HasModifier("modifier_migi_inside_caster") then

            local ability = EntIndexToHScript(filterTable.entindex_ability)

            if ability and not ability:IsNull() and ability:IsItem() then

                local item_name = ability:GetAbilityName()

                if not MigiCanCastItem(unit, item_name) then

                    local player = unit:GetPlayerOwner()

                    if player then

                        CustomGameEventManager:Send_ServerToPlayer(player, "display_custom_error", { message = "#migi_talent_required" })

                    end

                    return false

                end

            end

        end

    end



    -- Сохраняем работу DragonWishFilter из 10v10

    if filterTable.order_type == DOTA_UNIT_ORDER_CAST_TARGET and filterTable.entindex_ability and filterTable.entindex_target then

        local ability = EntIndexToHScript(filterTable.entindex_ability)

        local target = EntIndexToHScript(filterTable.entindex_target)

        if ability and target and not ability:IsNull() and not target:IsNull() then

            if ability:GetAbilityName() == "item_solar_crest" and target:GetTeamNumber() ~= ability:GetCaster():GetTeamNumber() then

                return false

            end

            if ability:GetAbilityName() == "axe_culling_blade" and target:HasModifier("modifier_item_helm_of_the_undying_active") then

                return false

            end

        end

    end



    -- Поддержка VectorTarget и Overlord

    if VectorTarget and VectorTarget.OrderFilter then

        return VectorTarget:OrderFilter(filterTable)

    end

    return true

end

    local hero = EntIndexToHScript(hero_index)

    if hero and hero:GetLevel() >= 50 then

        local akashi = self.AkashiEntity

        if not akashi or akashi:IsNull() or akashi:GetTeamNumber() ~= hero:GetTeamNumber() then

            filterTable["experience"] = 0

            return false

        end

    end

    return true

end



function IshakiMode:OnNPCSpawned(keys)

    local npc = EntIndexToHScript(keys.entindex)

    if not npc then return end



    if npc:IsRealHero() then

        Timers:CreateTimer(0.1, function()

            if npc and not npc:IsNull() then

                self:TransferStashToInventory(npc)

            end

        end)

    end





    local mapName = string.lower(GetMapName() or "")

    local isLaneCreep = false

    if npc.IsLaneCreep then

        isLaneCreep = npc:IsLaneCreep()

    elseif npc.IsCreep and npc:IsCreep() and not npc:IsNeutralUnitType() and not npc:IsAncient() and npc:GetClassname() == "npc_dota_creep_lane" then

        isLaneCreep = true

    end



    if string.find(mapName, "1x1") and isLaneCreep then

        local isSideLane = false

        local goal = npc:GetInitialGoalEntity()

        if goal and not goal:IsNull() then

            local gName = string.lower(goal:GetName() or "")

            if string.find(gName, "top") or string.find(gName, "bot") then

                isSideLane = true

            end

        end



        if not isSideLane then

            local pos = npc:GetAbsOrigin()

            -- Top lane spawn: (pos.y - pos.x) > 1800

            -- Bot lane spawn: (pos.x - pos.y) > 1800

            if (pos.y - pos.x > 1800) or (pos.x - pos.y > 1800) then

                isSideLane = true

            end

        end



        if isSideLane then

            npc:AddEffects(EF_NODRAW)

            Timers:CreateTimer(0.01, function()

                if npc and not npc:IsNull() then

                    npc:RemoveSelf()

                end

            end)

            return

        end

    end



    if npc:IsCourier() and not npc.bSpawnPlaced then

        npc.bSpawnPlaced = true

        local cTeam = npc:GetTeamNumber()

        local cOwner = npc:GetPlayerOwnerID()

        Timers:CreateTimer(0.1, function()

            if not npc or npc:IsNull() then return end

            local targetPos = nil

            if cOwner and cOwner >= 0 then

                local hHero = PlayerResource:GetSelectedHeroEntity(cOwner)

                if hHero and not hHero:IsNull() then

                    targetPos = hHero:GetAbsOrigin()

                end

            end

            if not targetPos then

                local forts = Entities:FindAllByClassname("npc_dota_fort")

                for _, f in pairs(forts) do

                    if f:GetTeamNumber() == cTeam then

                        targetPos = f:GetAbsOrigin()

                        break

                    end

                end

            end

            if not targetPos then

                local fountain = Entities:FindByClassname(nil, "ent_dota_fountain")

                if fountain then

                    targetPos = fountain:GetAbsOrigin()

                end

            end

            if targetPos then

                FindClearSpaceForUnit(npc, targetPos, true)

                npc:SetInitialGoalEntity(nil)

            end

        end)

        return

    end



    if not npc:IsHero() then return end



    if npc:GetUnitName() == "npc_dota_hero_lone_druid" then

        local function HideWearables()

            if not npc or npc:IsNull() then return end

            local children = npc:GetChildren()

            for _, child in pairs(children) do

                if child and not child:IsNull() and child:GetClassname() == "dota_item_wearable" then

                    child:AddEffects(EF_NODRAW)

                end

            end

        end

        Timers:CreateTimer(0.03, function() HideWearables() end)

        Timers:CreateTimer(0.1, function() HideWearables() end)

        Timers:CreateTimer(0.5, function() HideWearables() end)

    end



    if npc:IsRealHero() and not npc:IsClone() and not npc:IsTempestDouble() then
        local pID = npc:GetPlayerID()
        local unitName = npc:GetUnitName()

        -- Защита: боты не могут играть на Meepo и Tinker
        if (unitName == "npc_dota_hero_meepo" or unitName == "npc_dota_hero_tinker") and not npc._bBotHeroReplacing then
            local isBot = false
            if pID and pID >= 0 then
                if PlayerResource:IsFakeClient(pID) then
                    isBot = true
                elseif not PlayerResource:IsConnected(pID) and (not PlayerResource:GetSteamAccountID(pID) or PlayerResource:GetSteamAccountID(pID) == 0) then
                    isBot = true
                end
            end
            if isBot then
                npc._bBotHeroReplacing = true
                local safeBotPool = {
                    "npc_dota_hero_axe",
                    "npc_dota_hero_dragon_knight",
                    "npc_dota_hero_sven",
                    "npc_dota_hero_juggernaut",
                    "npc_dota_hero_sniper",
                    "npc_dota_hero_viper",
                    "npc_dota_hero_drow_ranger",
                    "npc_dota_hero_luna",
                    "npc_dota_hero_crystal_maiden",
                    "npc_dota_hero_lina",
                    "npc_dota_hero_lion",
                    "npc_dota_hero_witch_doctor",
                    "npc_dota_hero_skeleton_king",
                    "npc_dota_hero_tidehunter",
                    "npc_dota_hero_bristleback",
                    "npc_dota_hero_kunkka",
                    "npc_dota_hero_lich",
                    "npc_dota_hero_ogre_magi",
                    "npc_dota_hero_chaos_knight",
                    "npc_dota_hero_bounty_hunter"
                }
                local repHero = safeBotPool[RandomInt(1, #safeBotPool)]
                Timers:CreateTimer(0.05, function()
                    if npc and not npc:IsNull() then
                        local curGold = PlayerResource:GetGold(pID)
                        PlayerResource:ReplaceHeroWith(pID, repHero, curGold, 0)
                    end
                end)
                return
            end
        end

        if pID and pID >= 0 then

            self.PickedPlayers[pID] = true

            local p = PlayerResource:GetPlayer(pID)

            if p then

                CustomGameEventManager:Send_ServerToPlayer(p, "custom_hero_pick_success", {

                    hero_name = npc:GetUnitName()

                })

                local stats = self:GetPlayerStats(pID)

                CustomGameEventManager:Send_ServerToPlayer(p, "update_player_profile", stats)

            end

        end

    end



    if npc:GetUnitName() == "npc_dota_hero_akashi" then

        self.AkashiEntity = npc

    end

    

    if self.AkashiEntity and not self.AkashiEntity:IsNull() then

        if npc:GetTeamNumber() == self.AkashiEntity:GetTeamNumber() then

            local abil = self.AkashiEntity:FindAbilityByName("akashi_absolute_command")

            if abil then

                npc:AddNewModifier(self.AkashiEntity, abil, "modifier_akashi_absolute_command", {})

            end

        end

    end

end



function IshakiMode:OnEntityKilled(keys)

    local killedUnit = EntIndexToHScript(keys.entindex_killed)

    if not killedUnit then return end



    local mapName = string.lower(GetMapName() or "")

    if string.find(mapName, "1x1") and not self.b1v1GameOver then

        if killedUnit:IsTower() then

            local uName = string.lower(killedUnit:GetUnitName() or "")

            local entName = string.lower(killedUnit:GetName() or "")

            if string.find(uName, "tower2") or string.find(entName, "tower2") then

                local killedTeam = killedUnit:GetTeamNumber()

                if killedTeam == DOTA_TEAM_GOODGUYS then

                    self:End1v1Match(DOTA_TEAM_BADGUYS, "Пала Т2 башня Сил Света! Победа Сил Тьмы!")

                elseif killedTeam == DOTA_TEAM_BADGUYS then

                    self:End1v1Match(DOTA_TEAM_GOODGUYS, "Пала Т2 башня Сил Тьмы! Победа Сил Света!")

                end

            end

        end

    end



    if killedUnit:IsRealHero() and not killedUnit:IsReincarnating() then

        local heroLevel = killedUnit:GetLevel()

        

        if heroLevel > 30 then

            killedUnit:SetContextThink("FixRespawnTime", function()

                if killedUnit and not killedUnit:IsNull() and not killedUnit:IsAlive() then

                    killedUnit:SetTimeUntilRespawn(130)

                end

                return nil

            end, 0.5)

        end

    end

end



function IshakiMode:End1v1Match(winnerTeam, reason)

    if self.b1v1GameOver then return end

    self.b1v1GameOver = true



    if reason then

        GameRules:SendCustomMessage("<font color='#FF4444'><b>" .. reason .. "</b></font>", 0, 0)

    end



    local ancients = Entities:FindAllByClassname("dota_fort")

    if not ancients or #ancients == 0 then

        ancients = {}

        local radFort = Entities:FindByName(nil, "dota_goodguys_fort")

        local direFort = Entities:FindByName(nil, "dota_badguys_fort")

        if radFort then table.insert(ancients, radFort) end

        if direFort then table.insert(ancients, direFort) end

    end



    for _, ancient in pairs(ancients) do

        if ancient and not ancient:IsNull() and ancient:GetTeamNumber() ~= winnerTeam then

            ancient:Kill(nil, nil)

        end

    end



    if BirzhaGameMode and BirzhaGameMode.AddScoreToTeam then

        BirzhaGameMode:AddScoreToTeam(winnerTeam, 150)

    end



    if DotaNewFirebase then
        DotaNewFirebase.lastWinnerTeam = winnerTeam
        DotaNewFirebase.RecordMatchResult(winnerTeam)
    end

    Timers:CreateTimer(1.0, function()

        GameRules:SetGameWinner(winnerTeam)

    end)

end



function IshakiMode:TipPlayer(tipperID, targetID, image, phrase)

    tipperID = tonumber(tipperID)

    targetID = tonumber(targetID)

    if not tipperID or not targetID then return end

    if tipperID == targetID then return end



    local settings = (self.PlayerTipSettings and self.PlayerTipSettings[tipperID]) or {}

    image = image or settings.theme or "1"

    phrase = phrase or settings.phrase or "ХВАЛИТ"



    local upperPhrase = string.upper(tostring(phrase))

    if string.find(upperPhrase, "НАЙС") then

        EmitGlobalSound("Tip_Nais_Igraesh")

    elseif string.find(upperPhrase, "ЗАВАЛИСЬ") then

        EmitGlobalSound("Tip_Zavalis")

    elseif string.find(upperPhrase, "СДАВАЙСЯ") then

        EmitGlobalSound("Tip_Sdavaysya")

    elseif string.find(upperPhrase, "С ТОБОЙ") or string.find(upperPhrase, "НЕ ВЫИГРАТЬ") then

        EmitGlobalSound("Tip_Stoboy_Nam_Ne_Vyigrat")

    end



    CustomGameEventManager:Send_ServerToAllClients("PlayerTipped", {

        caster = tipperID,

        target = targetID,

        image = tostring(image or "1"),

        phrase = tostring(phrase or "ХВАЛИТ")

    })

end



function IshakiMode:OnPlayerChat(keys)

    local playerID = keys.playerid

    local text = keys.text



    if string.sub(text, 1, 5) == "-tip " or string.sub(text, 1, 5) == "-тип " then

        local targetID = tonumber(string.sub(text, 6))

        if targetID then

            self:TipPlayer(playerID, targetID, "1")

        end

    end



    if text == "-враг" then

        local hero = PlayerResource:GetSelectedHeroEntity(playerID)

        if not hero then return end



        local enemyTeam = DOTA_TEAM_BADGUYS

        if hero:GetTeamNumber() == DOTA_TEAM_BADGUYS then

            enemyTeam = DOTA_TEAM_GOODGUYS

        end



        local spawnPos = hero:GetAbsOrigin() + hero:GetForwardVector() * 150

        local enemyHero = CreateUnitByName("npc_dota_hero_axe", spawnPos, true, nil, nil, enemyTeam)



        if enemyHero then

            enemyHero:SetControllableByPlayer(-1, false)

            enemyHero:FaceTowards(hero:GetAbsOrigin())

        end

    end

end



function IshakiMode:OnCustomCastCommand(cmdName, abilityName)

    local cmdPlayer = Convars:GetCommandClient()

    if not cmdPlayer then return end

    local playerID = cmdPlayer:GetPlayerID()

    local playerHero = PlayerResource:GetSelectedHeroEntity(playerID)

    if playerHero and playerHero:IsAlive() then

        local ability = playerHero:FindAbilityByName(abilityName)

        if ability and ability:IsFullyCastable() then

            playerHero:CastAbilityNoTarget(ability, playerID)

        end

    end

end