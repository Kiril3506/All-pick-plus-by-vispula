-- Firebase Realtime Database Profile & Match History Backend for dotanew (IshakiMode)
-- Stores per-mode (5v5 / 1v1) MMR, rank, wins/losses, streaks, top 3 heroes, KDA/GPM averages, records & match history

if DotaNewFirebase == nil then
	_G.DotaNewFirebase = {}
end

local FB = _G.DotaNewFirebase

FB.DATABASE_URL = "https://dota1x6-ec581-default-rtdb.europe-west1.firebasedatabase.app"
FB.SERVER_SECRET = "fbk_dotanew_7a3c9e1f4b2d8056c1e8a4f2d9b3067a"
FB.BASE_PATH = FB.DATABASE_URL .. "/dotanew_v1/" .. FB.SERVER_SECRET

FB.MMR_DELTA_WIN = 25
FB.MMR_DELTA_LOSS = -25
FB.MIN_MATCH_DURATION = 15 * 60 -- 15 минут
FB.MIN_PLAYERS_PER_TEAM_5V5 = 3
FB.MIN_PLAYERS_PER_TEAM_1V1 = 1

FB.loadedAccounts = FB.loadedAccounts or {}
FB.playerServerStatus = FB.playerServerStatus or {}
FB.matchRecorded = FB.matchRecorded or false
FB.lastWinnerTeam = FB.lastWinnerTeam or nil

--------------------------------------------------------------------------------
-- Rank Ladder Helper (Russian Dota 2 Ranks)
--------------------------------------------------------------------------------

local RANK_TIERS = {
	{ min = 0,    name = "Рекрут I",    icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex" },
	{ min = 150,  name = "Рекрут II",   icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex" },
	{ min = 300,  name = "Рекрут III",  icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex" },
	{ min = 450,  name = "Рекрут IV",   icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex" },
	{ min = 600,  name = "Рекрут V",    icon = "s2r://panorama/images/rank_tier_icons/rank1_psd.vtex" },
	{ min = 770,  name = "Страж I",     icon = "s2r://panorama/images/rank_tier_icons/rank2_psd.vtex" },
	{ min = 920,  name = "Страж II",    icon = "s2r://panorama/images/rank_tier_icons/rank2_psd.vtex" },
	{ min = 1080, name = "Страж III",   icon = "s2r://panorama/images/rank_tier_icons/rank2_psd.vtex" },
	{ min = 1230, name = "Страж IV",    icon = "s2r://panorama/images/rank_tier_icons/rank2_psd.vtex" },
	{ min = 1380, name = "Страж V",     icon = "s2r://panorama/images/rank_tier_icons/rank2_psd.vtex" },
	{ min = 1540, name = "Рыцарь I",    icon = "s2r://panorama/images/rank_tier_icons/rank3_psd.vtex" },
	{ min = 1690, name = "Рыцарь II",   icon = "s2r://panorama/images/rank_tier_icons/rank3_psd.vtex" },
	{ min = 1850, name = "Рыцарь III",  icon = "s2r://panorama/images/rank_tier_icons/rank3_psd.vtex" },
	{ min = 2000, name = "Рыцарь IV",   icon = "s2r://panorama/images/rank_tier_icons/rank3_psd.vtex" },
	{ min = 2150, name = "Рыцарь V",    icon = "s2r://panorama/images/rank_tier_icons/rank3_psd.vtex" },
	{ min = 2310, name = "Герой I",     icon = "s2r://panorama/images/rank_tier_icons/rank4_psd.vtex" },
	{ min = 2460, name = "Герой II",    icon = "s2r://panorama/images/rank_tier_icons/rank4_psd.vtex" },
	{ min = 2620, name = "Герой III",   icon = "s2r://panorama/images/rank_tier_icons/rank4_psd.vtex" },
	{ min = 2770, name = "Герой IV",    icon = "s2r://panorama/images/rank_tier_icons/rank4_psd.vtex" },
	{ min = 2930, name = "Герой V",     icon = "s2r://panorama/images/rank_tier_icons/rank4_psd.vtex" },
	{ min = 3080, name = "Легенда I",   icon = "s2r://panorama/images/rank_tier_icons/rank5_psd.vtex" },
	{ min = 3230, name = "Легенда II",  icon = "s2r://panorama/images/rank_tier_icons/rank5_psd.vtex" },
	{ min = 3390, name = "Легенда III", icon = "s2r://panorama/images/rank_tier_icons/rank5_psd.vtex" },
	{ min = 3540, name = "Легенда IV",  icon = "s2r://panorama/images/rank_tier_icons/rank5_psd.vtex" },
	{ min = 3700, name = "Легенда V",   icon = "s2r://panorama/images/rank_tier_icons/rank5_psd.vtex" },
	{ min = 3850, name = "Властелин I", icon = "s2r://panorama/images/rank_tier_icons/rank6_psd.vtex" },
	{ min = 4000, name = "Властелин II",icon = "s2r://panorama/images/rank_tier_icons/rank6_psd.vtex" },
	{ min = 4160, name = "Властелин III",icon = "s2r://panorama/images/rank_tier_icons/rank6_psd.vtex" },
	{ min = 4310, name = "Властелин IV",icon = "s2r://panorama/images/rank_tier_icons/rank6_psd.vtex" },
	{ min = 4470, name = "Властелин V", icon = "s2r://panorama/images/rank_tier_icons/rank6_psd.vtex" },
	{ min = 4620, name = "Божество I",  icon = "s2r://panorama/images/rank_tier_icons/rank7_psd.vtex" },
	{ min = 4820, name = "Божество II", icon = "s2r://panorama/images/rank_tier_icons/rank7_psd.vtex" },
	{ min = 5020, name = "Божество III",icon = "s2r://panorama/images/rank_tier_icons/rank7_psd.vtex" },
	{ min = 5220, name = "Божество IV", icon = "s2r://panorama/images/rank_tier_icons/rank7_psd.vtex" },
	{ min = 5420, name = "Божество V",  icon = "s2r://panorama/images/rank_tier_icons/rank7_psd.vtex" },
	{ min = 5620, name = "Титан",       icon = "s2r://panorama/images/rank_tier_icons/rank8_psd.vtex" },
}

function FB.GetRankInfo(mmr)
	mmr = math.max(0, math.floor(tonumber(mmr) or 0))
	local chosen = RANK_TIERS[1]
	for _, tier in ipairs(RANK_TIERS) do
		if mmr >= tier.min then
			chosen = tier
		else
			break
		end
	end
	return chosen.name, chosen.icon
end

function FB.GetCurrentMode()
	local mapName = string.lower(GetMapName() or "")
	if string.find(mapName, "1x1", 1, true) or string.find(mapName, "1v1", 1, true) then
		return "1v1"
	end
	return "5v5"
end

function FB.NowMs()
	if GetUnixTimestamp then
		local ts = tonumber(GetUnixTimestamp())
		if ts and ts > 1000000000 then
			return math.floor(ts) * 1000
		end
	end
	return math.floor(GameRules:GetGameTime() * 1000)
end

function FB.SafeEncode(tbl)
	local ok, res = pcall(json.encode, tbl)
	if ok and type(res) == "string" then return res end
	return "{}"
end

function FB.SafeDecode(str, fallback)
	if type(str) ~= "string" or str == "" or str == "null" then return fallback end
	local ok, val = pcall(json.decode, str)
	if ok and val ~= nil then return val end
	return fallback
end

--------------------------------------------------------------------------------
-- Low-Level HTTP Client (Source 2 Safe X-HTTP-Method-Override)
--------------------------------------------------------------------------------

function FB.RawRequest(method, path, body, callback)
	if not CreateHTTPRequestScriptVM or not json then
		local err = "CreateHTTPRequestScriptVM или json недоступны на сервере"
		if callback then callback(nil, 0, err) end
		return
	end

	local url = FB.BASE_PATH .. path .. ".json"
	local httpMethod = (method == "GET") and "GET" or "POST"
	local req = CreateHTTPRequestScriptVM(httpMethod, url)
	if not req then
		local err = "CreateHTTPRequestScriptVM вернул nil (HTTP-запросы недоступны или заблокированы)"
		if callback then callback(nil, 0, err) end
		return
	end

	if method ~= "GET" and method ~= "POST" then
		req:SetHTTPRequestHeaderValue("X-HTTP-Method-Override", method)
	end

	if httpMethod == "POST" then
		req:SetHTTPRequestRawPostBody("application/json", body ~= nil and FB.SafeEncode(body) or "null")
	end

	req:SetHTTPRequestAbsoluteTimeoutMS(15000)
	req:Send(function(res)
		local status = tonumber(res and res.StatusCode) or 0
		if status >= 200 and status < 300 then
			local decoded = FB.SafeDecode(res and res.Body or "null", nil)
			if callback then callback(decoded, status, "") end
		else
			local rawBody = tostring(res and res.Body or "")
			local err
			if status == 0 then
				err = "HTTP 0: Нет ответа от Firebase (таймаут, нет соединения или блокировка сети).\nURL: " .. url
			else
				err = string.format("HTTP %d: %s\nURL: %s", status, rawBody ~= "" and rawBody or "Пустой ответ сервера", url)
			end
			print("[DotaNewFirebase] HTTP error", method, path, status, rawBody)
			if callback then callback(nil, status, err) end
		end
	end)
end

--------------------------------------------------------------------------------
-- Mode Data Normalization & UI Formatting
--------------------------------------------------------------------------------

function FB.DefaultModeRecord()
	return {
		mmr = 0,
		wins = 0,
		losses = 0,
		current_streak = 0,
		best_streak = 0,
		total_kills = 0,
		total_deaths = 0,
		total_assists = 0,
		total_gpm = 0,
		record_kills = 0,
		record_damage = 0,
		record_gold = 0,
		heroes = {},
	}
end

function FB.UnpackModeRecord(raw)
	raw = type(raw) == "table" and raw or {}
	local heroes = FB.SafeDecode(raw.heroesJson, nil)
	if type(heroes) ~= "table" then
		heroes = type(raw.heroes) == "table" and raw.heroes or {}
	end
	return {
		mmr = math.max(0, math.floor(tonumber(raw.mmr) or 0)),
		wins = math.max(0, math.floor(tonumber(raw.wins) or 0)),
		losses = math.max(0, math.floor(tonumber(raw.losses) or 0)),
		current_streak = math.max(0, math.floor(tonumber(raw.current_streak) or 0)),
		best_streak = math.max(0, math.floor(tonumber(raw.best_streak) or 0)),
		total_kills = math.max(0, math.floor(tonumber(raw.total_kills) or 0)),
		total_deaths = math.max(0, math.floor(tonumber(raw.total_deaths) or 0)),
		total_assists = math.max(0, math.floor(tonumber(raw.total_assists) or 0)),
		total_gpm = math.max(0, math.floor(tonumber(raw.total_gpm) or 0)),
		record_kills = math.max(0, math.floor(tonumber(raw.record_kills) or 0)),
		record_damage = math.max(0, math.floor(tonumber(raw.record_damage) or 0)),
		record_gold = math.max(0, math.floor(tonumber(raw.record_gold) or 0)),
		heroes = heroes,
	}
end

function FB.PackModeRecord(rec)
	return {
		mmr = rec.mmr,
		wins = rec.wins,
		losses = rec.losses,
		current_streak = rec.current_streak,
		best_streak = rec.best_streak,
		total_kills = rec.total_kills,
		total_deaths = rec.total_deaths,
		total_assists = rec.total_assists,
		total_gpm = rec.total_gpm,
		record_kills = rec.record_kills,
		record_damage = rec.record_damage,
		record_gold = rec.record_gold,
		heroesJson = FB.SafeEncode(rec.heroes or {}),
	}
end

function FB.BuildUiModeStats(modeKey, rec)
	local games = rec.wins + rec.losses
	local rankName, rankIcon = FB.GetRankInfo(rec.mmr)

	local avgKills = games > 0 and (rec.total_kills / games) or 0.0
	local avgDeaths = games > 0 and (rec.total_deaths / games) or 0.0
	local avgAssists = games > 0 and (rec.total_assists / games) or 0.0
	local avgGpm = games > 0 and math.floor(rec.total_gpm / games + 0.5) or 0
	local avgKda = games > 0 and ((rec.total_kills + rec.total_assists) / math.max(1, rec.total_deaths)) or 0.0

	local heroList = {}
	for hName, hData in pairs(rec.heroes or {}) do
		if type(hData) == "table" and (tonumber(hData.games) or 0) > 0 then
			local g = tonumber(hData.games) or 0
			local w = tonumber(hData.wins) or 0
			table.insert(heroList, {
				hero = hName,
				games = g,
				winrate = math.floor((w / g) * 100 + 0.5),
			})
		end
	end
	table.sort(heroList, function(a, b)
		if a.games ~= b.games then return a.games > b.games end
		if a.winrate ~= b.winrate then return a.winrate > b.winrate end
		return a.hero < b.hero
	end)

	return {
		title_tag = (modeKey == "1v1") and "1 НА 1" or "5 НА 5",
		mmr = rec.mmr,
		rank_name = rankName,
		rank_icon = rankIcon,
		wins = rec.wins,
		losses = rec.losses,
		current_streak = rec.current_streak,
		best_streak = rec.best_streak,
		top_hero_1 = heroList[1] or nil,
		top_hero_2 = heroList[2] or nil,
		top_hero_3 = heroList[3] or nil,
		avg_kda = math.floor(avgKda * 100 + 0.5) / 100,
		avg_kills = math.floor(avgKills * 10 + 0.5) / 10,
		avg_deaths = math.floor(avgDeaths * 10 + 0.5) / 10,
		avg_assists = math.floor(avgAssists * 10 + 0.5) / 10,
		avg_gpm = avgGpm,
		record_kills = rec.record_kills,
		record_damage = rec.record_damage,
		record_gold = rec.record_gold,
	}
end

function FB.BuildFullUiProfile(rawPlayer)
	local m5 = FB.UnpackModeRecord(rawPlayer and rawPlayer.mode_5v5)
	local m1 = FB.UnpackModeRecord(rawPlayer and rawPlayer.mode_1v1)
	return {
		["5v5"] = FB.BuildUiModeStats("5v5", m5),
		["1v1"] = FB.BuildUiModeStats("1v1", m1),
	}
end

--------------------------------------------------------------------------------
-- Public API: Load & Save
--------------------------------------------------------------------------------

function FB.SendStatusToPlayer(playerID)
	local player = PlayerResource:GetPlayer(playerID)
	if not player then return end
	local st = FB.playerServerStatus[playerID] or { status = "loading", error = "" }
	local stats = (IshakiMode and IshakiMode.GetPlayerStats) and IshakiMode:GetPlayerStats(playerID) or {}
	stats.server_status = st.status
	stats.server_error = st.error
	CustomGameEventManager:Send_ServerToPlayer(player, "update_player_profile", stats)
end

function FB.LoadPlayerProfile(playerID, force)
	if not PlayerResource:IsValidPlayerID(playerID) then return end
	local account = tostring(PlayerResource:GetSteamAccountID(playerID) or 0)
	if account == "0" or account == "" then
		FB.playerServerStatus[playerID] = {
			status = "error",
			error = "SteamAccountID = 0 (локальный бот или Steam не авторизован)"
		}
		FB.SendStatusToPlayer(playerID)
		return
	end

	if not force and FB.loadedAccounts[account] then
		FB.SendStatusToPlayer(playerID)
		return
	end
	FB.loadedAccounts[account] = true
	FB.playerServerStatus[playerID] = { status = "loading", error = "" }
	FB.SendStatusToPlayer(playerID)

	FB.RawRequest("GET", "/players/u_" .. account, nil, function(raw, status, errMsg)
		if status < 200 or status >= 300 then
			FB.loadedAccounts[account] = nil
			FB.playerServerStatus[playerID] = {
				status = "error",
				error = tostring(errMsg or ("HTTP " .. tostring(status)))
			}
			FB.SendStatusToPlayer(playerID)
			return
		end
		FB.playerServerStatus[playerID] = { status = "ok", error = "" }
		local uiStats = FB.BuildFullUiProfile(raw)
		if IshakiMode and IshakiMode.UpdatePlayerStats then
			IshakiMode:UpdatePlayerStats(playerID, uiStats)
		end
		FB.SendStatusToPlayer(playerID)
	end)
end

function FB.LoadAllPlayers()
	for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		if PlayerResource:IsValidPlayerID(playerID) and not PlayerResource:IsFakeClient(playerID) then
			FB.LoadPlayerProfile(playerID, false)
		end
	end
end

function FB.IsRankedMatchValid(modeKey, duration)
	if GameRules:IsCheatMode() then
		print("[DotaNewFirebase] MMR skipped: cheats mode enabled")
		return false
	end

	if duration < FB.MIN_MATCH_DURATION then
		print(string.format("[DotaNewFirebase] MMR skipped: match duration %ds < %ds", duration, FB.MIN_MATCH_DURATION))
		return false
	end

	local radiantPlayers = 0
	local direPlayers = 0
	for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		if PlayerResource:IsValidPlayerID(playerID) and not PlayerResource:IsFakeClient(playerID) then
			local steamId = tonumber(PlayerResource:GetSteamAccountID(playerID)) or 0
			if steamId > 0 then
				local team = PlayerResource:GetTeam(playerID)
				if team == DOTA_TEAM_GOODGUYS then
					radiantPlayers = radiantPlayers + 1
				elseif team == DOTA_TEAM_BADGUYS then
					direPlayers = direPlayers + 1
				end
			end
		end
	end

	local minPerTeam = (modeKey == "1v1") and FB.MIN_PLAYERS_PER_TEAM_1V1 or FB.MIN_PLAYERS_PER_TEAM_5V5
	if radiantPlayers < minPerTeam or direPlayers < minPerTeam then
		print(string.format("[DotaNewFirebase] MMR skipped: %s requires >=%d per team (Radiant=%d, Dire=%d)", modeKey, minPerTeam, radiantPlayers, direPlayers))
		return false
	end

	return true
end

function FB.RecordMatchResult(winnerTeam)
	if FB.matchRecorded then return end
	FB.matchRecorded = true

	local modeKey = FB.GetCurrentMode()
	local fieldKey = (modeKey == "1v1") and "mode_1v1" or "mode_5v5"
	local duration = math.max(0, math.floor(GameRules:GetDOTATime(false, false) or 0))

	if not FB.IsRankedMatchValid(modeKey, duration) then
		return
	end

	local matchId = tostring(GameRules:Script_GetMatchID())
	if matchId == "0" or matchId == "" then
		matchId = tostring(FB.NowMs())
	end
	local nowMs = FB.NowMs()

	for playerID = 0, DOTA_MAX_TEAM_PLAYERS - 1 do
		if PlayerResource:IsValidPlayerID(playerID) and not PlayerResource:IsFakeClient(playerID) then
			local account = tostring(PlayerResource:GetSteamAccountID(playerID) or 0)
			if account ~= "0" and account ~= "" then
				local team = PlayerResource:GetTeam(playerID)
				local isWin = (winnerTeam ~= nil) and (team == winnerTeam)
				local heroName = PlayerResource:GetSelectedHeroName(playerID) or ""
				local kills = math.max(0, math.floor(tonumber(PlayerResource:GetKills(playerID)) or 0))
				local deaths = math.max(0, math.floor(tonumber(PlayerResource:GetDeaths(playerID)) or 0))
				local assists = math.max(0, math.floor(tonumber(PlayerResource:GetAssists(playerID)) or 0))
				local gpm = math.max(0, math.floor(tonumber(PlayerResource:GetGoldPerMin(playerID)) or 0))
				local damage = math.max(0, math.floor(tonumber(PlayerResource:GetRawPlayerDamage(playerID)) or 0))
				local gold = math.max(0, math.floor(tonumber(PlayerResource:GetTotalEarnedGold(playerID)) or 0))
				local playerName = PlayerResource:GetPlayerName(playerID) or ""

				FB.RawRequest("GET", "/players/u_" .. account, nil, function(raw, status)
					if status == 0 then return end
					raw = type(raw) == "table" and raw or {}

					local m5 = FB.UnpackModeRecord(raw.mode_5v5)
					local m1 = FB.UnpackModeRecord(raw.mode_1v1)
					local rec = (modeKey == "1v1") and m1 or m5

					local mmrDelta = isWin and FB.MMR_DELTA_WIN or FB.MMR_DELTA_LOSS
					rec.mmr = math.max(0, rec.mmr + mmrDelta)
					if isWin then
						rec.wins = rec.wins + 1
						rec.current_streak = rec.current_streak + 1
						if rec.current_streak > rec.best_streak then
							rec.best_streak = rec.current_streak
						end
					else
						rec.losses = rec.losses + 1
						rec.current_streak = 0
					end

					rec.total_kills = rec.total_kills + kills
					rec.total_deaths = rec.total_deaths + deaths
					rec.total_assists = rec.total_assists + assists
					rec.total_gpm = rec.total_gpm + gpm

					if kills > rec.record_kills then rec.record_kills = kills end
					if damage > rec.record_damage then rec.record_damage = damage end
					if gold > rec.record_gold then rec.record_gold = gold end

					if heroName ~= "" then
						rec.heroes[heroName] = type(rec.heroes[heroName]) == "table" and rec.heroes[heroName] or { games = 0, wins = 0 }
						rec.heroes[heroName].games = (tonumber(rec.heroes[heroName].games) or 0) + 1
						if isWin then
							rec.heroes[heroName].wins = (tonumber(rec.heroes[heroName].wins) or 0) + 1
						end
					end

					local patchPayload = {
						playerId = account,
						playerName = playerName,
						updatedAt = nowMs,
					}
					patchPayload[fieldKey] = FB.PackModeRecord(rec)

					FB.RawRequest("PATCH", "/players/u_" .. account, patchPayload)

					FB.RawRequest("PUT", "/player_matches/u_" .. account .. "/m_" .. matchId, {
						matchId = matchId,
						mode = modeKey,
						hero = heroName,
						win = isWin,
						mmrChange = mmrDelta,
						kills = kills,
						deaths = deaths,
						assists = assists,
						gpm = gpm,
						damage = damage,
						gold = gold,
						duration = duration,
						createdAtMs = nowMs,
					})

					local uiStats = {
						["5v5"] = FB.BuildUiModeStats("5v5", m5),
						["1v1"] = FB.BuildUiModeStats("1v1", m1),
					}
					if IshakiMode and IshakiMode.UpdatePlayerStats then
						IshakiMode:UpdatePlayerStats(playerID, uiStats)
					end
				end)
			end
		end
	end
end

return FB
