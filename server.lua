local active, last = {}, {}
local serial = 0
local function stop(src)
    local cast = active[src]
    if not cast then return end
    active[src] = nil
    TriggerClientEvent('hex-bloodcast:stop', -1, src, cast.token)
end
RegisterNetEvent('hex-bloodcast:request', function(mode)
    local src = source
    if mode == 'stop' then stop(src); return end
    if type(mode) ~= 'number' or not Config.Modes[mode] then return end
    local now = GetGameTimer()
    if active[src] then return end
    if last[src] and now - last[src] < Config.Cooldown * 1000 then return end
    local ped = GetPlayerPed(src)
    if ped == 0 or GetEntityHealth(ped) <= 0 then return end
    last[src] = now
    serial = serial + 1
    local token = serial
    local duration = math.max(1, Config.Modes[mode].duration * 1000)
    active[src] = { token = token, mode = mode, expires = now + duration }
    TriggerClientEvent('hex-bloodcast:start', -1, src, mode, token, duration)
    SetTimeout(duration, function()
        if active[src] and active[src].token == token then stop(src) end
    end)
end)
RegisterNetEvent('hex-bloodcast:sync', function()
    local src = source
    for id, cast in pairs(active) do
        local remaining = cast.expires - GetGameTimer()
        if remaining > 0 then
            TriggerClientEvent('hex-bloodcast:start', src, id, cast.mode, cast.token, remaining)
        end
    end
end)
AddEventHandler('playerDropped', function() stop(source); last[source] = nil end)
