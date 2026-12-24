--==================================================
--              ALEX HUB V1
--       UNIVERSAL FPS + COMMUNITY HUB
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer

local API = "https://weathered-tree-ebe5.alexgod100000.workers.dev"

local ProfileLink = "https://www.roblox.com/users/11205584160/profile"

--==================================================
-- HTTP
--==================================================

local HttpRequest =
    (syn and syn.request)
    or http_request
    or request

local function APIRequest(method, path, data)
    if not HttpRequest then
        return nil
    end

    local success, response = pcall(function()
        return HttpRequest({
            Url = API .. path,
            Method = method,
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = data and HttpService:JSONEncode(data) or nil
        })
    end)

    if success and response and response.Body then
        local decoded, result = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)

        if decoded then
            return result
        end
    end

    return nil
end

--==================================================
-- RAYFIELD
--==================================================

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "ALEX HUB V1",
    LoadingTitle = "ALEX HUB V1",
    LoadingSubtitle = "UNIVERSAL FPS + COMMUNITY",
    ConfigurationSaving = {
        Enabled = false
    },
    Theme = "Default"
})

--==================================================
-- VARIABLES
--==================================================

local Saved = {}
local BoostEnabled = false
local CurrentMode = "Balanced"
local MonitorEnabled = true

local function ChangeProperty(obj, property, value)
    Saved[obj] = Saved[obj] or {}

    if Saved[obj][property] == nil then
        local ok, old = pcall(function()
            return obj[property]
        end)

        if ok then
            Saved[obj][property] = old
        end
    end

    pcall(function()
        obj[property] = value
    end)
end

local function RestoreGraphics()
    for obj, properties in pairs(Saved) do
        for property, value in pairs(properties) do
            pcall(function()
                obj[property] = value
            end)
        end
    end

    table.clear(Saved)
end

--==================================================
-- OPTIMIZER
--==================================================

local function OptimizeObject(obj)
    if obj:IsA("ParticleEmitter")
    or obj:IsA("Trail")
    or obj:IsA("Beam")
    or obj:IsA("Smoke")
    or obj:IsA("Fire")
    or obj:IsA("Sparkles") then

        ChangeProperty(obj, "Enabled", false)

    elseif obj:IsA("BasePart") then
        ChangeProperty(obj, "CastShadow", false)

    elseif obj:IsA("PostEffect") then
        ChangeProperty(obj, "Enabled", false)
    end
end

local function StartOptimizer(mode)
    CurrentMode = mode
    BoostEnabled = true

    ChangeProperty(Lighting, "GlobalShadows", false)
    ChangeProperty(Lighting, "EnvironmentDiffuseScale", 0)
    ChangeProperty(Lighting, "EnvironmentSpecularScale", 0)

    if mode == "Potato"
    or mode == "Ultra Low"
    or mode == "Low" then

        for _, obj in ipairs(Workspace:GetDescendants()) do
            OptimizeObject(obj)
        end

        for _, obj in ipairs(Lighting:GetDescendants()) do
            OptimizeObject(obj)
        end
    end
end

--==================================================
-- DASHBOARD
--==================================================

local Dashboard = Window:CreateTab("Dashboard", 4483362458)

Dashboard:CreateSection("WELCOME")

Dashboard:CreateParagraph({
    Title = "ALEX HUB V1",
    Content = "Universal Low-End FPS Booster\nPerformance | Anti Lag | Community"
})

local StatusParagraph = Dashboard:CreateParagraph({
    Title = "Optimizer Status",
    Content = "Status: Disabled"
})

local FPSParagraph = Dashboard:CreateParagraph({
    Title = "Live FPS",
    Content = "FPS: Calculating..."
})

--==================================================
-- FPS BOOSTER
--==================================================

local Booster = Window:CreateTab("FPS Booster", 4483362458)

Booster:CreateSection("MAIN OPTIMIZATION")

Booster:CreateToggle({
    Name = "FPS BOOST + ANTI LAG",
    CurrentValue = false,

    Callback = function(value)
        if value then
            StartOptimizer(CurrentMode)

            StatusParagraph:Set({
                Title = "Optimizer Status",
                Content = "Status: Enabled"
            })
        else
            BoostEnabled = false
            RestoreGraphics()

            StatusParagraph:Set({
                Title = "Optimizer Status",
                Content = "Status: Disabled"
            })
        end
    end
})

--==================================================
-- FPS MODES
--==================================================

local Modes = Window:CreateTab("FPS Modes", 4483362458)

Modes:CreateSection("PERFORMANCE PROFILES")

local function SelectMode(mode)
    if BoostEnabled then
        RestoreGraphics()
    end

    CurrentMode = mode

    if BoostEnabled then
        StartOptimizer(mode)
    end

    Rayfield:Notify({
        Title = "ALEX HUB V1",
        Content = mode .. " Selected!",
        Duration = 3
    })
end

for _, mode in ipairs({
    "Potato",
    "Ultra Low",
    "Low",
    "Balanced"
}) do
    Modes:CreateButton({
        Name = string.upper(mode) .. " MODE",
        Callback = function()
            SelectMode(mode)
        end
    })
end

--==================================================
-- GRAPHICS
--==================================================

local Graphics = Window:CreateTab("Graphics", 4483362458)

Graphics:CreateSection("VISUAL OPTIMIZATION")

Graphics:CreateToggle({
    Name = "Disable Shadows",
    CurrentValue = false,

    Callback = function(value)
        ChangeProperty(Lighting, "GlobalShadows", not value)
    end
})

Graphics:CreateToggle({
    Name = "Disable Post Effects",
    CurrentValue = false,

    Callback = function(value)
        for _, obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("PostEffect") then
                ChangeProperty(obj, "Enabled", not value)
            end
        end
    end
})

Graphics:CreateToggle({
    Name = "Disable Particles",
    CurrentValue = false,

    Callback = function(value)
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter")
            or obj:IsA("Trail")
            or obj:IsA("Beam")
            or obj:IsA("Smoke")
            or obj:IsA("Fire")
            or obj:IsA("Sparkles") then
                ChangeProperty(obj, "Enabled", not value)
            end
        end
    end
})

--==================================================
-- MONITOR
--==================================================

local Monitor = Window:CreateTab("Monitor", 4483362458)

Monitor:CreateSection("LIVE PERFORMANCE")

local MonitorParagraph = Monitor:CreateParagraph({
    Title = "Performance Monitor",
    Content = "FPS: --\nPING: --"
})

Monitor:CreateToggle({
    Name = "SHOW FPS / PING",
    CurrentValue = true,

    Callback = function(value)
        MonitorEnabled = value
    end
})

local Frames = 0
local Elapsed = 0

RunService.RenderStepped:Connect(function(dt)
    if not MonitorEnabled then
        return
    end

    Frames += 1
    Elapsed += dt

    if Elapsed >= 1 then
        local fps = math.floor(Frames / Elapsed)
        local ping = "--"

        pcall(function()
            ping = math.floor(
                Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            ) .. " ms"
        end)

        FPSParagraph:Set({
            Title = "Live FPS",
            Content = "FPS: " .. fps
        })

        MonitorParagraph:Set({
            Title = "Performance Monitor",
            Content = "FPS: " .. fps .. "\nPING: " .. ping
        })

        Frames = 0
        Elapsed = 0
    end
end)

Workspace.DescendantAdded:Connect(function(obj)
    if BoostEnabled and (
        CurrentMode == "Potato"
        or CurrentMode == "Ultra Low"
        or CurrentMode == "Low"
    ) then
        OptimizeObject(obj)
    end
end)

--==================================================
-- SETTINGS
--==================================================

local Settings = Window:CreateTab("Settings", 4483362458)

Settings:CreateSection("GENERAL SETTINGS")

Settings:CreateButton({
    Name = "RESTORE GRAPHICS",

    Callback = function()
        BoostEnabled = false
        RestoreGraphics()

        StatusParagraph:Set({
            Title = "Optimizer Status",
            Content = "Status: Disabled"
        })

        Rayfield:Notify({
            Title = "ALEX HUB V1",
            Content = "Original Graphics Restored!",
            Duration = 3
        })
    end
})

Settings:CreateParagraph({
    Title = "VERSION",
    Content = "ALEX HUB V1\nUniversal FPS Optimizer"
})

--==================================================
-- FOLLOW ME
--==================================================

local FollowTab = Window:CreateTab("Follow Me", 4483362458)

FollowTab:CreateSection("SUPPORT ALEX ❤️")

FollowTab:CreateParagraph({
    Title = "FOLLOW ALEX",
    Content = "Thanks for using ALEX HUB!"
})

FollowTab:CreateButton({
    Name = "❤️ FOLLOW ALEX",

    Callback = function()
        if setclipboard then
            pcall(function()
                setclipboard(ProfileLink)
            end)
        end

        Rayfield:Notify({
            Title = "ALEX HUB V1",
            Content = "Profile link copied! Open Roblox and press Follow.",
            Duration = 5
        })
    end
})

--==================================================
-- COMMUNITY / GLOBAL LIKES
--==================================================

local Community = Window:CreateTab("Community", 4483362458)

Community:CreateSection("👍 GLOBAL ALEX HUB LIKES")

local LikeParagraph = Community:CreateParagraph({
    Title = "TOTAL LIKES",
    Content = "Loading..."
})

local function RefreshCommunity()
    local result = APIRequest("GET", "/stats")

    if result and result.success then
        LikeParagraph:Set({
            Title = "TOTAL LIKES",
            Content = "👍 " .. tostring(result.likes)
        })

        local reviewText = ""

        for _, item in ipairs(result.reviews or {}) do
            reviewText = reviewText
                .. "\n\n👤 " .. tostring(item.username)
                .. "\n⭐ " .. tostring(item.review)
        end

        if reviewText == "" then
            reviewText = "No reviews yet. Be the first!"
        end

        return reviewText
    end

    LikeParagraph:Set({
        Title = "TOTAL LIKES",
        Content = "Unable to load likes. Check API."
    })

    return nil
end

Community:CreateButton({
    Name = "👍 LIKE ALEX HUB",

    Callback = function()
        local result = APIRequest("POST", "/like", {
            user_id = tostring(Player.UserId)
        })

        if result and result.success then
            LikeParagraph:Set({
                Title = "TOTAL LIKES",
                Content = "👍 " .. tostring(result.likes)
            })

            Rayfield:Notify({
                Title = "ALEX HUB",
                Content = result.alreadyLiked
                    and "You already liked ALEX HUB!"
                    or "Thanks for your Like! ❤️",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "ALEX HUB",
                Content = "Like failed. Check your connection.",
                Duration = 4
            })
        end
    end
})

--==================================================
-- GLOBAL REVIEWS
--==================================================

Community:CreateSection("⭐ GLOBAL REVIEWS")

local ReviewText = ""

Community:CreateInput({
    Name = "WRITE YOUR REVIEW",
    PlaceholderText = "Write your feedback...",
    RemoveTextAfterFocusLost = false,

    Callback = function(text)
        ReviewText = text
    end
})

Community:CreateButton({
    Name = "⭐ SUBMIT REVIEW",

    Callback = function()
        if #ReviewText < 3 or #ReviewText > 300 then
            Rayfield:Notify({
                Title = "ALEX HUB",
                Content = "Review must be 3-300 characters.",
                Duration = 4
            })
            return
        end

        local result = APIRequest("POST", "/review", {
            user_id = tostring(Player.UserId),
            username = Player.Name,
            review = ReviewText
        })

        if result and result.success then
            ReviewText = ""

            Rayfield:Notify({
                Title = "ALEX HUB",
                Content = "Review submitted! Thank you ❤️",
                Duration = 4
            })
        else
            Rayfield:Notify({
                Title = "ALEX HUB",
                Content = "Review submission failed.",
                Duration = 4
            })
        end
    end
})

local ReviewsParagraph = Community:CreateParagraph({
    Title = "LATEST REVIEWS",
    Content = "Loading reviews..."
})

Community:CreateButton({
    Name = "🔄 REFRESH REVIEWS",

    Callback = function()
        local reviews = RefreshCommunity()

        if reviews then
            ReviewsParagraph:Set({
                Title = "LATEST REVIEWS",
                Content = reviews
            })
        end
    end
})

--==================================================
-- LOAD COMMUNITY DATA
--==================================================

task.spawn(function()
    local reviews = RefreshCommunity()

    if reviews then
        ReviewsParagraph:Set({
            Title = "LATEST REVIEWS",
            Content = reviews
        })
    end
end)

--==================================================
-- LOADED
--==================================================

Rayfield:Notify({
    Title = "ALEX HUB V1",
    Content = "Successfully Loaded!",
    Duration = 5
})

print("ALEX HUB V1 LOADED")
