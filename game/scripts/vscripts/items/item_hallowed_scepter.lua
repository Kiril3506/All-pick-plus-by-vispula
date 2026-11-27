LinkLuaModifier("modifier_item_hallowed_scepter", "items/item_hallowed_scepter.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hallowed_scepter_active", "items/item_hallowed_scepter.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_hallowed_scepter_stats", "items/item_hallowed_scepter.lua", LUA_MODIFIER_MOTION_NONE)

item_hallowed_scepter = class({})

function item_hallowed_scepter:GetIntrinsicModifierName()
    return "modifier_item_hallowed_scepter"
end

function item_hallowed_scepter:OnSpellStart()
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("active_boost_duration") -- 4 секунды

    caster:EmitSound("arcane_scepter")
    caster:AddNewModifier(caster, self, "modifier_item_hallowed_scepter_active", { duration = duration })
end

--------------------------------------------------------------------------------
-- ОСНОВНОЙ МОДИФИКАТОР (ЛОГИКА SPELL AMP ОТ ИНТЕЛЛЕКТА)
--------------------------------------------------------------------------------
modifier_item_hallowed_scepter = class({})

function modifier_item_hallowed_scepter:IsHidden() return true end
function modifier_item_hallowed_scepter:IsPurgable() return false end
function modifier_item_hallowed_scepter:RemoveOnDeath() return false end
function modifier_item_hallowed_scepter:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_hallowed_scepter:OnCreated()
    if IsServer() then
        -- Накладываем статы интеллекта
        if self:GetAbility() then
            self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_item_hallowed_scepter_stats", {})
        end
    end
end

function modifier_item_hallowed_scepter:OnDestroy()
    if IsServer() then
        -- ПРИНУДИТЕЛЬНО удаляем интеллект, когда предмет выкладывают
        self:GetParent():RemoveModifierByName("modifier_item_hallowed_scepter_stats")
    end
end

function modifier_item_hallowed_scepter:DeclareFunctions()
    return { MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE }
end

function modifier_item_hallowed_scepter:GetModifierSpellAmplify_Percentage()
    if not self:GetAbility() then return 0 end
    -- Spell Amp: Интеллект * 0.2 (spell_amp_per_int)
    local intel = self:GetParent():GetIntellect(false)
    return intel * self:GetAbility():GetSpecialValueFor("spell_amp_per_int")
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР СТАТОВ (БЕЗ СТАКАНЬЯ ПРИ ПЕРЕКЛАДЫВАНИИ)
--------------------------------------------------------------------------------
modifier_item_hallowed_scepter_stats = class({})

function modifier_item_hallowed_scepter_stats:IsHidden() return true end
function modifier_item_hallowed_scepter_stats:IsPurgable() return false end
function modifier_item_hallowed_scepter_stats:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_hallowed_scepter_stats:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS, -- bonus_intelligence: 120
    }
end

function modifier_item_hallowed_scepter_stats:GetModifierBonusStats_Intellect() 
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("bonus_intelligence") or 0 
end

--------------------------------------------------------------------------------
-- АКТИВНЫЙ БАФФ (+100% SPELL AMP)
--------------------------------------------------------------------------------
modifier_item_hallowed_scepter_active = class({})

function modifier_item_hallowed_scepter_active:GetTexture() return "hallowed_scepter" end

function modifier_item_hallowed_scepter_active:DeclareFunctions()
    return { MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE }
end

function modifier_item_hallowed_scepter_active:GetModifierSpellAmplify_Percentage()
    -- active_boost: +100% урона заклинаний
    return self:GetAbility() and self:GetAbility():GetSpecialValueFor("active_boost") or 0
end

function modifier_item_hallowed_scepter_active:GetEffectName()
    return "particles/items4_fx/arcane_scepter.vpcf"
end

function modifier_item_hallowed_scepter_active:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end