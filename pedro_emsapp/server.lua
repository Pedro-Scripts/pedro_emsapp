print([[
╔════════════════════════════════╗
║          Pedro's Script        ║
║                                ║
║       Created by Pedro         ║
║                                ║
║    Current version: 1.0.0      ║
║    Latest recommended version: ║
║           1.0.0                ║
║                                ║
║   Pedro's Script is up to date!║
╚════════════════════════════════╝
]])
local QBCore = exports['qb-core']:GetCoreObject() -- Optional, remove if not using QBCore

local lastSubmit = {}

local function getPlayerIdentifier(source)
    local ids = GetPlayerIdentifiers(source)
    return ids[1] or "unknown"
end

RegisterNetEvent('emsapp:submit', function(data)
    local src = source
    if not data then return end

    local identifier = getPlayerIdentifier(src)
    local now = os.time()

    -- Check cooldown
    if lastSubmit[identifier] and (now - lastSubmit[identifier] < Config.Cooldown) then
        local wait = Config.Cooldown - (now - lastSubmit[identifier])
        TriggerClientEvent('emsapp:notify', src, 'Please wait ' .. wait .. ' seconds before submitting again.')
        return
    end

    lastSubmit[identifier] = now

    -- Sanitize inputs (limit length)
    local function sanitize(str, maxlen)
        if not str then return '' end
        str = tostring(str)
        if #str > maxlen then
            return str:sub(1, maxlen) .. "..."
        end
        return str
    end

    local safeData = {
        name = sanitize(data.name, 100),
        phone = sanitize(data.phone, 20),
        experience = sanitize(data.experience, 1000),
        reason = sanitize(data.reason, 1000),
        hire = sanitize(data.hire, 1000)
    }

    local playerName = GetPlayerName(src) or "Unknown"
    local embed = {
        {
            title = "New EMS Application",
            color = 3066993,
            fields = {
                { name = "Player Name", value = safeData.name, inline = true },
                { name = "Phone Number", value = safeData.phone, inline = true },
                { name = "Experience", value = safeData.experience, inline = false },
                { name = "Reason for Joining", value = safeData.reason, inline = false },
                { name = "Why Hire Me?", value = safeData.hire, inline = false },
                { name = "Submitted by", value = playerName .. " (" .. identifier .. ")", inline = false }
            },
            footer = { text = "EMS Applications" },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    local payload = {
        username = "EMS Application Bot",
        embeds = embed
    }

    PerformHttpRequest(Config.DiscordWebhook, function(err, text, headers)
        if err == 204 or err == 200 then
            TriggerClientEvent('emsapp:notify', src, "Application sent successfully! Thank you.")
        else
            print("[EMSApp] Failed to send webhook, error: " .. tostring(err))
            TriggerClientEvent('emsapp:notify', src, "Failed to send application. Please try again later.")
        end
    end, "POST", json.encode(payload), { ["Content-Type"] = "application/json" })
end)
