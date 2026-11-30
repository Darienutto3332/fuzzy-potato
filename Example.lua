local INIT_URL = "https://raw.githubusercontent.com/Darienutto3332/fuzzy-potato/refs/heads/main/init.lua"
local ICONS_URL = "https://raw.githubusercontent.com/Darienutto3332/fuzzy-potato/refs/heads/main/Icons.lua"

local function fetch(url)
    return game:HttpGet(url)
end

local iconsOk, Icons = pcall(function()
    local chunk = assert(loadstring(fetch(ICONS_URL), "Icons"))
    return chunk()
end)

if not iconsOk then
    error("Just Design: Icons.lua failed to load > " .. tostring(Icons))
end

local fakeScript = {
    Parent = {
        WaitForChild = function(_, name)
            if name == "Icons" then return Icons end
            return nil
        end
    }
}

local initChunk = assert(loadstring(fetch(INIT_URL), "JustDesign"))
local env = getfenv(initChunk)
env.script = fakeScript
env.require = function(x) return x end
setfenv(initChunk, env)

local JustDesign = initChunk()

local App = JustDesign:CreateWindow({
    Title = "Just Design",
    Subtitle = "Be better than anyone" .. JustDesign.Version,
    Width = 760,
    Height = 520,
    MinWidth = 500,
    MinHeight = 360
})

App:Notify({
    Title = "Just Design",
    Text = " loaded, panel active, Better is better.",
    Icon = "sparkles", --check icons.lua
    IconColor = JustDesign.Theme.Palette.Accent,
    Duration = 5
})

local Home = App:AddTab("Home", "home")
local Controls = App:AddTab("Controls", "sliders")
local Appearance = App:AddTab("Appearance", "palette")
local Utilities = App:AddTab("Utilities", "wrench")
local About = App:AddTab("About", "info")

local function buildPaletteIconTab(container)
    local section, content = JustDesign.SectionFrame(container, "Palette Icons", "palette", "lucide set")
    local names = Icons.List()
    local grid = Instance.new("Frame")
    grid.BackgroundTransparency = 1
    grid.Size = UDim2.new(1, 0, 0, 0)
    grid.AutomaticSize = Enum.AutomaticSize.Y
    grid.Parent = content

    local layout = Instance.new("UIGridLayout")
    layout.CellSize = UDim2.fromOffset(72, 72)
    layout.CellPadding = UDim2.fromOffset(6, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = grid

    for _, name in pairs(names) do
        local cell = JustDesign.GlassPanel(grid, {
            size = UDim2.fromOffset(72, 72),
            color = JustDesign.Theme.Palette.SurfaceAlt,
            transparency = 0.5,
            radius = JustDesign.Theme.Radius.Inner,
            strokeTransparency = 0.85,
            dropShadow = false
        })
        local ic = Icons.new(name, {
            Size = UDim2.fromOffset(22, 22),
            Color = JustDesign.Theme.Palette.Text,
            Parent = cell
        })
        ic.Position = UDim2.fromScale(0.5, 0.35)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = JustDesign.Theme.Fonts.Body
        label.Text = name
        label.TextColor3 = JustDesign.Theme.Palette.TextMuted
        label.TextSize = 9
        label.Size = UDim2.new(1, -6, 0, 16)
        label.Position = UDim2.new(0, 3, 1, -18)
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.Parent = cell
    end
    return section
end

do
    local section, content = JustDesign.SectionFrame(Home.Container, "Welcome", "sparkles", "everything at a glance")
    JustDesign.MakeLabel(content, {
        Text = "Just Design is a full glassmorphism UI library built for Roblox. It packs Lucide icon rendering via EditableImage, mobile-first touch input, and a hand-built element kit that ships whole. Every panel is composed from layered translucent frames, gradient sheens, and hairline strokes.",
        Size = 12
    })
    JustDesign.MakeDivider(content)
    local stats = Instance.new("Frame")
    stats.BackgroundTransparency = 1
    stats.Size = UDim2.new(1, 0, 0, 80)
    stats.Parent = content
    local statsList = Instance.new("UIListLayout")
    statsList.FillDirection = Enum.FillDirection.Horizontal
    statsList.SortOrder = Enum.SortOrder.LayoutOrder
    statsList.Padding = UDim.new(0, 8)
    statsList.Parent = stats

    JustDesign.MakeStatCard(stats, {
        Label = "Icons",
        Value = tostring(#Icons.List()),
        Delta = "+lucide",
        DeltaColor = JustDesign.Theme.Palette.Success,
        Size = UDim2.new(0.33, -6, 0, 80)
    })
    JustDesign.MakeStatCard(stats, {
        Label = "Elements",
        Value = "14",
        Delta = "toggle→color",
        DeltaColor = JustDesign.Theme.Palette.Accent,
        Size = UDim2.new(0.33, -6, 0, 80)
    })
    JustDesign.MakeStatCard(stats, {
        Label = "Mobile",
        Value = JustDesign.IsMobile and "YES" or "NO",
        Delta = JustDesign.IsMobile and "touch" or "mouse",
        DeltaColor = JustDesign.Theme.Palette.Accent,
        Size = UDim2.new(0.33, -6, 0, 80)
    })
end

do
    local section, content = JustDesign.SectionFrame(Home.Container, "Quick Actions", "zap", "the usual")
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 36)
    row.Parent = content
    local rowList = Instance.new("UIListLayout")
    rowList.FillDirection = Enum.FillDirection.Horizontal
    rowList.Padding = UDim.new(0, 6)
    rowList.Parent = row

    JustDesign.MakeButton(row, {
        Text = "Notify",
        Icon = "bell",
        Size = UDim2.new(0.33, -4, 0, 36),
        Callback = function()
            App:Notify({
                Title = "Heads up",
                Text = "A glass toast from the Just Design rail.",
                Icon = "bell",
                IconColor = JustDesign.Theme.Palette.Warning
            })
        end
    })
    JustDesign.MakeButton(row, {
        Text = "Reload",
        Icon = "refresh-cw",
        Size = UDim2.new(0.33, -4, 0, 36),
        Callback = function()
            App:Notify({
                Title = "Reloaded",
                Text = "Rebuilt the demo window from scratch.",
                Icon = "refresh-cw"
            })
        end
    })
    JustDesign.MakeButton(row, {
        Text = "Menu",
        Icon = "menu",
        Size = UDim2.new(0.33, -4, 0, 36),
        Callback = function()
            JustDesign:ShowContextMenu({
                { Label = "Copy", Icon = "copy", Callback = function() end },
                { Label = "Duplicate", Icon = "layers", Callback = function() end },
                { Label = "Delete", Icon = "trash", Danger = true, Callback = function() end }
            }, 400, 260)
        end
    })
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Toggles", "toggle-left", "binary switches")
    JustDesign.MakeToggle(content, {
        Text = "Enable overlay",
        Default = true,
        Callback = function(state)
            App:Notify({
                Title = state and "Enabled" or "Disabled",
                Text = "Overlay state changed.",
                Icon = state and "check" or "x",
                IconColor = state and JustDesign.Theme.Palette.Success or JustDesign.Theme.Palette.Danger
            })
        end
    })
    JustDesign.MakeToggle(content, { Text = "Auto save", Default = true, Callback = function() end })
    JustDesign.MakeToggle(content, { Text = "Debug logging", Default = false, Callback = function() end })
    JustDesign.MakeToggle(content, { Text = "Anti flicker", Default = false, Callback = function() end })
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Sliders", "sliders-horizontal", "range input")
    local alpha = JustDesign.MakeSlider(content, {
        Text = "Panel opacity",
        Min = 0,
        Max = 100,
        Default = 55,
        Decimals = 0
    })
    local blur = JustDesign.MakeSlider(content, {
        Text = "Blur radius",
        Min = 0,
        Max = 24,
        Default = 12,
        Decimals = 1
    })
    JustDesign.MakeSlider(content, {
        Text = "Fade speed (ms)",
        Min = 50,
        Max = 500,
        Default = 200
    })
    blur.Callback = function(v)
        JustDesign.TweenBlur(v, 0.15)
    end
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Dropdowns", "chevron-down", "single and multi")
    JustDesign.MakeDropdown(content, {
        Text = "Theme",
        Items = { "Midnight", "Obsidian", "Frost", "Solar", "Aurora" },
        Default = "Midnight",
        Callback = function(v) print("theme:", v) end
    })
    JustDesign.MakeDropdown(content, {
        Text = "Modules (multi)",
        Multi = true,
        Items = { "Aimbot", "ESP", "Radar", "Auto Save", "Silent" },
        Default = { ESP = true, Radar = true },
        Callback = function(set)
            local n = 0
            for _ in pairs(set) do n = n + 1 end
            print("modules selected:", n)
        end
    })
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Text Inputs", "type", "typed values")
    JustDesign.MakeTextbox(content, {
        Text = "Username",
        Placeholder = "type here...",
        Default = "Sam",
        Callback = function(v, enter)
            if enter then print("username committed:", v) end
        end
    })
    JustDesign.MakeTextbox(content, {
        Text = "Port",
        Placeholder = "0 - 65535",
        Default = "8080",
        Numeric = true,
        Callback = function(v) print("port:", tonumber(v)) end
    })
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Keybinds", "key", "bind anything")
    JustDesign.MakeKeybind(content, {
        Text = "Toggle UI",
        Default = Enum.KeyCode.RightShift,
        Callback = function(key) print("bound:", key) end
    })
    JustDesign.MakeKeybind(content, {
        Text = "Panic",
        Default = Enum.KeyCode.F,
        Callback = function(key) print("panic:", key) end
    })
end

do
    local section, content = JustDesign.SectionFrame(Controls.Container, "Progress & Radio", "activity", "state display")
    local prog = JustDesign.MakeProgressBar(content, {
        Text = "Installation",
        Default = 65
    })
    JustDesign.MakeButton(content, {
        Text = "Advance 5%",
        Icon = "arrow-right",
        Size = UDim2.new(1, 0, 0, 30),
        Callback = function()
            prog.SetValue(math.min(100, prog.GetValue() + 5))
        end
    })
    JustDesign.MakeRadioGroup(content, {
        Text = "Quality preset",
        Options = {
            { Label = "Low", Value = "low" },
            { Label = "Medium", Value = "medium" },
            { Label = "High", Value = "high" },
            { Label = "Ultra", Value = "ultra" }
        },
        Default = "medium",
        Callback = function(v) print("quality:", v) end
    })
end

do
    local section, content = JustDesign.SectionFrame(Appearance.Container, "Color Picker", "palette", "hsv input")
    JustDesign.MakeColorPicker(content, {
        Text = "Accent",
        Default = JustDesign.Theme.Palette.Accent,
        Callback = function(c)
            JustDesign.Theme.Palette.Accent = c
        end
    })
    JustDesign.MakeColorPicker(content, {
        Text = "Danger",
        Default = JustDesign.Theme.Palette.Danger,
        Callback = function(c)
            JustDesign.Theme.Palette.Danger = c
        end
    })
end

do
    local section, content = JustDesign.SectionFrame(Appearance.Container, "Sprite", "loader", "animated icon")
    local spriteRow = Instance.new("Frame")
    spriteRow.BackgroundTransparency = 1
    spriteRow.Size = UDim2.new(1, 0, 0, 110)
    spriteRow.Parent = content
    JustDesign.MakeSprite(spriteRow, {
        Icon = "sparkles",
        Size = UDim2.fromOffset(80, 80),
        Color = JustDesign.Theme.Palette.Accent
    })
end

do
    local section, content = JustDesign.SectionFrame(Appearance.Container, "Stat Cards", "bar-chart", "metrics")
    local row = Instance.new("Frame")
    row.BackgroundTransparency = 1
    row.Size = UDim2.new(1, 0, 0, 80)
    row.Parent = content
    local l = Instance.new("UIListLayout")
    l.FillDirection = Enum.FillDirection.Horizontal
    l.Padding = UDim.new(0, 6)
    l.Parent = row
    JustDesign.MakeStatCard(row, {
        Label = "FPS",
        Value = "240",
        Delta = "+3 today",
        Size = UDim2.new(0.5, -3, 0, 80)
    })
    JustDesign.MakeStatCard(row, {
        Label = "Ping",
        Value = "32ms",
        Delta = "stable",
        DeltaColor = JustDesign.Theme.Palette.Accent,
        Size = UDim2.new(0.5, -3, 0, 80)
    })
end

do
    local section, content = JustDesign.SectionFrame(Utilities.Container, "Key Value", "list", "metadata")
    JustDesign.MakeKeyValue(content, "Build", "1.2.0")
    JustDesign.MakeKeyValue(content, "Engine", "Roblox Studio")
    JustDesign.MakeKeyValue(content, "Renderer", "EditableImage")
    JustDesign.MakeKeyValue(content, "Icons", tostring(#Icons.List()) .. " lucide")
    JustDesign.MakeKeyValue(content, "Mobile", tostring(JustDesign.IsMobile))
end

do
    local section, content = JustDesign.SectionFrame(Utilities.Container, "Sections", "layers", "grouping")
    JustDesign.MakeLabel(content, {
        Text = "Sections group related controls behind a glass panel with an icon header and optional subtitle. Everything scrolls under a slim accent scrollbar tuned for both mouse and touch.",
        Size = 11
    })
    JustDesign.MakeDivider(content)
    JustDesign.MakeButton(content, {
        Text = "Open Modal",
        Icon = "maximize",
        Size = UDim2.new(1, 0, 0, 32),
        Callback = function()
            local modal = JustDesign.Modal.new({
                Title = "Are you sure?",
                Gui = App.Gui
            })
            modal:SetBody("This modal is glassmorphism styled with a sheen, hairline stroke, and soft drop shadow. Both buttons return to the caller.")
            JustDesign.MakeButton(modal.Body, {
                Text = "Cancel",
                Icon = "x",
                Size = UDim2.new(0.5, -4, 0, 32),
                Callback = function() modal:Hide() end
            })
            JustDesign.MakeButton(modal.Body, {
                Text = "Confirm",
                Icon = "check",
                Color = JustDesign.Theme.Palette.Accent,
                Size = UDim2.new(0.5, -4, 0, 32),
                Callback = function()
                    modal:Hide()
                    App:Notify({ Title = "Confirmed", Text = "Action confirmed.", Icon = "check", IconColor = JustDesign.Theme.Palette.Success })
                end
            })
            modal:Show()
        end
    })
end

buildPaletteIconTab(Appearance.Container)

do
    local section, content = JustDesign.SectionFrame(About.Container, "About Just Design", "info", "the bench")
    JustDesign.MakeLabel(content, {
        Text = "Just Design merges the visual language of fatality.lol, neverlose.cc, and memesense.cc into one coherent, human-feeling library. Every panel is layered glass. Every icon renders live through EditableImage. Every element ships whole, no stubs.",
        Size = 12
    })
    JustDesign.MakeDivider(content)
    JustDesign.MakeKeyValue(content, "Author", "Just Design")
    JustDesign.MakeKeyValue(content, "Version", JustDesign.Version)
    JustDesign.MakeKeyValue(content, "Renderer", "EditableImage")
    JustDesign.MakeKeyValue(content, "Runtime", "Roblox Player")
    JustDesign.MakeKeyValue(content, "Mobile", "input-auto-switch")
end

do
    local section, content = JustDesign.SectionFrame(About.Container, "Credits", "heart", "standing on shoulders")
    JustDesign.MakeLabel(content, {
        Text = "Icons by Lucide (ISC). Glass language inspired by the community. Element architecture is original.",
        Size = 11
    })
    JustDesign.MakeButton(content, {
        Text = "Destroy UI",
        Icon = "power",
        Size = UDim2.new(1, 0, 0, 32),
        Color = JustDesign.Theme.Palette.Danger,
        Callback = function()
            JustDesign:Destroy()
        end
    })
end

return App 
