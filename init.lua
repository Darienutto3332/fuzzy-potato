local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local AssetService = game:GetService("AssetService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local JustDesign = {}
JustDesign.Version = "1.2.0"
JustDesign.Author = "Just Design"
JustDesign.Icons = require(script.Parent:WaitForChild("Icons"))
JustDesign.Theme = {}
JustDesign.Windows = {}
JustDesign.Notifications = {}
JustDesign.Tooltip = nil
JustDesign.ContextMenu = nil
JustDesign.Modal = nil
JustDesign._connections = {}

JustDesign.Theme.Palette = {
    Background = Color3.fromRGB(18, 18, 22),
    Surface = Color3.fromRGB(30, 30, 36),
    SurfaceAlt = Color3.fromRGB(38, 38, 46),
    SurfaceGlass = Color3.fromRGB(45, 45, 55),
    Stroke = Color3.fromRGB(255, 255, 255),
    StrokeMuted = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(236, 236, 240),
    TextMuted = Color3.fromRGB(160, 160, 172),
    TextDim = Color3.fromRGB(120, 120, 132),
    Accent = Color3.fromRGB(140, 170, 255),
    AccentDark = Color3.fromRGB(90, 120, 210),
    Danger = Color3.fromRGB(255, 110, 110),
    Success = Color3.fromRGB(120, 210, 150),
    Warning = Color3.fromRGB(255, 200, 110),
    Shadow = Color3.fromRGB(0, 0, 0),
    Sheen = Color3.fromRGB(255, 255, 255)
}

JustDesign.Theme.Radius = {
    Window = UDim.new(0, 18),
    Panel = UDim.new(0, 14),
    Element = UDim.new(0, 10),
    Inner = UDim.new(0, 8),
    Pill = UDim.new(1, 0)
}

JustDesign.Theme.Fonts = {
    Title = Enum.Font.GothamBold,
    Heading = Enum.Font.GothamMedium,
    Body = Enum.Font.Gotham,
    Mono = Enum.Font.Code,
    Label = Enum.Font.GothamMedium
}

JustDesign.Theme.Transparency = {
    WindowBackground = 0.32,
    Surface = 0.55,
    Stroke = 0.86,
    Sheen = 0.94,
    Backdrop = 0.55
}

local Palette = JustDesign.Theme.Palette
local Radius = JustDesign.Theme.Radius
local Fonts = JustDesign.Theme.Fonts
local Transp = JustDesign.Theme.Transparency

JustDesign.IsMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
JustDesign.Scale = JustDesign.IsMobile and 0.92 or 1

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(JustDesign._connections, c)
    return c
end

JustDesign.Connect = connect

local function applyProps(instance, props)
    if not props then return instance end
    for key, value in pairs(props) do
        if type(key) == "string" then
            if key == "Parent" then
                instance.Parent = value
            elseif pcall(function() return instance[key] end) then
                instance[key] = value
            end
        end
    end
    return instance
end

JustDesign.ApplyProps = applyProps

local function create(className, props)
    local instance = Instance.new(className)
    applyProps(instance, props)
    return instance
end

JustDesign.Create = create

local function tween(instance, info, goal)
    local t = TweenService:Create(instance, info, goal)
    t:Play()
    return t
end

JustDesign.Tween = tween

local function quickTween(instance, goal, duration)
    return tween(instance, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
end

JustDesign.QuickTween = quickTween

local function addCorner(parent, radius)
    local c = create("UICorner", { CornerRadius = radius or Radius.Element, Parent = parent })
    return c
end

local function addStroke(parent, color, transparency, thickness, mode)
    local s = create("UIStroke", {
        Color = color or Palette.Stroke,
        Transparency = transparency or Transp.Stroke,
        Thickness = thickness or 1,
        ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
    return s
end

local function addGradient(parent, sequence, rotation, transparencySequence)
    local g = create("UIGradient", {
        Rotation = rotation or 90,
        Parent = parent
    })
    if sequence then
        g.Color = sequence
    end
    if transparencySequence then
        g.Transparency = transparencySequence
    end
    return g
end

local function addPadding(parent, top, right, bottom, left)
    return create("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        Parent = parent
    })
end

local function addList(parent, direction, padding)
    return create("UIListLayout", {
        FillDirection = direction or Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = padding or UDim.new(0, 6),
        Parent = parent
    })
end

local function addSizeConstraint(parent, minX, minY, maxX, maxY)
    return create("UISizeConstraint", {
        MinSize = Vector2.new(minX or 0, minY or 0),
        MaxSize = Vector2.new(maxX or 10000, maxY or 10000),
        Parent = parent
    })
end

JustDesign.Corner = addCorner
JustDesign.Stroke = addStroke
JustDesign.Gradient = addGradient
JustDesign.Padding = addPadding
JustDesign.ListLayout = addList

local function glassPanel(parent, opts)
    opts = opts or {}
    local frame = create("Frame", {
        BackgroundColor3 = opts.color or Palette.Surface,
        BackgroundTransparency = opts.transparency or Transp.Surface,
        BorderSizePixel = 0,
        Size = opts.size or UDim2.fromScale(1, 1),
        Position = opts.position or UDim2.fromScale(0, 0),
        Parent = parent
    })
    addCorner(frame, opts.radius or Radius.Element)
    addStroke(frame, opts.strokeColor or Palette.Stroke, opts.strokeTransparency or Transp.Stroke, opts.strokeThickness or 1)

    if opts.sheen ~= false then
        local sheen = create("Frame", {
            BackgroundColor3 = Palette.Sheen,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Parent = frame
        })
        addCorner(sheen, opts.radius or Radius.Element)
        addGradient(sheen, ColorSequence.new({
            ColorSequenceKeypoint.new(0, Palette.Sheen),
            ColorSequenceKeypoint.new(0.45, Palette.Sheen),
            ColorSequenceKeypoint.new(1, Palette.Sheen)
        }), 135, NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.94),
            NumberSequenceKeypoint.new(0.5, 0.97),
            NumberSequenceKeypoint.new(1, 1)
        }))
        sheen.Name = "Sheen"
        sheen.ZIndex = frame.ZIndex
    end

    if opts.dropShadow ~= false then
        local shadow = create("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://1316045217",
            ImageColor3 = Palette.Shadow,
            ImageTransparency = 0.55,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(10, 10, 118, 118),
            Size = UDim2.new(1, 24, 1, 24),
            Position = UDim2.new(0, -12, 0, -12),
            Parent = frame,
            ZIndex = frame.ZIndex - 1
        })
        shadow.Name = "Shadow"
    end

    return frame
end

JustDesign.GlassPanel = glassPanel

local function ensureBlur()
    if not Lighting:FindFirstChild("JustDesignBlur") then
        local blur = create("BlurEffect", {
            Name = "JustDesignBlur",
            Size = 0,
            Parent = Lighting
        })
        return blur
    end
    return Lighting:FindFirstChild("JustDesignBlur")
end

JustDesign.EnsureBlur = ensureBlur

local function tweenBlur(targetSize, duration)
    local blur = ensureBlur()
    tween(blur, TweenInfo.new(duration or 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = targetSize })
end

JustDesign.TweenBlur = tweenBlur

local function newScreenGui(name)
    local gui = create("ScreenGui", {
        Name = name or "JustDesign",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100
    })
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
        gui.Parent = CoreGui
    elseif gethui then
        gui.Parent = gethui()
    else
        gui.Parent = PlayerGui
    end
    return gui
end

JustDesign.NewScreenGui = newScreenGui

local function round(x)
    return math.floor(x + 0.5)
end

JustDesign.Round = round

local function lerp(a, b, t)
    return a + (b - a) * t
end

JustDesign.Lerp = lerp

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

JustDesign.Clamp = clamp

local function numberSequence(...)
    return NumberSequence.new(...)
end

local function colorSequence(...)
    return ColorSequence.new(...)
end

local function formatNumber(n)
    if n == math.floor(n) then
        return tostring(math.floor(n))
    end
    return string.format("%.2f", n)
end

JustDesign.FormatNumber = formatNumber

local function createRipple(parent, x, y)
    local ripple = create("Frame", {
        BackgroundColor3 = Palette.Sheen,
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(x - 4, y - 4),
        Size = UDim2.fromOffset(8, 8),
        Parent = parent,
        ZIndex = parent.ZIndex + 1
    })
    addCorner(ripple, Radius.Pill)
    tween(ripple, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(240, 240),
        Position = UDim2.fromOffset(x - 120, y - 120),
        BackgroundTransparency = 1
    })
    task.delay(0.6, function()
        if ripple and ripple.Parent then
            ripple:Destroy()
        end
    end)
end

JustDesign.Ripple = createRipple

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging = false
    local startPos, startFramePos

    local function begin(input)
        dragging = true
        startPos = input.Position
        startFramePos = frame.Position
    end

    local function move(input)
        if not dragging then return end
        local delta = input.Position - startPos
        frame.Position = UDim2.new(
            startFramePos.X.Scale,
            startFramePos.X.Offset + delta.X,
            startFramePos.Y.Scale,
            startFramePos.Y.Offset + delta.Y
        )
    end

    local function stop()
        dragging = false
    end

    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            begin(input)
        end
    end)
    connect(handle.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stop()
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            move(input)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stop()
        end
    end)
end

JustDesign.MakeDraggable = makeDraggable

local function makeResizable(frame, handle, minW, minH)
    minW = minW or 320
    minH = minH or 240
    local dragging = false
    local startPos, startSize

    local function begin(input)
        dragging = true
        startPos = input.Position
        startSize = frame.AbsoluteSize
    end

    local function move(input)
        if not dragging then return end
        local delta = input.Position - startPos
        local newW = math.max(minW, startSize.X + delta.X)
        local newH = math.max(minH, startSize.Y + delta.Y)
        frame.Size = UDim2.fromOffset(newW, newH)
    end

    local function stop()
        dragging = false
    end

    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            begin(input)
        end
    end)
    connect(handle.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stop()
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            move(input)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            stop()
        end
    end)
end

JustDesign.MakeResizable = makeResizable

local function icon(name, size, color, parent, transparency)
    return JustDesign.Icons.new(name, {
        Size = UDim2.fromOffset(size or 16, size or 16),
        Color = color or Palette.Text,
        Parent = parent,
        Transparency = transparency or 0
    })
end

JustDesign.Icon = icon

local Notification = {}
Notification.__index = Notification

function Notification.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Notification)
    self.Title = opts.Title or "Notification"
    self.Text = opts.Text or ""
    self.Duration = opts.Duration or 4
    self.Icon = opts.Icon or "info"
    self.IconColor = opts.IconColor or Palette.Accent
    self.Gui = opts.Gui or newScreenGui("JustDesignNotifications")
    self:Build()
    return self
end

function Notification:Build()
    local layer = self.Gui:FindFirstChild("NotificationLayer")
    if not layer then
        layer = create("Frame", {
            Name = "NotificationLayer",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -24, 1, -24),
            Size = UDim2.fromOffset(340, 0),
            Parent = self.Gui
        })
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            Parent = layer
        })
    end

    local card = glassPanel(layer, {
        size = UDim2.fromOffset(340, 0),
        color = Palette.Surface,
        transparency = 0.18,
        radius = Radius.Panel,
        strokeTransparency = 0.8
    })
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.Name = "Toast"

    addPadding(card, 14, 16, 14, 16)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = card
    })

    local head = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        Parent = card
    })
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 10),
        Parent = head
    })

    icon(self.Icon, 18, self.IconColor, head, 0)

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Heading,
        Text = self.Title,
        TextColor3 = Palette.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -60, 1, 0),
        Parent = head
    })

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = self.Text,
        TextColor3 = Palette.TextMuted,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = card
    })

    local close = create("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -4, 0, 4),
        AnchorPoint = Vector2.new(1, 0),
        Parent = card
    })
    icon("x", 14, Palette.TextDim, close, 0.2)

    connect(close.MouseButton1Click, function()
        self:Dismiss()
    end)

    card.BackgroundTransparency = 1
    card.Position = UDim2.new(1, 20, 0, 0)
    quickTween(card, { BackgroundTransparency = 0.18, Position = UDim2.new(0, 0, 0, 0) }, 0.25)

    task.delay(self.Duration, function()
        self:Dismiss()
    end)
end

function Notification:Dismiss()
    local card = self.Gui:FindFirstChild("NotificationLayer")
    if not card then return end
    for _, child in pairs(card:GetChildren()) do
        if child.Name == "Toast" and not child:GetAttribute("Dismissed") then
            child:SetAttribute("Dismissed", true)
            quickTween(child, { BackgroundTransparency = 1, Position = UDim2.new(1, 20, 0, 0) }, 0.22)
            task.delay(0.25, function()
                if child and child.Parent then
                    child:Destroy()
                end
            end)
        end
    end
end

function JustDesign:Notify(opts)
    if type(opts) == "string" then
        opts = { Text = opts }
    end
    if not opts.Gui then
        opts.Gui = self._gui or newScreenGui("JustDesignNotifications")
    end
    local n = Notification.new(opts)
    table.insert(JustDesign.Notifications, n)
    return n
end

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new()
    local self = setmetatable({}, Tooltip)
    self.Gui = newScreenGui("JustDesignTooltip")
    self.Frame = glassPanel(self.Gui, {
        size = UDim2.fromOffset(0, 0),
        color = Palette.SurfaceAlt,
        transparency = 0.1,
        radius = Radius.Inner,
        strokeTransparency = 0.7,
        dropShadow = true
    })
    self.Frame.Visible = false
    addPadding(self.Frame, 8, 10, 8, 10)
    self.Label = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = "",
        TextColor3 = Palette.Text,
        TextSize = 12,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = self.Frame
    })
    return self
end

function Tooltip:Show(text, anchor)
    self.Label.Text = text
    self.Frame.Visible = true
    local posX = anchor.AbsolutePosition.X + anchor.AbsoluteSize.X * 0.5
    local posY = anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y + 8
    self.Frame.Position = UDim2.fromOffset(posX, posY)
    self.Frame.AnchorPoint = Vector2.new(0.5, 0)
end

function Tooltip:Hide()
    self.Frame.Visible = false
end

function JustDesign:GetTooltip()
    if not JustDesign.Tooltip then
        JustDesign.Tooltip = Tooltip.new()
    end
    return JustDesign.Tooltip
end

local ContextMenu = {}
ContextMenu.__index = ContextMenu

function ContextMenu.new()
    local self = setmetatable({}, ContextMenu)
    self.Gui = newScreenGui("JustDesignContextMenu")
    self.Frame = glassPanel(self.Gui, {
        size = UDim2.fromOffset(200, 0),
        color = Palette.Surface,
        transparency = 0.1,
        radius = Radius.Panel,
        strokeTransparency = 0.7
    })
    self.Frame.AutomaticSize = Enum.AutomaticSize.Y
    self.Frame.Visible = false
    addPadding(self.Frame, 6, 6, 6, 6)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = self.Frame
    })
    return self
end

function ContextMenu:Clear()
    for _, child in pairs(self.Frame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end

function ContextMenu:Add(entry)
    local btn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 30),
        Text = "",
        AutoButtonColor = false,
        Parent = self.Frame
    })
    addCorner(btn, Radius.Inner)
    addPadding(btn, 0, 10, 0, 10)
    local iconChild = icon(entry.Icon or "circle", 14, entry.IconColor or Palette.TextMuted, btn)
    iconChild.Position = UDim2.fromOffset(8, 8)
    iconChild.AnchorPoint = Vector2.new(0, 0)
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = entry.Label or "",
        TextColor3 = entry.Danger and Palette.Danger or Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(30, 0),
        Size = UDim2.new(1, -34, 1, 0),
        Parent = btn
    })
    connect(btn.MouseEnter, function()
        quickTween(btn, { BackgroundTransparency = 0.85 })
    end)
    connect(btn.MouseLeave, function()
        quickTween(btn, { BackgroundTransparency = 1 })
    end)
    connect(btn.MouseButton1Click, function()
        self:Hide()
        if entry.Callback then
            task.spawn(entry.Callback)
        end
    end)
end

function ContextMenu:Show(x, y)
    self.Frame.Position = UDim2.fromOffset(x, y)
    self.Frame.Visible = true
end

function ContextMenu:Hide()
    self.Frame.Visible = false
end

function JustDesign:ShowContextMenu(entries, x, y)
    if not JustDesign.ContextMenu then
        JustDesign.ContextMenu = ContextMenu.new()
    end
    JustDesign.ContextMenu:Clear()
    for _, e in pairs(entries) do
        JustDesign.ContextMenu:Add(e)
    end
    JustDesign.ContextMenu:Show(x, y)
end

local Modal = {}
Modal.__index = Modal

function Modal.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Modal)
    self.Gui = opts.Gui or newScreenGui("JustDesignModal")
    self.Backdrop = create("Frame", {
        BackgroundColor3 = Palette.Shadow,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = self.Gui
    })
    self.Frame = glassPanel(self.Backdrop, {
        size = UDim2.fromOffset(opts.Width or 420, 0),
        color = Palette.Surface,
        transparency = 0.08,
        radius = Radius.Window,
        strokeTransparency = 0.75
    })
    self.Frame.AutomaticSize = Enum.AutomaticSize.Y
    self.Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    self.Frame.Position = UDim2.fromScale(0.5, 0.5)
    addPadding(self.Frame, 20, 20, 20, 20)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 12),
        Parent = self.Frame
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Title,
        Text = opts.Title or "Modal",
        TextColor3 = Palette.Text,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 24),
        Parent = self.Frame
    })
    self.Body = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = self.Frame
    })
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = self.Body
    })
    return self
end

function Modal:SetBody(text)
    for _, child in pairs(self.Body:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = text,
        TextColor3 = Palette.TextMuted,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = self.Body
    })
end

function Modal:Show()
    self.Backdrop.Visible = true
    self.Backdrop.BackgroundTransparency = 1
    quickTween(self.Backdrop, { BackgroundTransparency = 0.4 }, 0.22)
end

function Modal:Hide()
    quickTween(self.Backdrop, { BackgroundTransparency = 1 }, 0.18)
    task.delay(0.2, function()
        self.Backdrop.Visible = false
    end)
end

JustDesign.Modal = Modal

local Window = {}
Window.__index = Window

function Window.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Window)
    self.Title = opts.Title or "Just Design"
    self.Subtitle = opts.Subtitle or ""
    self.Width = opts.Width or 720
    self.Height = opts.Height or 480
    self.MinWidth = opts.MinWidth or 460
    self.MinHeight = opts.MinHeight or 320
    self.Tabs = {}
    self.ActiveTab = nil
    self.Gui = opts.Gui or newScreenGui("JustDesignWindow")
    self.Open = true
    self:_build()
    table.insert(JustDesign.Windows, self)
    return self
end

function Window:_build()
    local gui = self.Gui

    local backdrop = create("Frame", {
        Name = "Backdrop",
        BackgroundColor3 = Palette.Shadow,
        BackgroundTransparency = Transp.Backdrop,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = gui
    })
    self.Backdrop = backdrop

    local root = create("Frame", {
        Name = "Root",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(self.Width, self.Height),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = gui
    })
    self.Root = root

    local window = glassPanel(root, {
        size = UDim2.fromScale(1, 1),
        color = Palette.Background,
        transparency = Transp.WindowBackground,
        radius = Radius.Window,
        strokeTransparency = 0.78
    })
    window.Name = "Window"
    self.Window = window

    local topbar = create("Frame", {
        Name = "Topbar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 54),
        Parent = window
    })
    self.Topbar = topbar

    local accentLine = create("Frame", {
        BackgroundColor3 = Palette.Accent,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -32, 0, 1),
        Position = UDim2.new(0, 16, 1, -1),
        Parent = topbar
    })
    addGradient(accentLine, colorSequence({
        ColorSequenceKeypoint.new(0, Palette.Accent),
        ColorSequenceKeypoint.new(0.5, Palette.Sheen),
        ColorSequenceKeypoint.new(1, Palette.Accent)
    }), 90, numberSequence({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.4),
        NumberSequenceKeypoint.new(1, 1)
    }))
    self.AccentLine = accentLine

    local logoBox = create("Frame", {
        BackgroundColor3 = Palette.Accent,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.fromOffset(16, 12),
        Parent = topbar
    })
    addCorner(logoBox, Radius.Inner)
    addStroke(logoBox, Palette.Accent, 0.4, 1)
    icon("sparkles", 16, Palette.Accent, logoBox, 0)
    local logoIcon = logoBox:FindFirstChildWhichIsA("ImageLabel")
    if logoIcon then
        logoIcon.Position = UDim2.fromScale(0.5, 0.5)
        logoIcon.AnchorPoint = Vector2.new(0.5, 0.5)
    end

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Title,
        Text = self.Title,
        TextColor3 = Palette.Text,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(56, 12),
        Size = UDim2.fromOffset(200, 18),
        Parent = topbar
    })

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = self.Subtitle,
        TextColor3 = Palette.TextMuted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(56, 30),
        Size = UDim2.fromOffset(240, 14),
        Parent = topbar
    })

    local controls = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(96, 30),
        Position = UDim2.new(1, -16, 0, 12),
        AnchorPoint = Vector2.new(1, 0),
        Parent = topbar
    })
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        Parent = controls
    })

    local searchBtn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(28, 28),
        Text = "",
        AutoButtonColor = false,
        Parent = controls
    })
    addCorner(searchBtn, Radius.Inner)
    addStroke(searchBtn, Palette.Stroke, 0.85, 1)
    icon("search", 14, Palette.TextMuted, searchBtn)
    local sicon = searchBtn:FindFirstChildWhichIsA("ImageLabel")
    if sicon then sicon.Position = UDim2.fromScale(0.5, 0.5) sicon.AnchorPoint = Vector2.new(0.5, 0.5) end

    local minBtn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(28, 28),
        Text = "",
        AutoButtonColor = false,
        Parent = controls
    })
    addCorner(minBtn, Radius.Inner)
    addStroke(minBtn, Palette.Stroke, 0.85, 1)
    icon("minus", 14, Palette.TextMuted, minBtn)
    local micon = minBtn:FindFirstChildWhichIsA("ImageLabel")
    if micon then micon.Position = UDim2.fromScale(0.5, 0.5) micon.AnchorPoint = Vector2.new(0.5, 0.5) end

    local closeBtn = create("TextButton", {
        BackgroundColor3 = Palette.Danger,
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(28, 28),
        Text = "",
        AutoButtonColor = false,
        Parent = controls
    })
    addCorner(closeBtn, Radius.Inner)
    addStroke(closeBtn, Palette.Danger, 0.7, 1)
    icon("x", 14, Palette.Danger, closeBtn)
    local cicon = closeBtn:FindFirstChildWhichIsA("ImageLabel")
    if cicon then cicon.Position = UDim2.fromScale(0.5, 0.5) cicon.AnchorPoint = Vector2.new(0.5, 0.5) end

    connect(searchBtn.MouseButton1Click, function()
        self:ToggleSearch()
    end)
    connect(minBtn.MouseButton1Click, function()
        self:Minimize()
    end)
    connect(closeBtn.MouseButton1Click, function()
        self:Close()
    end)
    connect(closeBtn.MouseEnter, function()
        quickTween(closeBtn, { BackgroundTransparency = 0.5 })
    end)
    connect(closeBtn.MouseLeave, function()
        quickTween(closeBtn, { BackgroundTransparency = 0.85 })
    end)

    JustDesign.MakeDraggable(root, topbar)

    local body = create("Frame", {
        Name = "Body",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 54),
        Size = UDim2.new(1, 0, 1, -54),
        Parent = window
    })
    self.Body = body

    local sidebar = glassPanel(body, {
        size = UDim2.fromOffset(168, 1),
        position = UDim2.fromOffset(12, 12),
        color = Palette.Surface,
        transparency = 0.55,
        radius = Radius.Panel,
        strokeTransparency = 0.9,
        dropShadow = false
    })
    sidebar.Size = UDim2.new(0, 168, 1, -24)
    sidebar.Name = "Sidebar"
    addPadding(sidebar, 10, 8, 10, 8)
    local sidebarList = create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = sidebar
    })
    self.Sidebar = sidebar
    self.SidebarList = sidebarList

    local tabLabel = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Heading,
        Text = "SECTIONS",
        TextColor3 = Palette.TextDim,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -4, 0, 18),
        Parent = sidebar
    })
    addPadding(tabLabel, 0, 0, 0, 4)

    local contentArea = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(192, 12),
        Size = UDim2.new(1, -204, 1, -24),
        Parent = body
    })
    contentArea.Name = "ContentArea"
    self.ContentArea = contentArea

    local scroll = create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        ScrollBarImageTransparency = 0.6,
        Scrollable = true,
        Parent = contentArea
    })
    scroll.Name = "Scroll"
    self.Scroll = scroll

    local scrollPad = create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 16),
        PaddingLeft = UDim.new(0, 0),
        Parent = scroll
    })

    local list = create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = scroll
    })
    self.ContentList = list

    local resizeHandle = create("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(1, -4, 1, -4),
        AnchorPoint = Vector2.new(1, 1),
        Parent = window
    })
    icon("move-diagonal-2", 10, Palette.TextDim, resizeHandle, 0.4)
    local ricon = resizeHandle:FindFirstChildWhichIsA("ImageLabel")
    if ricon then ricon.Position = UDim2.fromScale(0.5, 0.5) ricon.AnchorPoint = Vector2.new(0.5, 0.5) end
    JustDesign.MakeResizable(root, resizeHandle, self.MinWidth, self.MinHeight)

    self.SearchBar = self:_buildSearchBar(body)

    self:_applyResponsive()
    connect(UserInputService.LastInputTypeChanged, function()
        self:_applyResponsive()
    end)
end

function Window:_buildSearchBar(parent)
    local search = glassPanel(parent, {
        size = UDim2.new(1, -204, 0, 0),
        position = UDim2.fromOffset(192, -44),
        color = Palette.SurfaceAlt,
        transparency = 0.55,
        radius = Radius.Element,
        strokeTransparency = 0.85,
        dropShadow = false
    })
    search.Visible = false
    search.Size = UDim2.new(1, -204, 0, 32)
    search.Position = UDim2.new(0, 192, 1, 12)
    search.AnchorPoint = Vector2.new(0, 1)
    search.Parent = parent
    addPadding(search, 0, 12, 0, 12)

    local iconChild = icon("search", 14, Palette.TextMuted, search)
    iconChild.Position = UDim2.fromOffset(10, 9)

    local box = create("TextBox", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        PlaceholderText = "Search elements...",
        PlaceholderColor3 = Palette.TextDim,
        Text = "",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -36, 1, 0),
        Parent = search
    })
    search.Name = "SearchBar"
    return search
end

function Window:_applyResponsive()
    if JustDesign.IsMobile then
        self.Root.Size = UDim2.fromScale(0.96, 0.85)
        self.Root.Position = UDim2.fromScale(0.5, 0.5)
        self.Sidebar.Size = UDim2.new(1, -24, 0, 44)
        self.SidebarList.FillDirection = Enum.FillDirection.Horizontal
        self.SidebarList.Padding = UDim.new(0, 4)
        self.ContentArea.Position = UDim2.new(0, 12, 0, 68)
        self.ContentArea.Size = UDim2.new(1, -24, 1, -80)
        self.Sidebar:FindFirstChildWhichIsA("TextLabel").Visible = false
    else
        self.Root.Size = UDim2.fromOffset(self.Width, self.Height)
        self.Sidebar.Size = UDim2.new(0, 168, 1, -24)
        self.SidebarList.FillDirection = Enum.FillDirection.Vertical
        self.SidebarList.Padding = UDim.new(0, 4)
        self.ContentArea.Position = UDim2.fromOffset(192, 12)
        self.ContentArea.Size = UDim2.new(1, -204, 1, -24)
    end
end

function Window:ToggleSearch()
    local bar = self.SearchBar
    bar.Visible = not bar.Visible
    if bar.Visible then
        bar.Position = UDim2.new(0, 192, 1, 60)
        quickTween(bar, { Position = UDim2.new(0, 192, 1, 12) }, 0.2)
    end
end

function Window:Minimize()
    self.Open = not self.Open
    local target = self.Open and UDim2.new(0, 54, 0, 0) or UDim2.new(0, 54, 0, 54)
    quickTween(self.Body, { Size = target }, 0.2)
end

function Window:Close()
    self.Open = false
    quickTween(self.Root, { Size = UDim2.fromOffset(0, 0) }, 0.2)
    task.delay(0.25, function()
        self.Gui.Enabled = false
    end)
end

function Window:SetTitle(text)
    self.Title = text
end

function Window:AddTab(name, iconName)
    local tab = {}
    tab.Name = name
    tab.Icon = iconName or "circle"

    local btn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 30),
        Text = "",
        AutoButtonColor = false,
        Parent = self.Sidebar
    })
    addCorner(btn, Radius.Inner)
    addStroke(btn, Palette.Stroke, 1, 1)
    addPadding(btn, 0, 8, 0, 8)

    local iconChild = icon(tab.Icon, 14, Palette.TextMuted, btn)
    iconChild.Position = UDim2.fromOffset(8, 8)
    iconChild.Name = "TabIcon"

    local label = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Heading,
        Text = name,
        TextColor3 = Palette.TextMuted,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(30, 0),
        Size = UDim2.new(1, -34, 1, 0),
        Parent = btn,
        Name = "TabLabel"
    })

    local container = create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Palette.Accent,
        ScrollBarImageTransparency = 0.6,
        Visible = false,
        Parent = self.ContentArea
    })
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = container
    })
    create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 16),
        PaddingLeft = UDim.new(0, 0),
        Parent = container
    })

    tab.Button = btn
    tab.Container = container
    tab.Label = label
    tab.IconElement = iconChild

    connect(btn.MouseButton1Click, function()
        self:SelectTab(tab)
    end)

    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then
        self:SelectTab(tab)
    end
    return tab
end

function Window:SelectTab(tab)
    for _, t in pairs(self.Tabs) do
        local active = t == tab
        t.Container.Visible = active
        quickTween(t.Button, { BackgroundTransparency = active and 0.7 or 1 }, 0.15)
        quickTween(t.Button.UIStroke, { Transparency = active and 0.55 or 1 }, 0.15)
        t.Label.TextColor3 = active and Palette.Text or Palette.TextMuted
        t.IconElement.ImageColor3 = active and Palette.Accent or Palette.TextMuted
    end
    self.ActiveTab = tab
end

local function elementFrame(parent, height)
    local frame = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or 42),
        Parent = parent
    })
    return frame
end

local function sectionFrame(parent, title, iconName, subtitle)
    local section = glassPanel(parent, {
        size = UDim2.new(1, 0, 0, 0),
        color = Palette.Surface,
        transparency = 0.62,
        radius = Radius.Panel,
        strokeTransparency = 0.9,
        dropShadow = false
    })
    section.AutomaticSize = Enum.AutomaticSize.Y
    addPadding(section, 14, 14, 14, 14)

    local head = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
        Parent = section
    })

    if iconName then
        local ic = icon(iconName, 14, Palette.Accent, head)
        ic.Position = UDim2.fromOffset(0, 5)
    end

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Heading,
        Text = title or "Section",
        TextColor3 = Palette.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(iconName and 22 or 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        Parent = head
    })

    if subtitle then
        create("TextLabel", {
            BackgroundTransparency = 1,
            Font = Fonts.Body,
            Text = subtitle,
            TextColor3 = Palette.TextDim,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(1, -160, 0, 4),
            Size = UDim2.fromOffset(160, 16),
            Parent = head
        })
    end

    local content = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 32),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = section
    })
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = content
    })

    section.Name = "Section"
    return section, content
end

local function makeButton(parent, opts)
    opts = opts or {}
    local btn = create("TextButton", {
        BackgroundColor3 = opts.Color or Palette.SurfaceAlt,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Size = opts.Size or UDim2.new(1, 0, 0, 32),
        Text = "",
        AutoButtonColor = false,
        Parent = parent
    })
    addCorner(btn, Radius.Element)
    addStroke(btn, Palette.Stroke, 0.85, 1)
    addPadding(btn, 0, 12, 0, 12)

    local iconChild
    if opts.Icon then
        iconChild = icon(opts.Icon, 14, opts.IconColor or Palette.Text, btn)
        iconChild.Position = UDim2.fromOffset(10, 9)
    end

    local label = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Heading,
        Text = opts.Text or "Button",
        TextColor3 = opts.TextColor or Palette.Text,
        TextSize = 12,
        TextXAlignment = opts.Icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
        Position = opts.Icon and UDim2.fromOffset(30, 0) or UDim2.fromOffset(0, 0),
        Size = opts.Icon and UDim2.new(1, -34, 1, 0) or UDim2.fromScale(1, 1),
        Parent = btn
    })

    connect(btn.MouseEnter, function()
        quickTween(btn, { BackgroundTransparency = 0.15 })
    end)
    connect(btn.MouseLeave, function()
        quickTween(btn, { BackgroundTransparency = 0.35 })
    end)
    connect(btn.MouseButton1Down, function()
        createRipple(btn, btn.AbsoluteSize.X * 0.5, btn.AbsoluteSize.Y * 0.5)
    end)

    if opts.Callback then
        connect(btn.MouseButton1Click, function()
            task.spawn(opts.Callback)
        end)
    end

    return btn, label
end

local function makeToggle(parent, opts)
    opts = opts or {}
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Toggle",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -60, 1, 0),
        Parent = row
    })

    local pill = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -42, 0.5, -11),
        Parent = row
    })
    addCorner(pill, Radius.Pill)
    addStroke(pill, Palette.Stroke, 0.85, 1)

    local dot = create("Frame", {
        BackgroundColor3 = Palette.Text,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(3, 3),
        Parent = pill
    })
    addCorner(dot, Radius.Pill)

    local state = opts.Default or false

    local function update(animated)
        local target = state
        local goalPill = {
            BackgroundColor3 = target and Palette.Accent or Palette.SurfaceAlt,
            BackgroundTransparency = target and 0.4 or 0.3
        }
        local goalDot = {
            Position = target and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = target and Palette.Text or Palette.TextMuted
        }
        if animated then
            quickTween(pill, goalPill, 0.2)
            quickTween(dot, goalDot, 0.2)
        else
            for k, v in pairs(goalPill) do pill[k] = v end
            for k, v in pairs(goalDot) do dot[k] = v end
        end
    end

    update(false)

    connect(pill.MouseButton1Click, function()
        state = not state
        update(true)
        if opts.Callback then
            task.spawn(opts.Callback, state)
        end
    end)

    row.GetState = function() return state end
    row.SetState = function(v)
        state = v and true or false
        update(true)
        if opts.Callback then task.spawn(opts.Callback, state) end
    end
    return row
end

local function makeSlider(parent, opts)
    opts = opts or {}
    local min = opts.Min or 0
    local max = opts.Max or 100
    local value = opts.Default or min
    local decimals = opts.Decimals or 0

    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 54),
        Parent = parent
    })

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Slider",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -70, 0, 20),
        Parent = row
    })

    local readout = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Mono,
        Text = formatNumber(value),
        TextColor3 = Palette.Accent,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        Size = UDim2.fromOffset(60, 20),
        Position = UDim2.new(1, -60, 0, 0),
        Parent = row
    })

    local track = create("Frame", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.fromOffset(0, 34),
        Parent = row
    })
    addCorner(track, Radius.Pill)

    local fill = create("Frame", {
        BackgroundColor3 = Palette.Accent,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
        Parent = track
    })
    addCorner(fill, Radius.Pill)
    addGradient(fill, colorSequence({
        ColorSequenceKeypoint.new(0, Palette.Accent),
        ColorSequenceKeypoint.new(1, Palette.AccentDark)
    }), 0)

    local knob = create("Frame", {
        BackgroundColor3 = Palette.Text,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0, -7, 0.5, -7),
        Parent = track
    })
    addCorner(knob, Radius.Pill)
    addStroke(knob, Palette.Shadow, 0.6, 1)

    local dragging = false

    local function apply(v, fire)
        v = clamp(v, min, max)
        if decimals == 0 then
            v = math.floor(v + 0.5)
        else
            local mult = 10 ^ decimals
            v = math.floor(v * mult + 0.5) / mult
        end
        value = v
        local pct = (value - min) / (max - min)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -7, 0.5, -7)
        readout.Text = formatNumber(value)
        if fire and opts.Callback then
            task.spawn(opts.Callback, value)
        end
    end

    local function handleInput(input)
        local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
        apply(min + (max - min) * rel, true)
    end

    connect(track.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            handleInput(input)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            handleInput(input)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    apply(value, false)

    row.GetValue = function() return value end
    row.SetValue = function(v, fire)
        apply(v, fire ~= false)
    end
    return row
end

local function makeDropdown(parent, opts)
    opts = opts or {}
    local items = opts.Items or {}
    local selected = opts.Multi and (opts.Default or {}) or (opts.Default or items[1])
    local open = false

    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        Parent = parent
    })

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Dropdown",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row
    })

    local btn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.new(0.5, 0, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        Parent = row
    })
    addCorner(btn, Radius.Element)
    addStroke(btn, Palette.Stroke, 0.85, 1)
    addPadding(btn, 0, 10, 0, 10)

    local display = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Multi and "0 selected" or tostring(selected or ""),
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -20, 1, 0),
        Parent = btn
    })

    local caret = icon("chevron-down", 12, Palette.TextMuted, btn)
    caret.Position = UDim2.new(1, -18, 0.5, -6)
    caret.Name = "Caret"

    local list = create("Frame", {
        BackgroundTransparency = 1,
        Visible = false,
        Size = UDim2.new(0.5, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 1, 4),
        Parent = row,
        ZIndex = row.ZIndex + 5
    })

    local listInner = glassPanel(list, {
        size = UDim2.new(1, 0, 0, 0),
        color = Palette.Surface,
        transparency = 0.15,
        radius = Radius.Element,
        strokeTransparency = 0.7
    })
    listInner.AutomaticSize = Enum.AutomaticSize.Y
    listInner.ZIndex = list.ZIndex + 1
    addPadding(listInner, 4, 4, 4, 4)
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = listInner
    })

    local buttons = {}

    local function refreshDisplay()
        if opts.Multi then
            local count = 0
            for _ in pairs(selected) do count = count + 1 end
            display.Text = count .. " selected"
        else
            display.Text = tostring(selected or "")
        end
        for item, btnEl in pairs(buttons) do
            local isSel = opts.Multi and selected[item] or selected == item
            quickTween(btnEl, { BackgroundTransparency = isSel and 0.7 or 1 }, 0.15)
        end
    end

    local function buildItem(item)
        local itemBtn = create("TextButton", {
            BackgroundColor3 = Palette.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.new(1, 0, 0, 26),
            Parent = listInner,
            ZIndex = listInner.ZIndex + 1
        })
        addCorner(itemBtn, Radius.Inner)
        create("TextLabel", {
            BackgroundTransparency = 1,
            Font = Fonts.Body,
            Text = tostring(item),
            TextColor3 = Palette.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 1, 0),
            Parent = itemBtn,
            ZIndex = itemBtn.ZIndex + 1
        })
        connect(itemBtn.MouseButton1Click, function()
            if opts.Multi then
                selected[item] = not selected[item] or nil
                if selected[item] == false then selected[item] = nil end
            else
                selected = item
                open = false
                list.Visible = false
            end
            refreshDisplay()
            if opts.Callback then
                task.spawn(opts.Callback, selected)
            end
        end)
        buttons[item] = itemBtn
    end

    for _, item in pairs(items) do
        buildItem(item)
    end

    refreshDisplay()

    connect(btn.MouseButton1Click, function()
        open = not open
        list.Visible = open
        if open then
            listInner.Size = UDim2.new(1, 0, 0, 0)
            listInner.AutomaticSize = Enum.AutomaticSize.Y
        end
    end)

    row.GetValue = function() return selected end
    row.SetValue = function(v)
        selected = v
        refreshDisplay()
    end
    return row
end

local function makeTextbox(parent, opts)
    opts = opts or {}
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Input",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(0.4, 0, 1, 0),
        Parent = row
    })

    local box = create("TextBox", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Font = Fonts.Body,
        PlaceholderText = opts.Placeholder or "Type...",
        PlaceholderColor3 = Palette.TextDim,
        Text = opts.Default or "",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Size = UDim2.new(0.6, 0, 1, 0),
        Position = UDim2.new(0.4, 0, 0, 0),
        Parent = row
    })
    addCorner(box, Radius.Element)
    addStroke(box, Palette.Stroke, 0.85, 1)
    addPadding(box, 0, 10, 0, 10)

    if opts.Numeric then
        box:GetPropertyChangedSignal("Text"):Connect(function()
            local filtered = box.Text:gsub("[^%d%.%-]", "")
            if filtered ~= box.Text then box.Text = filtered end
        end)
    end

    connect(box.FocusLost, function(enter)
        if opts.Callback then
            task.spawn(opts.Callback, box.Text, enter)
        end
    end)

    row.GetValue = function() return box.Text end
    row.SetValue = function(v) box.Text = tostring(v) end
    return row
end

local function makeKeybind(parent, opts)
    opts = opts or {}
    local key = opts.Default or Enum.KeyCode.RightShift
    local held = false
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Keybind",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -120, 1, 0),
        Parent = row
    })

    local btn = create("TextButton", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(108, 26),
        Position = UDim2.new(1, -108, 0.5, -13),
        Parent = row
    })
    addCorner(btn, Radius.Element)
    addStroke(btn, Palette.Stroke, 0.85, 1)

    local label = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Mono,
        Text = key.Name,
        TextColor3 = Palette.Text,
        TextSize = 11,
        Size = UDim2.fromScale(1, 1),
        Parent = btn
    })

    local listening = false

    connect(btn.MouseButton1Click, function()
        listening = true
        label.Text = "..."
        label.TextColor3 = Palette.Accent
    end)

    connect(UserInputService.InputBegan, function(input, processed)
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            key = input.KeyCode
            label.Text = key.Name
            label.TextColor3 = Palette.Text
            listening = false
            if opts.Callback then task.spawn(opts.Callback, key) end
            return
        end
        if not listening and input.KeyCode == key and not processed then
            held = true
            if opts.Held then task.spawn(opts.Held) end
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.KeyCode == key then
            held = false
            if opts.Released then task.spawn(opts.Released) end
        end
    end)

    row.GetValue = function() return key end
    return row
end

local function makeColorPicker(parent, opts)
    opts = opts or {}
    local color = opts.Default or Color3.fromRGB(140, 170, 255)
    local expanded = false
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 30),
        ClipsDescendants = true,
        Parent = parent
    })
    row.ClipsDescendants = false

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Color",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -50, 0, 30),
        Parent = row
    })

    local swatch = create("TextButton", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(28, 20),
        Position = UDim2.new(1, -28, 0, 5),
        Parent = row
    })
    addCorner(swatch, Radius.Inner)
    addStroke(swatch, Palette.Stroke, 0.75, 1)

    local panel = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 160),
        Position = UDim2.fromOffset(0, 34),
        Visible = false,
        Parent = row
    })

    local satFrame = create("Frame", {
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -20, 0, 100),
        Position = UDim2.fromOffset(0, 0),
        Parent = panel
    })
    addCorner(satFrame, Radius.Inner)
    addStroke(satFrame, Palette.Stroke, 0.85, 1)

    local whiteGrad = create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = satFrame
    })
    addCorner(whiteGrad, Radius.Inner)
    addGradient(whiteGrad, colorSequence({
        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
    }), 0, numberSequence({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1)
    }))
    whiteGrad.BackgroundTransparency = 0

    local blackGrad = create("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Parent = satFrame
    })
    addCorner(blackGrad, Radius.Inner)
    addGradient(blackGrad, colorSequence({
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0))
    }), 90, numberSequence({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1)
    }))
    blackGrad.BackgroundTransparency = 0

    local cursor = create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(10, 10),
        Parent = satFrame
    })
    addCorner(cursor, Radius.Pill)
    addStroke(cursor, Palette.Shadow, 0.3, 1)

    local hueTrack = create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.new(1, -20, 0, 12),
        Position = UDim2.fromOffset(0, 108),
        Parent = panel
    })
    addCorner(hueTrack, Radius.Pill)
    addGradient(hueTrack, colorSequence({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
    }), 0)

    local hueKnob = create("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(6, 16),
        Position = UDim2.new(0, -3, 0.5, -8),
        Parent = hueTrack
    })
    addCorner(hueKnob, Radius.Inner)
    addStroke(hueKnob, Palette.Shadow, 0.4, 1)

    local hex = create("TextBox", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Font = Fonts.Mono,
        PlaceholderText = "#8CAAFF",
        Text = string.format("#%02X%02X%02X", round(color.R * 255), round(color.G * 255), round(color.B * 255)),
        TextColor3 = Palette.Text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -20, 0, 26),
        Position = UDim2.fromOffset(0, 128),
        Parent = panel
    })
    addCorner(hex, Radius.Inner)
    addStroke(hex, Palette.Stroke, 0.85, 1)
    addPadding(hex, 0, 8, 0, 8)

    local function hsvToRgb(h, s, v)
        h = h % 1
        local i = math.floor(h * 6)
        local f = h * 6 - i
        local p = v * (1 - s)
        local q = v * (1 - f * s)
        local t = v * (1 - (1 - f) * s)
        local r, g, b
        i = i % 6
        if i == 0 then r, g, b = v, t, p
        elseif i == 1 then r, g, b = q, v, p
        elseif i == 2 then r, g, b = p, v, t
        elseif i == 3 then r, g, b = p, q, v
        elseif i == 4 then r, g, b = t, p, v
        else r, g, b = v, p, q end
        return Color3.new(r, g, b)
    end

    local function rgbToHsv(c)
        local r, g, b = c.R, c.G, c.B
        local mx = math.max(r, g, b)
        local mn = math.min(r, g, b)
        local d = mx - mn
        local h, s, v
        v = mx
        if d == 0 then
            h = 0
            s = 0
        else
            s = d / mx
            if mx == r then h = ((g - b) / d) % 6
            elseif mx == g then h = (b - r) / d + 2
            else h = (r - g) / d + 4 end
            h = h / 6
        end
        return h, s, v
    end

    local hue, sat, val = rgbToHsv(color)
    local draggingSat, draggingHue = false, false

    local function updateVisuals(fire)
        local c = hsvToRgb(hue, sat, val)
        color = c
        satFrame.BackgroundColor3 = hsvToRgb(hue, 1, 1)
        swatch.BackgroundColor3 = c
        cursor.Position = UDim2.new(sat, -5, 1 - val, -5)
        hueKnob.Position = UDim2.new(hue, -3, 0.5, -8)
        hex.Text = string.format("#%02X%02X%02X", round(c.R * 255), round(c.G * 255), round(c.B * 255))
        if fire and opts.Callback then task.spawn(opts.Callback, c) end
    end

    local function satInput(input)
        local relX = clamp((input.Position.X - satFrame.AbsolutePosition.X) / satFrame.AbsoluteSize.X, 0, 1)
        local relY = clamp((input.Position.Y - satFrame.AbsolutePosition.Y) / satFrame.AbsoluteSize.Y, 0, 1)
        sat = relX
        val = 1 - relY
        updateVisuals(true)
    end

    local function hueInput(input)
        local relX = clamp((input.Position.X - hueTrack.AbsolutePosition.X) / hueTrack.AbsoluteSize.X, 0, 1)
        hue = relX
        updateVisuals(true)
    end

    connect(satFrame.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSat = true
            satInput(input)
        end
    end)
    connect(hueTrack.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingHue = true
            hueInput(input)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if draggingSat and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            satInput(input)
        end
        if draggingHue and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            hueInput(input)
        end
    end)
    connect(UserInputService.InputEnded, function()
        draggingSat = false
        draggingHue = false
    end)

    connect(hex.FocusLost, function()
        local r = hex.Text:match("#?(%x%x)(%x%x)(%x%x)")
        if r then
            local r1, g1, b1 = hex.Text:match("#?(%x%x)(%x%x)(%x%x)")
            local cr = tonumber(r1, 16) / 255
            local cg = tonumber(g1, 16) / 255
            local cb = tonumber(b1, 16) / 255
            local c = Color3.new(cr, cg, cb)
            hue, sat, val = rgbToHsv(c)
            updateVisuals(true)
        end
    end)

    connect(swatch.MouseButton1Click, function()
        expanded = not expanded
        panel.Visible = expanded
        row.Size = expanded and UDim2.new(1, 0, 0, 200) or UDim2.new(1, 0, 0, 30)
    end)

    updateVisuals(false)

    row.GetValue = function() return color end
    row.SetValue = function(c)
        hue, sat, val = rgbToHsv(c)
        updateVisuals(true)
    end
    return row
end

local function makeLabel(parent, opts)
    opts = opts or {}
    local label = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = opts.Font or Fonts.Body,
        Text = opts.Text or "",
        TextColor3 = opts.Color or Palette.TextMuted,
        TextSize = opts.Size or 12,
        TextWrapped = true,
        TextXAlignment = opts.Align or Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = parent
    })
    return label
end

local function makeDivider(parent)
    local line = create("Frame", {
        BackgroundColor3 = Palette.Stroke,
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        Parent = parent
    })
    return line
end

local function makeProgressBar(parent, opts)
    opts = opts or {}
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 42),
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Progress",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -60, 0, 20),
        Parent = row
    })
    local readout = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Mono,
        Text = "0%",
        TextColor3 = Palette.Accent,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        Size = UDim2.fromOffset(60, 20),
        Position = UDim2.new(1, -60, 0, 0),
        Parent = row
    })
    local track = create("Frame", {
        BackgroundColor3 = Palette.SurfaceAlt,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 8),
        Position = UDim2.fromOffset(0, 26),
        Parent = row
    })
    addCorner(track, Radius.Pill)
    local fill = create("Frame", {
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
        Parent = track
    })
    addCorner(fill, Radius.Pill)
    addGradient(fill, colorSequence({
        ColorSequenceKeypoint.new(0, Palette.Accent),
        ColorSequenceKeypoint.new(1, Palette.AccentDark)
    }), 0)

    local value = opts.Default or 0
    local function set(v)
        value = clamp(v, 0, 100)
        quickTween(fill, { Size = UDim2.new(value / 100, 0, 1, 0) }, 0.3)
        readout.Text = round(value) .. "%"
    end
    set(value)
    row.SetValue = set
    row.GetValue = function() return value end
    return row
end

local function makeRadioGroup(parent, opts)
    opts = opts or {}
    local options = opts.Options or {}
    local selected = opts.Default or (options[1] and options[1].Value) or nil
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Text or "Select one",
        TextColor3 = Palette.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 22),
        Parent = row
    })
    local listFrame = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 26),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = row
    })
    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = listFrame
    })
    local circles = {}
    local function refresh()
        for value, circle in pairs(circles) do
            local on = selected == value
            quickTween(circle.Inner, { BackgroundTransparency = on and 0.2 or 1 }, 0.15)
            quickTween(circle.Frame, { BackgroundColor3 = on and Palette.Accent or Palette.SurfaceAlt }, 0.15)
        end
    end
    for _, option in pairs(options) do
        local optionRow = create("TextButton", {
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.new(1, 0, 0, 26),
            Parent = listFrame
        })
        local circle = create("Frame", {
            BackgroundColor3 = Palette.SurfaceAlt,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.fromOffset(0, 5),
            Parent = optionRow
        })
        addCorner(circle, Radius.Pill)
        addStroke(circle, Palette.Stroke, 0.85, 1)
        local inner = create("Frame", {
            BackgroundColor3 = Palette.Text,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(0.55, 0.55),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Parent = circle
        })
        addCorner(inner, Radius.Pill)
        circles[option.Value] = { Frame = circle, Inner = inner }
        create("TextLabel", {
            BackgroundTransparency = 1,
            Font = Fonts.Body,
            Text = option.Label or tostring(option.Value),
            TextColor3 = Palette.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(24, 0),
            Size = UDim2.new(1, -24, 1, 0),
            Parent = optionRow
        })
        connect(optionRow.MouseButton1Click, function()
            selected = option.Value
            refresh()
            if opts.Callback then task.spawn(opts.Callback, selected) end
        end)
    end
    refresh()
    row.GetValue = function() return selected end
    return row
end

local function makeSprite(parent, opts)
    opts = opts or {}
    local frame = create("Frame", {
        BackgroundTransparency = 1,
        Size = opts.Size or UDim2.fromOffset(64, 64),
        Parent = parent
    })
    local iconName = opts.Icon or "sparkles"
    local base = icon(iconName, 64, opts.Color or Palette.Accent, frame)
    base.Position = UDim2.fromScale(0.5, 0.5)
    base.AnchorPoint = Vector2.new(0.5, 0.5)
    local ring = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(90, 90),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Parent = frame
    })
    addStroke(ring, Palette.Accent, 0.6, 1)
    addCorner(ring, Radius.Pill)
    local conn = RunService.Heartbeat:Connect(function()
        if not frame.Parent then conn:Disconnect() return end
        ring.Rotation = (ring.Rotation + 1) % 360
        local s = 0.9 + math.sin(os.clock() * 2) * 0.05
        ring.Size = UDim2.fromOffset(90 * s, 90 * s)
    end)
    return frame
end

local function makeTooltipBadge(parent, text)
    local dot = create("Frame", {
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(6, 6),
        Parent = parent
    })
    addCorner(dot, Radius.Pill)
    return dot
end

local function makeStatCard(parent, opts)
    opts = opts or {}
    local card = glassPanel(parent, {
        size = opts.Size or UDim2.new(0.5, -4, 0, 80),
        color = Palette.Surface,
        transparency = 0.6,
        radius = Radius.Element,
        strokeTransparency = 0.9,
        dropShadow = false
    })
    addPadding(card, 12, 12, 12, 12)
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = opts.Label or "Metric",
        TextColor3 = Palette.TextMuted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 16),
        Parent = card
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Title,
        Text = opts.Value or "0",
        TextColor3 = opts.Color or Palette.Text,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(0, 22),
        Size = UDim2.new(1, 0, 0, 28),
        Parent = card
    })
    if opts.Delta then
        create("TextLabel", {
            BackgroundTransparency = 1,
            Font = Fonts.Body,
            Text = opts.Delta,
            TextColor3 = opts.DeltaColor or Palette.Success,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(0, 54),
            Size = UDim2.new(1, 0, 0, 14),
            Parent = card
        })
    end
    return card
end

local function makeKeyValueRow(parent, key, value)
    local row = create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 22),
        Parent = parent
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Body,
        Text = key,
        TextColor3 = Palette.TextMuted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(0.5, 0, 1, 0),
        Parent = row
    })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Fonts.Mono,
        Text = value,
        TextColor3 = Palette.Text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        Size = UDim2.new(0.5, 0, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        Parent = row
    })
    return row
end

local function attachSearchFilter(window, names)
    return function(query)
        for _, tab in pairs(window.Tabs) do
            for _, child in pairs(tab.Container:GetChildren()) do
                if child:IsA("Frame") then
                    if query == "" then
                        child.Visible = true
                    else
                        local found = false
                        for _, textObj in pairs(child:GetDescendants()) do
                            if textObj:IsA("TextLabel") or textObj:IsA("TextBox") then
                                if textObj.Text:lower():find(query:lower(), 1, true) then
                                    found = true
                                    break
                                end
                            end
                        end
                        child.Visible = found
                    end
                end
            end
        end
    end
end

JustDesign.MakeButton = makeButton
JustDesign.MakeToggle = makeToggle
JustDesign.MakeSlider = makeSlider
JustDesign.MakeDropdown = makeDropdown
JustDesign.MakeTextbox = makeTextbox
JustDesign.MakeKeybind = makeKeybind
JustDesign.MakeColorPicker = makeColorPicker
JustDesign.MakeLabel = makeLabel
JustDesign.MakeDivider = makeDivider
JustDesign.MakeProgressBar = makeProgressBar
JustDesign.MakeRadioGroup = makeRadioGroup
JustDesign.MakeSprite = makeSprite
JustDesign.MakeStatCard = makeStatCard
JustDesign.MakeKeyValueRow = makeKeyValueRow
JustDesign.SectionFrame = sectionFrame
JustDesign.ElementFrame = elementFrame
JustDesign.AttachSearchFilter = attachSearchFilter

function Window:AddSection(title, iconName, subtitle)
    return sectionFrame(self.Scroll, title, iconName, subtitle)
end

function Window:AddLabel(text)
    return makeLabel(self.Scroll, { Text = text })
end

function Window:AddDivider()
    return makeDivider(self.Scroll)
end

function Window:AddButton(opts)
    return makeButton(self.Scroll, opts)
end

function Window:AddToggle(opts)
    return makeToggle(self.Scroll, opts)
end

function Window:AddSlider(opts)
    return makeSlider(self.Scroll, opts)
end

function Window:AddDropdown(opts)
    return makeDropdown(self.Scroll, opts)
end

function Window:AddTextbox(opts)
    return makeTextbox(self.Scroll, opts)
end

function Window:AddKeybind(opts)
    return makeKeybind(self.Scroll, opts)
end

function Window:AddColorPicker(opts)
    return makeColorPicker(self.Scroll, opts)
end

function Window:AddProgressBar(opts)
    return makeProgressBar(self.Scroll, opts)
end

function Window:AddRadioGroup(opts)
    return makeRadioGroup(self.Scroll, opts)
end

function Window:AddStatCard(opts)
    return makeStatCard(self.Scroll, opts)
end

function Window:AddKeyValue(key, value)
    return makeKeyValueRow(self.Scroll, key, value)
end

function JustDesign:CreateWindow(opts)
    local w = Window.new(opts)
    if not self._gui then
        self._gui = w.Gui
    end
    ensureBlur()
    tweenBlur(12, 0.35)
    return w
end

function JustDesign:Destroy()
    for _, c in pairs(self._connections) do
        if c then c:Disconnect() end
    end
    self._connections = {}
    for _, w in pairs(self.Windows) do
        if w.Gui and w.Gui.Parent then
            w.Gui:Destroy()
        end
    end
    self.Windows = {}
    if JustDesign.Tooltip and JustDesign.Tooltip.Gui then
        JustDesign.Tooltip.Gui:Destroy()
    end
    if JustDesign.ContextMenu and JustDesign.ContextMenu.Gui then
        JustDesign.ContextMenu.Gui:Destroy()
    end
    tweenBlur(0, 0.25)
end

return JustDesign
