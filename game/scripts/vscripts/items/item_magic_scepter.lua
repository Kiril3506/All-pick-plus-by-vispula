LinkLuaModifier("modifier_item_magic_scepter", "items/item_magic_scepter.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magic_scepter_active", "items/item_magic_scepter.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_magic_scepter_stats", "items/item_magic_scepter.lua", LUA_MODIFIER_MOTION_NONE)

item_magic_scepter = class({})

function item_magic_scepter:GetIntrinsicModifierName()
    return "modifier_item_magic_scepter"
end

function item_magic_scepter:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("active_boost_duration") -- 4 секунды

    caster:EmitSound("arcane_scepter")
    caster:AddNewModifier(caster, self, "modifier_item_magic_scepter_active", { duration = duration })
end

--------------------------------------------------------------------------------
-- Основной пассивный модификатор (Логика Spell Amp от Интеллекта)
--------------------------------------------------------------------------------
modifier_item_magic_scepter = class({})

function modifier_item_magic_scepter:IsHidden() return true end
function modifier_item_magic_scepter:IsPurgable() return false end
function modifier_item_magic_scepter:RemoveOnDeath() return false end
function modifier_item_magic_scepter:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_magic_scepter:OnCreated()
    if IsServer() then
        -- Накладываем статы интеллекта при создании
        if self:GetAbility() then
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_magic_scepter_stats", {})
        end
    end
end

function modifier_item_magic_scepter:OnDestroy()
    if IsServer() then
        -- Удаляем интеллект, когда предмет выкладывают
        self:GetParent():RemoveModifierByName("modifier_item_magic_scepter_stats")
    end
end

function modifier_item_magic_scepter:DeclareFunctions()
    return { MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE }
end

function modifier_item_magic_scepter:GetModifierSpellAmplify_Percentage()
    if not self:GetAbility() then return 0 end
    -- Spell Amp: Интеллект * 0.12 (spell_amp_per_int)
    local intel = self:GetParent():GetIntellect(false)
    return intel * self:GetAbility():GetSpecialValueFor("spell_amp_per_int")
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР СТАТОВ (Фикс бесконечного суммирования)
--------------------------------------------------------------------------------
modifier_item_magic_scepter_stats = class({})

function modifier_item_magic_scepter_stats:IsHidden() return true end
function modifier_item_magic_scepter_stats:IsPurgable() return false end
function modifier_item_magic_scepter_stats:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_magic_scepter_stats:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS, -- bonus_intelligence: 60
    }
end

function modifier_item_magic_scepter_stats:GetModifierBonusStats_Intellect() 
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("bonus_intelligence") or 0 
end

--------------------------------------------------------------------------------
-- Активный бафф (+50% Spell Amp)
--------------------------------------------------------------------------------
modifier_item_magic_scepter_active = class({})

function modifier_item_magic_scepter_active:GetTexture() return "magic_scepter" end

function modifier_item_magic_scepter_active:DeclareFunctions()
    return { MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE }
end

function modifier_item_magic_scepter_active:GetModifierSpellAmplify_Percentage()
    -- active_boost: +50% урона заклинаний
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("active_boost") or 0
end

function modifier_item_magic_scepter_active:GetEffectName()
    return "particles/items4_fx/arcane_scepter.vpcf"
end

function modifier_item_magic_scepter_active:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end