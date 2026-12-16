--[[
    Anime Pixel Legends - Auto Farm & Hub (Rayfield UI)
    ---------------------------------------------------
    UI: Rayfield (biblioteca externa leve, carregada via loadstring).
    Nada de UI é criado do zero — só usamos a API do Rayfield.

    ATENÇÃO: Os caminhos dos RemoteEvents em Config.Remotes são HIPOTÉTICOS.
    Use a aba "Configurações" -> botão "AutoDiscoverRemotes()" para listar
    os remotes reais do jogo e depois ajuste a tabela Config.Remotes.
]]

--=====================================================================
-- 1. CONFIG
--=====================================================================
local Config = {
    GameName = "Anime Pixel Legends",
    PlaceId = 127888232241302,

    Codes = {
        "310KCCU",
        "200KCCU",
    },

    -- >>> AJUSTE AQUI OS CAMINHOS REAIS DOS REMOTES <<<
    Remotes = {
        Summon        = "ReplicatedStorage.Remotes.SummonRequest",
        SummonPink    = "ReplicatedStorage.Remotes.SummonPinkRequest",
        BattleStart   = "ReplicatedStorage.Remotes.BattleStart",
        BattleAction  = "ReplicatedStorage.Remotes.BattleAction",
        EquipItem     = "ReplicatedStorage.Remotes.EquipItem",
        RefineItem    = "ReplicatedStorage.Remotes.RefineItem",
        AwakenHero    = "ReplicatedStorage.Remotes.AwakenHero",
        RollCrest     = "ReplicatedStorage.Remotes.RollCrest",
        ClaimBond     = "ReplicatedStorage.Remotes.ClaimBond",
        CookBuff      = "ReplicatedStorage.Remotes.CookBuff",
        RedeemCode    = "ReplicatedStorage.Remotes.RedeemCode",
        GuildAttack   = "ReplicatedStorage.Remotes.GuildAttack",
        GuildClaim    = "ReplicatedStorage.Remotes.GuildClaim",
        WorldBossAtk  = "ReplicatedStorage.Remotes.WorldBossAttack",
        DuelQueue     = "ReplicatedStorage.Remotes.DuelQueue",
        AuctionBid    = "ReplicatedStorage.Remotes.AuctionBid",
        SetFormation  = "ReplicatedStorage.Remotes.SetFormation",
    },

    Delays = {
        Short     = 0.5,
        Medium    = 1.0,
        Long      = 2.0,
        ExtraLong = 5.0,
    },

    ElementalCycle = {
        Fire   = "Nature",
        Nature = "Water",
        Water  = "Fire",
        Light  = "Dark",
        Dark   = "Light",
    },
}

--=====================================================================
-- 2. SERVICES
--=====================================================================
local Services = {
    Players           = game:GetService("Players"),
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    Workspace         = game:GetService("Workspace"),
    VirtualUser       = game:GetService("VirtualUser"),
    UserInputService  = game:GetService("UserInputService"),
}

local LocalPlayer = Services.Players.LocalPlayer

--=====================================================================
-- 3. UTILS
--=====================================================================
local Utils = {}
local uiLogRef = function() end -- será sobrescrito pela UI

function Utils.log(msg)
    print("[APL-Hub] " .. tostring(msg))
    pcall(uiLogRef, tostring(msg))
end

function Utils.safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Utils.log("Erro: " .. tostring(err)) end
    return ok, err
end

function Utils.getRemote(path)
    local ok, remote = pcall(function()
        local cur = game
        for _, part in ipairs(string.split(path, ".")) do
            cur = cur[part]
        end
        return cur
    end)
    if ok and remote then return remote end
    Utils.log("Remote não encontrado: " .. path)
    return nil
end

function Utils.fireRemote(path, ...)
    local r = Utils.getRemote(path)
    if not r or not r:IsA("RemoteEvent") then
        Utils.log("RemoteEvent inválido: " .. path)
        return false
    end
    local ok, err = pcall(function() r:FireServer(...) end)
    if not ok then Utils.log("FireServer erro (" .. path .. "): " .. tostring(err)) end
    return ok
end

function Utils.isCorrectGame()
    return game.PlaceId == Config.PlaceId
end

--=====================================================================
-- 4. GAME HOOKS (AUTO-DISCOVERY)
--=====================================================================
local GameHooks = {}

function GameHooks.AutoDiscoverRemotes()
    Utils.log("=== AutoDiscoverRemotes ===")
    local found = {}
    local function scan(container, prefix)
        for _, child in ipairs(container:GetChildren()) do
            local fullPath = prefix .. child.Name
            if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
                table.insert(found, fullPath)
            elseif child:IsA("Folder") or child:IsA("Model") then
                scan(child, fullPath .. ".")
            end
        end
    end
    pcall(scan, Services.ReplicatedStorage, "ReplicatedStorage.")
    if #found == 0 then
        Utils.log("Nenhum remote encontrado em ReplicatedStorage.")
    else
        for _, p in ipairs(found) do
            Utils.log("  " .. p)
        end
        Utils.log("Copie os relevantes para Config.Remotes.")
    end
    return found
end

--=====================================================================
-- 5. MODULES
--=====================================================================
local Modules = {}

Modules.AutoFarm = {
    active = false,
    mode = "Story",
    start = function(mode)
        if not Utils.isCorrectGame() then Utils.log("Jogo errado.") return end
        Modules.AutoFarm.active = true
        Modules.AutoFarm.mode = mode or Modules.AutoFarm.mode
        Utils.log("AutoFarm ON | modo=" .. Modules.AutoFarm.mode)
        task.spawn(function()
            while Modules.AutoFarm.active do
                Utils.safeCall(function()
                    if Modules.AutoFarm.mode == "ElementalRush" then
                        local opp = Config.ElementalCycle["Fire"]
                        Utils.fireRemote(Config.Remotes.BattleStart, "ElementalRush", opp)
                    else
                        Utils.fireRemote(Config.Remotes.BattleStart, Modules.AutoFarm.mode)
                    end
                end)
                task.wait(Config.Delays.ExtraLong)
            end
        end)
    end,
    stop = function()
        Modules.AutoFarm.active = false
        Utils.log("AutoFarm OFF")
    end,
}

Modules.TeamBuilder = {
    active = false,
    start = function()
        Modules.TeamBuilder.active = true
        Utils.log("TeamBuilder ON")
        task.spawn(function()
            while Modules.TeamBuilder.active do
                Utils.safeCall(function()
                    Utils.fireRemote(Config.Remotes.SetFormation, {
                        FrontLeft  = "Tank",
                        FrontRight = "Fighter",
                        BackLeft   = "DPS",
                        BackRight  = "Support",
                    })
                end)
                task.wait(Config.Delays.Medium)
            end
        end)
    end,
    stop = function()
        Modules.TeamBuilder.active = false
        Utils.log("TeamBuilder OFF")
    end,
}

Modules.AutoSummon = {
    active = false,
    usePink = false,
    stopRarity = "Mythic",
    start = function(usePink, stopRarity)
        Modules.AutoSummon.active = true
        Modules.AutoSummon.usePink = usePink or false
        Modules.AutoSummon.stopRarity = stopRarity or "Mythic"
        Utils.log(("AutoSummon ON | pink=%s | stop=%s"):format(tostring(Modules.AutoSummon.usePink), Modules.AutoSummon.stopRarity))
        task.spawn(function()
            while Modules.AutoSummon.active do
                local path = Modules.AutoSummon.usePink and Config.Remotes.SummonPink or Config.Remotes.Summon
                Utils.fireRemote(path)
                task.wait(Config.Delays.Medium)
            end
        end)
    end,
    stop = function()
        Modules.AutoSummon.active = false
        Utils.log("AutoSummon OFF")
    end,
}

Modules.AutoUpgrade = {
    active = false,
    start = function()
        Modules.AutoUpgrade.active = true
        Utils.log("AutoUpgrade ON")
        task.spawn(function()
            while Modules.AutoUpgrade.active do
                Utils.safeCall(function()
                    Utils.fireRemote(Config.Remotes.AwakenHero)
                    Utils.fireRemote(Config.Remotes.EquipItem)
                    Utils.fireRemote(Config.Remotes.RefineItem)
                    Utils.fireRemote(Config.Remotes.RollCrest)
                    Utils.fireRemote(Config.Remotes.ClaimBond)
                    Utils.fireRemote(Config.Remotes.CookBuff)
                end)
                task.wait(Config.Delays.Long)
            end
        end)
    end,
    stop = function()
        Modules.AutoUpgrade.active = false
        Utils.log("AutoUpgrade OFF")
    end,
}

Modules.AutoCodes = {
    active = false,
    start = function()
        Modules.AutoCodes.active = true
        Utils.log("AutoCodes ON")
        task.spawn(function()
            for _, code in ipairs(Config.Codes) do
                if not Modules.AutoCodes.active then break end
                Utils.fireRemote(Config.Remotes.RedeemCode, code)
                Utils.log("Código resgatado: " .. code)
                task.wait(Config.Delays.Long)
            end
            Modules.AutoCodes.active = false
        end)
    end,
    stop = function()
        Modules.AutoCodes.active = false
        Utils.log("AutoCodes OFF")
    end,
}

Modules.AutoGuild = {
    active = false,
    start = function()
        Modules.AutoGuild.active = true
        Utils.log("AutoGuild ON")
        task.spawn(function()
            while Modules.AutoGuild.active do
                Utils.safeCall(function()
                    Utils.fireRemote(Config.Remotes.GuildClaim)
                    Utils.fireRemote(Config.Remotes.GuildAttack)
                    Utils.fireRemote(Config.Remotes.WorldBossAtk)
                end)
                task.wait(Config.Delays.ExtraLong)
            end
        end)
    end,
    stop = function()
        Modules.AutoGuild.active = false
        Utils.log("AutoGuild OFF")
    end,
}

Modules.AutoPvP = {
    active = false,
    start = function()
        Modules.AutoPvP.active = true
        Utils.log("AutoPvP ON")
        task.spawn(function()
            while Modules.AutoPvP.active do
                Utils.safeCall(function()
                    Utils.fireRemote(Config.Remotes.DuelQueue)
                    Utils.fireRemote(Config.Remotes.AuctionBid)
                end)
                task.wait(Config.Delays.Long)
            end
        end)
    end,
    stop = function()
        Modules.AutoPvP.active = false
        Utils.log("AutoPvP OFF")
    end,
}

local function stopAll()
    Modules.AutoFarm.stop()
    Modules.TeamBuilder.stop()
    Modules.AutoSummon.stop()
    Modules.AutoUpgrade.stop()
    Modules.AutoCodes.stop()
    Modules.AutoGuild.stop()
    Modules.AutoPvP.stop()
    Utils.log("PANIC: tudo parado.")
end

--=====================================================================
-- ANTI-AFK (sempre ativo)
--=====================================================================
LocalPlayer.Idled:Connect(function()
    Services.VirtualUser:CaptureController()
    Services.VirtualUser:ClickButton2(Vector2.new())
end)

--=====================================================================
-- 6. UI (RAYFIELD — biblioteca externa leve)
--=====================================================================
-- Se o loadstring falhar, nada do resto quebra (pcall).
local Rayfield
do
    local ok, result = pcall(function()
        return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
    end)
    if ok then
        Rayfield = result
    else
        warn("[APL-Hub] Falha ao carregar Rayfield: " .. tostring(result))
        return
    end
end

local Window = Rayfield:CreateWindow({
    Name = "Anime Pixel Legends Hub",
    LoadingTitle = "APL Hub",
    LoadingSubtitle = "by você",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "APLHub",
        FileName = "config",
    },
    KeySystem = false,
})

-- Hook de log -> notificação Rayfield (limitado para não floodar)
local lastNotify = 0
uiLogRef = function(msg)
    local now = os.clock()
    if now - lastNotify > 0.4 then
        lastNotify = now
        pcall(function()
            Rayfield:Notify({
                Title = "APL Hub",
                Content = msg,
                Duration = 2,
            })
        end)
    end
end

-- ---------- ABA: FARM ----------
local TabFarm = Window:CreateTab("Farm", 4483362458)
TabFarm:CreateSection("Modo de Farm")

local farmModes = {"Story", "Infinite", "Raid", "ElementalRush"}
TabFarm:CreateDropdown({
    Name = "Modo",
    Options = farmModes,
    CurrentOption = {"Story"},
    Flag = "farmMode",
    Callback = function(opt)
        local chosen = type(opt) == "table" and opt[1] or opt
        Modules.AutoFarm.mode = chosen
        Utils.log("Modo de farm: " .. chosen)
    end,
})

TabFarm:CreateSection("Controle")

TabFarm:CreateToggle({
    Name = "Auto-Farm",
    CurrentValue = false,
    Flag = "autoFarm",
    Callback = function(v)
        if v then Modules.AutoFarm.start(Modules.AutoFarm.mode) else Modules.AutoFarm.stop() end
    end,
})

-- ---------- ABA: COMBATE / TIME ----------
local TabCombat = Window:CreateTab("Combate/Time", 4483362458)
TabCombat:CreateSection("Formação 2x2")

TabCombat:CreateToggle({
    Name = "Auto-Team Builder",
    CurrentValue = false,
    Flag = "teamBuilder",
    Callback = function(v)
        if v then Modules.TeamBuilder.start() else Modules.TeamBuilder.stop() end
    end,
})

-- ---------- ABA: GACHA / UPGRADE ----------
local TabGacha = Window:CreateTab("Gacha/Upgrade", 4483362458)
TabGacha:CreateSection("Summon")

TabGacha:CreateToggle({
    Name = "Auto-Summon (Gems)",
    CurrentValue = false,
    Flag = "summonGems",
    Callback = function(v)
        if v then Modules.AutoSummon.start(false, "Mythic") else Modules.AutoSummon.stop() end
    end,
})

TabGacha:CreateToggle({
    Name = "Auto-Summon (Pink Gems)",
    CurrentValue = false,
    Flag = "summonPink",
    Callback = function(v)
        if v then Modules.AutoSummon.start(true, "Secret") else Modules.AutoSummon.stop() end
    end,
})

TabGacha:CreateSection("Progressão")

TabGacha:CreateToggle({
    Name = "Auto-Upgrade (Awaken/Equip/Crest/Bond/Kitchen)",
    CurrentValue = false,
    Flag = "autoUpgrade",
    Callback = function(v)
        if v then Modules.AutoUpgrade.start() else Modules.AutoUpgrade.stop() end
    end,
})

-- ---------- ABA: EVENTOS / CODES ----------
local TabEvents = Window:CreateTab("Eventos/Codes", 4483362458)
TabEvents:CreateSection("Códigos")

TabEvents:CreateButton({
    Name = "Resgatar códigos agora",
    Callback = function()
        Modules.AutoCodes.start()
    end,
})

TabEvents:CreateSection("Guilda & Mundo")

TabEvents:CreateToggle({
    Name = "Auto-Guild / World Boss",
    CurrentValue = false,
    Flag = "autoGuild",
    Callback = function(v)
        if v then Modules.AutoGuild.start() else Modules.AutoGuild.stop() end
    end,
})

TabEvents:CreateSection("PvP & Auction")

TabEvents:CreateToggle({
    Name = "Auto-Duel / Auction Bid",
    CurrentValue = false,
    Flag = "autoPvP",
    Callback = function(v)
        if v then Modules.AutoPvP.start() else Modules.AutoPvP.stop() end
    end,
})

-- ---------- ABA: CONFIGURAÇÕES ----------
local TabCfg = Window:CreateTab("Configurações", 4483362458)
TabCfg:CreateSection("Remotes")

TabCfg:CreateButton({
    Name = "AutoDiscoverRemotes()  →  ver no console (F9)",
    Callback = function()
        local list = GameHooks.AutoDiscoverRemotes()
        if #list > 0 then
            Rayfield:Notify({
                Title = "Remotes encontrados",
                Content = ("%d remotes listados no console (F9)"):format(#list),
                Duration = 4,
            })
        end
    end,
})

TabCfg:CreateSection("Emergência")

TabCfg:CreateButton({
    Name = "PANIC — Parar tudo",
    Callback = function()
        stopAll()
    end,
})

--=====================================================================
-- 7. INICIALIZAÇÃO
--=====================================================================
if Utils.isCorrectGame() then
    Utils.log("Hub iniciado. Ajuste Config.Remotes conforme o jogo.")
else
    warn("[APL-Hub] Este script é para o jogo ID " .. Config.PlaceId .. ". Jogo atual: " .. game.PlaceId)
end
