local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")

local Icons = {}
Icons.Cache = {}
Icons.Resolution = 32
Icons.Thickness = 2.2
Icons.Registry = {}

local function parseNumber(str, index)
    local start = index
    local len = #str
    while index <= len do
        local c = str:sub(index, index)
        if c:match("[%d%.eE%+%-]") then
            index = index + 1
        else
            break
        end
    end
    if index == start then return nil, index end
    return tonumber(str:sub(start, index - 1)), index
end

local function tokenize(d)
    local tokens = {}
    local i = 1
    local len = #d
    while i <= len do
        local c = d:sub(i, i)
        if c:match("%s") or c == "," then
            i = i + 1
        elseif c:match("[MmLlHhVvCcSsQqTtAaZz]") then
            table.insert(tokens, { type = "cmd", value = c })
            i = i + 1
        else
            local n, ni = parseNumber(d, i)
            if n then
                table.insert(tokens, { type = "num", value = n })
                i = ni
            else
                i = i + 1
            end
        end
    end
    return tokens
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function cubic(p0, p1, p2, p3, t)
    local mt = 1 - t
    local a = mt * mt * mt
    local b = 3 * mt * mt * t
    local c = 3 * mt * t * t
    local d = t * t * t
    return {
        x = a * p0.x + b * p1.x + c * p2.x + d * p3.x,
        y = a * p0.y + b * p1.y + c * p2.y + d * p3.y
    }
end

local function quad(p0, p1, p2, t)
    local mt = 1 - t
    local a = mt * mt
    local b = 2 * mt * t
    local c = t * t
    return {
        x = a * p0.x + b * p1.x + c * p2.x,
        y = a * p0.y + b * p1.y + c * p2.y
    }
end

local function arc(cx, cy, rx, ry, xrot, largeArc, sweep, ex, ey)
    local points = {}
    local phi = math.rad(xrot)
    local cosPhi = math.cos(phi)
    local sinPhi = math.sin(phi)
    local dx = (cx - ex) / 2
    local dy = (cy - ey) / 2
    local x1p = cosPhi * dx + sinPhi * dy
    local y1p = -sinPhi * dx + cosPhi * dy
    local rxSq = rx * rx
    local rySq = ry * ry
    local x1pSq = x1p * x1p
    local y1pSq = y1p * y1p
    local radiiCheck = x1pSq / rxSq + y1pSq / rySq
    if radiiCheck > 1 then
        rx = rx * math.sqrt(radiiCheck)
        ry = ry * math.sqrt(radiiCheck)
        rxSq = rx * rx
        rySq = ry * ry
    end
    local sign = (largeArc ~= sweep) and 1 or -1
    local sq = (rxSq * rySq - rxSq * y1pSq - rySq * x1pSq) / (rxSq * y1pSq + rySq * x1pSq)
    if sq < 0 then sq = 0 end
    local coef = sign * math.sqrt(sq)
    local cxp = coef * (rx * y1p / ry)
    local cyp = coef * (-ry * x1p / rx)
    local cx2 = cosPhi * cxp - sinPhi * cyp + (cx + ex) / 2
    local cy2 = sinPhi * cxp + cosPhi * cyp + (cy + ey) / 2
    local ux = (x1p - cxp) / rx
    local uy = (y1p - cyp) / ry
    local vx = (-x1p - cxp) / rx
    local vy = (-y1p - cyp) / ry
    local theta1 = math.acos(math.clamp and math.clamp((ux), -1, 1) or math.max(-1, math.min(1, ux)))
    if uy < 0 then theta1 = -theta1 end
    local dtheta = math.acos(math.clamp and math.clamp(ux * vx + uy * vy, -1, 1) or math.max(-1, math.min(1, ux * vx + uy * vy)))
    if ux * vy - uy * vx < 0 then dtheta = -dtheta end
    if sweep == 0 and dtheta > 0 then dtheta = dtheta - 2 * math.pi end
    if sweep == 1 and dtheta < 0 then dtheta = dtheta + 2 * math.pi end
    local steps = math.max(6, math.floor(math.abs(dtheta) * 12))
    for s = 0, steps do
        local t = s / steps
        local angle = theta1 + dtheta * t
        local x = cosPhi * rx * math.cos(angle) - sinPhi * ry * math.sin(angle) + cx2
        local y = sinPhi * rx * math.cos(angle) + cosPhi * ry * math.sin(angle) + cy2
        table.insert(points, { x = x, y = y })
    end
    return points
end

local function flatten(d)
    local tokens = tokenize(d)
    local paths = {}
    local current = nil
    local cx, cy = 0, 0
    local startX, startY = 0, 0
    local lastCmd = nil
    local lastCtrlX, lastCtrlY = nil, nil
    local i = 1
    local function addPoint(x, y)
        if current then
            table.insert(current, { x = x, y = y })
        end
    end
    local function newPath()
        current = {}
        table.insert(paths, current)
    end
    while i <= #tokens do
        local tok = tokens[i]
        if tok.type == "cmd" then
            local cmd = tok.value
            lastCmd = cmd
            local cmdLower = cmd:lower()
            if cmd == "M" or cmd == "m" then
                i = i + 1
                local x = tokens[i].value
                local y = tokens[i + 1].value
                i = i + 1
                if cmd == "m" then x = cx + x y = cy + y end
                cx, cy = x, y
                startX, startY = x, y
                newPath()
                addPoint(x, y)
                while i + 1 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x2 = tokens[i].value
                    i = i + 1
                    local y2 = tokens[i].value
                    if cmd == "m" then x2 = cx + x2 y2 = cy + y2 end
                    cx, cy = x2, y2
                    addPoint(x2, y2)
                end
            elseif cmdLower == "l" then
                while i + 1 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmdLower == "l" then
                        if cmd == "l" then x = cx + x y = cy + y end
                    end
                    cx, cy = x, y
                    addPoint(x, y)
                end
            elseif cmdLower == "h" then
                while i + 1 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x = tokens[i].value
                    if cmd == "h" then x = cx + x end
                    cx = x
                    addPoint(cx, cy)
                end
            elseif cmdLower == "v" then
                while i + 1 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "v" then y = cy + y end
                    cy = y
                    addPoint(cx, cy)
                end
            elseif cmdLower == "c" then
                while i + 5 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x1 = tokens[i].value
                    i = i + 1
                    local y1 = tokens[i].value
                    i = i + 1
                    local x2 = tokens[i].value
                    i = i + 1
                    local y2 = tokens[i].value
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "c" then
                        x1 = cx + x1 y1 = cy + y1
                        x2 = cx + x2 y2 = cy + y2
                        x = cx + x y = cy + y
                    end
                    local p0 = { x = cx, y = cy }
                    local p1 = { x = x1, y = y1 }
                    local p2 = { x = x2, y = y2 }
                    local p3 = { x = x, y = y }
                    for s = 1, 20 do
                        local p = cubic(p0, p1, p2, p3, s / 20)
                        addPoint(p.x, p.y)
                    end
                    lastCtrlX, lastCtrlY = x2, y2
                    cx, cy = x, y
                end
            elseif cmdLower == "s" then
                while i + 3 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x2 = tokens[i].value
                    i = i + 1
                    local y2 = tokens[i].value
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "s" then
                        x2 = cx + x2 y2 = cy + y2
                        x = cx + x y = cy + y
                    end
                    local x1, y1
                    if lastCtrlX then
                        x1 = 2 * cx - lastCtrlX
                        y1 = 2 * cy - lastCtrlY
                    else
                        x1, y1 = cx, cy
                    end
                    local p0 = { x = cx, y = cy }
                    local p1 = { x = x1, y = y1 }
                    local p2 = { x = x2, y = y2 }
                    local p3 = { x = x, y = y }
                    for s = 1, 20 do
                        local p = cubic(p0, p1, p2, p3, s / 20)
                        addPoint(p.x, p.y)
                    end
                    lastCtrlX, lastCtrlY = x2, y2
                    cx, cy = x, y
                end
            elseif cmdLower == "q" then
                while i + 3 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x1 = tokens[i].value
                    i = i + 1
                    local y1 = tokens[i].value
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "q" then
                        x1 = cx + x1 y1 = cy + y1
                        x = cx + x y = cy + y
                    end
                    local p0 = { x = cx, y = cy }
                    local p1 = { x = x1, y = y1 }
                    local p2 = { x = x, y = y }
                    for s = 1, 16 do
                        local p = quad(p0, p1, p2, s / 16)
                        addPoint(p.x, p.y)
                    end
                    lastCtrlX, lastCtrlY = x1, y1
                    cx, cy = x, y
                end
            elseif cmdLower == "t" then
                while i + 1 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "t" then
                        x = cx + x y = cy + y
                    end
                    local x1, y1
                    if lastCtrlX then
                        x1 = 2 * cx - lastCtrlX
                        y1 = 2 * cy - lastCtrlY
                    else
                        x1, y1 = cx, cy
                    end
                    local p0 = { x = cx, y = cy }
                    local p1 = { x = x1, y = y1 }
                    local p2 = { x = x, y = y }
                    for s = 1, 16 do
                        local p = quad(p0, p1, p2, s / 16)
                        addPoint(p.x, p.y)
                    end
                    lastCtrlX, lastCtrlY = x1, y1
                    cx, cy = x, y
                end
            elseif cmdLower == "a" then
                while i + 6 <= #tokens and tokens[i + 1] and tokens[i + 1].type == "num" do
                    i = i + 1
                    local rx = tokens[i].value
                    i = i + 1
                    local ry = tokens[i].value
                    i = i + 1
                    local xrot = tokens[i].value
                    i = i + 1
                    local largeArc = tokens[i].value
                    i = i + 1
                    local sweep = tokens[i].value
                    i = i + 1
                    local x = tokens[i].value
                    i = i + 1
                    local y = tokens[i].value
                    if cmd == "a" then
                        x = cx + x y = cy + y
                    end
                    local pts = arc(cx, cy, rx, ry, xrot, largeArc == 1, sweep == 1, x, y)
                    for _, p in pairs(pts) do
                        addPoint(p.x, p.y)
                    end
                    cx, cy = x, y
                end
            elseif cmdLower == "z" then
                addPoint(startX, startY)
                cx, cy = startX, startY
            end
        else
            i = i + 1
        end
    end
    return paths
end

local function drawLine(pixels, w, h, x0, y0, x1, y1, radius)
    local minX = math.max(0, math.floor(math.min(x0, x1) - radius))
    local maxX = math.min(w - 1, math.ceil(math.max(x0, x1) + radius))
    local minY = math.max(0, math.floor(math.min(y0, y1) - radius))
    local maxY = math.min(h - 1, math.ceil(math.max(y0, y1) + radius))
    local dx = x1 - x0
    local dy = y1 - y0
    local lenSq = dx * dx + dy * dy
    if lenSq == 0 then return end
    for py = minY, maxY do
        for px = minX, maxX do
            local t = ((px - x0) * dx + (py - y0) * dy) / lenSq
            if t < 0 then t = 0 elseif t > 1 then t = 1 end
            local nx = x0 + t * dx
            local ny = y0 + t * dy
            local ddx = px - nx
            local ddy = py - ny
            local d2 = ddx * ddx + ddy * ddy
            if d2 <= radius * radius then
                local a = 1
                if d2 > (radius - 1) * (radius - 1) then
                    a = (radius * radius - d2) / (2 * radius - 1)
                    a = math.max(0, math.min(1, a))
                end
                local idx = (py * w + px) * 4
                local existing = pixels[idx + 4] or 0
                pixels[idx + 4] = math.min(1, existing + a)
            end
        end
    end
end

local function rasterize(paths, size, thickness, padding)
    local w = size
    local h = size
    local pixels = {}
    for i = 1, w * h * 4 do pixels[i] = 0 end
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    for _, path in pairs(paths) do
        for _, p in pairs(path) do
            if p.x < minX then minX = p.x end
            if p.y < minY then minY = p.y end
            if p.x > maxX then maxX = p.x end
            if p.y > maxY then maxY = p.y end
        end
    end
    if minX == math.huge then return pixels, w, h end
    local sw = maxX - minX
    local sh = maxY - minY
    local pad = padding or 1
    local scale = math.min((w - pad * 2) / sw, (h - pad * 2) / sh)
    local ox = (w - sw * scale) / 2 - minX * scale
    local oy = (h - sh * scale) / 2 - minY * scale
    local r = thickness or 1.1
    for _, path in pairs(paths) do
        for i = 2, #path do
            local p0 = path[i - 1]
            local p1 = path[i]
            local x0 = p0.x * scale + ox
            local y0 = p0.y * scale + oy
            local x1 = p1.x * scale + ox
            local y1 = p1.y * scale + oy
            drawLine(pixels, w, h, x0, y0, x1, y1, r)
        end
    end
    local out = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local idx = (y * w + x) * 4
            local a = pixels[idx + 4] or 0
            out[idx + 1] = 255
            out[idx + 2] = 255
            out[idx + 3] = 255
            out[idx + 4] = round(a * 255)
        end
    end
    return out, w, h
end

function round(x)
    return math.floor(x + 0.5)
end

local function buildImage(pathData, size, color)
    local paths = flatten(pathData)
    local pixels, w, h = rasterize(paths, size, 1.1, 2)
    local success, editable = pcall(function()
        return AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
    end)
    if not success or not editable then
        return nil
    end
    pcall(function()
        editable:WritePixels(Vector2.new(0, 0), Vector2.new(w, h), pixels)
    end)
    local label = Instance.new("ImageLabel")
    label.BackgroundTransparency = 1
    label.ImageContent = Content.fromObject(editable)
    label.ImageColor3 = color or Color3.new(1, 1, 1)
    label.ImageTransparency = 0
    label.ScaleType = Enum.ScaleType.Fit
    return label
end

local function register(name, pathData)
    Icons.Registry[name] = pathData
end

register("x", "M18 6L6 18M6 6l12 12")
register("check", "M20 6L9 17l-5-5")
register("plus", "M12 5v14M5 12h14")
register("minus", "M5 12h14")
register("search", "M11 17.5a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13zM21 21l-4.35-4.35")
register("chevron-down", "M6 9l6 6 6-6")
register("chevron-up", "M18 15l-6-6-6 6")
register("chevron-right", "M9 18l6-6-6-6")
register("chevron-left", "M15 18l-6-6 6-6")
register("arrow-right", "M5 12h14M12 5l7 7-7 7")
register("arrow-left", "M19 12H5M12 19l-7-7 7-7")
register("arrow-up", "M12 19V5M5 12l7-7 7 7")
register("arrow-down", "M12 5v14M19 12l-7 7-7-7")
register("move-diagonal-2", "M19 13v6h-6M5 11V5h6M19 19l-6-6M5 5l6 6")
register("settings", "M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z")
register("user", "M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2M12 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z")
register("users", "M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75")
register("home", "M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM9 22V12h6v10")
register("heart", "M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z")
register("star", "M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z")
register("sparkles", "M12 3l1.9 5.7 5.9 1.9-5.9 1.9L12 18.2l-1.9-5.7-5.9-1.9 5.9-1.9L12 3zM19 3v4M21 5h-4M5 17v4M7 19H3")
register("lock", "M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM7 11V7a5 5 0 0 1 10 0v4")
register("unlock", "M5 11h14a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2zM7 11V7a5 5 0 0 1 9.9-1")
register("info", "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 16v-4M12 8h.01")
register("alert-triangle", "M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0zM12 9v4M12 17h.01")
register("alert-circle", "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 8v4M12 16h.01")
register("trash", "M3 6h18M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2M10 11v6M14 11v6")
register("edit", "M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4z")
register("copy", "M20 9h-9a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h9a2 2 0 0 0 2-2v-9a2 2 0 0 0-2-2zM5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1")
register("download", "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3")
register("upload", "M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M17 8l-5-5-5 5M12 3v12")
register("refresh-cw", "M23 4v6h-6M1 20v-6h6M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15")
register("power", "M18.36 6.64a9 9 0 1 1-12.73 0M12 2v10")
register("play", "M5 3l14 9-14 9V3z")
register("pause", "M6 4h4v16H6zM14 4h4v16h-4z")
register("circle", "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20z")
register("square", "M3 3h18v18H3z")
register("menu", "M3 12h18M3 6h18M3 18h18")
register("grid", "M3 3h7v7H3zM14 3h7v7h-7zM14 14h7v7h-7zM3 14h7v7H3z")
register("layers", "M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5")
register("activity", "M22 12h-4l-3 9L9 3l-3 9H2")
register("bell", "M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 0 1-3.46 0")
register("mail", "M4 4h16a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM22 6l-10 7L2 6")
register("message-circle", "M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z")
register("send", "M22 2L11 13M22 2l-7 20-4-9-9-4 20-7z")
register("eye", "M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z")
register("eye-off", "M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19M14.12 14.12a3 3 0 1 1-4.24-4.24M1 1l22 22")
register("shield", "M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z")
register("key", "M21 2l-2 2m-7.61 7.61a5.5 5.5 0 1 1-7.778 7.778 5.5 5.5 0 0 1 7.777-7.777zm0 0L15.5 7.5m0 0l3 3L22 7l-3-3m-3.5 3.5L19 4")
register("cpu", "M4 4h16v16H4zM9 9h6v6H9zM9 1v3M15 1v3M9 20v3M15 20v3M20 9h3M20 14h3M1 9h3M1 14h3")
register("database", "M12 8c4.97 0 9-1.34 9-3s-4.03-3-9-3-9 1.34-9 3 4.03 3 9 3zM3 5v6c0 1.66 4.03 3 9 3s9-1.34 9-3V5M3 11v6c0 1.66 4.03 3 9 3s9-1.34 9-3v-6")
register("zap", "M13 2L3 14h9l-1 8 10-12h-9l1-8z")
register("terminal", "M4 17l6-6-6-6M12 19h8")
register("code", "M16 18l6-6-6-6M8 6L2 12l6 6")
register("file", "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8zM14 2v6h6")
register("folder", "M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z")
register("image", "M21 3H3v18h18V3zM8.5 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM21 15l-5-5L5 21")
register("sliders", "M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6")
register("filter", "M22 3H2l8 9.46V19l4 2v-8.54L22 3z")
register("calendar", "M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM16 2v4M8 2v4M3 10h18")
register("clock", "M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20zM12 6v6l4 2")
register("link", "M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71")
register("external-link", "M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6M15 3h6v6M10 14L21 3")
register("maximize", "M8 3H5a2 2 0 0 0-2 2v3M21 8V5a2 2 0 0 0-2-2h-3M3 16v3a2 2 0 0 0 2 2h3M16 21h3a2 2 0 0 0 2-2v-3")
register("minimize", "M8 3v3a2 2 0 0 1-2 2H3M21 8h-3a2 2 0 0 1-2-2V3M3 16h3a2 2 0 0 1 2 2v3M16 21v-3a2 2 0 0 1 2-2h3")
register("grip", "M9 5a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM9 13a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM9 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM15 5a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM15 13a1 1 0 1 0 0-2 1 1 0 0 0 0 2zM15 21a1 1 0 1 0 0-2 1 1 0 0 0 0 2z")
register("loader", "M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83")
register("sun", "M17 12a5 5 0 1 1-10 0 5 5 0 0 1 10 0zM12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42")
register("moon", "M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z")
register("cloud", "M18 10h-1.26A8 8 0 1 0 9 20h9a5 5 0 0 0 0-10z")
register("wifi", "M5 12.55a11 11 0 0 1 14.08 0M1.42 9a16 16 0 0 1 21.16 0M8.53 16.11a6 6 0 0 1 6.95 0M12 20h.01")
register("bluetooth", "M6.5 6.5l11 11L12 23V1l5.5 5.5-11 11")
register("battery", "M4 6h16a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2zM22 11v2M6 10v4M10 10v4")
register("volume", "M11 5L6 9H2v6h4l5 4V5zM19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07")
register("music", "M9 18a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM12 15V3l8 3M9 18V7")

function Icons.new(name, opts)
    opts = opts or {}
    local size = opts.Size and opts.Size.X.Offset or 16
    if size <= 0 then size = 16 end
    local color = opts.Color or Color3.new(1, 1, 1)
    local transparency = opts.Transparency or 0
    local key = name .. "_" .. tostring(size) .. "_" .. tostring(color.R) .. "_" .. tostring(color.G) .. "_" .. tostring(color.B)

    local label
    local path = Icons.Registry[name]
    if not path then
        path = Icons.Registry["circle"]
    end

    local cached = Icons.Cache[key]
    if cached and cached.Parent == nil then
        label = cached:Clone()
        label.Parent = opts.Parent
        label.ImageTransparency = transparency
        return label
    end

    local built = buildImage(path, Icons.Resolution, color)
    if built then
        label = built
        label.Name = "JustIcon_" .. name
        label.Size = UDim2.fromOffset(size, size)
        label.ImageTransparency = transparency
        label.Parent = opts.Parent
        Icons.Cache[key] = label:Clone()
    else
        label = Instance.new("ImageLabel")
        label.Name = "JustIcon_" .. name
        label.BackgroundTransparency = 1
        label.Image = "rbxassetid://14978048121"
        label.ImageColor3 = color
        label.ImageTransparency = transparency
        label.Size = UDim2.fromOffset(size, size)
        label.ScaleType = Enum.ScaleType.Fit
        label.Parent = opts.Parent
    end
    return label
end

function Icons.Get(name)
    return Icons.Registry[name]
end

function Icons.Has(name)
    return Icons.Registry[name] ~= nil
end

function Icons.List()
    local names = {}
    for k in pairs(Icons.Registry) do
        table.insert(names, k)
    end
    table.sort(names)
    return names
end

return Icons
