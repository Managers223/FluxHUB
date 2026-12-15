local ContextActionService = game:GetService("ContextActionService")
local Players            = game:GetService("Players")
local TweenService       = game:GetService("TweenService")
local UserInputService   = game:GetService("UserInputService")
local RunService         = game:GetService("RunService")
local TextService        = game:GetService("TextService")
local StatsService       = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer        = Players.LocalPlayer

local LOGO_URL = "https://raw.githubusercontent.com/Managers223/LOGO/refs/heads/main/Three_Slanted_Bars_Logo.png"

local Icons = {
	crosshairs = "rbxassetid://96677288280405",
	ghost      = "rbxassetid://95400397758754",
	mouse      = "rbxassetid://74350468513068",
	user       = "rbxassetid://97066657594742",
	pallet     = "rbxassetid://83365140694071",
	hammer     = "rbxassetid://118512898552101",
	code       = "rbxassetid://100793810819046",
	save       = "rbxassetid://136566823798983",
	feather    = "rbxassetid://130188814728078",
	crown      = "rbxassetid://73317911385704",
	dagger     = "rbxassetid://133081986539088",
	baby       = "rbxassetid://127135446273067",
	ad         = "rbxassetid://134916447199398",
	axe_battle = "rbxassetid://91285868461583",
	avatar     = "rbxassetid://0",
}

local function rgbf(r, g, b) return Color3.new(r, g, b) end

-- Palette matched to Three_Slanted_Bars_Logo.png:
-- Deep Midnight Navy RGB(1, 19, 55), Electric Cobalt RGB(51, 69, 245), Ice Periwinkle RGB(163..179, 189..200, 252..253)
local Theme = {
	Accent             = Color3.fromRGB(51, 69, 245),
	AccentLight        = Color3.fromRGB(163, 189, 253),
	AccentSoft         = Color3.fromRGB(179, 200, 252),
	NavyDeep           = Color3.fromRGB(1, 19, 55),
	Success            = Color3.fromRGB(52, 211, 153),
	Warning            = Color3.fromRGB(251, 191, 36),
	Error              = Color3.fromRGB(248, 113, 113),
	Text               = Color3.fromRGB(242, 246, 255),
	TextSecondary      = Color3.fromRGB(182, 197, 238),
	TextDisabled       = Color3.fromRGB(115, 133, 182),
	Border             = rgbf(1, 1, 1),
	BorderTransparency = 0.86,
	WindowBg           = Color3.fromRGB(6, 12, 30),
	SidebarBg          = Color3.fromRGB(4, 9, 24),
	TopbarBg           = Color3.fromRGB(9, 17, 42),
	ContentBg          = Color3.fromRGB(7, 14, 34),
	GroupBoxBg         = Color3.fromRGB(11, 21, 50),
	FrameInactive      = Color3.fromRGB(16, 29, 66),
	FrameActive        = Color3.fromRGB(29, 48, 106),
	Button             = Color3.fromRGB(18, 32, 72),
	ButtonHovered      = Color3.fromRGB(30, 50, 108),
	ButtonActive       = Color3.fromRGB(44, 68, 138),
	SwitchOff          = Color3.fromRGB(24, 40, 84),
	Font               = Enum.Font.BuilderSans,
	FontBold           = Enum.Font.BuilderSansMedium,
	TextSize           = 13,
}

local function New(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then o[k] = v end
	end
	for _, c in ipairs(children or {}) do
		c.Parent = o
		if c:IsA("UIGradient") and o:IsA("GuiObject") and c.Color ~= ColorSequence.new(Color3.new(1, 1, 1)) then
			o.BackgroundColor3 = Color3.new(1, 1, 1)
		end
	end
	if props and props.Parent then o.Parent = props.Parent end
	return o
end

local function Corner(r)
	return New("UICorner", { CornerRadius = UDim.new(0, r or 10) })
end

local function Stroke(color, trans, thickness)
	return New("UIStroke", {
		Color = color or Theme.Border,
		Transparency = trans or Theme.BorderTransparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Thickness = thickness or 1,
	})
end

local function GlassStroke(topTrans, midTrans, botTrans, thickness)
	local st = Stroke(Color3.fromRGB(220, 232, 255), 0, thickness or 1)
	New("UIGradient", {
		Rotation = 45,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, topTrans or 0.74),
			NumberSequenceKeypoint.new(0.48, midTrans or 0.91),
			NumberSequenceKeypoint.new(1, botTrans or 0.80),
		}),
		Parent = st,
	})
	return st
end

local function GlassSheen(topCol, botCol, rotation)
	return New("UIGradient", {
		Rotation = rotation or 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, topCol or Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(1, botCol or Color3.fromRGB(175, 195, 245)),
		}),
	})
end

local function TopHighlight(parent, inset, trans, zindex)
	return New("Frame", {
		Name = "TopHighlight",
		Size = UDim2.new(1, -(inset or 44), 0, 1),
		Position = UDim2.fromOffset((inset or 44) / 2, 0),
		BackgroundColor3 = Color3.fromRGB(240, 247, 255),
		BackgroundTransparency = trans or 0.68,
		BorderSizePixel = 0,
		ZIndex = zindex or 5,
		Parent = parent,
	}, {
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.22, 0),
				NumberSequenceKeypoint.new(0.78, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
end

-- Clean single soft ambient shadow (no stepped multi-line rings)
local function AddSoftShadow(parent, cornerRadius, baseZ, pad, trans)
	local r = cornerRadius or 20
	local p = pad or 12
	return New("Frame", {
		Name = "SoftShadow",
		Size = UDim2.new(1, p, 1, p),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 3),
		BackgroundColor3 = Color3.fromRGB(1, 5, 16),
		BackgroundTransparency = trans or 0.84,
		BorderSizePixel = 0,
		ZIndex = baseZ or 0,
		Parent = parent,
	}, { Corner(r + math.floor(p / 2)) })
end

-- Liquid Glass Orbiting Light: 2 fused outer layers (crisp glossy rim + soft overlapping bloom, zero gap)
local function AttachOrbitLight(parent, cornerRadius, baseZ, orbitList)
	local r = cornerRadius or 22

	local liquidPrismColors = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), -- pure glossy white catchlight
		ColorSequenceKeypoint.new(0.14, Color3.fromRGB(224, 246, 255)), -- crystal ice white
		ColorSequenceKeypoint.new(0.28, Color3.fromRGB(168, 214, 255)), -- prism cyan-periwinkle
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(163, 189, 253)), -- delicate opal lavender
		ColorSequenceKeypoint.new(0.62, Color3.fromRGB(179, 200, 252)), -- soft rose quartz
		ColorSequenceKeypoint.new(0.78, Color3.fromRGB(150, 185, 255)), -- prism aqua
		ColorSequenceKeypoint.new(0.90, Color3.fromRGB(238, 247, 255)), -- pearl white
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)), -- opposing white catchlight
	})

	-- Layer 2: Soft outer halo bloom sharing the exact same radius (no double-line gap)
	local bloomFrame = New("Frame", {
		Name = "OrbitGlassBloom",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = baseZ,
		Parent = parent,
	})
	local bloomCorner = Corner(r)
	bloomCorner.Parent = bloomFrame
	local bloomStroke = Stroke(Color3.new(1, 1, 1), 0, 4.0)
	bloomStroke.Parent = bloomFrame
	local bloomGrad = New("UIGradient", {
		Color = liquidPrismColors,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 0.68),
			NumberSequenceKeypoint.new(0.18, 0.78),
			NumberSequenceKeypoint.new(0.36, 0.92),
			NumberSequenceKeypoint.new(0.50, 0.96),
			NumberSequenceKeypoint.new(0.64, 0.92),
			NumberSequenceKeypoint.new(0.82, 0.80),
			NumberSequenceKeypoint.new(1.00, 0.70),
		}),
		Parent = bloomStroke,
	})

	-- Layer 1: Shiny liquid-glass white/prism edge directly on the border
	local ringFrame = New("Frame", {
		Name = "OrbitGlassRim",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = baseZ + 1,
		Parent = parent,
	})
	local ringCorner = Corner(r)
	ringCorner.Parent = ringFrame
	local ringStroke = Stroke(Color3.new(1, 1, 1), 0, 1.5)
	ringStroke.Parent = ringFrame
	local ringGrad = New("UIGradient", {
		Color = liquidPrismColors,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0.00, 0.00),
			NumberSequenceKeypoint.new(0.14, 0.10),
			NumberSequenceKeypoint.new(0.30, 0.36),
			NumberSequenceKeypoint.new(0.50, 0.72),
			NumberSequenceKeypoint.new(0.70, 0.38),
			NumberSequenceKeypoint.new(0.86, 0.12),
			NumberSequenceKeypoint.new(1.00, 0.04),
		}),
		Parent = ringStroke,
	})

	table.insert(orbitList, { grad = bloomGrad, host = parent })
	table.insert(orbitList, { grad = ringGrad, host = parent })

	return {
		SetRadius = function(newR, duration, style)
			local cr = UDim.new(0, newR)
			if duration and duration > 0 then
				local info = TweenInfo.new(duration, style or Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				TweenService:Create(ringCorner, info, { CornerRadius = cr }):Play()
				TweenService:Create(bloomCorner, info, { CornerRadius = cr }):Play()
			else
				ringCorner.CornerRadius = cr
				bloomCorner.CornerRadius = cr
			end
		end,
	}
end

-- Async cache for exact Three_Slanted_Bars_Logo.png in executors (falls back cleanly to vector in Studio)
local CachedLogoAsset = nil
local StudioLogoAsset = nil
local LogoFetchStarted = false
local LogoWaiters = {}

local function ResolveLogoImage(callback)
    -- Optional uploaded Roblox image asset; otherwise use the built-in vector logo.
    local asset = CachedLogoAsset or StudioLogoAsset
    if asset then
        asset = tostring(asset)
        if asset:match("^%d+$") then asset = "rbxassetid://" .. asset end
        callback(asset)
    end
end

-- Logo Widget: instant CanvasGroup-clipped slanted bars (works offline/Studio) + auto PNG swap in executors
local function BuildLogo(parent, size, zindex, props)
	props = props or {}
	local cr = props.CornerRadius or math.floor(size * 0.28 + 0.5)

	local tile = New("Frame", {
		Name = props.Name or "FluxLogoTile",
		Size = UDim2.fromOffset(size, size),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		Position = props.Position or UDim2.fromOffset(0, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = zindex,
		Parent = parent,
	}, {
		Corner(cr),
		Stroke(Color3.fromRGB(235, 244, 255), 0.30, 1),
		New("UIGradient", {
			Rotation = 45,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(179, 200, 252)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 189, 253)),
			}),
		}),
	})

	-- CanvasGroup clips rotated parallelogram bars properly even on Roblox engine
	local S = math.floor(size * 0.64 + 0.5)
	local iconBox = New("Frame", {
		Size = UDim2.fromOffset(S, S),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -1, 0.5, 0),
		BackgroundTransparency = 1,
		ZIndex = zindex + 1,
		Parent = tile,
	})

    -- Simple non-clipped fallback; exact artwork requires a Roblox image asset.
    for i, length in ipairs({0.76, 0.58, 0.32}) do
        New("Frame", {
            Size = UDim2.fromScale(length, 0.18),
            Position = UDim2.fromScale(0.12, 0.12 + (i - 1) * 0.30),
            Rotation = -12,
            BackgroundColor3 = i == 2 and Theme.Accent or Theme.NavyDeep,
            BorderSizePixel = 0,
            ZIndex = zindex + 2,
            Parent = iconBox,
        })
    end

	-- Upgrade seamlessly to the exact GitHub PNG when running in an executor
	local img = New("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		ZIndex = zindex + 4,
		Parent = tile,
	}, { Corner(cr) })

	ResolveLogoImage(function(uri)
		if img.Parent then
			img.Image = uri
			img.Visible = true
            if img.IsLoaded then iconBox.Visible = false else
                img:GetPropertyChangedSignal("IsLoaded"):Connect(function()
                    if img.IsLoaded then iconBox.Visible = false end
                end)
            end
		end
	end)

	return tile
end

local function Tween(obj, t, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(
		t or 0.25,
		style or Enum.EasingStyle.Quint,
		dir or Enum.EasingDirection.Out
	), props)
	tw:Play()
	return tw
end

local function Label(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Theme.Font
	props.TextSize = props.TextSize or Theme.TextSize
	props.TextColor3 = props.TextColor3 or Theme.Text
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return New("TextLabel", props)
end

local function Icon(id, size, color, props)
	props = props or {}
	props.BackgroundTransparency = 1
	props.Image = id or ""
	props.ImageColor3 = color or Theme.AccentLight
	props.Size = UDim2.fromOffset(size, size)
	props.ScaleType = Enum.ScaleType.Fit
	return New("ImageLabel", props)
end

local function MeasureText(text, size, font)
	local ok, bounds = pcall(function()
		return TextService:GetTextSize(text, size or Theme.TextSize, font or Theme.Font, Vector2.new(1000, 100))
	end)
	return ok and bounds or Vector2.new(#tostring(text) * (size or 13) * 0.55, size or 13)
end

local function PressScale(btn, scaleTo)
	scaleTo = scaleTo or 0.95
	local us = btn:FindFirstChildOfClass("UIScale")
	if not us then
		us = New("UIScale", { Scale = 1, Parent = btn })
	end
	btn.MouseButton1Down:Connect(function()
		Tween(us, 0.09, { Scale = scaleTo }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	end)
	btn.MouseButton1Up:Connect(function()
		Tween(us, 0.24, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	btn.MouseLeave:Connect(function()
		if us.Scale ~= 1 then
			Tween(us, 0.2, { Scale = 1 }, Enum.EasingStyle.Quint)
		end
	end)
end

local function GetParentGui()
    return LocalPlayer:WaitForChild("PlayerGui")
end

---------------------------------------------------------------------------
-- 120Hz Smooth Inertial Scroll + Auto-Fading Apple Scrollbar
---------------------------------------------------------------------------
local function BindSmoothScroll(sf, parentSf, conns)
    sf.Active = true
    sf.ScrollingDirection = Enum.ScrollingDirection.Y
    sf.ScrollingEnabled = true
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Theme.AccentLight
    sf.ScrollBarImageTransparency = 0.45
end

---------------------------------------------------------------------------
-- Library
---------------------------------------------------------------------------
local Library = { Flags = {}, Icons = Icons, Theme = Theme, ToggleKey = Enum.KeyCode.Insert }
Library.__index = Library

local ActiveNotifier = nil
function Library:Notify(opts)
	if ActiveNotifier then
		return ActiveNotifier(opts)
	end
end

function Library:CreateWindow(cfg)
	cfg = cfg or {}
	CachedLogoAsset = cfg.LogoAsset
	StudioLogoAsset = cfg.LogoImage
	local Window = { Tabs = {}, CurrentTab = nil, Minimized = false, Hidden = false }
	local connections = {}
	local popups = {}
	local orbitGrads = {}

	local function trackConn(c)
		table.insert(connections, c)
		return c
	end

	local function closeAllPopovers(except)
		for _, p in ipairs(popups) do
			if p ~= except and p.isOpen() then
				p.close()
			end
		end
	end

	local gui = New("ScreenGui", {
		Name = "FluxHubUI",
		DisplayOrder = 100,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})
	Window.Gui = gui

	local WIN_W, WIN_H = 732, 518
	local SIDE_W, TOP_H = 182, 58
	local WIN_RADIUS = 26

	-- Outer root (unclipped so soft shadow & 2 liquid-glass orbiting rim layers render cleanly)
	local main = New("Frame", {
		Name = "Main",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(WIN_W, WIN_H),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 2,
		Parent = gui,
	})
	Window.Main = main
	Window._fullSize = UDim2.fromOffset(WIN_W, WIN_H)
	Window._fullPos = main.Position

	local function fitScale()
        local v = gui.AbsoluteSize
        if v.X <= 0 or v.Y <= 0 then return 1 end
        return math.min(1, (v.X - 16) / WIN_W, (v.Y - 24) / WIN_H)
    end
    local mainScale = New("UIScale", { Scale = fitScale(), Parent = main })
    trackConn(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        mainScale.Scale = fitScale()
        main.Position = UDim2.fromScale(0.5, 0.5)
        Window._fullPos = main.Position
    end))
	AddSoftShadow(main, WIN_RADIUS, 1, 14, 0.84)
	AttachOrbitLight(main, WIN_RADIUS, 21, orbitGrads)

	local shell = New("Frame", {
		Name = "GlassShell",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.WindowBg,
		BackgroundTransparency = 0.36,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = main,
	}, {
		Corner(WIN_RADIUS),
		GlassSheen(Color3.fromRGB(49, 66, 126), Color3.fromRGB(1, 19, 55), 115),
	})
	TopHighlight(shell, 56, 0.48, 20)

	-- Soft Liquid Glass corner sheen inside shell
	New("Frame", {
		Name = "AmbientRefraction",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(205, 224, 255),
		BackgroundTransparency = 0.93,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = shell,
	}, {
		Corner(WIN_RADIUS),
		New("UIGradient", {
			Rotation = 135,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.30),
				NumberSequenceKeypoint.new(0.42, 0.92),
				NumberSequenceKeypoint.new(1, 0.74),
			}),
		}),
	})

	local function ClippedGlassPanel(x, y, w, h, ox, oy, ew, eh, bgCol, trans, sheenTop, sheenBot, z)
		local clip = New("Frame", {
			Size = UDim2.fromOffset(w, h),
			Position = UDim2.fromOffset(x, y),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = shell,
		})
		New("Frame", {
			Size = UDim2.fromOffset(w + ew, h + eh),
			Position = UDim2.fromOffset(ox, oy),
			BackgroundColor3 = bgCol,
			BackgroundTransparency = trans,
			BorderSizePixel = 0,
			ZIndex = z,
			Parent = clip,
		}, {
			Corner(WIN_RADIUS),
			GlassSheen(sheenTop, sheenBot, 95),
		})
		return clip
	end

	-----------------------------------------------------------------------
	-- Dynamic Island (only 2 clean outside orbiting lines + Hover Telemetry)
	-----------------------------------------------------------------------
	local ISLAND_W, ISLAND_H = 264, 44
	local ISLAND_HOV_W, ISLAND_HOV_H = 356, 78
	local ISLAND_EXP_W, ISLAND_EXP_H = 356, 76
	local ISLAND_RADIUS = 22

	local island = New("TextButton", {
		Name = "DynamicIsland",
		Size = UDim2.fromOffset(ISLAND_W, ISLAND_H),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		ClipsDescendants = false,
		Text = "",
		Visible = false,
		ZIndex = 200,
		Parent = gui,
	})
	Window.Island = island

	local islandScale = New("UIScale", { Scale = 1, Parent = island })
	-- Keep ONLY 2 outer smooth orbiting light lines around Dynamic Island (no extra shadow rings!)
	local islandOrbit = AttachOrbitLight(island, ISLAND_RADIUS, 206, orbitGrads)

	local islandShell = New("Frame", {
		Name = "IslandGlassShell",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(4, 10, 26),
		BackgroundTransparency = 0.06,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 200,
		Parent = island,
	}, {
		Corner(ISLAND_RADIUS),
		GlassSheen(Color3.fromRGB(20, 38, 86), Color3.fromRGB(4, 10, 24), 95),
	})
	local islandShellCorner = islandShell:FindFirstChildOfClass("UICorner")
	TopHighlight(islandShell, 44, 0.66, 205)

	-- 1. Compact Island view (short logo + short title + live dot + equalizer)
	local islandCompact = New("Frame", {
		Name = "CompactContent",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 201,
		Parent = islandShell,
	})

	BuildLogo(islandCompact, 24, 202, {
		Name = "IslandLogo",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		CornerRadius = 7,
	})

	local shortTitle = cfg.ShortTitle or string.split(cfg.Title or "Flux Hub", " ")[1] or "Flux"
	local profileImages = {}
	local function islandProfile(parent, size, position, z)
		local image = New("ImageLabel", {
			Name = "PlayerProfile", Size = UDim2.fromOffset(size, size),
			Position = position, AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Theme.FrameActive, Image = "", ZIndex = z,
			Parent = parent,
		}, { Corner(size / 2), Stroke(Theme.AccentLight, 0.55) })
		table.insert(profileImages, image)
		return image
	end
	islandProfile(islandCompact, 28, UDim2.new(0, 42, 0.5, 0), 203)
	Label({ Text = LocalPlayer.DisplayName, Font = Theme.FontBold, TextSize = 13,
		Size = UDim2.fromOffset(128, 16), Position = UDim2.fromOffset(78, 6),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 203, Parent = islandCompact })
	Label({ Text = "@" .. LocalPlayer.Name, TextSize = 10, TextColor3 = Theme.TextSecondary,
		Size = UDim2.fromOffset(128, 14), Position = UDim2.fromOffset(78, 23),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 203, Parent = islandCompact })

	local barsHold = New("Frame", {
		Size = UDim2.fromOffset(40, 22),
		Position = UDim2.new(1, -52, 0.5, -11),
		BackgroundTransparency = 1,
		ZIndex = 201,
		Parent = islandCompact,
	})
	local musicBars = {}
	local barW, barGap = 4, 4
	local barSeeds = { 0.3, 1.3, 2.5, 0.9, 2.0 }
	for i = 1, #barSeeds do
		local bar = New("Frame", {
			Name = "MusicBar" .. i,
			Size = UDim2.fromOffset(barW, 5),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, (i - 1) * (barW + barGap), 0.5, 0),
			BackgroundColor3 = (i % 2 == 0) and Theme.AccentLight or Theme.Accent,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 202,
			Parent = barsHold,
		}, { Corner(2) })
		musicBars[i] = bar
	end

	-- 2. Hover Telemetry view inside Dynamic Island (Date + Current Game + FPS + Ping)
	local islandHover = New("Frame", {
		Name = "HoverTelemetryContent",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 203,
		Parent = islandShell,
	})

	islandProfile(islandHover, 30, UDim2.fromOffset(14, 24), 204)
	task.spawn(function()
		for attempt = 1, 4 do
			local ok, uri, ready = pcall(function()
				return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
			end)
			if ok and uri and ready then
				for _, image in ipairs(profileImages) do
					if image.Parent then image.Image = uri end
				end
				break
			end
			task.wait(1)
		end
	end)

	local resolvedGameName = "Roblox Game"

	local hoverTitleLbl = Label({
		Text = LocalPlayer.DisplayName,
		Font = Theme.FontBold,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -158, 0, 16),
		Position = UDim2.fromOffset(50, 11),
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClipsDescendants = true,
		ZIndex = 204,
		Parent = islandHover,
	})
	local hoverDateLbl = Label({
		Text = os.date("%b %d, %Y"),
		Font = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.AccentLight,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.fromOffset(96, 16),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 9),
		ZIndex = 204,
		Parent = islandHover,
	})
	local hoverSubLbl = Label({
		Text = "@" .. LocalPlayer.Name,
		Font = Theme.Font,
		TextSize = 10,
		TextColor3 = Theme.TextDisabled,
		Size = UDim2.new(1, -66, 0, 12),
		Position = UDim2.fromOffset(50, 27),
		ZIndex = 204,
		Parent = islandHover,
	})

	local function makeStatPill(xPos, dotColor, initialText)
		local pill = New("Frame", {
			Size = UDim2.fromOffset(92, 22),
			Position = UDim2.fromOffset(xPos, 45),
			BackgroundColor3 = Theme.FrameInactive,
			BackgroundTransparency = 0.28,
			ZIndex = 204,
			Parent = islandHover,
		}, { Corner(11), Stroke(Theme.AccentLight, 0.80) })
		local dot = New("Frame", {
			Size = UDim2.fromOffset(6, 6),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 9, 0.5, 0),
			BackgroundColor3 = dotColor,
			BorderSizePixel = 0,
			ZIndex = 205,
			Parent = pill,
		}, { Corner(3) })
		local txt = Label({
			Text = initialText,
			Font = Theme.FontBold,
			TextSize = 11,
			TextColor3 = Theme.Text,
			Size = UDim2.new(1, -22, 1, 0),
			Position = UDim2.fromOffset(20, 0),
			ZIndex = 205,
			Parent = pill,
		})
		return pill, txt, dot
	end

	local _, fpsValLbl, fpsDot = makeStatPill(14, Theme.Success, "60 FPS")
	local _, pingValLbl, pingDot = makeStatPill(114, Theme.AccentLight, "0 ms")

	local gameChip = New("Frame", {
		Size = UDim2.fromOffset(128, 22),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 45),
		BackgroundColor3 = Theme.FrameInactive,
		BackgroundTransparency = 0.28,
		ZIndex = 204,
		Parent = islandHover,
	}, { Corner(11), Stroke(Theme.AccentLight, 0.80) })
	local gameChipLbl = Label({
		Text = resolvedGameName,
		Font = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.TextSecondary,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -14, 1, 0),
		Position = UDim2.fromOffset(7, 0),
		ClipsDescendants = true,
		ZIndex = 205,
		Parent = gameChip,
	})

	-- Live Activity notification content inside expanded Dynamic Island
	local islandNotify = New("Frame", {
		Name = "LiveActivityContent",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 203,
		Parent = islandShell,
	})
	local islandBadge = New("Frame", {
		Size = UDim2.fromOffset(36, 36),
		Position = UDim2.fromOffset(15, 19),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.78,
		ZIndex = 204,
		Parent = islandNotify,
	}, { Corner(12), Stroke(Theme.Accent, 0.50) })
	local islandBadgeGlyph = Label({
		Text = "i",
		Font = Theme.FontBold,
		TextSize = 15,
		TextColor3 = Theme.AccentLight,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 205,
		Parent = islandBadge,
	})
	local islandNTitle = Label({
		Text = "",
		Font = Theme.FontBold,
		TextSize = 13,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -98, 0, 17),
		Position = UDim2.fromOffset(62, 17),
		ClipsDescendants = true,
		ZIndex = 204,
		Parent = islandNotify,
	})
	local islandNDesc = Label({
		Text = "",
		Font = Theme.Font,
		TextSize = 12,
		TextColor3 = Theme.TextSecondary,
		Size = UDim2.new(1, -98, 0, 16),
		Position = UDim2.fromOffset(62, 36),
		ClipsDescendants = true,
		ZIndex = 204,
		Parent = islandNotify,
	})
	local islandProgressTrack = New("Frame", {
		Size = UDim2.new(1, -56, 0, 2),
		Position = UDim2.new(0, 28, 1, -6),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.90,
		BorderSizePixel = 0,
		ZIndex = 204,
		Parent = islandNotify,
	}, { Corner(2) })
	local islandProgressFill = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		ZIndex = 205,
		Parent = islandProgressTrack,
	}, { Corner(2) })

	local islandDismissBtn = New("TextButton", {
		Size = UDim2.fromOffset(22, 22),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -15, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.90,
		AutoButtonColor = false,
		Text = "×",
		Font = Theme.FontBold,
		TextSize = 14,
		TextColor3 = Theme.TextSecondary,
		ZIndex = 206,
		Parent = islandNotify,
	}, { Corner(11) })

	-- Unified render loop: smooth orbiting glass light + live FPS/Ping when Dynamic Island is hovered
	local orbitAngle = 0
	local fpsAccum, fpsFrames, smoothedFps = 0, 0, 60
	local pingAccum = 0
	local isHoveringIsland = false
	local islandExpanded = false
	local islandNotifyToken = 0

	local function getPingMs()
		local ok, val = pcall(function()
			return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
		end)
		if ok and type(val) == "number" then
			return math.max(0, math.floor(val + 0.5))
		end
		local ok2, val2 = pcall(function()
			return LocalPlayer:GetNetworkPing() * 1000
		end)
		if ok2 and type(val2) == "number" then
			return math.max(0, math.floor(val2 + 0.5))
		end
		return 0
	end

	local function refreshHoverStats()
		hoverTitleLbl.Text = LocalPlayer.DisplayName
		hoverDateLbl.Text = os.date("%b %d, %Y")
		gameChipLbl.Text = resolvedGameName
		local fpsInt = math.max(1, math.floor(smoothedFps + 0.5))
		fpsValLbl.Text = tostring(fpsInt) .. " FPS"
		fpsDot.BackgroundColor3 = (fpsInt >= 50) and Theme.Success or ((fpsInt >= 30) and Theme.Warning or Theme.Error)
		local p = getPingMs()
		pingValLbl.Text = tostring(p) .. " ms"
		pingDot.BackgroundColor3 = (p <= 90) and Theme.AccentLight or ((p <= 160) and Theme.Warning or Theme.Error)
	end

	task.spawn(function()
		if game.PlaceId and game.PlaceId ~= 0 then
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfoAsync(game.PlaceId)
			end)
			if ok and info and info.Name and info.Name ~= "" then
				resolvedGameName = info.Name
			else
				resolvedGameName = "Place " .. tostring(game.PlaceId)
			end
		else
			resolvedGameName = "Studio Preview"
		end
		if isHoveringIsland then
			refreshHoverStats()
		end
	end)

	trackConn(RunService.RenderStepped:Connect(function(dt)
		orbitAngle = (orbitAngle + dt * 12) % 360
		for _, entry in ipairs(orbitGrads) do
			if entry.host.Visible and entry.grad.Parent then
				entry.grad.Rotation = orbitAngle
			end
		end

		if island.Visible and isHoveringIsland and not islandExpanded then
			fpsAccum += dt
			fpsFrames += 1
			pingAccum += dt
			if fpsAccum >= 0.25 then
				smoothedFps = fpsFrames / fpsAccum
				fpsAccum = 0
				fpsFrames = 0
				refreshHoverStats()
			elseif pingAccum >= 0.5 then
				pingAccum = 0
				refreshHoverStats()
			end
		end
	end))

	local barPhase = 0
	local barConn = nil
	local function startBars()
		if barConn then return end
		barConn = trackConn(RunService.RenderStepped:Connect(function(dt)
			if not island.Parent then
				if barConn then barConn:Disconnect(); barConn = nil end
				return
			end
			if not island.Visible or not islandCompact.Visible then return end
			barPhase += dt * 5.8
			for i, bar in ipairs(musicBars) do
				local phase = barPhase * (0.82 + i * 0.075) + barSeeds[i]
				local wave = (math.sin(phase) + math.sin(phase * 1.7 + barSeeds[i])) * 0.25 + 0.5
				local height = 4 + math.clamp(wave, 0, 1) * 15
				bar.Size = UDim2.fromOffset(barW, height)
			end
		end))
	end
	local function stopBars()
		if barConn then
			barConn:Disconnect()
			barConn = nil
		end
	end

	local function setIslandCompactImmediate()
		isHoveringIsland = false
		islandExpanded = false
		islandNotify.Visible = false
		islandHover.Visible = false
		islandCompact.Visible = true
		island.Size = UDim2.fromOffset(ISLAND_W, ISLAND_H)
		islandShellCorner.CornerRadius = UDim.new(0, ISLAND_RADIUS)
		islandOrbit.SetRadius(ISLAND_RADIUS, 0)
	end

	local function collapseIslandNotify(instant)
		islandNotifyToken += 1
		islandExpanded = false
		islandNotify.Visible = false
		if isHoveringIsland then
			islandCompact.Visible = false
			islandHover.Visible = true
			refreshHoverStats()
			Tween(island, 0.34, { Size = UDim2.fromOffset(ISLAND_HOV_W, ISLAND_HOV_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Tween(islandShellCorner, 0.34, { CornerRadius = UDim.new(0, 24) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			islandOrbit.SetRadius(24, 0.34)
			return
		end
		islandHover.Visible = false
		islandCompact.Visible = true
		if instant then
			island.Size = UDim2.fromOffset(ISLAND_W, ISLAND_H)
			islandShellCorner.CornerRadius = UDim.new(0, ISLAND_RADIUS)
			islandOrbit.SetRadius(ISLAND_RADIUS, 0)
		else
			Tween(island, 0.34, { Size = UDim2.fromOffset(ISLAND_W, ISLAND_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Tween(islandShellCorner, 0.34, { CornerRadius = UDim.new(0, ISLAND_RADIUS) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			islandOrbit.SetRadius(ISLAND_RADIUS, 0.34)
		end
	end

	islandDismissBtn.Activated:Connect(function()
		collapseIslandNotify(false)
	end)

	island.MouseEnter:Connect(function()
		if not island.Visible or islandExpanded then return end
		isHoveringIsland = true
		fpsAccum, fpsFrames, pingAccum = 0, 0, 0
		refreshHoverStats()
		islandCompact.Visible = false
		islandHover.Visible = true
		Tween(island, 0.32, { Size = UDim2.fromOffset(ISLAND_HOV_W, ISLAND_HOV_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Tween(islandShellCorner, 0.32, { CornerRadius = UDim.new(0, 24) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		islandOrbit.SetRadius(24, 0.32)
	end)

	island.MouseLeave:Connect(function()
		if not isHoveringIsland then return end
		isHoveringIsland = false
		if not islandExpanded then
			islandHover.Visible = false
			islandCompact.Visible = true
			Tween(island, 0.30, { Size = UDim2.fromOffset(ISLAND_W, ISLAND_H) }, Enum.EasingStyle.Quint)
			Tween(islandShellCorner, 0.30, { CornerRadius = UDim.new(0, ISLAND_RADIUS) }, Enum.EasingStyle.Quint)
			islandOrbit.SetRadius(ISLAND_RADIUS, 0.30, Enum.EasingStyle.Quint)
		end
	end)
	PressScale(island, 0.97)

	-----------------------------------------------------------------------
	-- Apple Glass Notification Stack
	-----------------------------------------------------------------------
	local toastContainer = New("Frame", {
		Name = "ToastStack",
		Size = UDim2.fromOffset(342, 400),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		BackgroundTransparency = 1,
		ZIndex = 210,
		Parent = gui,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local function repositionToastStack()
		if Window.Minimized and island.Visible then
			local h = islandExpanded and ISLAND_EXP_H or (isHoveringIsland and ISLAND_HOV_H or ISLAND_H)
			Tween(toastContainer, 0.28, { Position = UDim2.new(0.5, 0, 0, 12 + h + 10) }, Enum.EasingStyle.Quint)
		else
			Tween(toastContainer, 0.28, { Position = UDim2.new(0.5, 0, 0, 14) }, Enum.EasingStyle.Quint)
		end
	end

	local typeColors = {
		Info    = { color = Theme.AccentLight, glyph = "i" },
		Success = { color = Theme.Success,     glyph = "✓" },
		Warning = { color = Theme.Warning,     glyph = "!" },
		Error   = { color = Theme.Error,       glyph = "×" },
	}
	local toastSeq = 0

	function Window:Notify(opts, maybeDesc, maybeDur)
		if type(opts) == "string" then
			opts = { Title = opts, Description = maybeDesc, Duration = maybeDur }
		end
		opts = opts or {}
		local titleText = opts.Title or "Notification"
		local descText = opts.Description or opts.Content or opts.Text or ""
		local duration = opts.Duration or 3.5
		local kind = typeColors[opts.Type] or typeColors.Info

		if Window.Minimized and island.Visible and not islandExpanded then
			islandExpanded = true
			islandNotifyToken += 1
			local myToken = islandNotifyToken

			islandCompact.Visible = false
			islandHover.Visible = false
			islandNotify.Visible = true
			islandBadge.BackgroundColor3 = kind.color
			islandBadgeGlyph.Text = kind.glyph
			islandBadgeGlyph.TextColor3 = kind.color
			local bStroke = islandBadge:FindFirstChildOfClass("UIStroke")
			if bStroke then bStroke.Color = kind.color end

			islandNTitle.Text = titleText
			islandNDesc.Text = (descText ~= "") and descText or "Tap to restore window"
			islandProgressFill.BackgroundColor3 = kind.color
			islandProgressFill.Size = UDim2.fromScale(1, 1)

			Tween(island, 0.36, { Size = UDim2.fromOffset(ISLAND_EXP_W, ISLAND_EXP_H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			Tween(islandShellCorner, 0.36, { CornerRadius = UDim.new(0, 26) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			islandOrbit.SetRadius(26, 0.36)
			Tween(islandProgressFill, duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
			repositionToastStack()

			task.delay(duration, function()
				if islandNotifyToken == myToken and islandExpanded then
					collapseIslandNotify(false)
					repositionToastStack()
				end
			end)
			return
		end

		repositionToastStack()
		toastSeq += 1

		local hasDesc = descText ~= ""
		local cardH = hasDesc and 64 or 46

		local wrap = New("Frame", {
			Name = "ToastWrap",
			Size = UDim2.fromOffset(342, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			LayoutOrder = toastSeq,
			ZIndex = 211,
			Parent = toastContainer,
		})

		local toast = New("TextButton", {
			Name = "AppleToast",
			Size = UDim2.fromOffset(342, cardH),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			BackgroundColor3 = Color3.fromRGB(7, 15, 36),
			BackgroundTransparency = 0.08,
			AutoButtonColor = false,
			ClipsDescendants = true,
			Text = "",
			ZIndex = 212,
			Parent = wrap,
		}, {
			Corner(20),
			GlassStroke(0.58, 0.88, 0.72, 1.1),
			GlassSheen(Color3.fromRGB(20, 36, 82), Color3.fromRGB(5, 11, 28), 95),
		})
		local toastShadow = AddSoftShadow(wrap, 20, 210, 10, 0.85)
		TopHighlight(toast, 44, 0.70, 216)

		local tScale = New("UIScale", { Scale = 0.88, Parent = toast })

		local badge = New("Frame", {
			Size = UDim2.fromOffset(28, 28),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 14, 0.5, -1),
			BackgroundColor3 = kind.color,
			BackgroundTransparency = 0.80,
			ZIndex = 213,
			Parent = toast,
		}, { Corner(14), Stroke(kind.color, 0.50) })
		Label({
			Text = kind.glyph,
			Font = Theme.FontBold,
			TextSize = 13,
			TextColor3 = kind.color,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 214,
			Parent = badge,
		})

		Label({
			Text = titleText,
			Font = Theme.FontBold,
			TextSize = 13,
			TextColor3 = Theme.Text,
			Size = UDim2.new(1, -84, 0, 17),
			Position = UDim2.fromOffset(52, hasDesc and 12 or 14),
			ClipsDescendants = true,
			ZIndex = 213,
			Parent = toast,
		})
		if hasDesc then
			Label({
				Text = descText,
				Font = Theme.Font,
				TextSize = 12,
				TextColor3 = Theme.TextSecondary,
				Size = UDim2.new(1, -84, 0, 16),
				Position = UDim2.fromOffset(52, 31),
				ClipsDescendants = true,
				ZIndex = 213,
				Parent = toast,
			})
		end

		local closeX = Label({
			Text = "×",
			Font = Theme.FontBold,
			TextSize = 14,
			TextColor3 = Theme.TextDisabled,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromOffset(20, 20),
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -14, 0.5, 0),
			ZIndex = 213,
			Parent = toast,
		})

		local barTrack = New("Frame", {
			Size = UDim2.new(1, -48, 0, 2),
			Position = UDim2.new(0, 24, 1, -5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.92,
			BorderSizePixel = 0,
			ZIndex = 213,
			Parent = toast,
		}, { Corner(2) })
		local barFill = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = kind.color,
			BorderSizePixel = 0,
			ZIndex = 214,
			Parent = barTrack,
		}, { Corner(2) })

		Tween(wrap, 0.28, { Size = UDim2.fromOffset(342, cardH) }, Enum.EasingStyle.Quint)
		Tween(toast, 0.34, { Position = UDim2.new(0.5, 0, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Tween(tScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Tween(barFill, duration, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)

		local dismissed = false
		local function dismiss()
			if dismissed then return end
			dismissed = true
			Tween(toastShadow, 0.18, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint)
			Tween(tScale, 0.2, { Scale = 0.88 }, Enum.EasingStyle.Quint)
			Tween(toast, 0.22, { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, -10) }, Enum.EasingStyle.Quint)
			Tween(wrap, 0.24, { Size = UDim2.fromOffset(342, 0) }, Enum.EasingStyle.Quint)
			task.delay(0.25, function()
				if wrap.Parent then wrap:Destroy() end
			end)
		end

		toast.MouseEnter:Connect(function()
			closeX.TextColor3 = Theme.Text
		end)
		toast.MouseLeave:Connect(function()
			closeX.TextColor3 = Theme.TextDisabled
		end)
		toast.Activated:Connect(dismiss)

		task.delay(duration, dismiss)
		return { Dismiss = dismiss }
	end
	ActiveNotifier = function(opts)
		return Window:Notify(opts)
	end

	-----------------------------------------------------------------------
	-- Center-to-Center Morph Streak (Window <-> Dynamic Island)
	-----------------------------------------------------------------------
	local streak = New("Frame", {
		Name = "MorphStreak",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromRGB(6, 13, 32),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 190,
		Parent = gui,
	}, {
		Corner(WIN_RADIUS),
		GlassStroke(0.55, 0.85, 0.70, 1.2),
	})
	local streakCorner = streak:FindFirstChildOfClass("UICorner")
	local streakOrbit = AttachOrbitLight(streak, WIN_RADIUS, 191, orbitGrads)

	local zoomed = false
	local morphing = false
	local function morphToIsland()
		if Window.Minimized or morphing then return end
		morphing = true
		closeAllPopovers()
		Window.Minimized = true
		Window._fullPos = main.Position
		Window._fullSize = main.Size

		local ap = main.AbsolutePosition
		local as = main.AbsoluteSize
		local centerMain = Vector2.new(ap.X + as.X / 2, ap.Y + as.Y / 2)
		local viewSize = gui.AbsoluteSize
		local targetCenter = Vector2.new(viewSize.X / 2, 12 + ISLAND_H / 2)

		streakCorner.CornerRadius = UDim.new(0, WIN_RADIUS)
		streakOrbit.SetRadius(WIN_RADIUS, 0)
		streak.Size = UDim2.fromOffset(as.X, as.Y)
		streak.Position = UDim2.fromOffset(centerMain.X, centerMain.Y)
		streak.BackgroundTransparency = 0.12
		streak.Visible = true

		main.Visible = false
		Tween(streak, 0.42, {
			Size = UDim2.fromOffset(ISLAND_W, ISLAND_H),
			Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y),
			BackgroundTransparency = 0.06,
		}, Enum.EasingStyle.Quint)
		Tween(streakCorner, 0.42, { CornerRadius = UDim.new(0, ISLAND_RADIUS) }, Enum.EasingStyle.Quint)
		streakOrbit.SetRadius(ISLAND_RADIUS, 0.42, Enum.EasingStyle.Quint)

		task.delay(0.39, function()
			streak.Visible = false
			setIslandCompactImmediate()
			island.Visible = true
			startBars()
			repositionToastStack()
			islandScale.Scale = 0.82
			Tween(islandScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			morphing = false
		end)
	end

	local function morphFromIsland()
		if not Window.Minimized or morphing then return end
		morphing = true
		local ip = island.AbsolutePosition
		local isz = island.AbsoluteSize
		local curR = islandShellCorner.CornerRadius.Offset
		setIslandCompactImmediate()
		Window.Minimized = false
		Window.Hidden = false
		stopBars()
		island.Visible = false
		repositionToastStack()

		local centerIsland = Vector2.new(ip.X + isz.X / 2, ip.Y + isz.Y / 2)
		local targetPos = Window._fullPos or UDim2.new(0.5, 0, 0.5, 0)
		local targetSize = Window._fullSize or UDim2.fromOffset(WIN_W, WIN_H)
		local viewSize = gui.AbsoluteSize
		local targetScale = math.min(fitScale(), zoomed and 1.07 or 1)
		local targetCenterX = targetPos.X.Scale * viewSize.X + targetPos.X.Offset
		local targetCenterY = targetPos.Y.Scale * viewSize.Y + targetPos.Y.Offset

		streakCorner.CornerRadius = UDim.new(0, curR)
		streakOrbit.SetRadius(curR, 0)
		streak.Size = UDim2.fromOffset(isz.X, isz.Y)
		streak.Position = UDim2.fromOffset(centerIsland.X, centerIsland.Y)
		streak.BackgroundTransparency = 0.06
		streak.Visible = true

		Tween(streak, 0.44, {
			Size = UDim2.fromOffset(targetSize.X.Offset * targetScale, targetSize.Y.Offset * targetScale),
			Position = UDim2.fromOffset(targetCenterX, targetCenterY),
			BackgroundTransparency = 0.22,
		}, Enum.EasingStyle.Quint)
		Tween(streakCorner, 0.44, { CornerRadius = UDim.new(0, WIN_RADIUS) }, Enum.EasingStyle.Quint)
		streakOrbit.SetRadius(WIN_RADIUS, 0.44, Enum.EasingStyle.Quint)

		task.delay(0.26, function()
			main.Position = targetPos
			main.Size = targetSize
			mainScale.Scale = fitScale() * 0.90
			main.Visible = true
			Tween(mainScale, 0.34, { Scale = targetScale }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end)
		task.delay(0.46, function()
			streak.Visible = false
			morphing = false
		end)
	end

	Window.Minimize = morphToIsland
	Window.Restore = morphFromIsland

	island.Activated:Connect(function()
		morphFromIsland()
	end)

	-----------------------------------------------------------------------
	-- Smooth-Corner Clipped Sidebar + Topbar + Content Backdrop
	-----------------------------------------------------------------------
	local sidebar = ClippedGlassPanel(
		0, 0, SIDE_W, WIN_H,
		0, 0, 24, 0,
		Theme.SidebarBg, 0.48,
		Color3.fromRGB(16, 28, 66), Color3.fromRGB(4, 9, 24),
		3
	)
	local topbar = ClippedGlassPanel(
		SIDE_W + 1, 0, WIN_W - SIDE_W - 1, TOP_H,
		-24, 0, 24, 24,
		Theme.TopbarBg, 0.55,
		Color3.fromRGB(22, 38, 88), Color3.fromRGB(8, 16, 40),
		4
	)
	ClippedGlassPanel(
		SIDE_W + 1, TOP_H + 1, WIN_W - SIDE_W - 1, WIN_H - TOP_H - 1,
		-24, -24, 24, 24,
		Theme.ContentBg, 0.62,
		Color3.fromRGB(12, 22, 54), Color3.fromRGB(4, 10, 26),
		3
	)

	-- Tapered 1px glass hairlines
	New("Frame", {
		Size = UDim2.fromOffset(1, WIN_H),
		Position = UDim2.fromOffset(SIDE_W, 0),
		BackgroundColor3 = Theme.AccentLight,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = shell,
	}, {
		New("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.08, 0),
				NumberSequenceKeypoint.new(0.92, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})

	New("Frame", {
		Size = UDim2.fromOffset(WIN_W - SIDE_W - 1, 1),
		Position = UDim2.fromOffset(SIDE_W + 1, TOP_H),
		BackgroundColor3 = Theme.AccentLight,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 12,
		Parent = shell,
	}, {
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.92, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})

	-- macOS Traffic Light Controls
	local trafficGroup = New("Frame", {
		Name = "TrafficLights",
		Size = UDim2.fromOffset(60, 16),
		Position = UDim2.fromOffset(18, 16),
		BackgroundTransparency = 1,
		ZIndex = 16,
		Parent = sidebar,
	})

	local function makeTrafficDot(xPos, baseCol, hoverCol, glyphText, glyphCol, onClick)
		local dot = New("TextButton", {
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.fromOffset(xPos, 2),
			BackgroundColor3 = baseCol,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 17,
			Parent = trafficGroup,
		}, { Corner(6), Stroke(Color3.new(0, 0, 0), 0.72) })
		PressScale(dot, 0.82)
		local g = Label({
			Text = glyphText,
			TextSize = 10,
			Font = Theme.FontBold,
			TextColor3 = glyphCol,
			TextTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 18,
			Parent = dot,
		})
		dot.MouseEnter:Connect(function()
			Tween(g, 0.12, { TextTransparency = 0 })
			Tween(dot, 0.12, { BackgroundColor3 = hoverCol })
		end)
		dot.MouseLeave:Connect(function()
			Tween(g, 0.12, { TextTransparency = 1 })
			Tween(dot, 0.12, { BackgroundColor3 = baseCol })
		end)
		dot.Activated:Connect(onClick)
		return dot
	end

	local hintedHide = false
	makeTrafficDot(0, Color3.fromRGB(255, 95, 87), Color3.fromRGB(255, 118, 110), "×", Color3.fromRGB(115, 18, 14), function()
		closeAllPopovers()
		Window.Hidden = true
		Tween(mainScale, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quint)
		task.delay(0.18, function()
			main.Visible = false
			mainScale.Scale = 1
		end)
		if not hintedHide then
			hintedHide = true
			Window:Notify({
				Title = "Window Hidden",
				Description = "Press " .. Library.ToggleKey.Name .. " anytime to reopen",
				Type = "Info",
				Duration = 3,
			})
		end
	end)

	makeTrafficDot(20, Color3.fromRGB(254, 188, 46), Color3.fromRGB(255, 208, 84), "−", Color3.fromRGB(115, 70, 0), function()
		if not morphing then morphToIsland() end
	end)

	makeTrafficDot(40, Color3.fromRGB(40, 200, 64), Color3.fromRGB(72, 224, 94), "+", Color3.fromRGB(12, 78, 22), function()
		zoomed = not zoomed
		local centered = UDim2.new(0.5, 0, 0.5, 0)
		Window._fullPos = centered
		Tween(main, 0.34, { Position = centered }, Enum.EasingStyle.Quint)
		Tween(mainScale, 0.34, { Scale = math.min(fitScale(), zoomed and 1.07 or 1) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)

	-- Sidebar Brand Title
	local titleText = cfg.Title or "Flux Hub"
	Label({
		Text = titleText,
		Font = Theme.FontBold,
		TextSize = 19,
		TextColor3 = Theme.Text,
		Size = UDim2.fromOffset(SIDE_W - 34, 26),
		Position = UDim2.fromOffset(18, 40),
		ClipsDescendants = true,
		ZIndex = 10,
		Parent = sidebar,
	})

	local tabList = New("ScrollingFrame", {
		Name = "TabList",
		Size = UDim2.fromOffset(SIDE_W - 18, WIN_H - 138),
		Position = UDim2.fromOffset(9, 74),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 6,
		Parent = sidebar,
	}, {
		New("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }),
		New("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }),
	})
	-- Wheel navigation is scoped to the sidebar tab viewport.
	tabList.ScrollingEnabled = true
	tabList.Active = true
	local tabScrollTween
	local lastTabWheel = -math.huge
	local function revealTab(tab)
		if not tab or not tab.Button then return end
		local y = (tab.Button.AbsolutePosition.Y - tabList.AbsolutePosition.Y) / math.max(mainScale.Scale, 0.01) + tabList.CanvasPosition.Y
		local h = tab.Button.AbsoluteSize.Y / math.max(mainScale.Scale, 0.01)
		local view = tabList.AbsoluteWindowSize.Y
		local target = math.clamp(y - (view - h) / 2, 0, math.max(0, tabList.AbsoluteCanvasSize.Y - view))
		if tabScrollTween then tabScrollTween:Cancel() end
		tabScrollTween = Tween(tabList, 0.30, { CanvasPosition = Vector2.new(0, target) }, Enum.EasingStyle.Quint)
	end
	-- Frosted User Profile Footer Card
	New("Frame", {
		Size = UDim2.fromOffset(SIDE_W - 28, 1),
		Position = UDim2.fromOffset(14, WIN_H - 60),
		BackgroundColor3 = Theme.AccentLight,
		BackgroundTransparency = 0.90,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = sidebar,
	}, {
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	local profileCard = New("Frame", {
		Size = UDim2.fromOffset(SIDE_W - 22, 42),
		Position = UDim2.fromOffset(11, WIN_H - 52),
		BackgroundColor3 = Theme.FrameInactive,
		BackgroundTransparency = 0.45,
		ZIndex = 6,
		Parent = sidebar,
	}, { Corner(13), GlassStroke(0.76, 0.94, 0.84) })

	local av = New("ImageLabel", {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Theme.FrameActive,
		Image = cfg.Avatar or Icons.avatar,
		ZIndex = 7,
		Parent = profileCard,
	}, { Corner(14), Stroke(Theme.AccentLight, 0.65) })
	if (cfg.Avatar or Icons.avatar) == "rbxassetid://0" then
		task.spawn(function()
			pcall(function()
				av.Image = Players:GetUserThumbnailAsync(
					LocalPlayer.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size48x48
				)
			end)
		end)
	end

	Label({
		Text = cfg.User or LocalPlayer.Name,
		Font = Theme.FontBold,
		TextSize = 12,
		TextColor3 = Theme.Text,
		Size = UDim2.new(1, -46, 0, 15),
		Position = UDim2.fromOffset(42, 6),
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = profileCard,
	})

	local statusRow = New("Frame", {
		Size = UDim2.new(1, -46, 0, 14),
		Position = UDim2.fromOffset(42, 22),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = profileCard,
	}, {
		New("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	New("Frame", {
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = Theme.Success,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		ZIndex = 8,
		Parent = statusRow,
	}, { Corner(3) })
	Label({
		Text = "Limited",
		Font = Theme.Font,
		TextSize = 11,
		TextColor3 = Theme.AccentLight,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 14),
		LayoutOrder = 2,
		ZIndex = 8,
		Parent = statusRow,
	})

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	-----------------------------------------------------------------------
	-- Topbar: Drag Handle + Save Pill + Segmented Control + Top-Right Logo
	-----------------------------------------------------------------------
	-- Reliable topbar + sidebar header drag button (sits behind topbar buttons/controls)
	local headerDrag = New("TextButton", {
		Name = "HeaderDragZone",
		Size = UDim2.new(1, 0, 0, TOP_H),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Active = true,
		Text = "",
		ZIndex = 8,
		Parent = shell,
	})

	do
		local activeInput, startPointer, startCenter
		local function stopDrag()
			activeInput = nil
			Window._fullPos = main.Position
		end
		trackConn(headerDrag.InputBegan:Connect(function(input)
			if activeInput or morphing or Window.Minimized then return end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
			activeInput = input
			startPointer = Vector2.new(input.Position.X, input.Position.Y)
			startCenter = main.AbsolutePosition + main.AbsoluteSize / 2
			closeAllPopovers()
		end))
		trackConn(UserInputService.InputChanged:Connect(function(input)
			if not activeInput then return end
			if not main.Visible or morphing then stopDrag(); return end
			local mouse = activeInput.UserInputType == Enum.UserInputType.MouseButton1
			if mouse and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
			if not mouse and input ~= activeInput then return end
			local center = startCenter + Vector2.new(input.Position.X, input.Position.Y) - startPointer
			local view, half = gui.AbsoluteSize, main.AbsoluteSize / 2
			local x = math.clamp(center.X, math.min(half.X, view.X / 2), math.max(view.X - half.X, view.X / 2))
			local y = math.clamp(center.Y, math.min(half.Y, view.Y / 2), math.max(view.Y - half.Y, view.Y / 2))
			main.Position = UDim2.fromOffset(x, y)
			Window._fullPos = main.Position
		end))
		trackConn(UserInputService.InputEnded:Connect(function(input)
			if input == activeInput then stopDrag() end
		end))
		trackConn(UserInputService.WindowFocusReleased:Connect(stopDrag))
	end

	local saveBtn = New("TextButton", {
		Size = UDim2.fromOffset(92, 32),
		Position = UDim2.fromOffset(SIDE_W + 17, 13),
		BackgroundColor3 = Theme.Button,
		BackgroundTransparency = 0.24,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 12,
		Parent = shell,
	}, { Corner(10), GlassStroke(0.72, 0.92, 0.82) })
	PressScale(saveBtn, 0.94)
	local saveIcon = Icon(Icons.save, 13, Theme.TextSecondary, { Position = UDim2.fromOffset(18, 9), ZIndex = 13, Parent = saveBtn })
	local saveTxt = Label({
		Text = "Save",
		Font = Theme.FontBold,
		TextSize = 12,
		TextColor3 = Theme.TextSecondary,
		Size = UDim2.fromOffset(48, 32),
		Position = UDim2.fromOffset(37, 0),
		ZIndex = 13,
		Parent = saveBtn,
	})
	local savingFlash = false
	saveBtn.MouseEnter:Connect(function()
		if savingFlash then return end
		Tween(saveBtn, 0.16, { BackgroundColor3 = Theme.ButtonHovered, BackgroundTransparency = 0.10 })
		Tween(saveTxt, 0.16, { TextColor3 = Theme.Text })
		Tween(saveIcon, 0.16, { ImageColor3 = Theme.Text })
	end)
	saveBtn.MouseLeave:Connect(function()
		if savingFlash then return end
		Tween(saveBtn, 0.16, { BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.24 })
		Tween(saveTxt, 0.16, { TextColor3 = Theme.TextSecondary })
		Tween(saveIcon, 0.16, { ImageColor3 = Theme.TextSecondary })
	end)
	saveBtn.Activated:Connect(function()
		if cfg.OnSave then cfg.OnSave(Library.Flags) end
		savingFlash = true
		saveTxt.Text = "Saved"
		Tween(saveBtn, 0.18, { BackgroundColor3 = Theme.Success, BackgroundTransparency = 0.78 })
		Tween(saveTxt, 0.18, { TextColor3 = Theme.Success })
		Tween(saveIcon, 0.18, { ImageColor3 = Theme.Success })
		task.delay(1.1, function()
			savingFlash = false
			if not saveBtn.Parent then return end
			saveTxt.Text = "Save"
			Tween(saveBtn, 0.22, { BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.24 })
			Tween(saveTxt, 0.22, { TextColor3 = Theme.TextSecondary })
			Tween(saveIcon, 0.22, { ImageColor3 = Theme.TextSecondary })
		end)
	end)

	-- Three-Slanted-Bars Logo clearly placed on Top-Right corner of normal GUI
	local topLogo = BuildLogo(shell, 40, 32, {
		Name = "TopRightLogo",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 11),
		CornerRadius = 11,
	})
	local topLogoScale = New("UIScale", { Scale = 1, Parent = topLogo })
	local topLogoHit = New("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 38,
		Parent = topLogo,
	})
	topLogoHit.MouseEnter:Connect(function()
		Tween(topLogoScale, 0.20, { Scale = 1.07 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end)
	topLogoHit.MouseLeave:Connect(function()
		Tween(topLogoScale, 0.20, { Scale = 1 }, Enum.EasingStyle.Quint)
	end)
	topLogoHit.Activated:Connect(function()
		if not morphing then morphToIsland() end
	end)

	local SEG_MAX_W = WIN_W - SIDE_W - 190
	local subHolder = New("Frame", {
		Size = UDim2.fromOffset(SEG_MAX_W, 32),
		Position = UDim2.fromOffset(SIDE_W + 121, 13),
		BackgroundTransparency = 1,
		ZIndex = 12,
		Parent = shell,
	})

	local pageHolder = New("Frame", {
		Size = UDim2.fromOffset(WIN_W - SIDE_W - 32, WIN_H - TOP_H - 28),
		Position = UDim2.fromOffset(SIDE_W + 17, TOP_H + 14),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = shell,
	})
	local fade = New("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		ZIndex = 5,
		Parent = pageHolder,
	})
	local pageScale = New("UIScale", { Scale = 1, Parent = fade })

	-- Smooth directional transition (vertical on Tab switch, horizontal on Subtab switch)
	local function animatePage(dx, dy)
		dx = dx or 0
		dy = dy or 12
		fade.GroupTransparency = 0.78
		fade.Position = UDim2.fromOffset(dx, dy)
		pageScale.Scale = 0.985
		Tween(fade, 0.42, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
		Tween(pageScale, 0.42, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	end
	Window.Animate = animatePage

	trackConn(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == Enum.KeyCode.Escape then
			closeAllPopovers()
			return
		end
		if input.KeyCode == Library.ToggleKey then
			if morphing then return end
			if Window.Minimized then
				morphFromIsland()
			elseif main.Visible then
				morphToIsland()
			else
				Window.Hidden = false
				main.Visible = true
				mainScale.Scale = fitScale() * 0.92
				Tween(mainScale, 0.28, { Scale = math.min(fitScale(), zoomed and 1.07 or 1) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
	end))

	-----------------------------------------------------------------------
	-- Categories & Tabs
	-----------------------------------------------------------------------
	function Window:AddCategory(name)
		if order > 0 then
			New("Frame", {
				Size = UDim2.new(1, 0, 0, 8),
				BackgroundTransparency = 1,
				LayoutOrder = nextOrder(),
				Parent = tabList,
			})
		end
		local t = Label({
			Text = string.upper(name),
			Font = Theme.FontBold,
			TextSize = 10,
			TextColor3 = Theme.TextDisabled,
			TextTransparency = 0.12,
			Size = UDim2.new(1, 0, 0, 18),
			LayoutOrder = nextOrder(),
			ZIndex = 6,
			Parent = tabList,
		})
		New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = t })
	end

	function Window:AddTab(name, icon)
		local Tab = { Subtabs = {}, Current = nil, _tabIndex = #Window.Tabs + 1 }

		local btn = New("TextButton", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = nextOrder(),
			ZIndex = 7,
			Parent = tabList,
		}, { Corner(10) })
		local activeStroke = Stroke(Theme.AccentLight, 1, 1)
		activeStroke.Parent = btn
		PressScale(btn, 0.96)

		local accentPill = New("Frame", {
			Size = UDim2.fromOffset(3, 6),
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			BackgroundColor3 = Theme.AccentLight,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = btn,
		}, { Corner(2) })

		local ic = Icon(icon or "", 14, Theme.TextSecondary, {
			Position = UDim2.fromOffset(12, 9),
			ZIndex = 8,
			Parent = btn,
		})
		local lbl = Label({
			Text = name,
			Font = Theme.Font,
			TextSize = 13,
			TextColor3 = Theme.TextSecondary,
			Size = UDim2.new(1, -42, 1, 0),
			Position = UDim2.fromOffset(34, 0),
			ZIndex = 8,
			Parent = btn,
		})

		local subBar = New("Frame", {
			Size = UDim2.fromOffset(180, 32),
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			BackgroundColor3 = Color3.fromRGB(4, 9, 24),
			BackgroundTransparency = 0.30,
			Visible = false,
			ZIndex = 12,
			Parent = subHolder,
		}, {
			Corner(11),
			GlassStroke(0.72, 0.92, 0.82),
		})
		local segPill = New("Frame", {
			Name = "ActiveSegmentPill",
			Size = UDim2.new(1, -6, 1, -6),
			Position = UDim2.fromOffset(3, 3),
			BackgroundColor3 = Theme.FrameActive,
			BackgroundTransparency = 0.10,
			Visible = false,
			ZIndex = 13,
			Parent = subBar,
		}, {
			Corner(8),
			GlassStroke(0.62, 0.88, 0.78),
			GlassSheen(Color3.fromRGB(56, 84, 178), Color3.fromRGB(28, 46, 104), 90),
		})
		local segBtns = New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 14,
			Parent = subBar,
		})

		Tab.Button, Tab.SubBar = btn, subBar
		Tab._icon, Tab._label, Tab._stroke, Tab._pill = ic, lbl, activeStroke, accentPill

		local function layoutSubs()
			local n = #Tab.Subtabs
			subBar.Visible = n > 0 and Window.CurrentTab == Tab
			if n == 0 then return end
			local barW = math.clamp(n * 102, 130, SEG_MAX_W)
			subBar.Size = UDim2.fromOffset(barW, 32)
			for i, s in ipairs(Tab.Subtabs) do
				s.Button.Size = UDim2.new(1 / n, 0, 1, 0)
				s.Button.Position = UDim2.new((i - 1) / n, 0, 0, 0)
				if Tab.Current == s then
					segPill.Visible = true
					segPill.Size = UDim2.new(1 / n, -6, 1, -6)
					segPill.Position = UDim2.new((i - 1) / n, 3, 0, 3)
				end
			end
		end

		btn.MouseEnter:Connect(function()
			if Window.CurrentTab ~= Tab then
				btn.BackgroundColor3 = Theme.AccentLight
				Tween(btn, 0.16, { BackgroundTransparency = 0.93 })
				Tween(lbl, 0.16, { TextColor3 = Theme.Text })
				Tween(ic, 0.16, { ImageColor3 = Theme.Text })
			end
		end)
		btn.MouseLeave:Connect(function()
			if Window.CurrentTab ~= Tab then
				Tween(btn, 0.18, { BackgroundTransparency = 1 })
				Tween(lbl, 0.18, { TextColor3 = Theme.TextSecondary })
				Tween(ic, 0.18, { ImageColor3 = Theme.TextSecondary })
			end
		end)

		function Tab:Select()
			if Window.CurrentTab == Tab then return end
			closeAllPopovers()
			local prevIdx = Window.CurrentTab and Window.CurrentTab._tabIndex or 0
			local dirY = (Tab._tabIndex >= prevIdx) and 30 or -30

			for _, t in ipairs(Window.Tabs) do
				Tween(t.Button, 0.24, { BackgroundTransparency = 1 })
				Tween(t._stroke, 0.24, { Transparency = 1 })
				Tween(t._label, 0.24, { TextColor3 = Theme.TextSecondary })
				Tween(t._icon, 0.24, { ImageColor3 = Theme.TextSecondary })
				Tween(t._pill, 0.20, { Size = UDim2.fromOffset(3, 6), BackgroundTransparency = 1 })
				t.SubBar.Visible = false
				for _, s in ipairs(t.Subtabs) do
					s.Page.Visible = false
				end
			end
			Window.CurrentTab = Tab
			task.defer(function() if tabList.Parent and Window.CurrentTab == Tab then revealTab(Tab) end end)
			btn.BackgroundColor3 = Theme.Accent
			Tween(btn, 0.26, { BackgroundTransparency = 0.74 })
			Tween(activeStroke, 0.26, { Transparency = 0.56 })
			Tween(lbl, 0.26, { TextColor3 = Theme.Text })
			Tween(ic, 0.26, { ImageColor3 = Theme.AccentLight })
			Tween(accentPill, 0.30, { Size = UDim2.fromOffset(3, 18), BackgroundTransparency = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

			layoutSubs()
			if Tab.Current then
				Tab.Current.Page.Visible = true
				animatePage(0, dirY)
			elseif Tab.Subtabs[1] then
				Tab.Subtabs[1]:Select(true, dirY)
			else
				animatePage(0, dirY)
			end
		end
		btn.Activated:Connect(function() Tab:Select() end)

		function Tab:AddSubtab(sname)
			local Sub = {}
			local idx = #Tab.Subtabs + 1
			local sb = New("TextButton", {
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = sname,
				Font = Theme.FontBold,
				TextSize = 12,
				TextColor3 = Theme.TextDisabled,
				ZIndex = 15,
				Parent = segBtns,
			})
			PressScale(sb, 0.95)

			local page = New("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Visible = false,
				ZIndex = 5,
				Parent = fade,
			})

			local COL_W = 252
			local COL_H = WIN_H - TOP_H - 28
			local function column(x)
				local sf = New("ScrollingFrame", {
					Size = UDim2.fromOffset(COL_W, COL_H),
					Position = UDim2.fromOffset(x, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 0,
					CanvasSize = UDim2.new(),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ZIndex = 5,
					Parent = page,
				}, {
					New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
				})
				BindSmoothScroll(sf, nil, connections)
				return sf
			end
			Sub.Left, Sub.Right = column(0), column(COL_W + 14)
			Sub.Button, Sub.Page = sb, page

			sb.MouseEnter:Connect(function()
				if Tab.Current ~= Sub then
					Tween(sb, 0.14, { TextColor3 = Theme.TextSecondary })
				end
			end)
			sb.MouseLeave:Connect(function()
				if Tab.Current ~= Sub then
					Tween(sb, 0.14, { TextColor3 = Theme.TextDisabled })
				end
			end)

			function Sub:Select(fromTabSwitch, tabDirY)
				closeAllPopovers()
				local n = math.max(#Tab.Subtabs, 1)
				local oldIndex = Tab.Current and (table.find(Tab.Subtabs, Tab.Current) or 1) or 1
				local myIndex = table.find(Tab.Subtabs, Sub) or idx
				for _, s in ipairs(Tab.Subtabs) do
					s.Page.Visible = false
					Tween(s.Button, 0.20, { TextColor3 = Theme.TextDisabled })
				end
				Tab.Current = Sub
				page.Visible = true
				Tween(sb, 0.22, { TextColor3 = Theme.Text })

				segPill.Visible = true
				Tween(segPill, 0.28, {
					Size = UDim2.new(1 / n, -6, 1, -6),
					Position = UDim2.new((myIndex - 1) / n, 3, 0, 3),
				}, Enum.EasingStyle.Quint)

				if fromTabSwitch then
					animatePage(0, tabDirY or 16)
				else
					local dirX = (myIndex >= oldIndex) and 22 or -22
					animatePage(dirX, 0)
				end
			end
			sb.Activated:Connect(function() Sub:Select() end)

			-------------------------------------------------------------------
			-- Smooth Frosted Navy Group Card
			-------------------------------------------------------------------
			function Sub:AddGroup(gname, gicon, side, height)
				local col = (side == "Right") and Sub.Right or Sub.Left
				local G = {}
				local holder = New("Frame", {
					Size = UDim2.fromOffset(COL_W, height or COL_H),
					BackgroundTransparency = 1,
					LayoutOrder = #col:GetChildren(),
					ZIndex = 6,
					Parent = col,
				})
				local tx = 6
				if gicon then
					Icon(gicon, 12, Theme.AccentLight, {
						Position = UDim2.fromOffset(6, 3),
						ImageTransparency = 0.12,
						ZIndex = 7,
						Parent = holder,
					})
					tx = 23
				end
				Label({
					Text = gname,
					Font = Theme.FontBold,
					TextSize = 12,
					TextColor3 = Theme.TextSecondary,
					Size = UDim2.fromOffset(215, 18),
					Position = UDim2.fromOffset(tx, 0),
					ZIndex = 7,
					Parent = holder,
				})
				local box = New("Frame", {
					Size = UDim2.new(1, 0, 1, -22),
					Position = UDim2.fromOffset(0, 22),
					BackgroundColor3 = Theme.GroupBoxBg,
					BackgroundTransparency = 0.20,
					ClipsDescendants = true,
					BorderSizePixel = 0,
					ZIndex = 6,
					Parent = holder,
				}, {
					Corner(14),
					GlassStroke(0.72, 0.92, 0.82),
					GlassSheen(Color3.fromRGB(22, 38, 86), Color3.fromRGB(9, 18, 44), 95),
				})
				TopHighlight(box, 28, 0.74, 8)

				local list = New("ScrollingFrame", {
					Size = UDim2.new(1, -20, 1, -8),
					Position = UDim2.fromOffset(10, 4),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 0,
					CanvasSize = UDim2.new(),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ZIndex = 7,
					Parent = box,
				}, {
					New("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }),
					New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2) }),
				})
				if UserInputService.TouchEnabled then
                    list.ScrollingEnabled = true
                    local layout = list:FindFirstChildOfClass("UIListLayout")
                    local function resizeGroup()
                        holder.Size = UDim2.fromOffset(COL_W, math.max(height or 0, layout.AbsoluteContentSize.Y / math.max(mainScale.Scale, 0.01) + 48))
                    end
                    trackConn(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeGroup))
                    task.defer(resizeGroup)
                else
                    BindSmoothScroll(list, col, connections)
                end

				local n = 0
				local function row(h)
					n += 1
					return New("Frame", {
						Size = UDim2.new(1, 0, 0, h),
						BackgroundTransparency = 1,
						LayoutOrder = n,
						ZIndex = 8,
						Parent = list,
					})
				end
				local function flag(f, v)
					if f then Library.Flags[f] = v end
				end

				function G:AddCheckbox(o)
					o = type(o) == "string" and { Name = o } or o
					local state = o.Default or false
					local r = row(UserInputService.TouchEnabled and 34 or 26)

					local hit = New("TextButton", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Text = "",
						ZIndex = 8,
						Parent = r,
					})

					local lbl = Label({
						Text = o.Name,
						TextSize = 13,
						Size = UDim2.new(1, -46, 1, 0),
						TextColor3 = state and Theme.Text or Theme.TextSecondary,
						ZIndex = 9,
						Parent = r,
					})
					if o.Icon then
						local tw = MeasureText(o.Name, 13, Theme.Font).X
						Icon(o.Icon, 12, state and Theme.AccentLight or Theme.TextDisabled, {
							Position = UDim2.fromOffset(math.min(tw + 6, 165), 5),
							ZIndex = 9,
							Parent = r,
						})
					end

					local sw = New("Frame", {
						Size = UDim2.fromOffset(38, 22),
						Position = UDim2.new(1, -38, 0.5, -11),
						BackgroundColor3 = state and Theme.Accent or Theme.SwitchOff,
						ZIndex = 9,
						Parent = r,
					}, { Corner(11) })
					local swStroke = Stroke(state and Theme.AccentLight or Color3.new(1, 1, 1), state and 0.55 or 0.86)
					swStroke.Parent = sw

					local knob = New("Frame", {
						Size = UDim2.fromOffset(18, 18),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, state and 27 or 11, 0.5, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						ZIndex = 10,
						Parent = sw,
					}, { Corner(9), Stroke(Color3.new(0, 0, 0), 0.82) })

					local obj = {}
					function obj:Set(v)
						state = v
						Tween(sw, 0.24, {
							BackgroundColor3 = v and Theme.Accent or Theme.SwitchOff,
						}, Enum.EasingStyle.Quint)
						Tween(swStroke, 0.24, {
							Color = v and Theme.AccentLight or Color3.new(1, 1, 1),
							Transparency = v and 0.52 or 0.86,
						}, Enum.EasingStyle.Quint)
						knob.Size = UDim2.fromOffset(21, 18)
						Tween(knob, 0.28, {
							Position = UDim2.new(0, v and 27 or 11, 0.5, 0),
							Size = UDim2.fromOffset(18, 18),
						}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
						Tween(lbl, 0.20, { TextColor3 = v and Theme.Text or Theme.TextSecondary })
						flag(o.Flag, v)
						if o.Callback then task.spawn(o.Callback, v) end
					end
					function obj:Get() return state end

					hit.Activated:Connect(function() obj:Set(not state) end)
					hit.MouseEnter:Connect(function()
						if not state then Tween(lbl, 0.14, { TextColor3 = Theme.Text }) end
					end)
					hit.MouseLeave:Connect(function()
						if not state then Tween(lbl, 0.14, { TextColor3 = Theme.TextSecondary }) end
					end)
					flag(o.Flag, state)
					return obj
				end

				function G:AddSlider(o)
					local min, max = o.Min or 0, o.Max or 100
					local val = math.clamp(o.Default or min, min, max)
					local suffix = o.Suffix or ""
					local r = row(UserInputService.TouchEnabled and 34 or 26)

					Label({
						Text = o.Name,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.new(1, -138, 1, 0),
						ClipsDescendants = true,
						ZIndex = 9,
						Parent = r,
					})

					local valBadge = New("Frame", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(38, 18),
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						BackgroundColor3 = Theme.FrameInactive,
						BackgroundTransparency = 0.20,
						ZIndex = 9,
						Parent = r,
					}, {
						Corner(8),
						Stroke(Theme.AccentLight, 0.84),
						New("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }),
					})
					local vt = Label({
						Text = "",
						Font = Theme.FontBold,
						TextSize = 11,
						TextColor3 = Theme.Text,
						TextXAlignment = Enum.TextXAlignment.Center,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.fromOffset(0, 18),
						ZIndex = 10,
						Parent = valBadge,
					})

					local hitBar = New("TextButton", {
						Size = UDim2.fromOffset(74, 18),
						Position = UDim2.new(1, -128, 0.5, -9),
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Text = "",
						ZIndex = 9,
						Parent = r,
					})
					local bar = New("Frame", {
						Size = UDim2.new(1, 0, 0, 6),
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						BackgroundColor3 = Theme.SwitchOff,
						BorderSizePixel = 0,
						ZIndex = 9,
						Parent = hitBar,
					}, { Corner(3), Stroke(Color3.new(1, 1, 1), 0.90) })

					local fill = New("Frame", {
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 0,
						ZIndex = 10,
						Parent = bar,
					}, {
						Corner(3),
						New("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Theme.Accent),
								ColorSequenceKeypoint.new(1, Theme.AccentLight),
							}),
						}),
					})
					local grab = New("Frame", {
						Size = UDim2.fromOffset(14, 14),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						BackgroundColor3 = Color3.new(1, 1, 1),
						ZIndex = 11,
						Parent = bar,
					}, { Corner(7), Stroke(Color3.new(0, 0, 0), 0.78) })

					local obj = {}
					function obj:Set(v, instant)
						v = math.clamp(v, min, max)
						if not o.Decimals then
							v = math.floor(v + 0.5)
						else
							v = math.floor(v * 10 ^ o.Decimals + 0.5) / 10 ^ o.Decimals
						end
						val = v
						local denom = (max - min)
						local p = (denom ~= 0) and ((v - min) / denom) or 0
						local t = instant and 0 or 0.12
						Tween(fill, t, { Size = UDim2.new(p, 0, 1, 0) }, Enum.EasingStyle.Quint)
						Tween(grab, t, { Position = UDim2.new(p, 0, 0.5, 0) }, Enum.EasingStyle.Quint)
						vt.Text = tostring(v) .. suffix
						flag(o.Flag, v)
						if o.Callback then task.spawn(o.Callback, v) end
					end
					function obj:Get() return val end

					local sliding = false
					local function update(x)
						local w = math.max(bar.AbsoluteSize.X, 1)
						obj:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / w, 0, 1))
					end
					hitBar.MouseEnter:Connect(function()
						Tween(grab, 0.16, { Size = UDim2.fromOffset(16, 16) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end)
					hitBar.MouseLeave:Connect(function()
						if not sliding then
							Tween(grab, 0.16, { Size = UDim2.fromOffset(14, 14) }, Enum.EasingStyle.Quint)
						end
					end)
					hitBar.InputBegan:Connect(function(i)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
							sliding = true
							Tween(grab, 0.14, { Size = UDim2.fromOffset(17, 17) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
							update(i.Position.X)
						end
					end)
					trackConn(UserInputService.InputEnded:Connect(function(i)
						if sliding and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
							sliding = false
							Tween(grab, 0.16, { Size = UDim2.fromOffset(14, 14) }, Enum.EasingStyle.Quint)
						end
					end))
					trackConn(UserInputService.InputChanged:Connect(function(i)
						if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
							update(i.Position.X)
						end
					end))
					obj:Set(val, true)
					return obj
				end

				function G:AddDropdown(o)
					local items = o.Items or {}
					local sel = o.Default or items[1]
					local r = row(UserInputService.TouchEnabled and 36 or 28)
					r.ZIndex = 8

					Label({
						Text = o.Name,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.new(1, -128, 1, 0),
						ClipsDescendants = true,
						ZIndex = 9,
						Parent = r,
					})
					local box = New("TextButton", {
						Size = UDim2.fromOffset(122, 22),
						Position = UDim2.new(1, -122, 0.5, -11),
						BackgroundColor3 = Theme.FrameInactive,
						BackgroundTransparency = 0.20,
						AutoButtonColor = false,
						Text = "",
						ZIndex = 9,
						Parent = r,
					}, { Corner(8), GlassStroke(0.74, 0.92, 0.84) })
					PressScale(box, 0.96)

					local pv = Label({
						Text = tostring(sel or ""),
						TextSize = 12,
						TextColor3 = Theme.Text,
						ClipsDescendants = true,
						Size = UDim2.new(1, -24, 1, 0),
						Position = UDim2.fromOffset(9, 0),
						ZIndex = 10,
						Parent = box,
					})
					local chevron = Label({
						Text = "⌄",
						TextSize = 13,
						Font = Theme.FontBold,
						TextColor3 = Theme.AccentLight,
						TextXAlignment = Enum.TextXAlignment.Center,
						Size = UDim2.fromOffset(16, 16),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(1, -11, 0.5, -1),
						ZIndex = 10,
						Parent = box,
					})

					local popupWrap = New("Frame", {
						Visible = false,
						ZIndex = 120,
						Size = UDim2.fromOffset(130, 0),
						BackgroundTransparency = 1,
						ClipsDescendants = false,
						Parent = gui,
					})
					AddSoftShadow(popupWrap, 13, 118, 10, 0.84)

					local popupCard = New("Frame", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.fromRGB(9, 18, 44),
						BackgroundTransparency = 0.05,
						ClipsDescendants = true,
						ZIndex = 120,
						Parent = popupWrap,
					}, {
						Corner(13),
						GlassStroke(0.58, 0.88, 0.72, 1.1),
						GlassSheen(Color3.fromRGB(22, 38, 86), Color3.fromRGB(7, 15, 36), 95),
					})
					local popScale = New("UIScale", { Scale = 0.92, Parent = popupWrap })

					local popup = New("ScrollingFrame", {
						ZIndex = 121,
						Size = UDim2.new(1, -8, 1, -8),
						Position = UDim2.fromOffset(4, 4),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ScrollBarThickness = 2,
						ScrollBarImageColor3 = Theme.AccentLight,
						CanvasSize = UDim2.new(),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						Parent = popupCard,
					}, {
						New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
					})

					local obj, open = {}, false
					local regEntry = {
						isOpen = function() return open end,
						close = function() obj:Close() end,
					}
					table.insert(popups, regEntry)

					local function build()
						for _, c in ipairs(popup:GetChildren()) do
							if c:IsA("TextButton") then c:Destroy() end
						end
						for i, it in ipairs(items) do
							local isSel = (it == sel)
							local b = New("TextButton", {
								Size = UDim2.new(1, 0, 0, 24),
								BackgroundColor3 = isSel and Theme.Accent or Theme.AccentLight,
								BackgroundTransparency = isSel and 0.76 or 1,
								AutoButtonColor = false,
								ZIndex = 122,
								Text = "",
								LayoutOrder = i,
								Parent = popup,
							}, { Corner(7) })
							PressScale(b, 0.97)
							local itemTxt = Label({
								Text = tostring(it),
								Font = isSel and Theme.FontBold or Theme.Font,
								TextSize = 12,
								TextColor3 = isSel and Theme.Text or Theme.TextSecondary,
								Size = UDim2.new(1, -24, 1, 0),
								Position = UDim2.fromOffset(8, 0),
								ClipsDescendants = true,
								ZIndex = 123,
								Parent = b,
							})
							Label({
								Text = isSel and "✓" or "",
								Font = Theme.FontBold,
								TextSize = 11,
								TextColor3 = Theme.AccentLight,
								TextXAlignment = Enum.TextXAlignment.Center,
								Size = UDim2.fromOffset(16, 24),
								Position = UDim2.new(1, -18, 0, 0),
								ZIndex = 123,
								Parent = b,
							})
							b.MouseEnter:Connect(function()
								if not isSel then
									Tween(b, 0.12, { BackgroundTransparency = 0.90 })
									itemTxt.TextColor3 = Theme.Text
								end
							end)
							b.MouseLeave:Connect(function()
								if not isSel then
									Tween(b, 0.12, { BackgroundTransparency = 1 })
									itemTxt.TextColor3 = Theme.TextSecondary
								end
							end)
							b.Activated:Connect(function()
								obj:Set(it)
								obj:Close()
							end)
						end
					end

					function obj:Close()
						if not open then return end
						open = false
						Tween(chevron, 0.18, { Rotation = 0 })
						Tween(popScale, 0.16, { Scale = 0.92 }, Enum.EasingStyle.Quint)
						Tween(popupWrap, 0.18, { Size = UDim2.fromOffset(130, 0) }, Enum.EasingStyle.Quint)
							.Completed:Connect(function()
								if not open then popupWrap.Visible = false end
							end)
					end

					function obj:Open()
						closeAllPopovers(regEntry)
						open = true
						build()
						local count = math.min(#items, 7)
						local targetH = math.max(count * 26 + 6, 32)
						local ap = box.AbsolutePosition
						local view = gui.AbsoluteSize
						local px = math.clamp(ap.X - 4, 8, math.max(8, view.X - 138))
						local py = ap.Y + 26
						if py + targetH > view.Y - 8 then
							py = math.max(8, ap.Y - targetH - 4)
						end
						popupWrap.Position = UDim2.fromOffset(px, py)
						popupWrap.Size = UDim2.fromOffset(130, 12)
						popScale.Scale = 0.92
						popupWrap.Visible = true
						Tween(chevron, 0.20, { Rotation = 180 })
						Tween(popScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
						Tween(popupWrap, 0.22, { Size = UDim2.fromOffset(130, targetH) }, Enum.EasingStyle.Quint)
					end

					function obj:Set(v)
						sel = v
						pv.Text = tostring(v)
						flag(o.Flag, v)
						if o.Callback then task.spawn(o.Callback, v) end
					end
					function obj:Refresh(newItems)
						items = newItems
						if open then build() end
					end
					function obj:Get() return sel end

					box.MouseEnter:Connect(function()
						Tween(box, 0.16, { BackgroundColor3 = Theme.ButtonHovered, BackgroundTransparency = 0.10 })
					end)
					box.MouseLeave:Connect(function()
						Tween(box, 0.16, { BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.20 })
					end)
					box.Activated:Connect(function()
						if open then obj:Close() else obj:Open() end
					end)
					trackConn(UserInputService.InputBegan:Connect(function(i)
						if open and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
							local m, p, s = i.Position, popupWrap.AbsolutePosition, popupWrap.AbsoluteSize
							local b, bs = box.AbsolutePosition, box.AbsoluteSize
							local inPop = m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
							local inBox = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
							if not inPop and not inBox then obj:Close() end
						end
					end))
					flag(o.Flag, sel)
					return obj
				end
				G.AddCombo = G.AddDropdown

				function G:AddTextbox(o)
					local r = row(UserInputService.TouchEnabled and 36 or 28)
					Label({
						Text = o.Name,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.new(1, -128, 1, 0),
						ClipsDescendants = true,
						ZIndex = 9,
						Parent = r,
					})
					local frame = New("Frame", {
						Size = UDim2.fromOffset(122, 22),
						Position = UDim2.new(1, -122, 0.5, -11),
						BackgroundColor3 = Theme.FrameInactive,
						BackgroundTransparency = 0.20,
						ZIndex = 9,
						Parent = r,
					}, { Corner(8) })
					local fStroke = Stroke(Theme.AccentLight, 0.85)
					fStroke.Parent = frame

					local tb = New("TextBox", {
						Size = UDim2.new(1, -16, 1, 0),
						Position = UDim2.fromOffset(8, 0),
						BackgroundTransparency = 1,
						Text = o.Default or "",
						PlaceholderText = o.Placeholder or "Type here...",
						ClearTextOnFocus = false,
						Font = Theme.Font,
						TextSize = 12,
						TextColor3 = Theme.Text,
						PlaceholderColor3 = Theme.TextDisabled,
						TextXAlignment = Enum.TextXAlignment.Left,
						ClipsDescendants = true,
						ZIndex = 10,
						Parent = frame,
					})
					frame.MouseEnter:Connect(function()
						if not tb:IsFocused() then
							Tween(frame, 0.16, { BackgroundColor3 = Theme.ButtonHovered, BackgroundTransparency = 0.12 })
						end
					end)
					frame.MouseLeave:Connect(function()
						if not tb:IsFocused() then
							Tween(frame, 0.16, { BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.20 })
						end
					end)
					tb.Focused:Connect(function()
						Tween(frame, 0.18, { BackgroundColor3 = Theme.FrameActive, BackgroundTransparency = 0.08 })
						Tween(fStroke, 0.18, { Color = Theme.Accent, Transparency = 0.20 })
					end)
					tb.FocusLost:Connect(function(enter)
						Tween(frame, 0.18, { BackgroundColor3 = Theme.FrameInactive, BackgroundTransparency = 0.20 })
						Tween(fStroke, 0.18, { Color = Theme.AccentLight, Transparency = 0.85 })
						flag(o.Flag, tb.Text)
						if o.Callback then task.spawn(o.Callback, tb.Text, enter) end
					end)
					flag(o.Flag, tb.Text)
					return {
						Set = function(_, v) tb.Text = v flag(o.Flag, v) end,
						Get = function() return tb.Text end,
					}
				end
				G.AddInput = G.AddTextbox

				function G:AddColorPicker(o)
					local h, s, v = (o.Default or Color3.new(1, 1, 1)):ToHSV()
					local alpha = o.Alpha or 1
					local r = row(UserInputService.TouchEnabled and 34 or 26)
					Label({
						Text = o.Name,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.new(1, -34, 1, 0),
						ClipsDescendants = true,
						ZIndex = 9,
						Parent = r,
					})
					local prev = New("TextButton", {
						Size = UDim2.fromOffset(26, 16),
						Position = UDim2.new(1, -26, 0.5, -8),
						BackgroundColor3 = Color3.fromHSV(h, s, v),
						AutoButtonColor = false,
						Text = "",
						ZIndex = 9,
						Parent = r,
					}, { Corner(8), Stroke(Theme.AccentLight, 0.55) })
					PressScale(prev, 0.90)

					local POP_W, POP_H = 196, 240
					local pop = New("Frame", {
						Visible = false,
						ZIndex = 130,
						Size = UDim2.fromOffset(POP_W, POP_H),
						BackgroundColor3 = Color3.fromRGB(9, 18, 44),
						BackgroundTransparency = 0.05,
						ClipsDescendants = false,
						Parent = gui,
					}, {
						Corner(15),
						GlassStroke(0.58, 0.88, 0.72, 1.1),
						GlassSheen(Color3.fromRGB(22, 38, 86), Color3.fromRGB(7, 15, 36), 95),
					})
					AddSoftShadow(pop, 15, 128, 10, 0.84)
					local cpScale = New("UIScale", { Scale = 0.92, Parent = pop })

					local sv = New("ImageButton", {
						ZIndex = 131,
						Size = UDim2.fromOffset(180, 148),
						Position = UDim2.fromOffset(8, 8),
						BackgroundColor3 = Color3.fromHSV(h, 1, 1),
						AutoButtonColor = false,
						Image = "",
						Parent = pop,
					}, { Corner(10), Stroke(Theme.AccentLight, 0.82) })
					New("Frame", {
						ZIndex = 132,
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.new(1, 1, 1),
						Parent = sv,
					}, {
						Corner(10),
						New("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
					})
					New("Frame", {
						ZIndex = 133,
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.new(0, 0, 0),
						Parent = sv,
					}, {
						Corner(10),
						New("UIGradient", {
							Rotation = 90,
							Transparency = NumberSequence.new(1, 0),
						}),
					})
					local svKnob = New("Frame", {
						ZIndex = 134,
						Size = UDim2.fromOffset(10, 10),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BackgroundTransparency = 0.15,
						Parent = sv,
					}, { Corner(5), Stroke(Color3.new(0, 0, 0), 0.35, 1.5) })

					local hue = New("ImageButton", {
						ZIndex = 131,
						Size = UDim2.fromOffset(180, 10),
						Position = UDim2.fromOffset(8, 166),
						BackgroundColor3 = Color3.new(1, 1, 1),
						AutoButtonColor = false,
						Image = "",
						Parent = pop,
					}, {
						Corner(5),
						New("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
								ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
								ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
								ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
								ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
								ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
								ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
							}),
						}),
					})
					local hueKnob = New("Frame", {
						ZIndex = 132,
						Size = UDim2.fromOffset(14, 14),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(h, 0, 0.5, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						Parent = hue,
					}, { Corner(7), Stroke(Color3.new(0, 0, 0), 0.6) })

					local abarBg = New("Frame", {
						ZIndex = 131,
						Size = UDim2.fromOffset(180, 10),
						Position = UDim2.fromOffset(8, 186),
						BackgroundColor3 = Theme.FrameInactive,
						BorderSizePixel = 0,
						Parent = pop,
					}, { Corner(5) })
					local abar = New("ImageButton", {
						ZIndex = 132,
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.fromHSV(h, s, v),
						AutoButtonColor = false,
						Image = "",
						Parent = abarBg,
					}, {
						Corner(5),
						Stroke(Color3.new(1, 1, 1), 0.86),
						New("UIGradient", { Transparency = NumberSequence.new(1, 0) }),
					})
					local aKnob = New("Frame", {
						ZIndex = 133,
						Size = UDim2.fromOffset(14, 14),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(alpha, 0, 0.5, 0),
						BackgroundColor3 = Color3.new(1, 1, 1),
						Parent = abar,
					}, { Corner(7), Stroke(Color3.new(0, 0, 0), 0.6) })

					local hexPill = New("Frame", {
						ZIndex = 131,
						Size = UDim2.fromOffset(180, 24),
						Position = UDim2.fromOffset(8, 206),
						BackgroundColor3 = Theme.FrameInactive,
						BackgroundTransparency = 0.20,
						Parent = pop,
					}, { Corner(8), Stroke(Theme.AccentLight, 0.86) })
					local hexLbl = Label({
						Text = "#FFFFFF · 100%",
						Font = Theme.FontBold,
						TextSize = 11,
						TextColor3 = Theme.TextSecondary,
						TextXAlignment = Enum.TextXAlignment.Center,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 132,
						Parent = hexPill,
					})

					local obj = {}
					local cpOpen = false
					local function closeCP()
						if not cpOpen then return end
						cpOpen = false
						Tween(cpScale, 0.16, { Scale = 0.92 }, Enum.EasingStyle.Quint)
						task.delay(0.14, function()
							if not cpOpen then pop.Visible = false end
						end)
					end
					local regEntry = {
						isOpen = function() return cpOpen end,
						close = closeCP,
					}
					table.insert(popups, regEntry)

					local function refresh()
						local c = Color3.fromHSV(h, s, v)
						prev.BackgroundColor3 = c
						sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
						svKnob.Position = UDim2.fromScale(s, 1 - v)
						hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
						abar.BackgroundColor3 = c
						aKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
						hexLbl.Text = string.format(
							"#%02X%02X%02X · %d%%",
							math.floor(c.R * 255 + 0.5),
							math.floor(c.G * 255 + 0.5),
							math.floor(c.B * 255 + 0.5),
							math.floor(alpha * 100 + 0.5)
						)
						flag(o.Flag, c)
						if o.Callback then task.spawn(o.Callback, c, alpha) end
					end
					function obj:Set(c, a)
						h, s, v = c:ToHSV()
						alpha = a or alpha
						refresh()
					end
					function obj:Get()
						return Color3.fromHSV(h, s, v), alpha
					end

					local mode
					local function drag(pos)
						if mode == "sv" then
							s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
							v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
						elseif mode == "h" then
							h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
						elseif mode == "a" then
							alpha = math.clamp((pos.X - abar.AbsolutePosition.X) / abar.AbsoluteSize.X, 0, 1)
						end
						refresh()
					end
					for el, m in pairs({ [sv] = "sv", [hue] = "h", [abar] = "a" }) do
						el.InputBegan:Connect(function(i)
							if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
								mode = m
								drag(i.Position)
							end
						end)
					end
					trackConn(UserInputService.InputChanged:Connect(function(i)
						if mode and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
							drag(i.Position)
						end
					end))
					trackConn(UserInputService.InputEnded:Connect(function(i)
						if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
							mode = nil
						end
					end))
					prev.Activated:Connect(function()
						if cpOpen then
							closeCP()
							return
						end
						closeAllPopovers(regEntry)
						cpOpen = true
						local ap = prev.AbsolutePosition
						local view = gui.AbsoluteSize
						local px = ap.X + 30
						if px + POP_W > view.X - 8 then
							px = math.max(8, ap.X - POP_W - 8)
						end
						local py = math.clamp(ap.Y - 12, 8, math.max(8, view.Y - POP_H - 8))
						pop.Position = UDim2.fromOffset(px, py)
						cpScale.Scale = 0.92
						pop.Visible = true
						Tween(cpScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end)
					trackConn(UserInputService.InputBegan:Connect(function(i)
						if cpOpen and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
							local m, p, sz = i.Position, pop.AbsolutePosition, pop.AbsoluteSize
							local b, bs = prev.AbsolutePosition, prev.AbsoluteSize
							local inPop = m.X >= p.X and m.X <= p.X + sz.X and m.Y >= p.Y and m.Y <= p.Y + sz.Y
							local inPrev = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
							if not inPop and not inPrev then closeCP() end
						end
					end))
					refresh()
					return obj
				end

				function G:AddButton(o)
					o = type(o) == "string" and { Name = o } or o
					local r = row(30)
					local b = New("TextButton", {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Theme.Button,
						BackgroundTransparency = 0.20,
						AutoButtonColor = false,
						Text = o.Name,
						Font = Theme.FontBold,
						TextSize = 12,
						TextColor3 = Theme.TextSecondary,
						ZIndex = 9,
						Parent = r,
					}, {
						Corner(10),
						GlassStroke(0.72, 0.92, 0.82),
						GlassSheen(Color3.fromRGB(38, 60, 128), Color3.fromRGB(16, 29, 66), 90),
					})
					PressScale(b, 0.96)
					b.MouseEnter:Connect(function()
						Tween(b, 0.16, { BackgroundColor3 = Theme.ButtonHovered, BackgroundTransparency = 0.08, TextColor3 = Theme.Text })
					end)
					b.MouseLeave:Connect(function()
						Tween(b, 0.16, { BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.20, TextColor3 = Theme.TextSecondary })
					end)
					b.Activated:Connect(function()
						Tween(b, 0.10, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.65 })
						task.delay(0.14, function()
							if b.Parent then
								Tween(b, 0.22, { BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.20 })
							end
						end)
						if o.Callback then task.spawn(o.Callback) end
					end)
					return b
				end

				function G:AddKeybind(o)
					local key = o.Default
					local r = row(UserInputService.TouchEnabled and 34 or 26)
					Label({
						Text = o.Name,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.new(1, -78, 1, 0),
						ClipsDescendants = true,
						ZIndex = 9,
						Parent = r,
					})
					local b = New("TextButton", {
						Size = UDim2.fromOffset(72, 20),
						Position = UDim2.new(1, -72, 0.5, -10),
						BackgroundColor3 = Theme.FrameInactive,
						BackgroundTransparency = 0.20,
						AutoButtonColor = false,
						Text = key and key.Name or "None",
						Font = Theme.FontBold,
						TextSize = 11,
						TextColor3 = Theme.Text,
						ZIndex = 9,
						Parent = r,
					}, { Corner(8) })
					local bStroke = Stroke(Theme.AccentLight, 0.85)
					bStroke.Parent = b
					PressScale(b, 0.94)

					local listening = false
					b.MouseEnter:Connect(function()
						if not listening then
							Tween(b, 0.14, { BackgroundColor3 = Theme.ButtonHovered })
						end
					end)
					b.MouseLeave:Connect(function()
						if not listening then
							Tween(b, 0.14, { BackgroundColor3 = Theme.FrameInactive })
						end
					end)
					b.Activated:Connect(function()
						listening = true
						b.Text = "..."
						Tween(bStroke, 0.16, { Color = Theme.Accent, Transparency = 0.20 })
						Tween(b, 0.16, { TextColor3 = Theme.AccentLight })
					end)
					trackConn(UserInputService.InputBegan:Connect(function(i, gp)
						if listening and i.UserInputType == Enum.UserInputType.Keyboard then
							listening = false
							key = (i.KeyCode ~= Enum.KeyCode.Escape) and i.KeyCode or nil
							b.Text = key and key.Name or "None"
							Tween(bStroke, 0.16, { Color = Theme.AccentLight, Transparency = 0.85 })
							Tween(b, 0.16, { TextColor3 = key and Theme.Text or Theme.TextDisabled })
							flag(o.Flag, key)
						elseif not gp and key and i.KeyCode == key and o.Callback then
							task.spawn(o.Callback, key)
						end
					end))
					flag(o.Flag, key)
					return {
						Set = function(_, k)
							key = k
							b.Text = key and key.Name or "None"
							flag(o.Flag, key)
						end,
						Get = function() return key end,
					}
				end

				function G:AddSeparator()
					local r = row(1)
					r.BackgroundColor3 = Theme.AccentLight
					r.BackgroundTransparency = 0.86
					r.BorderSizePixel = 0
					New("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.15, 0),
							NumberSequenceKeypoint.new(0.85, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
						Parent = r,
					})
				end

				function G:AddLabel(text)
					local r = row(16)
					return Label({
						Text = text,
						TextSize = 12,
						TextColor3 = Theme.TextSecondary,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 9,
						Parent = r,
					})
				end


				-- Arsenal / Airflow compatibility
				G.AddToggle = G.AddCheckbox
				function G:AddParagraph(title, content)
					self:AddLabel(tostring(title or ""))
					if content and tostring(content) ~= "" then
						self:AddLabel(tostring(content))
					end
				end
				function G:CreateToggle(o)
					o = o or {}
					return self:AddCheckbox({
						Name = o.Name or o.Text or "Toggle",
						Default = o.Default or o.CurrentValue,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end
				function G:CreateSlider(o)
					o = o or {}
					return self:AddSlider({
						Name = o.Name or "Slider",
						Min = o.Min or o.Range and o.Range[1],
						Max = o.Max or o.Range and o.Range[2],
						Default = o.Default or o.CurrentValue,
						Suffix = o.Suffix or o.Suffixing,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end
				function G:CreateDropdown(o)
					o = o or {}
					return self:AddDropdown({
						Name = o.Name or "Dropdown",
						Options = o.Options or o.Values or {},
						Default = o.Default or o.CurrentOption,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end
				function G:CreateButton(o)
					o = type(o) == "string" and { Name = o } or (o or {})
					return self:AddButton(o)
				end
				function G:CreateLabel(o)
					if type(o) == "string" then return self:AddLabel(o) end
					return self:AddLabel((o and (o.Text or o.Name)) or "")
				end
				function G:CreateInput(o)
					o = o or {}
					return self:AddTextbox({
						Name = o.Name or "Input",
						Default = o.Default or o.CurrentValue or "",
						Placeholder = o.Placeholder or o.PlaceholderText,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end
				function G:CreateKeybind(o)
					o = o or {}
					return self:AddKeybind({
						Name = o.Name or "Keybind",
						Default = o.Default or o.CurrentKeybind,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end
				function G:CreateColorPicker(o)
					o = o or {}
					return self:AddColorPicker({
						Name = o.Name or "Color",
						Default = o.Default or o.Color,
						Flag = o.Flag,
						Callback = o.Callback,
					})
				end


				return G
			end

			
			function Sub:AddLeftGroupbox(name, opts)
				opts = type(opts) == "table" and opts or {}
				local title = type(name) == "string" and name or (opts.Name or "Group")
				return self:AddGroup(title, opts.Icon, "Left", opts.Height)
			end
			function Sub:AddRightGroupbox(name, opts)
				opts = type(opts) == "table" and opts or {}
				local title = type(name) == "string" and name or (opts.Name or "Group")
				return self:AddGroup(title, opts.Icon, "Right", opts.Height)
			end
			function Sub:AddGroupbox(name, opts)
				opts = type(opts) == "table" and opts or {}
				local side = (opts.Side or "Left")
				if type(side) == "string" and side:lower():find("right") then
					return self:AddRightGroupbox(name, opts)
				end
				return self:AddLeftGroupbox(name, opts)
			end
			Sub.CreateGroupbox = Sub.AddGroupbox

table.insert(Tab.Subtabs, Sub)
			layoutSubs()
			if Window.CurrentTab == Tab and not Tab.Current then
				Sub:Select(true, 12)
			end
			return Sub
		end

		-- Support both spellings of the generic subtab API.
		Tab.AddSubTab = Tab.AddSubtab

		function Tab:AddGroup(...)
			Tab._default = Tab._default or Tab:AddSubtab("General")
			return Tab._default:AddGroup(...)
		end

		
		function Tab:AddLeftGroupbox(name, opts)
			self._default = self._default or self:AddSubtab("General")
			return self._default:AddLeftGroupbox(name, opts)
		end
		function Tab:AddRightGroupbox(name, opts)
			self._default = self._default or self:AddSubtab("General")
			return self._default:AddRightGroupbox(name, opts)
		end
		function Tab:AddGroupbox(name, opts)
			self._default = self._default or self:AddSubtab("General")
			return self._default:AddGroupbox(name, opts)
		end
		Tab.CreateGroupbox = Tab.AddGroupbox

table.insert(Window.Tabs, Tab)
		if not Window.CurrentTab then Tab:Select() end
		return Tab
	end

	function Window:Destroy()
		
		closeAllPopovers()
		stopBars()
		for _, c in ipairs(connections) do
			if c and c.Connected then
				c:Disconnect()
			end
		end
		table.clear(connections)
		table.clear(orbitGrads)
		if ActiveNotifier then ActiveNotifier = nil end
		gui:Destroy()
	end

	return Window
end

---------------------------------------------------------------------------
Library.Version = "4.0.0"
return Library
