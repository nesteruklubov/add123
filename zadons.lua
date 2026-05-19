script_name('Guard Underground')
script_author('Capy')

local sampev = require 'lib.samp.events'

local targetSkinId = 15130
local undergroundOffset = 30.0

local hiddenActors = {}
local hiddenPlayers = {}

local function moveUnderground(position)
    if position ~= nil then
        position.z = position.z - undergroundOffset
    end
    return position
end

function sampev.onCreateActor(actorId, skinId, position, rotation, health)
    if skinId == targetSkinId then
        hiddenActors[actorId] = true
        moveUnderground(position)
        return {actorId, skinId, position, rotation, health}
    end

    hiddenActors[actorId] = nil
end

function sampev.onDestroyActor(actorId)
    hiddenActors[actorId] = nil
end

function sampev.onSetActorPos(actorId, position)
    if hiddenActors[actorId] then
        moveUnderground(position)
        return {actorId, position}
    end
end

function sampev.onPlayerStreamIn(playerId, team, model, position, rotation, color, fightingStyle)
    if model == targetSkinId then
        hiddenPlayers[playerId] = true
        moveUnderground(position)
        return {playerId, team, model, position, rotation, color, fightingStyle}
    end

    hiddenPlayers[playerId] = nil
end

function sampev.onPlayerStreamOut(playerId)
    hiddenPlayers[playerId] = nil
end

function sampev.onSetPlayerSkin(playerId, skinId)
    hiddenPlayers[playerId] = skinId == targetSkinId or nil
end

function sampev.onPlayerSync(playerId, data)
    if hiddenPlayers[playerId] then
        moveUnderground(data.position)
        return {playerId, data}
    end
end

function main()
    while not isSampAvailable() do
        wait(100)
    end
    wait(-1)
end
