function get_hud() {
    var p = $.GetContextPanel();
    while (p !== null && p.id !== "Hud") {
        p = p.GetParent();
    }
    return p;
}

function find_hud_element(find) {
    return get_hud().FindChildTraverse(find);
}

function FindDotaHudElement(id) {
    return find_hud_element(id);
}

if (!GameEvents.Subscribe_custom) {
    GameEvents.Subscribe_custom = function(eventName, callback) {
        return GameEvents.Subscribe(eventName, callback);
    };
}

if (!Game.GetHeroImage) {
    Game.GetHeroImage = function(id, hero_name) {
        if (!hero_name && id !== undefined) {
            var info = Game.GetPlayerInfo(id);
            if (info && info.player_selected_hero) {
                hero_name = info.player_selected_hero;
            }
        }
        return hero_name || "npc_dota_hero_default";
    };
}
