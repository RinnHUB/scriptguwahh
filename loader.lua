-- [RinnHUB LOADER - scriptguwahh]
-- Fixed for Real/Krnl - Dec 08, 2026
-- Size: ~15KB | Safe for loadstring

if game.GameId ~= 9979684281 then return end -- Mechanic Legends only
if not game:IsLoaded() then game.Loaded:Wait() end

local G = getgenv()
if G.MLH and G.MLH.Unload then pcall(G.MLH.Unload) end

local H = {conns = {}, insts = {}, alive = true}
G.MLH = H

function H.Unload() 
    H.alive = false 
    for _, c in ipairs(H.conns) do pcall(c.Disconnect, c) end 
    for _, i in ipairs(H.insts) do pcall(i.Destroy, i) end 
end 

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

while not Players.LocalPlayer do task.wait() end
local LP = Players.LocalPlayer

local okHui, HUI = pcall(function() return gethui and gethui() end)
if not (okHui and HUI) then HUI = game:GetService("CoreGui") end

local function conn(sig, f) local c = sig:Connect(function(...) pcall(f, ...) end) H.conns[#H.conns + 1] = c return c end
local function inst(cls, p, parent) local i = Instance.new(cls) for k, v in pairs(p or {}) do i[k] = v end if parent then i.Parent = parent end return i end

-- ===== RinnHUB KEY GATE (LOADER VERSION) =====
do
    local SCRIPT = "mechanic-legends"
    local KEY_API = "https://rinnhub.web.id/api/validate.php"
    local DISCORD = "https://discord.gg/ISI_INVITE_KAMU" -- GANTI INI DENGAN LINK ASLI
    local KEY_FILE = "RinnHUB_key_" .. SCRIPT .. ".txt"
    
    local BLUE = Color3.fromRGB(45, 110, 255)
    local BG = Color3.fromHex("05070D")
    local CARD = Color3.fromHex("0D1322")
    local LINE = Color3.fromHex("233358")
    local TXT = Color3.fromHex("EAF0FF")
    local MUTED = Color3.fromHex("8794B5")
    local RED = Color3.fromRGB(255, 122, 122)
    local GREEN = Color3.fromRGB(74, 222, 128)
    
    local function font(w) return Font.new("rbxasset://fonts/families/Montserrat.json", w or Enum.FontWeight.Regular) end
    local function hwid()
        local ok, id = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
        return ok and id or "unknown"
    end
    
    local function check(key)
        local ok, body = pcall(game.HttpGet, game, KEY_API .. "?key=" .. Http:UrlEncode(key) .. "&hwid=" .. Http:UrlEncode(hwid()) .. "&s=" .. Http:UrlEncode(SCRIPT))
        if not ok then return nil, "Can't reach server" end
        local ok2, t = pcall(Http.JSONDecode, Http, body)
        if not (ok2 and type(t) == "table") then return nil, "Bad reply" end
        return t.valid == true, tostring(t.reason or "Invalid key")
    end

    local cached = ""
    pcall(function() if isfile and isfile(KEY_FILE) then cached = readfile(KEY_FILE):gsub("%s", "") end end)
    
    -- Jika key cached valid, langsung load features tanpa UI
    if cached ~= "" and select(1, check(cached)) == true then
        print("[RinnHUB] Cached key valid. Loading features...")
        -- UPDATE URL REPO BARU DI SINI
        local featUrl = "https://raw.githubusercontent.com/RinnHUB/scriptguwahh/main/features.lua"
        local s, c = pcall(game.HttpGet, game, featUrl)
        if s then
            writefile("RinnHUB_Features_Cache.lua", c)
            local f = loadstring(readfile("RinnHUB_Features_Cache.lua"))
            if f then f(H, Players, UIS, TS, Http, RS, RunS, Lighting, LP, HUI, conn, inst) return end
        end
    end

    -- Tampilkan UI Key Gate jika belum punya key valid
    local Gui = inst("ScreenGui", {Name = "RH_Loader", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100}, HUI)
    H.insts[#H.insts + 1] = Gui
    
    local Win = inst("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 320), BackgroundColor3 = BG, BorderSizePixel = 0}, Gui)
    inst("UICorner", {CornerRadius = UDim.new(0, 18)}, Win)
    inst("UIStroke", {Color = BLUE, Thickness = 1.5}, Win)
    
    inst("TextLabel", {Text = "RinnHUB", FontFace = font(Enum.FontWeight.Bold), TextSize = 32, TextColor3 = BLUE, BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 16), Size = UDim2.fromOffset(200, 40)}, Win)
    inst("TextLabel", {Text = "SECURE PROTOCOL // MECHANIC LEGENDS", FontFace = font(), TextSize = 10, TextColor3 = MUTED, BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 58)}, Win)
    
    local box = inst("TextBox", {Text = cached, PlaceholderText = "Paste your key here", PlaceholderColor3 = MUTED, TextColor3 = TXT, FontFace = font(), TextSize = 14, BackgroundColor3 = CARD, BorderSizePixel = 0, Position = UDim2.fromOffset(24, 110), Size = UDim2.fromOffset(372, 44)}, Win)
    inst("UICorner", {CornerRadius = UDim.new(0, 12)}, box)
    inst("UIPadding", {PaddingLeft = UDim.new(0, 14)}, box)
    
    local status = inst("TextLabel", {Text = cached ~= "" and "Saved key expired" or "Enter your license key", FontFace = font(), TextSize = 12, TextColor3 = cached ~= "" and RED or MUTED, BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 165)}, Win)
    
    local btn = inst("TextButton", {Text = "VERIFY ACCESS", FontFace = font(Enum.FontWeight.Bold), TextSize = 13, TextColor3 = Color3.new(1,1,1), BackgroundColor3 = Color3.fromRGB(10, 108, 255), Position = UDim2.fromOffset(24, 200), Size = UDim2.fromOffset(372, 44)}, Win)
    inst("UICorner", {CornerRadius = UDim.new(0, 12)}, btn)
    
    local dcBtn = inst("TextButton", {Text = "GET KEY / DISCORD", FontFace = font(), TextSize = 12, TextColor3 = TXT, BackgroundColor3 = CARD, Position = UDim2.fromOffset(24, 255), Size = UDim2.fromOffset(372, 36)}, Win)
    inst("UICorner", {CornerRadius = UDim.new(0, 10)}, dcBtn)
    
    dcBtn.MouseButton1Click:Connect(function() if setclipboard then setclipboard(DISCORD) end status.Text = "Discord link copied!" status.TextColor3 = GREEN end)
    
    btn.MouseButton1Click:Connect(function()
        local key = box.Text:gsub("%s", ""):upper()
        if key == "" then status.Text = "Paste key first" status.TextColor3 = RED return end
        status.Text = "Checking..." status.TextColor3 = BLUE
        
        task.spawn(function()
            local valid, reason = check(key)
            if valid then
                writefile(KEY_FILE, key)
                status.Text = "Access granted! Loading features..." status.TextColor3 = GREEN
                
                -- Load features via writefile/readfile trick (bypasses loadstring limit)
                -- UPDATE URL REPO BARU DI SINI JUGA
                local featUrl = "https://raw.githubusercontent.com/RinnHUB/scriptguwahh/main/features.lua"
                local s, c = pcall(game.HttpGet, game, featUrl)
                if s then
                    writefile("RinnHUB_Features_Cache.lua", c)
                    task.wait(0.5)
                    local f = loadstring(readfile("RinnHUB_Features_Cache.lua"))
                    if f then
                        Gui:Destroy()
                        f(H, Players, UIS, TS, Http, RS, RunS, Lighting, LP, HUI, conn, inst)
                    else
                        status.Text = "Failed to compile features" status.TextColor3 = RED
                    end
                else
                    status.Text = "Failed to fetch features" status.TextColor3 = RED
                end
            else
                status.Text = "Denied: " .. tostring(reason) status.TextColor3 = RED
            end
        end)
    end)
end
-- ===== END LOADER =====
