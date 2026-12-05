local casts = {}
local animationToken
local function clearAnimation(token)
    if animationToken ~= token then return end
    animationToken = nil
    StopAnimTask(PlayerPedId(), Config.Animation.dict, Config.Animation.name, 2.0)
end
local function remove(id, token)
    local cast = casts[id]
    if not cast or cast.token ~= token then return end
    casts[id] = nil
    if id == GetPlayerServerId(PlayerId()) then clearAnimation(token) end
end
local function loadAsset()
    if HasNamedPtfxAssetLoaded(Config.Asset) then return true end
    RequestNamedPtfxAsset(Config.Asset)
    local deadline = GetGameTimer() + Config.LoadTimeout
    while not HasNamedPtfxAssetLoaded(Config.Asset) and GetGameTimer() < deadline do Wait(20) end
    return HasNamedPtfxAssetLoaded(Config.Asset)
end
local function animate(cast)
    if not Config.Animation.enabled then return end
    CreateThread(function()
        local a = Config.Animation
        RequestAnimDict(a.dict)
        local deadline = GetGameTimer() + Config.LoadTimeout
        while not HasAnimDictLoaded(a.dict) and GetGameTimer() < deadline do Wait(20) end
        if casts[GetPlayerServerId(PlayerId())] ~= cast or not HasAnimDictLoaded(a.dict) then return end
        animationToken = cast.token
        TaskPlayAnim(PlayerPedId(), a.dict, a.name, 4.0, -4.0, math.max(0, cast.expires - GetGameTimer()), a.flag, 0.0, false, false, false)
    end)
end
local function emit(ped, mode, elapsed)
    local count = math.max(1, math.min(6, mode.count))
    for i = 1, count do
        local boneId = Config.FingerBones[((i - 1) % #Config.FingerBones) + 1]
        if mode.orbit then boneId = Config.HandBone end
        local bone = GetPedBoneIndex(ped, boneId)
        if bone == -1 then bone = GetPedBoneIndex(ped, Config.HandBone) end
        if bone ~= -1 then
            local x, y, z = 0.0, Config.ForwardOffset, 0.0
            if mode.orbit then
                local angle = elapsed * mode.speed + (i - 1) * math.pi * 2 / count
                x, z = math.cos(angle) * mode.orbit, math.sin(angle) * mode.orbit
            elseif mode.spread > 0 then
                x = (math.random() * 2 - 1) * mode.spread
                z = (math.random() * 2 - 1) * mode.spread
            end
            local r = Config.Rotation
            UseParticleFxAssetNextCall(Config.Asset)
            StartParticleFxNonLoopedOnPedBone(mode.effect, ped, x, y, z, r.x, r.y, r.z, bone, mode.scale, false, false, false)
        end
    end
end
RegisterNetEvent('hex-bloodcast:start', function(id, modeId, token, duration)
    if not Config.Modes[modeId] or duration <= 0 then return end
    if casts[id] and casts[id].token >= token then return end
    if casts[id] then remove(id, casts[id].token) end
    local now = GetGameTimer()
    local cast = { token = token, expires = now + duration }
    casts[id] = cast
    local own = id == GetPlayerServerId(PlayerId())
    if own then animate(cast) end
    CreateThread(function()
        if not loadAsset() then remove(id, token); return end
        local mode = Config.Modes[modeId]
        while casts[id] == cast and GetGameTimer() < cast.expires do
            local player = GetPlayerFromServerId(id)
            if player ~= -1 then
                local ped = GetPlayerPed(player)
                if DoesEntityExist(ped) then
                    if own and IsEntityDead(ped) then
                        TriggerServerEvent('hex-bloodcast:request', 'stop'); break
                    end
                    if not IsEntityDead(ped) and #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(ped)) <= Config.ViewDistance then
                        emit(ped, mode, (GetGameTimer() - now) / 1000)
                    end
                end
            end
            Wait(math.max(50, mode.interval))
        end
        remove(id, token)
    end)
end)
RegisterNetEvent('hex-bloodcast:stop', remove)
RegisterCommand(Config.Command, function(_, args)
    local arg = args[1] or '1'
    if arg == 'stop' then TriggerServerEvent('hex-bloodcast:request', 'stop'); return end
    local mode = tonumber(arg)
    if not mode or not Config.Modes[mode] then
        TriggerEvent('chat:addMessage', { args = {'Hex-Bloodcast', 'Usage: /' .. Config.Command .. ' 1-5 or stop'} }); return
    end
    TriggerServerEvent('hex-bloodcast:request', mode)
end, false)
CreateThread(function() Wait(1000); TriggerServerEvent('hex-bloodcast:sync') end)
AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if animationToken then clearAnimation(animationToken) end
    casts = {}
    RemoveNamedPtfxAsset(Config.Asset)
end)
