-- DECOMPILA TODOS OS LOCALSCRIPTS QUE USAM REMOTES
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local function tryDecompile(obj)
    if not decompile then
        return "-- decompile não disponível neste executor"
    end
    local ok, src = pcall(function() return decompile(obj) end)
    return ok and src or ("-- falhou: " .. tostring(src))
end

local function dumpTree(root, label)
    print(("\n===== %s ====="):format(label))
    for _, s in ipairs(root:GetDescendants()) do
        if s:IsA("LocalScript") or s:IsA("Script") then
            local src = tryDecompile(s)
            if src and src:find("FireServer") or (src and src:find("InvokeServer")) then
                print(("\n--- %s ---"):format(s:GetFullName()))
                print(src)
            end
        end
    end
end

dumpTree(LP:WaitForChild("PlayerScripts", 5) or LP, "PlayerScripts")
dumpTree(RS, "ReplicatedStorage")
