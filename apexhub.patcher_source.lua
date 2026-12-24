local CONFIG = {
    HUB_NAME                 = "APEX HUB",
    EDITION_NAME             = "FREEMIUM",
    NEW_IMAGE                = "rbxassetid://131679774975668",
    OLD_DISCORD_CODE         = "bihuynhgaming",
    NEW_DISCORD              = "https://discord.gg/UA2ZyyjfuJ",
    SYNC_FILE                = "ApexHub_SyncPatcher.lua",
    REMOVE_COMMUNITY_TAB     = true,  -- Ẩn tab Cộng Đồng & khung Discord
    HIDE_EXTRA_NOTIFS        = true,  -- Ẩn thông báo Key Server & AuraHub
    REPLACE_TOGGLE_BTN_IMAGE = true,  -- Đổi ảnh nút nổi mở bảng
    PANEL_SCALE              = 1.22,  -- Độ phóng to bảng chức năng
    BUTTON_SCALE             = 1.20,  -- Độ phóng to nút mở bảng
    BATCH_PER_FRAME          = 90,    -- Giảm xuống 50 nếu máy rất yếu
    WHITE                    = Color3.fromRGB(255, 255, 255),
    DARK_TEXT                = Color3.fromRGB(10, 10, 10),
    NOTIF_BG                 = Color3.fromRGB(16, 16, 18),
}

local BLOCKED_NOTIF_KEYWORDS = {
    "free mode",
    "khong can key",
    "key server",
    "key sever",
    "aurahub",
    "aura hub",
    "dang load script",
    "pls wait",
    "khoi chay script",
    "blackhub thanh cong",
}

local SELF_SOURCE = ...
local env = (getgenv and getgenv()) or _G

-- Ngắt kết nối bản patcher cũ (nếu chạy đè trong cùng server) để tránh chạy trùng gây lag
if type(env.__APEX_CONNS) == "table" then
    for _, conn in ipairs(env.__APEX_CONNS) do
        pcall(function() conn:Disconnect() end)
    end
end
env.__APEX_CONNS = {}
env.__APEX_BLOCKED_NOTIFS = BLOCKED_NOTIF_KEYWORDS

local myGen = (env.__APEX_PATCHER_GEN or 0) + 1
env.__APEX_PATCHER_GEN = myGen

local function trackConn(conn)
    if conn then
        local list = env.__APEX_CONNS
        if list then
            list[#list + 1] = conn
        end
    end
    return conn
end

-- 1. TỰ ĐĂNG KÝ ĐỒNG BỘ KHI ĐỔI SERVER / CHUYỂN SEA / REJOIN
local function registerTeleportSync()
    if env.__APEX_TELEPORT_QUEUED then return end
    local qt = queue_on_teleport
        or queueonteleport
        or (syn and syn.queue_on_teleport)
        or (fluxus and fluxus.queue_on_teleport)
        or env.queue_on_teleport
        or env.queueonteleport
    if type(qt) ~= "function" then return end

    env.__APEX_TELEPORT_QUEUED = true
    local isf = isfile or env.isfile
    local rf  = readfile or env.readfile

    if type(isf) == "function" and type(rf) == "function" then
        local ok, exists = pcall(isf, CONFIG.SYNC_FILE)
        if ok and exists then
            pcall(qt, string.format(
                'local isf=isfile or (getgenv and getgenv().isfile); local rf=readfile or (getgenv and getgenv().readfile); if isf and rf and isf(%q) then loadstring(rf(%q))() end',
                CONFIG.SYNC_FILE, CONFIG.SYNC_FILE
            ))
            return
        end
    end

    if type(SELF_SOURCE) == "string" and SELF_SOURCE ~= "" then
        pcall(qt, SELF_SOURCE)
    end
end

registerTeleportSync()

local CoreGui = game:GetService("CoreGui")
local HiddenUI = nil
if gethui then
    local ok, res = pcall(gethui)
    if ok and res and res ~= CoreGui then
        HiddenUI = res
    end
end

local GUI_NAME_MAP = {
    ["BLACK HUB Btn"]          = "APEX HUB Btn",
    ["BLACK HUB GUI"]          = "APEX HUB GUI",
    ["BLACK HUB Notification"] = "APEX HUB Notification",
    ["BlackHubPvPAimCircle"]   = "ApexHubPvPAimCircle",
    ["APEX HUB Btn"]           = "APEX HUB Btn",
    ["APEX HUB GUI"]           = "APEX HUB GUI",
    ["APEX HUB Notification"]  = "APEX HUB Notification",
    ["ApexHubPvPAimCircle"]    = "ApexHubPvPAimCircle",
}

-- 2. CHUẨN HÓA TIẾNG VIỆT KHÔNG DẤU
local VI_MAP = {
    ["à"]="a",["á"]="a",["ạ"]="a",["ả"]="a",["ã"]="a",["â"]="a",["ầ"]="a",["ấ"]="a",["ậ"]="a",["ẩ"]="a",["ẫ"]="a",["ă"]="a",["ằ"]="a",["ắ"]="a",["ặ"]="a",["ẳ"]="a",["ẵ"]="a",
    ["À"]="a",["Á"]="a",["Ạ"]="a",["Ả"]="a",["Ã"]="a",["Â"]="a",["Ầ"]="a",["Ấ"]="a",["Ậ"]="a",["Ẩ"]="a",["Ẫ"]="a",["Ă"]="a",["Ằ"]="a",["Ắ"]="a",["Ặ"]="a",["Ẳ"]="a",["Ẵ"]="a",
    ["è"]="e",["é"]="e",["ẹ"]="e",["ẻ"]="e",["ẽ"]="e",["ê"]="e",["ề"]="e",["ế"]="e",["ệ"]="e",["ể"]="e",["ễ"]="e",
    ["È"]="e",["É"]="e",["Ẹ"]="e",["Ẻ"]="e",["Ẽ"]="e",["Ê"]="e",["Ề"]="e",["Ế"]="e",["Ệ"]="e",["Ể"]="e",["Ễ"]="e",
    ["ì"]="i",["í"]="i",["ị"]="i",["ỉ"]="i",["ĩ"]="i",
    ["Ì"]="i",["Í"]="i",["Ị"]="i",["Ỉ"]="i",["Ĩ"]="i",
    ["ò"]="o",["ó"]="o",["ọ"]="o",["ỏ"]="o",["õ"]="o",["ô"]="o",["ồ"]="o",["ố"]="o",["ộ"]="o",["ổ"]="o",["ỗ"]="o",["ơ"]="o",["ờ"]="o",["ớ"]="o",["ợ"]="o",["ở"]="o",["ỡ"]="o",
    ["Ò"]="o",["Ó"]="o",["Ọ"]="o",["Ỏ"]="o",["Õ"]="o",["Ô"]="o",["Ồ"]="o",["Ố"]="o",["Ộ"]="o",["Ổ"]="o",["Ỗ"]="o",["Ơ"]="o",["Ờ"]="o",["Ớ"]="o",["Ợ"]="o",["Ở"]="o",["Ỡ"]="o",
    ["ù"]="u",["ú"]="u",["ụ"]="u",["ủ"]="u",["ũ"]="u",["ư"]="u",["ừ"]="u",["ứ"]="u",["ự"]="u",["ử"]="u",["ữ"]="u",
    ["Ù"]="u",["Ú"]="u",["Ụ"]="u",["Ủ"]="u",["Ũ"]="u",["Ư"]="u",["Ừ"]="u",["Ứ"]="u",["Ự"]="u",["Ử"]="u",["Ữ"]="u",
    ["ỳ"]="y",["ý"]="y",["ỵ"]="y",["ỷ"]="y",["ỹ"]="y",
    ["Ỳ"]="y",["Ý"]="y",["Ỵ"]="y",["Ỷ"]="y",["Ỹ"]="y",
    ["đ"]="d",["Đ"]="d",
}

local function toAsciiLower(str)
    if type(str) ~= "string" then return "" end
    return (str:gsub("[%z\1-\127\194-\244][\128-\191]*", function(ch)
        return VI_MAP[ch] or ch:lower()
    end))
end

local function trimStr(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function isBlockedNotifText(text)
    if not CONFIG.HIDE_EXTRA_NOTIFS or type(text) ~= "string" or text == "" then
        return false
    end
    local norm = toAsciiLower(text)
    local keywords = env.__APEX_BLOCKED_NOTIFS or BLOCKED_NOTIF_KEYWORDS
    for i = 1, #keywords do
        if norm:find(keywords[i], 1, true) then
            return true
        end
    end
    return false
end

-- 3. NHẬN DIỆN MÀU TÍM / XANH TÍM / TÍM NHẠT & XỬ LÝ VĂN BẢN
local function isPurpleOrBlue(color, allowPale)
    if typeof(color) ~= "Color3" then return false end
    local h, s, v = color:ToHSV()
    local minSat = allowPale and 0.13 or 0.20
    local minVal = allowPale and 0.20 or 0.24
    return (h >= 0.48 and h <= 0.92) and (s >= minSat) and (v >= minVal)
end

local function isDarkPurpleOrBlue(color)
    if typeof(color) ~= "Color3" then return false end
    local h, s, v = color:ToHSV()
    return (h >= 0.48 and h <= 0.92) and (s >= 0.12) and (v >= 0.04 and v < 0.26)
end

local function hasPurpleGradient(grad)
    if not grad or not grad:IsA("UIGradient") then return false end
    for _, kp in ipairs(grad.Color.Keypoints) do
        if isPurpleOrBlue(kp.Value, true) then
            return true
        end
    end
    return false
end

local function isEffectiveWhiteBg(guiObj)
    if not guiObj or not guiObj:IsA("GuiObject") then return false end
    if guiObj.BackgroundTransparency >= 0.6 then return false end
    if guiObj:GetAttribute("ApexWhiteBg") then return true end

    local _, s, v = guiObj.BackgroundColor3:ToHSV()
    if not (v >= 0.75 and s <= 0.25) then return false end

    local grad = guiObj:FindFirstChildOfClass("UIGradient")
    if grad then
        for _, kp in ipairs(grad.Color.Keypoints) do
            local _, gs, gv = kp.Value:ToHSV()
            if gv < 0.65 or gs > 0.30 then
                return false
            end
        end
    end
    return true
end

local function isFillsParent(obj)
    return obj.Size.X.Scale >= 0.8 and obj.Size.Y.Scale >= 0.8
end

local function escapePattern(str)
    return str:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
end

local function replaceCaseInsensitive(str, target, replacement)
    local pattern = escapePattern(target):gsub("(%a)", function(c)
        return "[" .. c:lower() .. c:upper() .. "]"
    end)
    return str:gsub(pattern, replacement)
end

local function sanitizeRichTextColors(str, targetHex, targetRgb)
    str = str:gsub('color%s*=%s*"#(%x%x)(%x%x)(%x%x)"', function(r, g, b)
        local c = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
        if targetHex == "#0A0A0A" or isPurpleOrBlue(c, true) then
            return 'color="' .. targetHex .. '"'
        end
        return string.format('color="#%s%s%s"', r, g, b)
    end)
    str = str:gsub('color%s*=%s*"rgb%((%d+)%s*,%s*(%d+)%s*,%s*(%d+)%)"', function(r, g, b)
        local c = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
        if targetHex == "#0A0A0A" or isPurpleOrBlue(c, true) then
            return 'color="' .. targetRgb .. '"'
        end
        return string.format('color="rgb(%s,%s,%s)"', r, g, b)
    end)
    return str
end

local function transformText(text)
    if type(text) ~= "string" or text == "" then return text end
    local lower = text:lower()
    local needsChange = lower:find("black", 1, true)
        or lower:find("obsidian", 1, true)
        or lower:find(CONFIG.OLD_DISCORD_CODE, 1, true)
        or lower:find("<font", 1, true)
    if not needsChange then return text end

    local res = text
    res = replaceCaseInsensitive(res, "https://discord.gg/" .. CONFIG.OLD_DISCORD_CODE, CONFIG.NEW_DISCORD)
    res = replaceCaseInsensitive(res, "http://discord.gg/" .. CONFIG.OLD_DISCORD_CODE, CONFIG.NEW_DISCORD)
    res = replaceCaseInsensitive(res, "discord.gg/" .. CONFIG.OLD_DISCORD_CODE, CONFIG.NEW_DISCORD)
    res = replaceCaseInsensitive(res, CONFIG.OLD_DISCORD_CODE, "UA2ZyyjfuJ")
    res = replaceCaseInsensitive(res, "BLACK HUB | Cộng Đồng", CONFIG.HUB_NAME .. " | Cộng Đồng")
    res = replaceCaseInsensitive(res, ": OBSIDIAN", ": " .. CONFIG.EDITION_NAME)
    res = replaceCaseInsensitive(res, "OBSIDIAN", CONFIG.EDITION_NAME)
    res = replaceCaseInsensitive(res, "BLACK HUB", CONFIG.HUB_NAME)
    res = replaceCaseInsensitive(res, "BLACKHUB", CONFIG.HUB_NAME)
    if res:find("<font", 1, true) then
        res = sanitizeRichTextColors(res, "#FFFFFF", "rgb(255,255,255)")
    end
    return res
end

local function getMappedGuiName(name)
    if GUI_NAME_MAP[name] then
        return GUI_NAME_MAP[name]
    end
    local lower = name:lower()
    if lower:find("black hub", 1, true) or lower:find("blackhub", 1, true) then
        local renamed = replaceCaseInsensitive(name, "BLACK HUB", CONFIG.HUB_NAME)
        renamed = replaceCaseInsensitive(renamed, "BLACKHUB", "ApexHub")
        return renamed
    end
    return nil
end

local function detectGuiType(name)
    local lower = name:lower()
    if lower:find("btn", 1, true) then return "BTN" end
    if lower:find("gui", 1, true) then return "GUI" end
    if lower:find("notif", 1, true) then return "NOTIF" end
    if lower:find("aim", 1, true) then return "AIM" end
    return "OTHER"
end

local function findInContainers(name)
    local found = CoreGui:FindFirstChild(name)
    if found then return found end
    if HiddenUI then
        return HiddenUI:FindFirstChild(name)
    end
    return nil
end

-- 4. ẨN CỨNG ĐỐI TƯỢNG (TAB CỘNG ĐỒNG & THÔNG BÁO KEY / AURAHUB)
local forceHiddenObjs = setmetatable({}, { __mode = "k" })

local function hidePermanently(obj, moveOffscreen)
    if not obj or not obj:IsA("GuiObject") or forceHiddenObjs[obj] then return end
    forceHiddenObjs[obj] = true

    pcall(function()
        obj.Visible = false
        obj.Size = UDim2.new(0, 0, 0, 0)
        if moveOffscreen then
            obj.Position = UDim2.new(5, 0, 5, 0)
            obj.BackgroundTransparency = 1
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("GuiObject") then
                    d.Visible = false
                end
            end
        end
    end)

    trackConn(obj:GetPropertyChangedSignal("Visible"):Connect(function()
        if obj.Visible then
            obj.Visible = false
        end
    end))
    if moveOffscreen then
        trackConn(obj:GetPropertyChangedSignal("Position"):Connect(function()
            if obj.Position.X.Scale < 4 then
                obj.Position = UDim2.new(5, 0, 5, 0)
            end
        end))
    else
        trackConn(obj:GetPropertyChangedSignal("Size"):Connect(function()
            if obj.Size ~= UDim2.new(0, 0, 0, 0) then
                obj.Size = UDim2.new(0, 0, 0, 0)
            end
        end))
    end
end

-- 5. XÓA THÔNG BÁO MẶC ĐỊNH CỦA ROBLOX ("Key Server" & "AuraHub")
local function checkRobloxNotifCard(card)
    if not CONFIG.HIDE_EXTRA_NOTIFS or not card or not card:IsA("GuiObject") then return end

    local function inspect()
        if not card or not card.Parent or forceHiddenObjs[card] then return end
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("TextLabel") and isBlockedNotifText(d.Text) then
                hidePermanently(card, true)
                return
            end
        end
    end

    inspect()
    task.defer(inspect)
    task.delay(0.05, inspect)

    trackConn(card.DescendantAdded:Connect(function(d)
        if d:IsA("TextLabel") then
            if isBlockedNotifText(d.Text) then
                inspect()
            end
            trackConn(d:GetPropertyChangedSignal("Text"):Connect(inspect))
        end
    end))
end

local function watchRobloxSendNotifications()
    if not CONFIG.HIDE_EXTRA_NOTIFS then return end
    local hookedContainers = setmetatable({}, { __mode = "k" })

    local function hookNotifContainer(container)
        if not container or hookedContainers[container] then return end
        hookedContainers[container] = true
        for _, child in ipairs(container:GetChildren()) do
            checkRobloxNotifCard(child)
        end
        trackConn(container.ChildAdded:Connect(checkRobloxNotifCard))
    end

    local function scanRobloxGui(rg)
        if not rg then return end
        for _, child in ipairs(rg:GetChildren()) do
            if child.Name:lower():find("notif", 1, true) then
                hookNotifContainer(child)
            end
        end
        local deep = rg:FindFirstChild("NotificationFrame", true)
        if deep then hookNotifContainer(deep) end

        trackConn(rg.ChildAdded:Connect(function(child)
            if child.Name:lower():find("notif", 1, true) then
                hookNotifContainer(child)
            end
        end))

        task.delay(1.0, function()
            if env.__APEX_PATCHER_GEN == myGen and rg and rg.Parent then
                local nf = rg:FindFirstChild("NotificationFrame", true)
                if nf then hookNotifContainer(nf) end
            end
        end)
    end

    local rg = CoreGui:FindFirstChild("RobloxGui")
    if rg then
        scanRobloxGui(rg)
    else
        trackConn(CoreGui.ChildAdded:Connect(function(child)
            if child.Name == "RobloxGui" then
                scanRobloxGui(child)
            end
        end))
    end
end

local function hideHubNotifCardOf(textObj)
    local rootGui = textObj:FindFirstAncestorOfClass("ScreenGui")
    if not rootGui then return end
    local curr = textObj.Parent
    local card = nil
    while curr and curr ~= rootGui do
        if curr:IsA("GuiObject") then
            local p = curr.Parent
            if p and (p:FindFirstChildOfClass("UIListLayout") or p:FindFirstChildOfClass("UIGridLayout")) then
                card = curr
                break
            end
            if curr:FindFirstChildOfClass("UICorner") or curr:FindFirstChildOfClass("UIStroke") then
                card = curr
            end
            if p == rootGui then
                card = card or curr
                break
            end
        end
        curr = curr.Parent
    end
    hidePermanently(card or textObj, true)
end

-- 6. CHỮ ĐEN RÕ NÉT TRÊN MỌI NÚT BẤM NỀN TRẮNG
local darkTextLocked = setmetatable({}, { __mode = "k" })

local function isOnWhiteSurface(txtObj)
    if not (txtObj:IsA("TextLabel") or txtObj:IsA("TextButton")) then return false end

    if txtObj:IsA("TextButton") and isEffectiveWhiteBg(txtObj) then
        return true
    end

    local p = txtObj.Parent
    for _ = 1, 2 do
        if not p or not p:IsA("GuiObject") then break end
        if p.BackgroundTransparency < 0.6 then
            return isEffectiveWhiteBg(p)
        end
        if p:IsA("GuiButton") then
            for _, ch in ipairs(p:GetChildren()) do
                if ch ~= txtObj and ch:IsA("GuiObject") and isEffectiveWhiteBg(ch) and isFillsParent(ch) then
                    return true
                end
            end
        end
        p = p.Parent
    end

    return false
end

local function forceDarkText(txtObj)
    if not (txtObj:IsA("TextLabel") or txtObj:IsA("TextButton")) then return end
    txtObj.TextColor3 = CONFIG.DARK_TEXT
    if txtObj.RichText and txtObj.Text:find("<font", 1, true) then
        txtObj.Text = sanitizeRichTextColors(txtObj.Text, "#0A0A0A", "rgb(10,10,10)")
    end

    if not darkTextLocked[txtObj] then
        darkTextLocked[txtObj] = true
        trackConn(txtObj:GetPropertyChangedSignal("TextColor3"):Connect(function()
            if txtObj.TextColor3 ~= CONFIG.DARK_TEXT and isOnWhiteSurface(txtObj) then
                txtObj.TextColor3 = CONFIG.DARK_TEXT
            end
        end))
    end
end

local function darkenTextInsideWhiteButton(whiteObj)
    if not whiteObj or not whiteObj:IsA("GuiObject") then return end
    if whiteObj.BackgroundTransparency >= 0.6 then return end

    whiteObj:SetAttribute("ApexWhiteBg", true)

    if whiteObj:IsA("TextButton") then
        forceDarkText(whiteObj)
    end

    for _, d in ipairs(whiteObj:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            forceDarkText(d)
        end
    end

    local p = whiteObj.Parent
    if p and p:IsA("GuiButton") and p.BackgroundTransparency >= 0.6 and isFillsParent(whiteObj) then
        if p:IsA("TextButton") then
            forceDarkText(p)
        end
        for _, sib in ipairs(p:GetChildren()) do
            if sib:IsA("TextLabel") or sib:IsA("TextButton") then
                forceDarkText(sib)
            end
        end
    end
end

-- 7. BẬT/TẮT BẢNG DỰ PHÒNG KHI BẤM NÚT
local mainPanelGui = nil
local toggleBound = setmetatable({}, { __mode = "k" })
local lastTapHandled = 0

local function findMainGui()
    if mainPanelGui and mainPanelGui.Parent then
        return mainPanelGui
    end
    local g = findInContainers("APEX HUB GUI") or findInContainers("BLACK HUB GUI")
    if g then mainPanelGui = g end
    return g
end

local function isPanelCurrentlyOpen(gui)
    if not gui or not gui.Enabled then return false end
    for _, child in ipairs(gui:GetChildren()) do
        if child:IsA("GuiObject") and child.Visible then
            local sc = child:FindFirstChildOfClass("UIScale")
            if (not sc) or (sc.Scale > 0.05) then
                return true
            end
        end
    end
    return false
end

local function forceSetPanelOpen(gui, shouldOpen)
    if not gui then return end
    if shouldOpen then
        gui.Enabled = true
        for _, child in ipairs(gui:GetChildren()) do
            if child:IsA("GuiObject") then
                child.Visible = true
                local sc = child:FindFirstChildOfClass("UIScale")
                if sc and sc.Scale <= 0.05 then
                    sc.Scale = sc:GetAttribute("ApexTargetScale") or CONFIG.PANEL_SCALE
                end
            end
        end
    else
        gui.Enabled = false
    end
end

local function triggerFallbackCheck(stateBefore)
    local now = os.clock()
    if now - lastTapHandled < 0.35 then return end
    lastTapHandled = now
    task.delay(0.2, function()
        local targetGui = findMainGui()
        if not targetGui then return end
        if isPanelCurrentlyOpen(targetGui) == stateBefore then
            forceSetPanelOpen(targetGui, not stateBefore)
        end
    end)
end

local function bindFallbackToggle(btnObj)
    if not btnObj or toggleBound[btnObj] then return end
    toggleBound[btnObj] = true

    local pressPos = nil
    local stateBeforeTap = false

    trackConn(btnObj.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            pressPos = input.Position
            stateBeforeTap = isPanelCurrentlyOpen(findMainGui())
        end
    end))

    trackConn(btnObj.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if not pressPos then return end
            local dist = (input.Position - pressPos).Magnitude
            pressPos = nil
            if dist <= 20 then
                triggerFallbackCheck(stateBeforeTap)
            end
        end
    end))

    if btnObj:IsA("GuiButton") then
        trackConn(btnObj.Activated:Connect(function()
            triggerFallbackCheck(isPanelCurrentlyOpen(findMainGui()))
        end))
    end
end

-- 8. ẨN TAB "CỘNG ĐỒNG" & CHUYỂN SANG TAB "MÁY CHỦ"
local switchedAwayFromCommunity = false

local function fireButtonClick(btn)
    if not btn or not btn:IsA("GuiButton") then return end
    if firesignal then
        pcall(function() firesignal(btn.MouseButton1Click) end)
        pcall(function() firesignal(btn.Activated) end)
    end
end

local function getQuickText(container)
    if container:IsA("TextLabel") or container:IsA("TextButton") then
        return container.Text
    end
    for _, ch in ipairs(container:GetChildren()) do
        if (ch:IsA("TextLabel") or ch:IsA("TextButton")) and ch.Text ~= "" then
            return ch.Text
        end
    end
    for _, d in ipairs(container:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
            return d.Text
        end
    end
    return ""
end

local function handleCommunityLabel(desc)
    if not CONFIG.REMOVE_COMMUNITY_TAB then return end
    local norm = trimStr(toAsciiLower(desc.Text))

    if norm == "cong dong" then
        local tabItem = desc
        local curr = desc
        for _ = 1, 4 do
            if not curr or not curr.Parent then break end
            if curr.Parent:FindFirstChildOfClass("UIListLayout") then
                tabItem = curr
                break
            end
            curr = curr.Parent
        end

        local listParent = tabItem.Parent
        if listParent and listParent:FindFirstChildOfClass("UIListLayout") then
            local isSidebarList = false
            local fallbackTabBtn = nil
            for _, sib in ipairs(listParent:GetChildren()) do
                if sib ~= tabItem and sib:IsA("GuiObject") then
                    local sibText = trimStr(toAsciiLower(getQuickText(sib)))
                    if sibText == "may chu" or sibText == "cay cuoc" or sibText == "cua hang" then
                        isSidebarList = true
                        if not fallbackTabBtn or sibText == "may chu" then
                            fallbackTabBtn = sib:IsA("GuiButton") and sib or sib:FindFirstChildWhichIsA("GuiButton", true)
                        end
                    end
                end
            end

            if isSidebarList then
                hidePermanently(tabItem, false)
                if not switchedAwayFromCommunity and fallbackTabBtn then
                    switchedAwayFromCommunity = true
                    task.delay(0.25, function() fireButtonClick(fallbackTabBtn) end)
                end
            end
        end
        return
    end

    if norm:find("sao chep link discord", 1, true)
        or norm:find("tham gia cong dong", 1, true)
        or (norm:find("|", 1, true) and norm:find("cong dong", 1, true)) then
        local card = desc.Parent
        local bestCard = nil
        for _ = 1, 5 do
            if not card or card:IsA("ScreenGui") then break end
            if card:IsA("GuiObject") then
                if card.Parent and card.Parent:FindFirstChildOfClass("UIListLayout") then
                    bestCard = card
                    break
                end
                if card:FindFirstChildOfClass("UIStroke") then
                    bestCard = card
                end
            end
            card = card.Parent
        end
        if bestCard then
            hidePermanently(bestCard, false)
        end
    end
end

-- 9. AVATAR HEADER + NÚT BẬT + NOTIFICATION (KHÔNG ĐỤNG NỀN / NÚT BẤM)
local oldLogoIds = {}
local headerLogoPatched = false
local toggleLogoPatched = false
local lockedImages = setmetatable({}, { __mode = "k" })

local function lockImageToNewLogo(imgObj)
    if not imgObj or lockedImages[imgObj] then return end
    lockedImages[imgObj] = true

    local orig = imgObj.Image
    if orig and orig ~= "" and orig ~= CONFIG.NEW_IMAGE then
        oldLogoIds[orig] = true
    end

    imgObj.Image = CONFIG.NEW_IMAGE
    imgObj.ImageColor3 = CONFIG.WHITE
    trackConn(imgObj:GetPropertyChangedSignal("Image"):Connect(function()
        if imgObj.Image ~= CONFIG.NEW_IMAGE then
            if imgObj.Image ~= "" then
                oldLogoIds[imgObj.Image] = true
            end
            imgObj.Image = CONFIG.NEW_IMAGE
        end
    end))
end

local function isSmallLogoCandidate(imgObj)
    if not (imgObj:IsA("ImageLabel") or imgObj:IsA("ImageButton")) then return false end
    if imgObj.ScaleType == Enum.ScaleType.Slice then return false end
    local w, h = imgObj.AbsoluteSize.X, imgObj.AbsoluteSize.Y
    if w > 0 and h > 0 then
        return w >= 10 and w <= 150 and h >= 10 and h <= 150
    end
    local ox, oy = imgObj.Size.X.Offset, imgObj.Size.Y.Offset
    if ox > 0 and oy > 0 then
        return ox >= 10 and ox <= 150 and oy >= 10 and oy <= 150
    end
    return imgObj.Size.X.Scale < 0.75 and imgObj.Size.Y.Scale < 0.95
end

local function isNotifAvatarImage(imgObj)
    if not imgObj:IsA("ImageLabel") then return false end
    if imgObj.ScaleType == Enum.ScaleType.Slice then return false end

    local lowerName = imgObj.Name:lower()
    if lowerName:find("close", 1, true) or lowerName:find("exit", 1, true) or lowerName:find("cross", 1, true)
        or lowerName:find("shadow", 1, true) or lowerName:find("glow", 1, true) or lowerName:find("blur", 1, true)
        or lowerName:find("background", 1, true) or lowerName == "bg" then
        return false
    end

    if imgObj.Position.X.Scale >= 0.65 or (imgObj.AnchorPoint.X >= 0.8 and imgObj.Position.X.Scale >= 0.45) then
        return false
    end

    return isSmallLogoCandidate(imgObj)
end

local function tryPatchHeaderLogoFromTitle(titleLabel)
    if headerLogoPatched or not titleLabel or not titleLabel.Parent then return end

    local headerBar = titleLabel.Parent
    if headerBar.Parent and headerBar.Parent:IsA("GuiObject") then
        local pY = headerBar.Parent.AbsoluteSize.Y
        if pY > 0 and pY <= 95 then
            headerBar = headerBar.Parent
        end
    end

    local titlePos = titleLabel.AbsolutePosition
    local titleCenterY = titlePos.Y + titleLabel.AbsoluteSize.Y * 0.5
    local bestImg = nil
    local bestDist = math.huge

    for _, desc in ipairs(headerBar:GetDescendants()) do
        if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
            local sz = desc.AbsoluteSize
            local w = sz.X > 0 and sz.X or desc.Size.X.Offset
            local h = sz.Y > 0 and sz.Y or desc.Size.Y.Offset
            local lowerName = desc.Name:lower()

            if w >= 14 and w <= 75 and h >= 14 and h <= 75 and math.abs(w - h) <= 14
                and not (lowerName:find("search", 1, true) or lowerName:find("close", 1, true) or lowerName:find("min", 1, true)) then
                if sz.X > 0 and titleLabel.AbsoluteSize.X > 0 then
                    local pos = desc.AbsolutePosition
                    local centerY = pos.Y + sz.Y * 0.5
                    if math.abs(centerY - titleCenterY) <= 35 and pos.X <= titlePos.X + 20 then
                        local dist = math.abs((pos.X + sz.X) - titlePos.X)
                        if dist < bestDist then
                            bestDist = dist
                            bestImg = desc
                        end
                    end
                else
                    bestImg = bestImg or desc
                end
            end
        end
    end

    if bestImg then
        headerLogoPatched = true
        lockImageToNewLogo(bestImg)
    end
end

local function tryPatchToggleBtnLogo(gui)
    if not CONFIG.REPLACE_TOGGLE_BTN_IMAGE or toggleLogoPatched or not gui then return end
    local bestImg = nil
    local bestArea = 0
    for _, desc in ipairs(gui:GetDescendants()) do
        if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
            local sz = desc.AbsoluteSize
            local w = sz.X > 0 and sz.X or desc.Size.X.Offset
            local h = sz.Y > 0 and sz.Y or desc.Size.Y.Offset
            local lowerName = desc.Name:lower()
            if desc.Image ~= ""
                and desc.ScaleType ~= Enum.ScaleType.Slice
                and w >= 20 and h >= 20 and math.abs(w - h) <= 18
                and not (lowerName:find("shadow", 1, true) or lowerName:find("glow", 1, true) or lowerName:find("stroke", 1, true)) then
                local area = w * h
                if area > bestArea then
                    bestArea = area
                    bestImg = desc
                end
            end
        end
    end
    if bestImg then
        toggleLogoPatched = true
        lockImageToNewLogo(bestImg)
    end
end

-- 10. PHÓNG TO ĐỀU BẰNG UIScale (CHỈ GẮN 1 LẦN, KHÔNG PHÓNG ĐÚP)
local function applyScaleToChild(child, scaleFactor)
    if not child or not child:IsA("GuiObject") or child:GetAttribute("ApexScaled") then return end
    child:SetAttribute("ApexScaled", true)

    local existingScale = child:FindFirstChildOfClass("UIScale")
    if existingScale then
        local baseScale = existingScale.Scale
        if baseScale <= 0.1 then baseScale = 1 end
        local targetScale = baseScale * scaleFactor
        existingScale:SetAttribute("ApexTargetScale", targetScale)
        existingScale.Scale = targetScale

        local updating = false
        existingScale:GetPropertyChangedSignal("Scale"):Connect(function()
            if updating then return end
            if math.abs(existingScale.Scale - baseScale) < 0.015 then
                task.delay(0.05, function()
                    if existingScale and existingScale.Parent
                        and math.abs(existingScale.Scale - baseScale) < 0.015 then
                        updating = true
                        existingScale.Scale = targetScale
                        updating = false
                    end
                end)
            end
        end)
    else
        local uiScale = Instance.new("UIScale")
        uiScale.Name = "ApexUIScale"
        uiScale:SetAttribute("ApexTargetScale", scaleFactor)
        uiScale.Scale = scaleFactor
        uiScale.Parent = child
    end
end

-- 11. HÀNG ĐỢI O(1) KHÔNG MẤT PHẦN TỬ (DÙNG HEAD / TAIL, KHÔNG DÙNG #pendingQueue)
local patching = setmetatable({}, { __mode = "k" })
local hookedSignals = setmetatable({}, { __mode = "k" })
local tabPageHooked = setmetatable({}, { __mode = "k" })
local lastTabScan = setmetatable({}, { __mode = "k" })
local activeGuis = setmetatable({}, { __mode = "k" })

local pendingQueue = {}
local queueHead = 1
local queueTail = 0
local queueRunning = false

local patchElement -- khai báo trước để enqueuePatch gọi được

local function enqueuePatch(obj, guiType)
    if not obj or not obj.Parent then return end
    queueTail = queueTail + 1
    pendingQueue[queueTail] = { obj, guiType }
    if queueRunning then return end
    queueRunning = true

    task.defer(function()
        local processed = 0
        while queueHead <= queueTail do
            if env.__APEX_PATCHER_GEN ~= myGen then break end
            local item = pendingQueue[queueHead]
            pendingQueue[queueHead] = nil
            queueHead = queueHead + 1
            if item then
                local target, gType = item[1], item[2]
                if target and target.Parent then
                    patchElement(target, gType)
                end
            end
            processed = processed + 1
            if processed >= CONFIG.BATCH_PER_FRAME and queueHead <= queueTail then
                processed = 0
                task.wait()
            end
        end
        pendingQueue = {}
        queueHead = 1
        queueTail = 0
        queueRunning = false
    end)
end

local function hookTabPageVisibleRefresh(pageObj, guiType)
    if guiType ~= "GUI" or tabPageHooked[pageObj] then return end
    local isCandidate = pageObj:IsA("ScrollingFrame")
        or (pageObj:IsA("Frame") and pageObj.Size.X.Scale >= 0.45 and pageObj.Size.Y.Scale >= 0.45)
    if not isCandidate then return end

    tabPageHooked[pageObj] = true
    trackConn(pageObj:GetPropertyChangedSignal("Visible"):Connect(function()
        if not pageObj.Visible then return end
        local now = os.clock()
        if lastTabScan[pageObj] and (now - lastTabScan[pageObj] < 0.4) then return end
        lastTabScan[pageObj] = now
        for _, d in ipairs(pageObj:GetDescendants()) do
            enqueuePatch(d, guiType)
        end
    end))
end

-- 12. PATCH TỪNG PHẦN TỬ O(1)
patchElement = function(obj, guiType)
    if not obj or not obj.Parent or patching[obj] then return end
    patching[obj] = true

    local convertedToWhite = false

    pcall(function()
        if guiType == "BTN" and obj:IsA("GuiButton") then
            bindFallbackToggle(obj)
        end

        if guiType == "GUI" and (obj:IsA("ScrollingFrame") or obj:IsA("Frame")) then
            hookTabPageVisibleRefresh(obj, guiType)
        end

        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local rawText = obj.Text
            if guiType == "NOTIF" and isBlockedNotifText(rawText) then
                hideHubNotifCardOf(obj)
                return
            end

            local newText = transformText(rawText)
            if newText ~= rawText then
                obj.Text = newText
            end

            if guiType == "GUI" then
                if not headerLogoPatched and obj:IsA("TextLabel") then
                    local up = obj.Text:upper()
                    if (up:find("APEX HUB", 1, true) or up:find("BLACK HUB", 1, true))
                        and (up:find("FREEMIUM", 1, true) or up:find("OBSIDIAN", 1, true) or up:find(":", 1, true)) then
                        tryPatchHeaderLogoFromTitle(obj)
                    end
                end
                handleCommunityLabel(obj)
            end

            if isOnWhiteSurface(obj) then
                forceDarkText(obj)
            elseif isPurpleOrBlue(obj.TextColor3, true) then
                obj.TextColor3 = CONFIG.WHITE
                convertedToWhite = true
            end
        end

        if obj:IsA("UIStroke") then
            local grad = obj:FindFirstChildOfClass("UIGradient")
            if isPurpleOrBlue(obj.Color, true) or isDarkPurpleOrBlue(obj.Color) or hasPurpleGradient(grad) then
                obj.Color = CONFIG.WHITE
                convertedToWhite = true
                if grad then
                    grad.Color = ColorSequence.new(CONFIG.WHITE)
                end
            end
        elseif obj:IsA("UIGradient") then
            if hasPurpleGradient(obj) then
                convertedToWhite = true
                local p = obj.Parent
                if p and p:IsA("UIStroke") then
                    obj.Color = ColorSequence.new(CONFIG.WHITE)
                    p.Color = CONFIG.WHITE
                elseif p and p:IsA("GuiObject") then
                    local sz = p.AbsoluteSize
                    if guiType == "NOTIF" and sz.X > 120 and sz.Y > 28 then
                        p.BackgroundColor3 = CONFIG.NOTIF_BG
                        obj.Color = ColorSequence.new(CONFIG.NOTIF_BG)
                    else
                        obj.Color = ColorSequence.new(CONFIG.WHITE)
                        p.BackgroundColor3 = CONFIG.WHITE
                        darkenTextInsideWhiteButton(p)
                    end
                else
                    obj.Color = ColorSequence.new(CONFIG.WHITE)
                end
            end
        elseif obj:IsA("GuiObject") then
            local bg = obj.BackgroundColor3
            if guiType == "NOTIF" and isDarkPurpleOrBlue(bg) and obj.AbsoluteSize.X > 120 then
                obj.BackgroundColor3 = CONFIG.NOTIF_BG
            elseif isPurpleOrBlue(bg, false) then
                obj.BackgroundColor3 = CONFIG.WHITE
                convertedToWhite = true
                darkenTextInsideWhiteButton(obj)
            elseif isEffectiveWhiteBg(obj) then
                darkenTextInsideWhiteButton(obj)
            end

            if obj:IsA("ScrollingFrame") and isPurpleOrBlue(obj.ScrollBarImageColor3, true) then
                obj.ScrollBarImageColor3 = CONFIG.WHITE
            end

            if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                if obj.Image ~= "" and oldLogoIds[obj.Image] and isSmallLogoCandidate(obj) then
                    lockImageToNewLogo(obj)
                elseif guiType == "NOTIF" and isNotifAvatarImage(obj) then
                    if obj.Image ~= "" then
                        lockImageToNewLogo(obj)
                    end
                end
                if isPurpleOrBlue(obj.ImageColor3, true) then
                    obj.ImageColor3 = CONFIG.WHITE
                    convertedToWhite = true
                end
            end
        end
    end)

    patching[obj] = nil

    -- Gắn listener nhẹ để chống màu tím quay lại khi bấm bật/tắt hoặc chuyển tab
    if not hookedSignals[obj] then
        if guiType == "NOTIF" then
            hookedSignals[obj] = true
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                trackConn(obj:GetPropertyChangedSignal("Text"):Connect(function()
                    patchElement(obj, guiType)
                end))
            elseif obj:IsA("ImageLabel") then
                trackConn(obj:GetPropertyChangedSignal("Image"):Connect(function()
                    patchElement(obj, guiType)
                end))
            end
        elseif obj:IsA("UIStroke") or obj:IsA("UIGradient") then
            hookedSignals[obj] = true
            trackConn(obj:GetPropertyChangedSignal("Color"):Connect(function()
                patchElement(obj, guiType)
            end))
        elseif convertedToWhite or obj:IsA("GuiButton") then
            hookedSignals[obj] = true
            if obj:IsA("GuiObject") then
                trackConn(obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                    patchElement(obj, guiType)
                end))
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                trackConn(obj:GetPropertyChangedSignal("TextColor3"):Connect(function()
                    patchElement(obj, guiType)
                end))
            elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                trackConn(obj:GetPropertyChangedSignal("ImageColor3"):Connect(function()
                    patchElement(obj, guiType)
                end))
            end
        elseif obj:IsA("Frame") then
            -- Theo dõi các thanh báo tab (nhỏ, hẹp) hoặc ô checkbox/toggle đổi màu khi tương tác
            local ox, oy = obj.Size.X.Offset, obj.Size.Y.Offset
            if (ox > 0 and ox <= 90) or (oy > 0 and oy <= 10) then
                hookedSignals[obj] = true
                trackConn(obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                    patchElement(obj, guiType)
                end))
            end
        end
    end
end

local function processTargetGui(gui)
    if not gui or activeGuis[gui] then return end
    local newName = getMappedGuiName(gui.Name)
    if not newName then return end

    activeGuis[gui] = true
    local guiType = detectGuiType(newName)

    if guiType == "GUI" then
        mainPanelGui = gui
    end

    if gui.Name ~= newName then
        task.delay(1.2, function()
            if env.__APEX_PATCHER_GEN == myGen and gui and gui.Parent then
                gui.Name = newName
            end
        end)
    end

    if guiType == "GUI" or guiType == "BTN" then
        local sf = (guiType == "GUI") and CONFIG.PANEL_SCALE or CONFIG.BUTTON_SCALE
        for _, ch in ipairs(gui:GetChildren()) do
            applyScaleToChild(ch, sf)
        end
        trackConn(gui.ChildAdded:Connect(function(ch)
            task.defer(function()
                applyScaleToChild(ch, sf)
            end)
        end))
    end

    for _, desc in ipairs(gui:GetDescendants()) do
        if guiType == "GUI" then
            enqueuePatch(desc, guiType)
        else
            patchElement(desc, guiType)
        end
    end

    if guiType == "BTN" then
        tryPatchToggleBtnLogo(gui)
        task.delay(0.6, function()
            if env.__APEX_PATCHER_GEN == myGen and gui and gui.Parent then
                tryPatchToggleBtnLogo(gui)
                if not gui:FindFirstChildWhichIsA("GuiButton", true) then
                    local frame = gui:FindFirstChildWhichIsA("GuiObject")
                    if frame then bindFallbackToggle(frame) end
                end
            end
        end)
    end

    trackConn(gui.DescendantAdded:Connect(function(desc)
        if guiType == "GUI" then
            enqueuePatch(desc, guiType)
        else
            patchElement(desc, guiType)
            task.defer(function()
                if env.__APEX_PATCHER_GEN == myGen and desc and desc.Parent then
                    patchElement(desc, guiType)
                    if guiType == "BTN" and not toggleLogoPatched then
                        tryPatchToggleBtnLogo(gui)
                    end
                end
            end)
        end
    end))
end

local function watchContainer(container)
    if not container then return end
    for _, child in ipairs(container:GetChildren()) do
        if getMappedGuiName(child.Name) then
            processTargetGui(child)
        end
    end
    trackConn(container.ChildAdded:Connect(function(child)
        if getMappedGuiName(child.Name) then
            processTargetGui(child)
        end
    end))
end

watchRobloxSendNotifications()
watchContainer(CoreGui)
if HiddenUI then
    watchContainer(HiddenUI)
end

-- 10. TẢI HUB GỐC — chạy độc lập giống apexhub.patcher_wrapper.lua
local ORIGINAL_SCRIPT_URL = "https://pastefy.app/koZiU97s/raw"
local alreadyLoaded = CoreGui:FindFirstChild("BLACK HUB GUI")
    or CoreGui:FindFirstChild("APEX HUB GUI")
    or CoreGui:FindFirstChild("BLACK HUB Btn")
    or CoreGui:FindFirstChild("APEX HUB Btn")
if not alreadyLoaded then
    local ok, err = pcall(function()
        local src = game:HttpGet(ORIGINAL_SCRIPT_URL)
        local fn, compileErr = loadstring(src)
        if not fn then error(compileErr) end
        fn()
    end)
    if not ok then
        warn("[APEX HUB] Load error:", tostring(err))
    end
end
