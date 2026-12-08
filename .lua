--============================================================
--  GUI EXECUTOR DETECTO · SERVIDOR
--  Dónde va: ServerScriptService  (Script normal)
--============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local DataStoreService = game:GetService("DataStoreService")

local HistoryStore = DataStoreService:GetDataStore("ExecutorDetectoHistory")
local BanStore = DataStoreService:GetDataStore("ExecutorDetectoBans")

local CONFIG = {
	AdminIds = { 1 },        -- UserIds con acceso a la GUI y sanciones
	ShowForEveryone = true,
	CheckAdmins = false,

	Tags = {
		-- [1234567] = "ADMIN",
	},
	DefaultTag = "JUGADOR",

	Interval = 0.5,
	WalkSpeedMax = 26,
	JumpPowerMax = 65,
	JumpHeightMax = 9,
	MaxStudsPerSecond = 48,
	TeleportStuds = 60,
	FlyGroundDist = 7,

	NoClipEnabled = true,
	NoClipHoldTime = 0.5,    -- segundos dentro de una parte antes de marcar
	NoClipMinSize = 4,       -- ignora partes decorativas pequeñas

	StrikesToReport = 3,
	StrikeDecay = 0.35,
	ReportCooldown = 4,

	KickOnDetect = false,
	KickAfterReports = 3,

	BanOnJoin = true,
	HistorySaveInterval = 30,

	MaxLogs = 150,
	ChatCooldown = 0.5,
}

--================ REMOTES =================
local Folder = ReplicatedStorage:FindFirstChild("ExecutorDetectoRemotes")
if not Folder then
	Folder = Instance.new("Folder")
	Folder.Name = "ExecutorDetectoRemotes"
	Folder.Parent = ReplicatedStorage
end

local function remote(class, name)
	local r = Folder:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = Folder
	end
	return r
end

local RE_Report      = remote("RemoteEvent", "Report")
local RE_ChatSend    = remote("RemoteEvent", "ChatSend")
local RE_ChatMessage = remote("RemoteEvent", "ChatMessage")
local RE_Toggle      = remote("RemoteEvent", "ToggleDetect")
local RF_GetState    = remote("RemoteFunction", "GetState")
local RF_Sanction    = remote("RemoteFunction", "Sanction")

--================ ESTADO =================
local Enabled = true
local Detections = {}
local ChatLogs = {}
local DetState = {}
local LastChat = {}
local History = {}
local LastSave = {}
local BanCache = {}

local function isAdmin(plr)
	for _, id in ipairs(CONFIG.AdminIds) do
		if plr.UserId == id then
			return true
		end
	end
	return false
end

local function tagFor(plr)
	local t = CONFIG.Tags[plr.UserId]
	if t then return t end
	if isAdmin(plr) then return "ADMIN" end
	return CONFIG.DefaultTag
end

local function getDetState(plr)
	local s = DetState[plr]
	if not s then
		s = { score = 0, lastPos = nil, lastReport = 0, reports = 0, insideSince = nil }
		DetState[plr] = s
	end
	return s
end

--================ HISTORIAL =================
local function loadHistory(userId, name)
	if History[userId] then
		return History[userId]
	end

	local h = { total = 0, kinds = {}, last = 0, name = name or ("User " .. userId) }
	local ok, data = pcall(function()
		return HistoryStore:GetAsync("h_" .. userId)
	end)

	if ok and type(data)
