-- [RinnHUB LOADER - REVISED CHUNKED SYSTEM]
-- Added Error Handling & Debugging - Dec 08, 2026

if game.GameId ~= 9979684281 then return end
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
local function loop(dt, f) task.spawn(function() while H.alive do local ok, e = xpcall(f, debug.traceback) if not ok then H.lastErr = e end task.wait(dt) end end) end

local S = {
    JobPick = "Highest pay", JobMinPay = 0, AutoAccept = false, AutoOrder = false, AutoCollect = false, AutoComplete = false, AutoWork = false, JobPace = 3, TrashScrapped = false,
    JunkESP = true, JunkMinProfit = 0, JunkAffordable = false, Snipe = false, SnipeMinProfit = 1000, SnipeMinPrice = 0, SnipeMaxPrice = 30000, SnipeReserve = 0, SnipeHop = false, AutoFlip = false, FlipMinProfit = 1500, FlipReserve = 0,
    NoDamage = false, InfFuel = false, ModsOn = false, Power = 1, TopSpeed = 1, Grip = 1, Brakes = 1, Steer = 1,
    PlayerESP = false, DriversOnly = false, ESPSelf = false, Sky = "Game", FPSBoost = "Off",
    AutoCodes = true, AntiAFK = true, Notify = true, FPSCap = 0, No3D = false, ReloadTP = true,
}
local CFG = "MLHub.json"
pcall(function() local t = Http:JSONDecode(readfile(CFG)) for k, v in pairs(t) do if S[k] ~= nil and type(v) == type(S[k]) then S[k] = v end end end)
H.S = S
local function save() pcall(function() writefile(CFG, Http:JSONEncode(S)) end) end

-- ===== KEY GATE =====
local key_valid = false
do
    local SCRIPT = "mechanic-legends"
    local KEY_API = "https://rinnhub.web.id/api/validate.php"
    local DISCORD = "https://discord.gg/ISI_INVITE_KAMU"
    local KEY_FILE = "RinnHUB_key_" .. SCRIPT .. ".txt"
    local BLUE = Color3.fromRGB(45, 110, 255); local BG = Color3.fromHex("05070D"); local CARD = Color3.fromHex("0D1322")
    local LINE = Color3.fromHex("233358"); local TXT = Color3.fromHex("EAF0FF"); local MUTED = Color3.fromHex("8794B5")
    local GREEN = Color3.fromRGB(74, 222, 128); local RED = Color3.fromRGB(255, 122, 122)
    local function font(w) return Font.new("rbxasset://fonts/families/Montserrat.json", w or Enum.FontWeight.Regular) end
    local function hwid() local ok, id = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end) return ok and id or "unknown" end
    local function check(key)
        local ok, body = pcall(game.HttpGet, game, KEY_API .. "?key=" .. Http:UrlEncode(key) .. "&hwid=" .. Http:UrlEncode(hwid()) .. "&s=" .. Http:UrlEncode(SCRIPT))
        if not ok then return nil, "Can't reach server" end
        local ok2, t = pcall(Http.JSONDecode, Http, body)
        if not (ok2 and type(t) == "table") then return nil, "Bad reply" end
        return t.valid == true, tostring(t.reason or "Invalid key")
    end
    local cached = ""
    pcall(function() if isfile and isfile(KEY_FILE) then cached = readfile(KEY_FILE):gsub("%s", "") end end)
    
    if cached ~= "" and select(1, check(cached)) == true then 
        key_valid = true 
    else
        local Gui = inst("ScreenGui", {Name = "RH" .. math.random(1e5, 1e6), ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100}, HUI)
        H.insts[#H.insts + 1] = Gui
        local dim = inst("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0}, Gui)
        TS:Create(dim, TweenInfo.new(0.3), {BackgroundTransparency = 0.45}):Play()
        local Win = inst("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 14), Size = UDim2.fromOffset(460, 360), BackgroundColor3 = BG, BorderSizePixel = 0}, dim)
        inst("UICorner", {CornerRadius = UDim.new(0, 18)}, Win); inst("UIStroke", {Color = BLUE, Thickness = 1.5}, Win)
        local fit = inst("UIScale", {}, Win)
        local function refit() local v = workspace.CurrentCamera.ViewportSize; fit.Scale = math.clamp(math.min((v.Y - 40) / 360, (v.X - 20) / 460), 0.5, 1) end
        refit(); conn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), refit)
        TS:Create(Win, TweenInfo.new(0.35, Enum.EasingStyle.Quint), {Position = UDim2.fromScale(0.5, 0.5)}):Play()
        local function text(p, props) props.BackgroundTransparency = 1; props.FontFace = props.FontFace or font(Enum.FontWeight.Medium); props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left; return inst("TextLabel", props, p) end
        text(Win, {Text = "RinnHUB", FontFace = font(Enum.FontWeight.Bold), TextSize = 36, TextColor3 = BLUE, Position = UDim2.fromOffset(28, 20)})
        text(Win, {Text = "SECURE PROTOCOL // KEY SYSTEM", FontFace = font(), TextSize = 11, TextColor3 = MUTED, Position = UDim2.fromOffset(28, 66)})
        inst("Frame", {BackgroundColor3 = LINE, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 94), Size = UDim2.fromOffset(404, 1)}, Win)
        local closeBtn = inst("TextButton", {Text = "×", FontFace = font(Enum.FontWeight.Bold), TextSize = 20, TextColor3 = TXT, AutoButtonColor = false, BackgroundColor3 = CARD, Position = UDim2.fromOffset(398, 24), Size = UDim2.fromOffset(34, 34)}, Win)
        inst("UICorner", {CornerRadius = UDim.new(0, 10)}, closeBtn); inst("UIStroke", {Color = LINE, Thickness = 1}, closeBtn)
        text(Win, {Text = "AUTHENTICATION KEY", FontFace = font(Enum.FontWeight.SemiBold), TextSize = 12, TextColor3 = TXT, Position = UDim2.fromOffset(28, 108)})
        local box = inst("TextBox", {Text = cached, PlaceholderText = "Paste your key here", PlaceholderColor3 = MUTED, TextColor3 = TXT, FontFace = font(), TextSize = 15, BackgroundColor3 = CARD, BorderSizePixel = 0, Position = UDim2.fromOffset(28, 130), Size = UDim2.fromOffset(404, 48)}, Win)
        inst("UICorner", {CornerRadius = UDim.new(0, 12)}, box); inst("UIPadding", {PaddingLeft = UDim.new(0, 16)}, box)
        local boxStroke = inst("UIStroke", {Color = LINE, Thickness = 1}, box)
        box.Focused:Connect(function() boxStroke.Color = BLUE end); box.FocusLost:Connect(function() boxStroke.Color = LINE end)
        local dot = inst("Frame", {BackgroundColor3 = MUTED, BorderSizePixel = 0, Position = UDim2.fromOffset(30, 195), Size = UDim2.fromOffset(7, 7)}, Win)
        inst("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
        local status = text(Win, {Text = "", FontFace = font(), TextSize = 12, TextColor3 = MUTED, Position = UDim2.fromOffset(44, 188)})
        local function setStatus(msg, col) status.Text, status.TextColor3, dot.BackgroundColor3 = msg, col, col end
        setStatus(cached ~= "" and "Saved key expired" or "Enter license key", cached ~= "" and RED or MUTED)
        local function button(label, x, w, y, h, bg, sc)
            local b = inst("TextButton", {Text = label, FontFace = font(Enum.FontWeight.Bold), TextSize = 13, TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, BackgroundColor3 = bg, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h)}, Win)
            inst("UICorner", {CornerRadius = UDim.new(0, 12)}, b); if sc then inst("UIStroke", {Color = sc, Thickness = 1}, b) end
            local s = inst("UIScale", {}, b)
            b.MouseButton1Down:Connect(function() TS:Create(s, TweenInfo.new(0.08), {Scale = 0.97}):Play() end)
            b.MouseButton1Up:Connect(function() TS:Create(s, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Scale = 1}):Play() end)
            return b
        end
        local getBtn = button("GET KEY", 28, 197, 218, 44, Color3.fromRGB(14, 62, 140), Color3.fromRGB(30, 90, 190))
        local dcBtn = button("DISCORD", 235, 197, 218, 44, CARD, LINE)
        local verBtn = button("VERIFY ACCESS", 28, 404, 272, 46, Color3.fromRGB(10, 108, 255))
        text(Win, {Text = "RINNHUB // ENCRYPTED GATEWAY", FontFace = font(), TextSize = 10, TextColor3 = Color3.fromHex("4B587A"), TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(28, 332)})
        local function copyLink(url, what) if setclipboard then pcall(setclipboard, url); setStatus(what .. " copied!", GREEN) else setStatus("Open: " .. url, BLUE) end end
        getBtn.MouseButton1Click:Connect(function() copyLink("https://rinnhub.web.id/rinnhubgetkey/getkey.php?s=" .. SCRIPT, "Key page") end)
        dcBtn.MouseButton1Click:Connect(function() copyLink(DISCORD, "Discord") end)
        local done, result, busy = false, false, false
        closeBtn.MouseButton1Click:Connect(function() done, result = true, false end)
        verBtn.MouseButton1Click:Connect(function()
            if busy then return end
            local key = box.Text:gsub("%s", ""):upper()
            if key == "" then setStatus("Paste key first", RED); return end
            busy = true; setStatus("Checking...", BLUE)
            task.spawn(function()
                local good, why = check(key)
                if good then writefile(KEY_FILE, key); setStatus("Access granted!", GREEN); task.wait(0.7); done, result = true, true
                else setStatus("Denied: " .. tostring(why), RED); busy = false end
            end)
        end)
        while not done and H.alive do task.wait(0.1) end
        local ok = result and H.alive
        TS:Create(dim, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        pcall(function() Win:Destroy() end); task.delay(0.25, function() pcall(function() Gui:Destroy() end) end)
        if not ok then H.Unload(); return end
        key_valid = true
    end
end
if not key_valid then return end

-- ===== IMPROVED CHUNKED LOADING WITH ERROR HANDLING =====
local parts = {}
local repoBase = "https://raw.githubusercontent.com/RinnHUB/scriptguwahh/main/"

for i = 1, 3 do
    local fileName = "feat" .. i .. ".lua"
    local fullUrl = repoBase .. fileName
    
    print("[RinnHUB] Fetching " .. fileName .. "...")
    local success, content = pcall(game.HttpGet, game, fullUrl)
    
    if success and content and #content > 100 then
        parts[#parts + 1] = content
        print("[RinnHUB] ✓ " .. fileName .. " loaded (" .. #content .. " bytes)")
    else
        warn("[RinnHUB] ✗ FAILED to load " .. fileName .. "! Error: " .. tostring(content))
        -- Show error on screen so user knows
        local errGui = inst("ScreenGui", {Name = "RinnHUB_Error", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, HUI)
        local errFrame = inst("Frame", {Size = UDim2.fromOffset(400, 100), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(200, 50, 50), BorderSizePixel = 0}, errGui)
        inst("UICorner", {CornerRadius = UDim.new(0, 12)}, errFrame)
        inst("TextLabel", {Text = "ERROR: Failed to load " .. fileName .. "\nCheck GitHub URL or internet connection", FontFace = font(), TextSize = 16, TextColor3 = Color3.new(1,1,1), BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -20), Position = UDim2.fromOffset(10, 10), TextWrapped = true}, errFrame)
        return -- Stop execution
    end
end

-- Combine all parts
local fullCode = table.concat(parts, "\n\n")
print("[RinnHUB] Total code size: " .. #fullCode .. " bytes")

-- Save cache for faster reloads
pcall(function() writefile("RinnHUB_Cache_Full.lua", fullCode) end)

-- Execute with error handling
local func, compileErr = loadstring(fullCode)
if func then
    print("[RinnHUB] Compilation successful! Executing...")
    local execSuccess, execErr = pcall(func, H, Players, UIS, TS, Http, RS, RunS, Lighting, LP, HUI, conn, inst, loop, S, save)
    if not execSuccess then
        warn("[RinnHUB] EXECUTION ERROR: " .. tostring(execErr))
        -- Show execution error
        local errGui = inst("ScreenGui", {Name = "RinnHUB_ExecError", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, HUI)
        local errFrame = inst("Frame", {Size = UDim2.fromOffset(500, 150), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(200, 50, 50), BorderSizePixel = 0}, errGui)
        inst("UICorner", {CornerRadius = UDim.new(0, 12)}, errFrame)
        inst("TextLabel", {Text = "EXECUTION ERROR:\n" .. tostring(execErr), FontFace = font(), TextSize = 14, TextColor3 = Color3.new(1,1,1), BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -20), Position = UDim2.fromOffset(10, 10), TextWrapped = true}, errFrame)
    else
        print("[RinnHUB] ✓ Successfully executed!")
    end
else
    warn("[RinnHUB] COMPILATION ERROR: " .. tostring(compileErr))
    -- Show compilation error
    local errGui = inst("ScreenGui", {Name = "RinnHUB_CompError", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, HUI)
    local errFrame = inst("Frame", {Size = UDim2.fromOffset(500, 150), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(200, 50, 50), BorderSizePixel = 0}, errGui)
    inst("UICorner", {CornerRadius = UDim.new(0, 12)}, errFrame)
    inst("TextLabel", {Text = "COMPILATION ERROR:\n" .. tostring(compileErr), FontFace = font(), TextSize = 14, TextColor3 = Color3.new(1,1,1), BackgroundTransparency = 1, Size = UDim2.new(1, -20, 1, -20), Position = UDim2.fromOffset(10, 10), TextWrapped = true}, errFrame)
end
