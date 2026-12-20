if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer
local Mouse = LP:GetMouse()
local Camera = workspace.CurrentCamera
local mem = (getgenv and getgenv()) or _G

pcall(math.randomseed, math.floor(os.clock() * 1000) + os.time())
local function rname(n)
	local c = {}
	for i = 1, n do c[i] = string.char(math.random(97, 122)) end
	return table.concat(c)
end

-- ===== clean up any previous run =====
do
	local old = mem._rm
	if type(old) == "table" and type(old.cleanup) == "function" then pcall(old.cleanup) end
	if type(mem.__RivalsCleanup) == "function" then pcall(mem.__RivalsCleanup) end
	pcall(function() RunService:UnbindFromRenderStep("RivalsAim") end)
	for _, root in ipairs({LP:FindFirstChildOfClass("PlayerGui"), game:GetService("CoreGui")}) do
		pcall(function() local o = root:FindFirstChild("RivalsMenu"); if o then o:Destroy() end end)
	end
	pcall(function() local o = gethui and gethui():FindFirstChild("RivalsMenu"); if o then o:Destroy() end end)
end
local R = {}
mem._rm = R
local BIND_NAME = "rm" .. rname(8)

-- ===== files =====
local hasFS = (writefile and readfile and isfile and isfolder and makefolder) ~= nil
local DIR = "RivalsMenu"
if hasFS then pcall(function() if not isfolder(DIR) then makefolder(DIR) end end) end
local function readFile(n)
	if hasFS and isfile(DIR .. "/" .. n) then
		local ok, c = pcall(readfile, DIR .. "/" .. n)
		if ok then return c end
	end
	return nil
end
local function writeFile(n, c)
	if hasFS then return pcall(writefile, DIR .. "/" .. n, c) end
	return false
end

-- ===== daily usage (persists across rejoins) =====
local function today()
	local ok, d = pcall(os.date, "!%Y-%m-%d")
	return ok and d or "0"
end
local usage = {day = today(), secs = 0}
do
	local raw = readFile("usage.json")
	if raw then
		local ok, d = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(d) == "table" and d.day == usage.day and type(d.secs) == "number" then usage.secs = d.secs end
	end
end
local function saveUsage()
	if usage.day ~= today() then usage.day = today(); usage.secs = 0 end
	writeFile("usage.json", HttpService:JSONEncode(usage))
end

-- ===== settings =====
local function autoScale()
	local vp = Camera and Camera.ViewportSize or Vector2.new(800, 400)
	if vp.Y < 100 then vp = Vector2.new(800, 400) end
	return math.clamp(math.floor(vp.Y * 0.85 / 340 * 20) / 20, 0.6, 1.1)
end

local S = {
	-- esp
	ESP = true, Wallhack = true, Chams = true, Outline = true, ChamFill = 40, Boxes = true, Names = true,
	Health = true, HealthBar = true, Distance = true, Tool = false, Tracers = false, TracerFrom = "Bottom",
	MaxDist = 800, MaxPlayers = 6, EspColor = "Team",
	-- aim
	Aim = true, AimMode = "Button", AimPart = "Smart", Priority = "Crosshair", AimFOV = 160, AimDist = 800,
	Strength = 40, Style = "Smooth", MaxSpeed = 360, React = 0, Jitter = 0, Deadzone = 0.3,
	Lead = 0, PingComp = false, Sticky = true, ShowFOV = true, AimWall = false, TeamCheck = false, SkipFF = false,
	-- safety
	Humanize = true, UseBudget = true, Budget = 240, UseRest = true, RestEvery = 60, RestFor = 5,
	-- legit (auto preset)
	Legit = true, LegitLevel = "Balanced",
	-- silent
	Silent = false, MouseHook = false, SilentFOV = 250, HitChance = 100, SilentPart = "Closest", SilentWall = false,
	-- visuals / performance
	Fullbright = false, NoFog = false, CustomFOV = false, FOV = 90, FPSBoost = true, AutoPerf = true,
	Crosshair = false, XSize = 8, XGap = 4, XColor = "White", HUD = true,
	-- ui
	UIScale = autoScale(),
}
local DEFAULTS = {}
for k, v in pairs(S) do DEFAULTS[k] = v end

local autoSlot = tonumber(readFile("auto.txt") or "")
local ST = {Slot = tostring((autoSlot and autoSlot >= 1 and autoSlot <= 3) and autoSlot or 1),
	Auto = (autoSlot ~= nil and autoSlot >= 1), Lang = "en"}

local PALETTE = {
	Red = Color3.fromRGB(255, 60, 60), Orange = Color3.fromRGB(255, 150, 40),
	Yellow = Color3.fromRGB(255, 220, 50), Green = Color3.fromRGB(70, 230, 100),
	Cyan = Color3.fromRGB(60, 220, 230), Blue = Color3.fromRGB(70, 120, 255),
	Purple = Color3.fromRGB(170, 90, 240), Pink = Color3.fromRGB(255, 110, 200),
	White = Color3.fromRGB(255, 255, 255),
}
local PALETTE_ORDER = {"Team", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink", "White"}
local PALETTE_PLAIN = {"White", "Red", "Orange", "Yellow", "Green", "Cyan", "Blue", "Purple", "Pink"}

-- ===== legit preset (automatic apply / restore) =====
local LEGIT_PRESET = {Silent = false, Tracers = false, Chams = false, Boxes = false, Wallhack = false,
	AimWall = true, AimMode = "Press", AimPart = "Smart", Style = "Human", Sticky = true}
local legit = {applied = false, backup = nil}
local function syncLegit()
	if S.Legit and not legit.applied then
		legit.backup = {}
		for k, v in pairs(LEGIT_PRESET) do legit.backup[k] = S[k]; S[k] = v end
		legit.applied = true
		return true
	elseif (not S.Legit) and legit.applied then
		for k, v in pairs(legit.backup or {}) do S[k] = v end
		legit.applied = false; legit.backup = nil
		return true
	end
	return false
end
local function resetLegit() legit.applied = false; legit.backup = nil end
syncLegit()

-- ===== translations =====
local TR = {
en = {
	tab_aim = "Aim", tab_legit = "Legit", tab_silent = "Silent", tab_esp = "ESP", tab_visuals = "Visuals",
	tab_safety = "Safety", tab_config = "Config", tab_info = "Info",
	s_aimbot = "Aimbot", s_target = "Targeting", s_smooth = "Smoothing", s_filters = "Filters",
	s_legit = "Legit mode", s_silent = "Silent aim", s_esp = "Player ESP", s_look = "Appearance",
	s_world = "World", s_overlay = "Overlay", s_interface = "Interface", s_language = "Language",
	s_system = "System", s_live = "Live", s_files = "Storage: files", s_mem = "Storage: memory only",
	s_session = "Session", s_human = "Human behavior", s_perf = "Performance",
	aim = "Aimbot", d_aim = "Master switch for the camera lock.",
	mode = "Mode", d_mode = "Button: tap AIM. Always: lock in the ring. Press: assist while you fire or use an ability.",
	part = "Target part", d_part = "Smart: mixes head and body, then the nearest part.",
	prio = "Priority", d_prio = "How to choose between several enemies.",
	fov = "Aim FOV", d_fov = "Size of the lock ring.",
	dist = "Max distance", d_dist = "Enemies farther than this are ignored.",
	str = "Strength", d_str = "Higher pulls to the target faster.",
	style = "Smoothing style", d_style = "Linear, eased, or human-like.",
	speed = "Max turn speed", d_speed = "Caps how many degrees per second the camera turns.",
	react = "Reaction delay", d_react = "Wait before pulling to a new target.",
	jit = "Hand shake", d_jit = "Tiny natural wobble (Human style).",
	dead = "Dead zone", d_dead = "Camera stops when this close to the target.",
	lead = "Lead", d_lead = "Aim slightly ahead of moving targets.",
	ping = "Ping compensation", d_ping = "Adds half your ping to the lead.",
	sticky = "Sticky target", d_sticky = "Stay on one enemy until you lose them.",
	showfov = "Show FOV ring",
	wall = "Wall check", d_wall = "Ignore enemies behind walls.",
	team = "Team check", d_team = "Ignore your teammates.",
	ff = "Skip spawn shield", d_ff = "Ignore players that have a ForceField.",
	legit = "Legit mode", d_legit = "Applies a safe preset automatically. Your old settings return when off.",
	level = "Intensity", d_level = "Stricter means smaller and slower.",
	legit_note = "Legit sets everything for you: assist only while you press fire or an ability, a mixed head and body ratio, natural aim error, time-limited locks, and silent aim, wallhack, chams, boxes and tracers off.",
	legit_auto = "Legit mode manages aim, silent and ESP style settings automatically.",
	legit_eff = "Effective: FOV %d | strength %d%% | speed %d | delay %d ms",
	silent = "Silent aim", d_silent = "Redirects shots without moving the camera.",
	mousehook = "Mouse hook", d_mousehook = "Also redirects Mouse.Hit. Costs FPS, leave off unless shots do not follow.",
	sil_fov = "Silent FOV", sil_hit = "Hit chance",
	sil_ok = "Hooks install the first time you enable it.",
	sil_no = "Hooks are not available in this executor.",
	sil_legit = "Disabled while legit mode is on.",
	esp = "ESP", d_esp = "Master switch for all player visuals.",
	maxp = "Max players drawn", d_maxp = "Only the nearest players get visuals. Lower is faster.",
	wh = "Wallhack (WH)", d_wh = "Draw through walls. Also on the WH button.",
	chams = "Chams", d_chams = "Glowing body fill. Costs more the closer the enemy is.",
	outline = "Outline", fill = "Fill strength",
	boxes = "Boxes", names = "Names", hptext = "Health text", hpbar = "Health bar",
	distance = "Distance", tool = "Held item",
	tracers = "Tracers", d_tracers = "Lines from the screen to each enemy.",
	tfrom = "Tracer origin", color = "Color", range = "Range",
	fullbright = "Fullbright", nofog = "No fog", cfov = "Custom FOV", fovval = "Field of view",
	fpsboost = "FPS boost", d_fpsboost = "Shadows and post effects off, lower quality level, no terrain decoration.",
	autoperf = "Auto performance", d_autoperf = "Lowers ESP detail by itself when FPS drops.",
	tier = "Performance tier", fps_lbl = "FPS",
	cross = "Crosshair", d_cross = "Draws a crosshair in the middle of the screen.",
	xsize = "Size", xgap = "Gap", xcolor = "Crosshair color",
	hud = "Stats HUD", d_hud = "Shows FPS, ping and the legit level.",
	usage = "Active aim today", budget_on = "Daily limit", d_budget_on = "Pauses assist after this much active time per day.",
	budget = "Limit per day", rest_on = "Auto rest", d_rest_on = "Pauses assist after long continuous use.",
	rest_every = "Rest after", rest_for = "Rest length", reset_usage = "Reset today's usage",
	humanize = "Humanize aim", d_humanize = "Aim error, mixed head and body, time-limited locks.",
	safety_note = "No script can promise a ban-proof account. These reduce risky patterns, they do not remove the risk. Other players can still report you.",
	slot = "Slot", save = "Save", load = "Load", reset = "Reset to defaults",
	auto = "Auto-load on start", d_auto = "Loads the last used slot.",
	scale = "UI scale", accent = "Accent color", lang = "Language", unload = "Unload script",
	m_saved = "Saved slot %s", m_saved_mem = "Saved slot %s (memory only)", m_loaded = "Loaded slot %s",
	m_empty = "Slot %s is empty", m_corrupt = "Slot %s is corrupt", m_reset = "Reset to defaults", m_ready = "Ready",
	f_status = "enemies %d | in FOV %d | blocked %d | %s%s", f_idle = "idle",
	f_lock = "lock %s > %s", f_silent = " | silent %s", f_perf = " | perf %d", f_error = "error in '%s' - see console",
	f_paused_budget = "assist paused: daily limit reached", f_paused_rest = "assist paused: resting (%d min left)",
	w_budget = "Daily limit almost reached",
	h_fmt = "FPS %d | Ping %d ms | %s", h_legit = "Legit: %s", h_off = "Legit off",
	i_ver = "Version", i_exec = "Executor", i_hooks = "Hooks available", i_hookst = "Silent hooks", i_fs = "File storage",
	i_tracked = "Players tracked", yes = "Yes", no = "No", active = "Active", idle = "Idle",
	i_note1 = "The camera is only changed while you are locked on. Nothing else in the game is modified.",
	i_note2 = "Low profile: random UI names, protected GUI, hooks only when you ask for them.",
	o_Button = "Button", o_Always = "Always", o_Press = "Press", o_Smart = "Smart", o_Closest = "Closest",
	o_Head = "Head", o_Body = "Body", o_Crosshair = "Crosshair", o_Distance = "Distance", o_Health = "Health",
	o_Linear = "Linear", o_Smooth = "Smooth", o_Human = "Human", o_Bottom = "Bottom", o_Center = "Center",
	o_Subtle = "Subtle", o_Balanced = "Balanced", o_Strict = "Strict", o_Team = "Team",
	o_Red = "Red", o_Orange = "Orange", o_Yellow = "Yellow", o_Green = "Green", o_Cyan = "Cyan",
	o_Blue = "Blue", o_Purple = "Purple", o_Pink = "Pink", o_White = "White", o_en = "English", o_tr = "Türkçe",
},
tr = {
	tab_aim = "Nişan", tab_legit = "Legit", tab_silent = "Sessiz", tab_esp = "ESP", tab_visuals = "Görsel",
	tab_safety = "Güvenlik", tab_config = "Ayarlar", tab_info = "Bilgi",
	s_aimbot = "Nişan botu", s_target = "Hedefleme", s_smooth = "Yumuşatma", s_filters = "Filtreler",
	s_legit = "Legit modu", s_silent = "Sessiz nişan", s_esp = "Oyuncu ESP", s_look = "Görünüm",
	s_world = "Dünya", s_overlay = "Ekran katmanı", s_interface = "Arayüz", s_language = "Dil",
	s_system = "Sistem", s_live = "Canlı", s_files = "Depolama: dosya", s_mem = "Depolama: yalnızca bellek",
	s_session = "Oturum", s_human = "İnsan davranışı", s_perf = "Performans",
	aim = "Nişan botu", d_aim = "Kamera kilidinin ana şalteri.",
	mode = "Mod", d_mode = "Düğme: AIM'e dokun. Sürekli: halkada kilitler. Basılı: ateş ederken veya yetenek kullanırken yardım eder.",
	part = "Hedef bölge", d_part = "Akıllı: kafa ve gövdeyi karıştırır, sonra en yakın parça.",
	prio = "Öncelik", d_prio = "Birden fazla düşman arasında seçim yöntemi.",
	fov = "Nişan alanı", d_fov = "Kilit halkasının boyutu.",
	dist = "Maks. mesafe", d_dist = "Bundan uzaktaki düşmanlar yok sayılır.",
	str = "Güç", d_str = "Yüksek değer hedefe daha hızlı çeker.",
	style = "Yumuşatma stili", d_style = "Doğrusal, yumuşak veya insan gibi.",
	speed = "Maks. dönüş hızı", d_speed = "Kameranın saniyedeki dönüş derecesini sınırlar.",
	react = "Tepki gecikmesi", d_react = "Yeni hedefe çekmeden önceki bekleme.",
	jit = "El titremesi", d_jit = "Küçük, doğal sapma (Doğal stil).",
	dead = "Ölü bölge", d_dead = "Hedefe bu kadar yakınken kamera durur.",
	lead = "Önden hedefleme", d_lead = "Hareketli hedefin biraz önünü hedefler.",
	ping = "Ping telafisi", d_ping = "Önden hedeflemeye pingin yarısını ekler.",
	sticky = "Yapışkan hedef", d_sticky = "Kaybedene kadar aynı düşmanda kalır.",
	showfov = "Halkayı göster",
	wall = "Duvar kontrolü", d_wall = "Duvar arkasındaki düşmanları yok sayar.",
	team = "Takım kontrolü", d_team = "Takım arkadaşlarını yok sayar.",
	ff = "Kalkanı atla", d_ff = "ForceField'i olan oyuncuları yok sayar.",
	legit = "Legit modu", d_legit = "Güvenli ayarları otomatik uygular. Kapatınca eski ayarlar geri gelir.",
	level = "Yoğunluk", d_level = "Sıkı mod daha küçük ve daha yavaştır.",
	legit_note = "Legit her şeyi sizin yerinize ayarlar: yalnızca ateş ederken veya yetenek kullanırken yardım, karışık kafa-gövde oranı, doğal nişan hatası, süre sınırlı kilitler; sessiz nişan, duvar arkası görüş, chams, kutular ve çizgiler kapalı.",
	legit_auto = "Legit modu nişan, sessiz nişan ve ESP stil ayarlarını otomatik yönetir.",
	legit_eff = "Etkin: alan %d | güç %d%% | hız %d | gecikme %d ms",
	silent = "Sessiz nişan", d_silent = "Kamerayı oynatmadan atışları yönlendirir.",
	mousehook = "Fare kancası", d_mousehook = "Mouse.Hit'i de yönlendirir. FPS düşürür, atışlar takip etmezse açın.",
	sil_fov = "Sessiz alan", sil_hit = "Vuruş şansı",
	sil_ok = "Kancalar ilk açışınızda kurulur.",
	sil_no = "Bu executor'da kancalar yok.",
	sil_legit = "Legit modu açıkken devre dışı.",
	esp = "ESP", d_esp = "Tüm oyuncu görsellerinin ana şalteri.",
	maxp = "Çizilecek maks. oyuncu", d_maxp = "Yalnızca en yakın oyunculara görsel çizilir. Düşük değer daha hızlıdır.",
	wh = "Duvar arkası görüş (WH)", d_wh = "Duvarların arkasını gösterir. WH düğmesiyle de açılır.",
	chams = "Chams", d_chams = "Parlayan vücut dolgusu. Düşman yaklaştıkça daha pahalıdır.",
	outline = "Kontur", fill = "Dolgu gücü",
	boxes = "Kutular", names = "Adlar", hptext = "Can yazısı", hpbar = "Can çubuğu",
	distance = "Mesafe", tool = "Tutulan eşya",
	tracers = "Hedef çizgileri", d_tracers = "Ekrandan her düşmana çizgi çeker.",
	tfrom = "Çizgi başlangıcı", color = "Renk", range = "Menzil",
	fullbright = "Tam aydınlık", nofog = "Sis yok", cfov = "Özel görüş açısı", fovval = "Görüş açısı",
	fpsboost = "FPS artırıcı", d_fpsboost = "Gölge ve ekran efektleri kapalı, düşük kalite, arazi süsü yok.",
	autoperf = "Otomatik performans", d_autoperf = "FPS düşünce ESP detayını kendiliğinden azaltır.",
	tier = "Performans seviyesi", fps_lbl = "FPS",
	cross = "Artı imleç", d_cross = "Ekranın ortasına bir artı imleç çizer.",
	xsize = "Boyut", xgap = "Boşluk", xcolor = "Artı rengi",
	hud = "Durum paneli", d_hud = "FPS, ping ve legit seviyesini gösterir.",
	usage = "Bugünkü aktif nişan", budget_on = "Günlük sınır", d_budget_on = "Günlük bu süreden sonra yardımı duraklatır.",
	budget = "Günlük süre", rest_on = "Otomatik mola", d_rest_on = "Uzun kesintisiz kullanımdan sonra yardımı duraklatır.",
	rest_every = "Mola aralığı", rest_for = "Mola süresi", reset_usage = "Bugünkü kullanımı sıfırla",
	humanize = "Nişanı insanlaştır", d_humanize = "Nişan hatası, karışık kafa-gövde, süre sınırlı kilitler.",
	safety_note = "Hiçbir betik ban korumasını garanti edemez. Bunlar riskli davranış kalıplarını azaltır, riski ortadan kaldırmaz. Diğer oyuncular yine de sizi bildirebilir.",
	slot = "Yuva", save = "Kaydet", load = "Yükle", reset = "Varsayılana dön",
	auto = "Açılışta otomatik yükle", d_auto = "Son kullanılan yuvayı yükler.",
	scale = "Arayüz boyutu", accent = "Vurgu rengi", lang = "Dil", unload = "Betiği kaldır",
	m_saved = "Yuva %s kaydedildi", m_saved_mem = "Yuva %s kaydedildi (yalnızca bellek)", m_loaded = "Yuva %s yüklendi",
	m_empty = "Yuva %s boş", m_corrupt = "Yuva %s bozuk", m_reset = "Varsayılanlara döndürüldü", m_ready = "Hazır",
	f_status = "düşman %d | alanda %d | engelli %d | %s%s", f_idle = "boşta",
	f_lock = "kilit %s > %s", f_silent = " | sessiz %s", f_perf = " | perf %d", f_error = "'%s' bölümünde hata - konsola bakın",
	f_paused_budget = "yardım duraklatıldı: günlük sınır doldu", f_paused_rest = "yardım duraklatıldı: moladasınız (%d dk kaldı)",
	w_budget = "Günlük sınıra yaklaşıldı",
	h_fmt = "FPS %d | Ping %d ms | %s", h_legit = "Legit: %s", h_off = "Legit kapalı",
	i_ver = "Sürüm", i_exec = "Executor", i_hooks = "Kancalar mevcut", i_hookst = "Sessiz nişan kancaları", i_fs = "Dosya depolama",
	i_tracked = "Takip edilen", yes = "Evet", no = "Hayır", active = "Aktif", idle = "Boşta",
	i_note1 = "Kamera yalnızca kilitliyken değiştirilir. Oyundaki başka hiçbir şey değiştirilmez.",
	i_note2 = "Düşük profil: rastgele arayüz adları, korumalı GUI, kancalar yalnızca istenince kurulur.",
	o_Button = "Düğme", o_Always = "Sürekli", o_Press = "Basılı", o_Smart = "Akıllı", o_Closest = "En yakın",
	o_Head = "Kafa", o_Body = "Gövde", o_Crosshair = "Merkez", o_Distance = "Mesafe", o_Health = "Can",
	o_Linear = "Doğrusal", o_Smooth = "Yumuşak", o_Human = "Doğal", o_Bottom = "Alt", o_Center = "Merkez",
	o_Subtle = "Hafif", o_Balanced = "Dengeli", o_Strict = "Sıkı", o_Team = "Takım",
	o_Red = "Kırmızı", o_Orange = "Turuncu", o_Yellow = "Sarı", o_Green = "Yeşil", o_Cyan = "Turkuaz",
	o_Blue = "Mavi", o_Purple = "Mor", o_Pink = "Pembe", o_White = "Beyaz", o_en = "English", o_tr = "Türkçe",
},
}

local LANG = (readFile("lang.txt") or ""):match("%a+")
if LANG ~= "en" and LANG ~= "tr" then LANG = mem._rm_lang end
if LANG ~= "en" and LANG ~= "tr" then LANG = nil end

local function loc(k, fb)
	local t = TR[LANG or "en"]
	return (t and t[k]) or TR.en[k] or fb or k
end
local texts = {}
local function tx(obj, key, fb)
	obj.Text = loc(key, fb)
	table.insert(texts, {obj, key, fb})
end
local function relang()
	for _, e in ipairs(texts) do
		if e[1].Parent then e[1].Text = loc(e[2], e[3]) end
	end
end

-- ===== shared state =====
local ui = {dyn = {}, rects = {}}
local rt = {locked = false, current = nil, curPart = nil, rmb = false, tracked = 0,
	dbg = {n = 0, fov = 0, wall = 0}, silentPart = nil, silentPos = nil, rolled = true, rollAt = 0,
	sOb = nil, sLast = 0, lockAt = 0, seed = 0, useHead = true, err = Vector3.zero, errTarget = Vector3.zero,
	errAt = 0, holdStart = 0, holdLen = 3, coolUntil = 0, lastUse = 0, cont = 0, restUntil = 0,
	pause = nil, warned = false, effAt = 0, tier = 0, fps = 60, low = 0, high = 0}
local conns, objs = {}, {}
local function bind(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end

local function fail(name, err)
	warn("[rm] " .. name .. " failed: " .. tostring(err))
	if ui.footer then
		ui.footer.Text = string.format(loc("f_error"), name)
		ui.flashUntil = os.clock() + 8
	end
end
local function stage(name, fn)
	local ok, err = pcall(fn)
	if not ok then fail(name, err) end
	return ok
end

-- time slicing: short slices so a tablet never misses several frames in a row
local lastYield = os.clock()
local function ts()
	if os.clock() - lastYield > 0.004 then
		task.wait()
		lastYield = os.clock()
	end
end

-- ===== theme + helpers =====
local TH = {
	bg = Color3.fromRGB(15, 16, 21), panel = Color3.fromRGB(23, 25, 33), row = Color3.fromRGB(31, 34, 45),
	off = Color3.fromRGB(58, 62, 80), text = Color3.fromRGB(236, 238, 246), sub = Color3.fromRGB(135, 140, 162),
	danger = Color3.fromRGB(190, 55, 60), good = Color3.fromRGB(46, 160, 80),
}
local ACCENTS = {Color3.fromRGB(46, 160, 100), Color3.fromRGB(70, 120, 235), Color3.fromRGB(160, 80, 220),
	Color3.fromRGB(230, 100, 55), Color3.fromRGB(230, 70, 120)}

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do i[k] = v end
	i.Parent = parent
	return i
end
local function corner(i, r) new("UICorner", {CornerRadius = UDim.new(0, r or 8)}, i) end
local function isPress(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
local function isMove(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement end
local function upd(inst, prop, val) if inst[prop] ~= val then inst[prop] = val end end

-- ===== mount (random name, protected, hidden container) =====
local gui = Instance.new("ScreenGui")
gui.Name = rname(math.random(8, 14)); gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.DisplayOrder = 999; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
	if syn and syn.protect_gui then syn.protect_gui(gui)
	elseif protectgui then protectgui(gui) end
end)
do
	local ok = false
	if gethui then ok = pcall(function() gui.Parent = gethui() end) and gui.Parent ~= nil end
	if not ok then ok = pcall(function() gui.Parent = game:GetService("CoreGui") end) and gui.Parent ~= nil end
	if not ok then gui.Parent = LP:WaitForChild("PlayerGui") end
end
local espFolder = Instance.new("Folder", gui)
espFolder.Name = rname(8)

local ring = Instance.new("Frame", gui)
ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.5)
ring.BackgroundTransparency = 1; ring.Visible = false
Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
do
	local st = Instance.new("UIStroke", ring)
	st.Color = Color3.new(1, 1, 1); st.Thickness = 1.5; st.Transparency = 0.35
end

-- flat overlay layer for boxes / names / bars / tracers (created before the menu so the menu stays on top)
local overlay = Instance.new("Frame")
overlay.Name = rname(8); overlay.BackgroundTransparency = 1; overlay.BorderSizePixel = 0
overlay.Size = UDim2.fromScale(1, 1); overlay.Active = false; overlay.Parent = gui

-- ===== first-run language picker =====
if not LANG then
	local done
	local card = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(320, 170), BackgroundColor3 = TH.bg}, gui)
	corner(card, 12)
	new("UIScale", {Scale = S.UIScale}, card)
	new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 16), Size = UDim2.new(1, 0, 0, 24),
		Text = "Select language / Dil seçin", TextColor3 = TH.text, Font = Enum.Font.GothamBold, TextSize = 15}, card)
	new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 44), Size = UDim2.new(1, -20, 0, 30),
		Text = "You can change it later in Config / Daha sonra Ayarlar'dan değiştirebilirsiniz",
		TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true}, card)
	local function langBtn(label, x, code)
		local b = new("TextButton", {Position = UDim2.fromOffset(x, 92), Size = UDim2.fromOffset(130, 52), Text = label,
			Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = ACCENTS[1]}, card)
		corner(b, 10)
		b.Activated:Connect(function() done = code end)
	end
	langBtn("English", 20, "en")
	langBtn("Türkçe", 170, "tr")
	repeat task.wait(0.1) until done or not gui.Parent
	pcall(function() card:Destroy() end)
	if not done then return end
	LANG = done
	mem._rm_lang = done
	writeFile("lang.txt", done)
end
ST.Lang = LANG

-- ===== players / characters =====
local nextFind = {}
local CONTAINERS = {"Characters", "Players", "Live", "Alive", "Entities", "Fighters"}
local function getChar(p)
	local c = p.Character
	if c and c.Parent then return c end
	if os.clock() < (nextFind[p] or 0) then return nil end
	nextFind[p] = os.clock() + 2
	local m = workspace:FindFirstChild(p.Name)
	if m and m:IsA("Model") then return m end
	for _, n in ipairs(CONTAINERS) do
		local f = workspace:FindFirstChild(n)
		if f then
			local mm = f:FindFirstChild(p.Name)
			if mm and mm:IsA("Model") then return mm end
		end
	end
	return nil
end

local function isEnemy(p)
	if p == LP then return false end
	if S.TeamCheck and p.Team ~= nil and p.Team == LP.Team then return false end
	return true
end

local function hpOf(o)
	if o.hum then return o.hum.Health, math.max(o.hum.MaxHealth, 1) end
	return 100, 100
end

local function espColor(p)
	if S.EspColor == "Team" then return (p.Team and p.TeamColor.Color) or Color3.fromRGB(255, 70, 70) end
	return PALETTE[S.EspColor] or Color3.fromRGB(255, 70, 70)
end

-- ===== raycast helpers (filter set once, not per ray) =====
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = true
local rpChar
local function syncRP()
	local c = LP.Character
	if c ~= rpChar then rpChar = c; rp.FilterDescendantsInstances = c and {c} or {} end
end
local fc = {pos = Vector3.zero, half = Vector2.zero, now = 0}
local function los(part, char)
	local hit = workspace:Raycast(fc.pos, part.Position - fc.pos, rp)
	return not hit or hit.Instance:IsDescendantOf(char)
end

-- ===== effect slot pool (reused, never created/destroyed per player) =====
local slots, MAXSLOTS = {}, 12
local function makeSlot()
	local s = {}
	local hl = Instance.new("Highlight")
	hl.FillTransparency = 0.6; hl.OutlineTransparency = 0; hl.Enabled = false; hl.Parent = espFolder
	s.hl = hl
	s.edges = {}
	for i = 1, 4 do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0; f.Visible = false; f.Parent = overlay
		s.edges[i] = f
	end
	local bb = Instance.new("Frame")
	bb.BackgroundColor3 = Color3.new(0, 0, 0); bb.BorderSizePixel = 0; bb.Visible = false; bb.Parent = overlay
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 1); bar.Position = UDim2.fromScale(0, 1); bar.Size = UDim2.fromScale(1, 1)
	bar.BorderSizePixel = 0; bar.BackgroundColor3 = Color3.fromRGB(60, 255, 90); bar.Parent = bb
	s.barBack, s.bar = bb, bar
	local tag = Instance.new("TextLabel")
	tag.AnchorPoint = Vector2.new(0.5, 1); tag.Size = UDim2.fromOffset(240, 14); tag.BackgroundTransparency = 1
	tag.Font = Enum.Font.GothamBold; tag.TextSize = 12; tag.TextStrokeTransparency = 0.4
	tag.TextColor3 = Color3.new(1, 1, 1); tag.Text = ""; tag.Visible = false; tag.Parent = overlay
	s.tag = tag
	local tr = Instance.new("Frame")
	tr.AnchorPoint = Vector2.new(0.5, 0.5); tr.BorderSizePixel = 0; tr.Visible = false; tr.Parent = overlay
	s.tr = tr
	return s
end

local function hideSlot(s)
	if s.shown == false then return end
	s.shown = false
	for i = 1, 4 do s.edges[i].Visible = false end
	s.barBack.Visible = false; s.tag.Visible = false; s.tr.Visible = false
	s.boxOn, s.barOn, s.tagOn, s.trOn, s.fl = nil, nil, nil, nil, nil
end

local function release(o)
	local s = o.slot
	if s then
		s.used = nil
		s.hl.Enabled = false; s.hl.Adornee = nil
		hideSlot(s)
		o.slot = nil
	end
end

local function claim(o)
	for _, s in ipairs(slots) do
		if not s.used then s.used = o; o.slot = s; return end
	end
	if #slots < MAXSLOTS then
		local s = makeSlot()
		s.used = o; o.slot = s
		table.insert(slots, s)
	end
end

local function clear(p)
	local o = objs[p]
	if o then release(o); objs[p] = nil end
end

-- ===== world helpers =====
local orig = {}
for _, k in ipairs({"Brightness", "ClockTime", "GlobalShadows", "Ambient", "OutdoorAmbient", "FogEnd", "FogStart"}) do
	orig[k] = Lighting[k]
end
local boost = {on = false, saved = nil}
local function restoreLighting()
	for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end
	if boost.on then pcall(function() Lighting.GlobalShadows = false end) end
end
local function setBoost(on)
	if on == boost.on then return end
	boost.on = on
	if on then
		local sv = {fx = {}}
		boost.saved = sv
		pcall(function()
			sv.shadows = Lighting.GlobalShadows
			Lighting.GlobalShadows = false
			for _, c in ipairs(Lighting:GetChildren()) do
				if c:IsA("PostEffect") then sv.fx[c] = {"Enabled", c.Enabled}; c.Enabled = false
				elseif c:IsA("Atmosphere") then sv.fx[c] = {"Density", c.Density}; c.Density = 0 end
			end
		end)
		pcall(function() local r = settings().Rendering; sv.q = r.QualityLevel; r.QualityLevel = Enum.QualityLevel.Level01 end)
		pcall(function() sv.deco = workspace.Terrain.Decoration; workspace.Terrain.Decoration = false end)
	else
		local sv = boost.saved
		boost.saved = nil
		if not sv then return end
		pcall(function() if sv.shadows ~= nil then Lighting.GlobalShadows = sv.shadows end end)
		pcall(function() for c, kv in pairs(sv.fx) do if c.Parent then c[kv[1]] = kv[2] end end end)
		pcall(function() if sv.q then settings().Rendering.QualityLevel = sv.q end end)
		pcall(function() if sv.deco ~= nil then workspace.Terrain.Decoration = sv.deco end end)
	end
end

local pingCache, pingAt = 0, 0
local function getPing()
	if os.clock() - pingAt > 1 then
		pingAt = os.clock()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if ok and type(v) == "number" then pingCache = v end
	end
	return pingCache
end

-- performance tiers (set by the auto-performance governor)
local TIER_K = {99, 5, 3, 2}
local TIER_SCAN = {0.15, 0.22, 0.30, 0.45}
local function effK() return math.max(1, math.min(S.MaxPlayers, TIER_K[rt.tier + 1] or 2)) end

-- ===== effective aim settings =====
local PROFILE = {
	Subtle   = {fov = 200, str = 45, speed = 280, react = 90,  jit = 15, dead = 0.3, head = 0.5,  err = 0.35, hold = 3.5},
	Balanced = {fov = 130, str = 30, speed = 190, react = 150, jit = 25, dead = 0.4, head = 0.35, err = 0.6,  hold = 2.5},
	Strict   = {fov = 90,  str = 20, speed = 130, react = 220, jit = 35, dead = 0.5, head = 0.25, err = 0.9,  hold = 1.8},
}
local eff = {fov = 160, str = 40, speed = 360, react = 0, jit = 0, dead = 0.3, wall = false, style = "Smooth",
	silent = false, dist = 800, part = "Smart", lead = 0, mode = "Button", head = 1, err = 0, hold = 0}
local function computeEff()
	if S.Legit then
		local P = PROFILE[S.LegitLevel] or PROFILE.Balanced
		eff.fov = math.min(S.AimFOV, P.fov)
		eff.str = math.min(S.Strength, P.str)
		eff.speed = math.min(S.MaxSpeed, P.speed)
		eff.react = math.max(S.React, P.react)
		eff.jit = math.max(S.Jitter, P.jit)
		eff.dead = math.max(S.Deadzone, P.dead)
		eff.wall = true
		eff.style = "Human"
		eff.silent = false
		eff.dist = math.min(S.AimDist, 450)
		eff.mode = "Press"
		eff.part = "Smart"
		eff.head, eff.err, eff.hold = P.head, P.err, P.hold
	else
		eff.fov = S.AimFOV; eff.str = S.Strength; eff.speed = S.MaxSpeed; eff.react = S.React
		eff.jit = S.Jitter; eff.dead = S.Deadzone; eff.wall = S.AimWall; eff.style = S.Style
		eff.silent = S.Silent; eff.dist = S.AimDist; eff.mode = S.AimMode; eff.part = S.AimPart
		if S.Humanize then eff.head, eff.err, eff.hold = 0.7, 0.3, 6 else eff.head, eff.err, eff.hold = 1, 0, 0 end
	end
	eff.lead = S.Lead
end
computeEff()

-- ===== silent aim hooks (lazy; the expensive __index hook is separate and optional) =====
local canHook = (hookmetamethod and getnamecallmethod and checkcaller and newcclosure) ~= nil
local hooksInstalled, indexInstalled = false, false
local function installHooks()
	if hooksInstalled or not canHook then return end
	hooksInstalled = true
	local ok, err = pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local pos = rt.silentPos
			if pos and rt.rolled then
				local m = getnamecallmethod()
				if self == workspace and (m == "Raycast" or m == "FindPartOnRay" or m == "FindPartOnRayWithIgnoreList" or m == "FindPartOnRayWithWhitelist") then
					if not checkcaller() then
						local n = select("#", ...)
						local a = {...}
						if m == "Raycast" then
							if typeof(a[1]) == "Vector3" and typeof(a[2]) == "Vector3" then
								local v = pos - a[1]
								if v.Magnitude > 0.001 then
									a[2] = v.Unit * a[2].Magnitude
									return oldNamecall(self, unpack(a, 1, n))
								end
							end
						elseif typeof(a[1]) == "Ray" then
							local v = pos - a[1].Origin
							if v.Magnitude > 0.001 then
								a[1] = Ray.new(a[1].Origin, v.Unit * a[1].Direction.Magnitude)
								return oldNamecall(self, unpack(a, 1, n))
							end
						end
					end
				elseif self == Camera and (m == "ScreenPointToRay" or m == "ViewportPointToRay") then
					if not checkcaller() then
						local o = Camera.CFrame.Position
						local v = pos - o
						if v.Magnitude > 0.001 then return Ray.new(o, v.Unit) end
					end
				end
			end
			return oldNamecall(self, ...)
		end))
		R.unhook = function()
			rt.silentPart, rt.silentPos = nil, nil
			pcall(function() hookmetamethod(game, "__namecall", oldNamecall) end)
		end
	end)
	if not ok then hooksInstalled = false; fail("hooks", err) end
end

local function installIndexHook()
	if indexInstalled or not canHook then return end
	indexInstalled = true
	local ok, err = pcall(function()
		local oldIndex
		oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, k)
			local pos = rt.silentPos
			if pos and rt.rolled and self == Mouse and not checkcaller() then
				if k == "Hit" then return CFrame.new(pos) end
				if k == "Target" then return rt.silentPart end
				if k == "UnitRay" then
					local o = Camera.CFrame.Position
					local v = pos - o
					if v.Magnitude > 0.001 then return Ray.new(o, v.Unit) end
				end
			end
			return oldIndex(self, k)
		end))
		R.unhookIndex = function() pcall(function() hookmetamethod(game, "__index", oldIndex) end) end
	end)
	if not ok then indexInstalled = false; fail("hooks", err) end
end

-- =====================================================================
-- STAGE 1: UI (only the open tab is built, in small slices)
-- =====================================================================
stage("ui", function()
	local accentIdx, refreshers = 1, {}
	local ON = ACCENTS[1]
	local advRows, legitRows = {}, {}
	local function dyn(fn) table.insert(ui.dyn, fn) end
	local function A(r) r.Visible = not S.Legit; table.insert(advRows, r); return r end
	local function L(r) r.Visible = S.Legit; table.insert(legitRows, r); return r end

	local function drag(handle, target)
		local dragging, startPos, startInput
		bind(handle.InputBegan, function(i)
			if isPress(i) then
				dragging = true; startInput = i.Position; startPos = target.Position
				local c; c = i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then dragging = false; c:Disconnect() end
				end)
			end
		end)
		bind(UIS.InputChanged, function(i)
			if dragging and isMove(i) then
				local d = i.Position - startInput
				target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
	end

	-- window
	local W, H = 520, 340
	local menu = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H), BackgroundColor3 = TH.bg, Visible = false}, gui)
	corner(menu, 12)
	local uiscale = new("UIScale", {Scale = S.UIScale}, menu)
	table.insert(refreshers, function() uiscale.Scale = S.UIScale end)
	ui.menu = menu
	table.insert(ui.rects, menu)

	local header = new("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = TH.panel}, menu)
	corner(header, 12)
	new("Frame", {Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 14), BackgroundColor3 = TH.panel, BorderSizePixel = 0}, header)
	local dot = new("Frame", {Position = UDim2.fromOffset(12, 13), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = ON}, header)
	corner(dot, 6)
	table.insert(refreshers, function() dot.BackgroundColor3 = ON end)
	new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.fromOffset(70, 38),
		Text = "RIVALS", TextColor3 = TH.text, Font = Enum.Font.GothamBold, TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left}, header)
	new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(100, 0), Size = UDim2.fromOffset(30, 38),
		Text = "v6", TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left}, header)
	local pill = new("TextLabel", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0),
		Size = UDim2.fromOffset(130, 20), BackgroundColor3 = TH.row, TextColor3 = TH.sub,
		Font = Enum.Font.GothamBold, TextSize = 10, Text = ""}, header)
	corner(pill, 10)
	dyn(function()
		if S.Legit then
			pill.Text = string.format(loc("h_legit"), loc("o_" .. S.LegitLevel))
			pill.TextColor3 = TH.good
		else
			pill.Text = loc("h_off")
			pill.TextColor3 = Color3.fromRGB(235, 120, 120)
		end
	end)
	drag(header, menu)
	local closeBtn = new("TextButton", {Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -38, 0, 0),
		BackgroundTransparency = 1, Text = "X", TextColor3 = Color3.fromRGB(255, 120, 120),
		Font = Enum.Font.GothamBold, TextSize = 14}, header)
	bind(closeBtn.Activated, function() menu.Visible = false end)

	local footer = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 12, 1, -24),
		Size = UDim2.new(1, -24, 0, 18), TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, Text = ""}, menu)
	ui.footer = footer
	footer.Text = loc("m_ready")
	function ui.flash(text) footer.Text = text; ui.flashUntil = os.clock() + 3.5 end

	local sidebar = new("ScrollingFrame", {Position = UDim2.fromOffset(8, 46), Size = UDim2.new(0, 100, 1, -76),
		BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), ScrollBarThickness = 0}, menu)
	local sbLay = new("UIListLayout", {Padding = UDim.new(0, 4)}, sidebar)
	bind(sbLay:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		sidebar.CanvasSize = UDim2.fromOffset(0, sbLay.AbsoluteContentSize.Y)
	end)

	local pages, tabBtns, curTab = {}, {}, "Aim"
	local builders, built, building = {}, {}, {}
	local function syncCanvas(pg)
		local lay = pg:FindFirstChildOfClass("UIListLayout")
		if lay then pg.CanvasSize = UDim2.fromOffset(0, lay.AbsoluteContentSize.Y + 8) end
	end
	local function ensureBuilt(name)
		if built[name] then return end
		built[name] = true
		building[name] = true
		local b = builders[name]
		if b then
			local ok, err = pcall(b, pages[name])
			if not ok then fail("tab " .. name, err) end
		end
		building[name] = nil
		syncCanvas(pages[name])
	end
	local function selectTab(name)
		curTab = name
		ensureBuilt(name)
		for n, pg in pairs(pages) do pg.Visible = (n == name) end
		for n, t in pairs(tabBtns) do
			local on = (n == name)
			t.btn.BackgroundColor3 = on and TH.panel or TH.row
			t.btn.TextColor3 = on and TH.text or TH.sub
			t.bar.Visible = on
			t.bar.BackgroundColor3 = ON
		end
		if pages[name] then syncCanvas(pages[name]) end
	end

	local function newTab(name, labelKey, builder)
		local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 32), Font = Enum.Font.GothamBold, TextSize = 12,
			BackgroundColor3 = TH.row, AutoButtonColor = false, TextColor3 = TH.sub,
			TextXAlignment = Enum.TextXAlignment.Left}, sidebar)
		corner(b, 8)
		new("UIPadding", {PaddingLeft = UDim.new(0, 14)}, b)
		tx(b, labelKey)
		local bar = new("Frame", {Position = UDim2.new(0, -10, 0.2, 0), Size = UDim2.new(0, 3, 0.6, 0),
			BackgroundColor3 = ON, BorderSizePixel = 0, Visible = false}, b)
		corner(bar, 2)
		tabBtns[name] = {btn = b, bar = bar}
		local pg = new("ScrollingFrame", {Position = UDim2.fromOffset(116, 46), Size = UDim2.new(1, -124, 1, -76),
			BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), ScrollBarThickness = 3,
			ScrollBarImageColor3 = TH.off, Visible = false}, menu)
		local lay = new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
		bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), function()
			if not building[name] then syncCanvas(pg) end
		end)
		pages[name] = pg
		builders[name] = builder
		bind(b.Activated, function() selectTab(name) end)
		return pg
	end

	-- ===== components (each returns its row; time-sliced) =====
	local function section(pg, key)
		local l = new("TextLabel", {Size = UDim2.new(1, -6, 0, 22), BackgroundTransparency = 1, TextColor3 = TH.sub,
			Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, pg)
		tx(l, key); ts()
		return l
	end

	local function note(pg, key, h)
		local l = new("TextLabel", {Size = UDim2.new(1, -6, 0, h or 44), BackgroundTransparency = 1, TextColor3 = TH.sub,
			Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top}, pg)
		tx(l, key); ts()
		return l
	end

	local function dynNote(pg, h, fn)
		local l = new("TextLabel", {Size = UDim2.new(1, -6, 0, h or 24), BackgroundTransparency = 1, TextColor3 = TH.sub,
			Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top, Text = ""}, pg)
		dyn(function() l.Text = fn() end)
		pcall(function() l.Text = fn() end)
		ts()
		return l
	end

	local function infoRow(pg, labelKey, fn)
		local row = new("Frame", {Size = UDim2.new(1, -6, 0, 30), BackgroundColor3 = TH.row}, pg)
		corner(row, 8)
		local l = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0),
			TextColor3 = TH.text, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left}, row)
		tx(l, labelKey)
		local v = new("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
			Size = UDim2.new(0.5, -12, 1, 0), TextColor3 = TH.sub, Font = Enum.Font.GothamBold, TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right, Text = ""}, row)
		dyn(function() v.Text = tostring(fn()) end)
		pcall(function() v.Text = tostring(fn()) end)
		ts()
		return row
	end

	local function toggle(pg, key, labelKey, descKey, after, store)
		store = store or S
		local row = new("TextButton", {Size = UDim2.new(1, -6, 0, descKey and 54 or 36), BackgroundColor3 = TH.row,
			Text = "", AutoButtonColor = false}, pg)
		corner(row, 8)
		local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, descKey and 6 or 0),
			Size = UDim2.new(1, -70, 0, descKey and 18 or 36), TextColor3 = TH.text, Font = Enum.Font.GothamMedium,
			TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, row)
		tx(lbl, labelKey)
		if descKey then
			local d = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 25),
				Size = UDim2.new(1, -72, 0, 26), TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 10,
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, row)
			tx(d, descKey)
		end
		local sw = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(40, 20), BackgroundColor3 = TH.off}, row)
		corner(sw, 10)
		local knob = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1)}, sw)
		corner(knob, 8)
		local function refresh()
			local on = store[key]
			sw.BackgroundColor3 = on and ON or TH.off
			knob.Position = on and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if after then after() end
		end
		table.insert(refreshers, refresh)
		bind(row.Activated, function() store[key] = not store[key]; refresh() end)
		refresh(); ts()
		return row
	end

	local function slider(pg, key, labelKey, min, max, step, suffix, descKey)
		local row = new("Frame", {Size = UDim2.new(1, -6, 0, descKey and 64 or 50), BackgroundColor3 = TH.row}, pg)
		corner(row, 8)
		local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -100, 0, 18),
			TextColor3 = TH.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, row)
		tx(lbl, labelKey)
		if descKey then
			local d = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 22), Size = UDim2.new(1, -24, 0, 14),
				TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd}, row)
			tx(d, descKey)
		end
		local val = new("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 5),
			Size = UDim2.fromOffset(90, 18), TextColor3 = TH.sub, Font = Enum.Font.GothamBold, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right, Text = ""}, row)
		local barY = descKey and 46 or 34
		local bar = new("Frame", {Position = UDim2.new(0, 12, 0, barY), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = TH.off}, row)
		corner(bar, 3)
		local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = ON}, bar)
		corner(fill, 3)
		local knob = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1)}, bar)
		corner(knob, 7)
		local hit = new("TextButton", {Position = UDim2.new(0, 0, 0, barY - 12), Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1, Text = ""}, row)

		local function refresh()
			local f = math.clamp((S[key] - min) / (max - min), 0, 1)
			fill.Size = UDim2.fromScale(f, 1); knob.Position = UDim2.fromScale(f, 0.5)
			fill.BackgroundColor3 = ON
			val.Text = (step < 1 and string.format("%.2f", S[key]) or tostring(S[key])) .. (suffix or "")
		end
		local function setFrac(f)
			local v = min + math.clamp(f, 0, 1) * (max - min)
			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
			S[key] = v; refresh()
		end
		table.insert(refreshers, refresh)

		local dragging = false
		local function fromInput(pos) setFrac((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)) end
		bind(hit.InputBegan, function(i)
			if isPress(i) then
				dragging = true; pg.ScrollingEnabled = false; fromInput(i.Position)
				local c; c = i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then
						dragging = false; pg.ScrollingEnabled = true; c:Disconnect()
					end
				end)
			end
		end)
		bind(UIS.InputChanged, function(i) if dragging and isMove(i) then fromInput(i.Position) end end)
		refresh(); ts()
		return row
	end

	local function segmented(pg, key, labelKey, options, store, onChange, descKey)
		store = store or S
		local row = new("Frame", {Size = UDim2.new(1, -6, 0, descKey and 72 or 58), BackgroundColor3 = TH.row}, pg)
		corner(row, 8)
		local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -24, 0, 18),
			TextColor3 = TH.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, row)
		tx(lbl, labelKey)
		if descKey then
			local d = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 22), Size = UDim2.new(1, -24, 0, 14),
				TextColor3 = TH.sub, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd}, row)
			tx(d, descKey)
		end
		local holder = new("Frame", {Position = UDim2.new(0, 8, 0, descKey and 40 or 28), Size = UDim2.new(1, -16, 0, 26),
			BackgroundTransparency = 1}, row)
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder}, holder)
		local btns = {}
		local function refresh()
			for opt, b in pairs(btns) do
				local on = store[key] == opt
				b.BackgroundColor3 = on and ON or TH.off
				b.TextColor3 = on and Color3.new(1, 1, 1) or TH.sub
			end
		end
		local n = #options
		for idx, opt in ipairs(options) do
			local b = new("TextButton", {LayoutOrder = idx, Size = UDim2.new(1 / n, -math.ceil(4 * (n - 1) / n), 1, 0),
				Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false, BackgroundColor3 = TH.off}, holder)
			corner(b, 6)
			tx(b, "o_" .. opt, opt)
			btns[opt] = b
			bind(b.Activated, function()
				store[key] = opt; refresh()
				if onChange then onChange(opt) end
			end)
		end
		table.insert(refreshers, refresh)
		refresh(); ts()
		return row
	end

	local function choice(pg, key, labelKey, values)
		local row = new("TextButton", {Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = TH.row, Text = "", AutoButtonColor = false}, pg)
		corner(row, 8)
		local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -120, 1, 0),
			TextColor3 = TH.text, Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, row)
		tx(lbl, labelKey)
		local pillL = new("TextLabel", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(92, 22), BackgroundColor3 = TH.off, Font = Enum.Font.GothamBold, TextSize = 11,
			TextColor3 = Color3.new(1, 1, 1), Text = ""}, row)
		corner(pillL, 6)
		local function refresh()
			pillL.Text = loc("o_" .. tostring(S[key]), tostring(S[key]))
			local c = PALETTE[S[key]]
			pillL.BackgroundColor3 = c or TH.off
			pillL.TextColor3 = (c and (c.R + c.G + c.B > 1.9)) and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
		end
		table.insert(refreshers, refresh)
		bind(row.Activated, function()
			local i = table.find(values, S[key]) or 0
			S[key] = values[i % #values + 1]; refresh()
		end)
		refresh(); ts()
		return row
	end

	local function action(pg, labelKey, color, fn)
		local b = new("TextButton", {Size = UDim2.new(1, -6, 0, 36), Font = Enum.Font.GothamBold, TextSize = 13,
			TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = color}, pg)
		corner(b, 8)
		tx(b, labelKey)
		bind(b.Activated, fn)
		ts()
		return b
	end

	local function refreshAll()
		ON = ACCENTS[accentIdx]
		for _, f in ipairs(refreshers) do f() end
		selectTab(curTab)
	end
	ui.refreshAll = refreshAll

	local function setLang(v)
		if v ~= "en" and v ~= "tr" then return end
		LANG = v; mem._rm_lang = v
		writeFile("lang.txt", v)
		relang(); refreshAll()
		for _, f in ipairs(ui.dyn) do pcall(f) end
	end

	-- row visibility for legit mode
	local advState, advN, legN
	dyn(function()
		if advState ~= S.Legit or advN ~= #advRows or legN ~= #legitRows then
			advState = S.Legit; advN = #advRows; legN = #legitRows
			for _, r in ipairs(advRows) do r.Visible = not S.Legit end
			for _, r in ipairs(legitRows) do r.Visible = S.Legit end
		end
	end)

	-- ===== config =====
	mem._rm_cfg = mem._rm_cfg or {}
	local function path(n) return DIR .. "/slot" .. n .. ".json" end
	local lastAuto
	local function autoWrite()
		local v = ST.Auto and tostring(ST.Slot) or "0"
		if v ~= lastAuto then lastAuto = v; writeFile("auto.txt", v) end
	end
	local function saveCfg(n)
		local d = {}
		for k, v in pairs(S) do d[k] = v end
		d._accent = accentIdx
		local json = HttpService:JSONEncode(d)
		if hasFS and pcall(writefile, path(n), json) then return string.format(loc("m_saved"), n) end
		mem._rm_cfg[n] = json
		return string.format(loc("m_saved_mem"), n)
	end
	local function loadCfg(n)
		local json
		if hasFS and isfile(path(n)) then json = readfile(path(n)) end
		json = json or mem._rm_cfg[n]
		if not json then return string.format(loc("m_empty"), n) end
		local ok, d = pcall(HttpService.JSONDecode, HttpService, json)
		if not ok or type(d) ~= "table" then return string.format(loc("m_corrupt"), n) end
		resetLegit()
		for k, v in pairs(S) do
			if d[k] ~= nil and type(d[k]) == type(v) then S[k] = d[k] end
		end
		if type(d._accent) == "number" and ACCENTS[d._accent] then accentIdx = d._accent end
		syncLegit()
		refreshAll()
		return string.format(loc("m_loaded"), n)
	end

	-- ===== floating buttons =====
	local function makeFab(text, pos, size, color, onTap)
		local b = new("TextButton", {Size = UDim2.fromOffset(size, size), Position = pos, BackgroundColor3 = color,
			Text = text, AutoButtonColor = false, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
			TextSize = size > 50 and 14 or 11}, gui)
		corner(b, size / 2)
		table.insert(ui.rects, b)
		local down, moved, start, p0
		bind(b.InputBegan, function(i)
			if isPress(i) then down = true; moved = false; start = i.Position; p0 = b.Position end
		end)
		bind(UIS.InputChanged, function(i)
			if down and isMove(i) then
				local d = i.Position - start
				if d.Magnitude > 8 then moved = true end
				if moved then b.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y) end
			end
		end)
		bind(b.InputEnded, function(i)
			if isPress(i) and down then
				down = false
				if not moved then onTap(b) end
			end
		end)
		return b
	end

	local whBtn
	local function syncWH()
		if whBtn then whBtn.BackgroundColor3 = S.Wallhack and TH.good or TH.danger end
	end
	local function hookCheck() if S.Silent and not S.Legit then installHooks() end end
	local function indexCheck() if S.Silent and S.MouseHook and not S.Legit then installIndexHook() end end

	-- ===== tabs (lazy builders) =====
	newTab("Aim", "tab_aim", function(pg)
		section(pg, "s_aimbot")
		toggle(pg, "Aim", "aim", "d_aim")
		L(note(pg, "legit_auto", 34))
		A(segmented(pg, "AimMode", "mode", {"Button", "Always", "Press"}, nil, nil, "d_mode"))
		A(section(pg, "s_target"))
		A(segmented(pg, "AimPart", "part", {"Smart", "Closest", "Head", "Body"}, nil, nil, "d_part"))
		A(segmented(pg, "Priority", "prio", {"Crosshair", "Distance", "Health"}, nil, nil, "d_prio"))
		A(slider(pg, "AimFOV", "fov", 40, 500, 10, " px", "d_fov"))
		A(slider(pg, "AimDist", "dist", 50, 1500, 50, "m", "d_dist"))
		A(toggle(pg, "Sticky", "sticky", "d_sticky"))
		toggle(pg, "ShowFOV", "showfov")
		A(section(pg, "s_smooth"))
		A(segmented(pg, "Style", "style", {"Linear", "Smooth", "Human"}, nil, nil, "d_style"))
		A(slider(pg, "Strength", "str", 5, 100, 5, "%", "d_str"))
		A(slider(pg, "MaxSpeed", "speed", 60, 720, 10, " deg/s", "d_speed"))
		A(slider(pg, "React", "react", 0, 400, 10, " ms", "d_react"))
		A(slider(pg, "Jitter", "jit", 0, 100, 5, "%", "d_jit"))
		A(slider(pg, "Deadzone", "dead", 0, 3, 0.1, " deg", "d_dead"))
		A(slider(pg, "Lead", "lead", 0, 300, 10, " ms", "d_lead"))
		A(toggle(pg, "PingComp", "ping", "d_ping"))
		A(section(pg, "s_filters"))
		A(toggle(pg, "AimWall", "wall", "d_wall"))
		A(toggle(pg, "TeamCheck", "team", "d_team"))
		A(toggle(pg, "SkipFF", "ff", "d_ff"))
	end)

	newTab("Legit", "tab_legit", function(pg)
		section(pg, "s_legit")
		toggle(pg, "Legit", "legit", "d_legit")
		segmented(pg, "LegitLevel", "level", {"Subtle", "Balanced", "Strict"}, nil, nil, "d_level")
		note(pg, "legit_note", 74)
		dynNote(pg, 20, function()
			return string.format(loc("legit_eff"), math.floor(eff.fov), math.floor(eff.str), math.floor(eff.speed), math.floor(eff.react))
		end)
	end)

	newTab("Silent", "tab_silent", function(pg)
		section(pg, "s_silent")
		dynNote(pg, 20, function()
			if not canHook then return loc("sil_no") end
			if S.Legit then return loc("sil_legit") end
			return loc("sil_ok")
		end)
		A(toggle(pg, "Silent", "silent", "d_silent", hookCheck))
		A(toggle(pg, "MouseHook", "mousehook", "d_mousehook", indexCheck))
		A(segmented(pg, "SilentPart", "part", {"Closest", "Head", "Body"}))
		A(slider(pg, "SilentFOV", "sil_fov", 50, 2000, 50, " px"))
		A(slider(pg, "HitChance", "sil_hit", 10, 100, 5, "%"))
		A(toggle(pg, "SilentWall", "wall"))
	end)

	newTab("ESP", "tab_esp", function(pg)
		section(pg, "s_esp")
		toggle(pg, "ESP", "esp", "d_esp")
		slider(pg, "MaxPlayers", "maxp", 1, 12, 1, "", "d_maxp")
		A(toggle(pg, "Wallhack", "wh", "d_wh", syncWH))
		A(section(pg, "s_look"))
		A(toggle(pg, "Chams", "chams", "d_chams"))
		A(toggle(pg, "Outline", "outline"))
		A(slider(pg, "ChamFill", "fill", 0, 100, 5, "%"))
		A(toggle(pg, "Boxes", "boxes"))
		toggle(pg, "Names", "names")
		toggle(pg, "Health", "hptext")
		A(toggle(pg, "HealthBar", "hpbar"))
		toggle(pg, "Distance", "distance")
		A(toggle(pg, "Tool", "tool"))
		A(toggle(pg, "Tracers", "tracers", "d_tracers"))
		A(segmented(pg, "TracerFrom", "tfrom", {"Bottom", "Center"}))
		choice(pg, "EspColor", "color", PALETTE_ORDER)
		slider(pg, "MaxDist", "range", 100, 3000, 100, "m")
	end)

	newTab("Visuals", "tab_visuals", function(pg)
		section(pg, "s_perf")
		toggle(pg, "FPSBoost", "fpsboost", "d_fpsboost")
		toggle(pg, "AutoPerf", "autoperf", "d_autoperf")
		infoRow(pg, "tier", function() return rt.tier end)
		infoRow(pg, "fps_lbl", function() return math.floor(rt.fps + 0.5) end)
		section(pg, "s_world")
		toggle(pg, "Fullbright", "fullbright")
		toggle(pg, "NoFog", "nofog")
		toggle(pg, "CustomFOV", "cfov")
		slider(pg, "FOV", "fovval", 60, 120, 5, "")
		section(pg, "s_overlay")
		toggle(pg, "Crosshair", "cross", "d_cross")
		slider(pg, "XSize", "xsize", 2, 20, 1, " px")
		slider(pg, "XGap", "xgap", 0, 20, 1, " px")
		choice(pg, "XColor", "xcolor", PALETTE_PLAIN)
		toggle(pg, "HUD", "hud", "d_hud")
	end)

	newTab("Safety", "tab_safety", function(pg)
		section(pg, "s_session")
		infoRow(pg, "usage", function()
			return string.format("%d / %d min", math.floor(usage.secs / 60), S.Budget)
		end)
		toggle(pg, "UseBudget", "budget_on", "d_budget_on")
		slider(pg, "Budget", "budget", 30, 600, 30, " min")
		toggle(pg, "UseRest", "rest_on", "d_rest_on")
		slider(pg, "RestEvery", "rest_every", 20, 180, 10, " min")
		slider(pg, "RestFor", "rest_for", 2, 20, 1, " min")
		action(pg, "reset_usage", TH.off, function() usage.secs = 0; rt.warned = false; rt.restUntil = 0; rt.cont = 0; saveUsage() end)
		A(section(pg, "s_human"))
		A(toggle(pg, "Humanize", "humanize", "d_humanize"))
		note(pg, "safety_note", 58)
	end)

	newTab("Config", "tab_config", function(pg)
		section(pg, hasFS and "s_files" or "s_mem")
		segmented(pg, "Slot", "slot", {"1", "2", "3"}, ST, function() if ST.Auto then autoWrite() end end)
		action(pg, "save", Color3.fromRGB(46, 130, 90), function() ui.flash(saveCfg(tonumber(ST.Slot))) end)
		action(pg, "load", TH.off, function() ui.flash(loadCfg(tonumber(ST.Slot))) end)
		action(pg, "reset", TH.off, function()
			resetLegit()
			for k, v in pairs(DEFAULTS) do S[k] = v end
			syncLegit()
			refreshAll(); ui.flash(loc("m_reset"))
		end)
		toggle(pg, "Auto", "auto", "d_auto", autoWrite, ST)
		section(pg, "s_interface")
		slider(pg, "UIScale", "scale", 0.6, 1.3, 0.05, "x")
		action(pg, "accent", TH.off, function() accentIdx = accentIdx % #ACCENTS + 1; refreshAll() end)
		section(pg, "s_language")
		segmented(pg, "Lang", "lang", {"en", "tr"}, ST, setLang)
		ui.unload = action(pg, "unload", TH.danger, function() end)
		if ui.unloadPending then bind(ui.unload.Activated, ui.unloadPending) end
	end)

	newTab("Info", "tab_info", function(pg)
		section(pg, "s_system")
		infoRow(pg, "i_ver", function() return "v6" end)
		infoRow(pg, "i_exec", function()
			local ok, n = pcall(function() return identifyexecutor and identifyexecutor() or "?" end)
			return ok and n or "?"
		end)
		infoRow(pg, "i_hooks", function() return canHook and loc("yes") or loc("no") end)
		infoRow(pg, "i_hookst", function() return hooksInstalled and loc("active") or loc("idle") end)
		infoRow(pg, "i_fs", function() return hasFS and loc("yes") or loc("no") end)
		section(pg, "s_live")
		infoRow(pg, "i_tracked", function() return rt.tracked end)
		note(pg, "i_note1", 40)
		note(pg, "i_note2", 40)
	end)

	-- floating buttons
	makeFab("MENU", UDim2.new(0, 12, 0.28, 0), 46, TH.panel, function() menu.Visible = not menu.Visible end)
	whBtn = makeFab("WH", UDim2.new(0, 12, 0.43, 0), 46, TH.good, function()
		S.Wallhack = not S.Wallhack; refreshAll()
	end)
	ui.aimBtn = makeFab("AIM", UDim2.new(1, -110, 0.55, 0), 70, TH.danger, function(b)
		rt.locked = not rt.locked; rt.current = nil
		b.Text = rt.locked and "LOCK" or "AIM"
		b.BackgroundColor3 = rt.locked and TH.good or TH.danger
	end)
	ui.aimBtn.BackgroundTransparency = 0.25; ui.aimBtn.Visible = false

	bind(UIS.InputBegan, function(i, gp)
		if not gp and i.KeyCode == Enum.KeyCode.RightShift then menu.Visible = not menu.Visible end
	end)

	-- build the first tab only, then show the menu. Other tabs build when opened.
	selectTab("Aim")
	syncWH()
	menu.Visible = true
	autoWrite()
	if autoSlot and autoSlot >= 1 and autoSlot <= 3 then
		task.defer(function() ui.flash(loadCfg(autoSlot)) end)
	end
end)

task.wait()

-- =====================================================================
-- STAGE 2: ESP (nearest-N only, pooled effects, flat overlay)
-- =====================================================================
stage("esp", function()
	local function newRecord(p, char, root)
		return {p = p, char = char, root = root, hum = char:FindFirstChildOfClass("Humanoid"), dist = 0,
			vt = {}, vv = {}, parts = nil, partsAt = 0, vis = true, col = Color3.new(1, 1, 1),
			lastText = "", lastRatio = -1}
	end

	local function scan()
		local now = os.clock()
		Camera = workspace.CurrentCamera
		fc.pos = Camera.CFrame.Position; fc.now = now
		syncRP()
		local K = effK()
		local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		local origin = myRoot and myRoot.Position or fc.pos

		-- candidates (cheap): enemies with a body inside range
		local cand, n = {}, 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and isEnemy(p) then
				local char = p.Character
				if not (char and char.Parent) then char = getChar(p) end
				if char then
					local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
					if root then
						local d = (root.Position - origin).Magnitude
						if d <= S.MaxDist then n += 1; cand[n] = {p, char, root, d} end
					end
				end
			end
		end
		table.sort(cand, function(a, b) return a[4] < b[4] end)

		-- keep only the nearest K alive ones
		local keep, kept = {}, 0
		for i = 1, n do
			if kept >= K then break end
			local c = cand[i]
			local p, char, root = c[1], c[2], c[3]
			local o = objs[p]
			if o and (o.char ~= char or o.root ~= root) then clear(p); o = nil end
			if not o then o = newRecord(p, char, root); objs[p] = o end
			if hpOf(o) > 0 then
				o.dist = c[4]; keep[p] = true; kept += 1
			else
				clear(p)
			end
		end
		for p in pairs(objs) do
			if not keep[p] then clear(p) end
		end
		rt.tracked = kept

		-- effects for kept players
		local depth = S.Wallhack and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		local chamsOn = S.ESP and S.Chams and rt.tier == 0
		for p, o in pairs(objs) do
			if S.ESP then
				if not o.slot then claim(o) end
			elseif o.slot then
				release(o)
			end
			local s = o.slot
			if s then
				local col = espColor(p)
				o.col = col
				if s.hl.Adornee ~= o.char then s.hl.Adornee = o.char end
				upd(s.hl, "DepthMode", depth)
				upd(s.hl, "Enabled", chamsOn)
				if chamsOn then
					upd(s.hl, "FillColor", col); upd(s.hl, "OutlineColor", col)
					upd(s.hl, "FillTransparency", 1 - S.ChamFill / 100)
					upd(s.hl, "OutlineTransparency", S.Outline and 0 or 1)
				end
				o.vis = S.Wallhack or los(o.root, o.char)
				-- health bar + tag text (only when changed)
				local hp, mx = hpOf(o)
				local ratio = math.floor(math.clamp(hp / mx, 0, 1) * 50) / 50
				if ratio ~= o.lastRatio then
					o.lastRatio = ratio
					s.bar.Size = UDim2.fromScale(1, ratio)
					s.bar.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 90), ratio)
				end
				if S.Names or S.Health or S.Distance or S.Tool then
					local parts = {}
					if S.Names then parts[#parts + 1] = p.DisplayName end
					if S.Tool then
						local t = o.char:FindFirstChildOfClass("Tool")
						if t then parts[#parts + 1] = t.Name end
					end
					if S.Health then parts[#parts + 1] = math.floor(hp) .. " HP" end
					if S.Distance then parts[#parts + 1] = math.floor(o.dist) .. "m" end
					local text = table.concat(parts, " | ")
					if text ~= o.lastText then o.lastText = text; s.tag.Text = text end
					upd(s.tag, "TextColor3", col)
				end
			end
		end
	end

	bind(Players.PlayerRemoving, function(p) clear(p); nextFind[p] = nil end)
	local nextAt = 0
	bind(RunService.Heartbeat, function()
		local now = os.clock()
		if now < nextAt then return end
		nextAt = now + (TIER_SCAN[rt.tier + 1] or 0.45) + math.random() * 0.05
		pcall(scan)
	end)

	-- flat overlay: only touches slots that are in use, only writes when geometry changed
	local UP, DOWN = Vector3.new(0, 2.8, 0), Vector3.new(0, 3.2, 0)
	local function renderOverlay()
		local tier = rt.tier
		local doBox = S.ESP and S.Boxes and tier <= 1
		local doBar = doBox and S.HealthBar
		local doTag = S.ESP and (S.Names or S.Health or S.Distance or S.Tool)
		local doTr = S.ESP and S.Tracers and tier <= 1
		local any = doBox or doTag or doTr
		local vp = Camera.ViewportSize
		local fromX = vp.X / 2
		local fromY = (S.TracerFrom == "Center") and vp.Y / 2 or vp.Y
		local flags = (doBox and 1 or 0) + (doBar and 2 or 0) + (doTag and 4 or 0) + (doTr and 8 or 0)
		for _, s in ipairs(slots) do
			local o = s.used
			if not (o and any and (S.Wallhack or o.vis)) then
				hideSlot(s)
			else
				local pos = o.root.Position
				local t = Camera:WorldToViewportPoint(pos + UP)
				local b = Camera:WorldToViewportPoint(pos - DOWN)
				local hh = b.Y - t.Y
				if t.Z <= 0 or b.Z <= 0 or hh < 2 then
					hideSlot(s)
				else
					s.shown = true
					local ww = math.floor(hh * 0.55 + 0.5)
					hh = math.floor(hh + 0.5)
					local cx = (t.X + b.X) * 0.5
					local x, y = math.floor(cx - ww / 2 + 0.5), math.floor(t.Y + 0.5)
					if s.fl ~= flags or s.gx ~= x or s.gy ~= y or s.gw ~= ww or s.gh ~= hh then
						s.fl = flags
						s.gx, s.gy, s.gw, s.gh = x, y, ww, hh
						if doBox then
							local e = s.edges
							e[1].Position = UDim2.fromOffset(x, y); e[1].Size = UDim2.fromOffset(ww, 2)
							e[2].Position = UDim2.fromOffset(x, y + hh - 2); e[2].Size = UDim2.fromOffset(ww, 2)
							e[3].Position = UDim2.fromOffset(x, y); e[3].Size = UDim2.fromOffset(2, hh)
							e[4].Position = UDim2.fromOffset(x + ww - 2, y); e[4].Size = UDim2.fromOffset(2, hh)
						end
						if doBar then
							s.barBack.Position = UDim2.fromOffset(x - 6, y); s.barBack.Size = UDim2.fromOffset(3, hh)
						end
						if doTag then s.tag.Position = UDim2.fromOffset(math.floor(cx + 0.5), y - 2) end
						if doTr then
							local tx2, ty2 = cx, t.Y + hh
							local dx, dy = tx2 - fromX, ty2 - fromY
							s.tr.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1.5)
							s.tr.Position = UDim2.fromOffset((fromX + tx2) * 0.5, (fromY + ty2) * 0.5)
							s.tr.Rotation = math.deg(math.atan2(dy, dx))
						end
					end
					-- visibility + color flags (set only on change)
					if s.boxOn ~= doBox then
						s.boxOn = doBox
						for i = 1, 4 do s.edges[i].Visible = doBox end
					end
					if s.barOn ~= doBar then s.barOn = doBar; s.barBack.Visible = doBar end
					if s.tagOn ~= doTag then s.tagOn = doTag; s.tag.Visible = doTag end
					if s.trOn ~= doTr then s.trOn = doTr; s.tr.Visible = doTr end
					if s.colSet ~= o.col then
						s.colSet = o.col
						for i = 1, 4 do s.edges[i].BackgroundColor3 = o.col end
						s.tr.BackgroundColor3 = o.col
					end
				end
			end
		end
	end
	bind(RunService.RenderStepped, function()
		Camera = workspace.CurrentCamera
		renderOverlay()
	end)
end)

task.wait()

-- =====================================================================
-- STAGE 3: world visuals + HUD
-- =====================================================================
stage("visuals", function()
	local active = false
	bind(RunService.RenderStepped, function(dt)
		if dt > 0 then rt.fps = rt.fps + (1 / dt - rt.fps) * 0.05 end
		if S.Fullbright or S.NoFog then
			active = true
			if S.Fullbright then
				upd(Lighting, "Brightness", 2); upd(Lighting, "ClockTime", 14); upd(Lighting, "GlobalShadows", false)
				upd(Lighting, "Ambient", Color3.new(1, 1, 1)); upd(Lighting, "OutdoorAmbient", Color3.new(1, 1, 1))
			end
			if S.NoFog then upd(Lighting, "FogEnd", 1e9); upd(Lighting, "FogStart", 1e9) end
		elseif active then
			active = false; restoreLighting()
		end
		if S.CustomFOV then upd(workspace.CurrentCamera, "FieldOfView", S.FOV) end
	end)

	local hud = new("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6),
		Size = UDim2.fromOffset(250, 18), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45,
		TextColor3 = TH.text, Font = Enum.Font.GothamMedium, TextSize = 11, Text = "", Visible = false}, gui)
	corner(hud, 6)
	local xh = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false}, gui)
	local bars = {}
	for i = 1, 4 do
		bars[i] = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
			BackgroundColor3 = Color3.new(1, 1, 1)}, xh)
	end

	local acc = 0
	bind(RunService.Heartbeat, function(dt)
		acc += dt
		if acc < 0.5 then return end
		acc = 0
		upd(hud, "Visible", S.HUD)
		if S.HUD then
			local lvl = S.Legit and string.format(loc("h_legit"), loc("o_" .. S.LegitLevel)) or loc("h_off")
			hud.Text = string.format(loc("h_fmt"), math.floor(rt.fps + 0.5), math.floor(getPing() + 0.5), lvl)
		end
		upd(xh, "Visible", S.Crosshair)
		if S.Crosshair then
			local c = PALETTE[S.XColor] or Color3.new(1, 1, 1)
			local s, g = S.XSize, S.XGap
			bars[1].Size = UDim2.fromOffset(s, 2); bars[1].Position = UDim2.fromOffset(-(g + s / 2), 0)
			bars[2].Size = UDim2.fromOffset(s, 2); bars[2].Position = UDim2.fromOffset(g + s / 2, 0)
			bars[3].Size = UDim2.fromOffset(2, s); bars[3].Position = UDim2.fromOffset(0, -(g + s / 2))
			bars[4].Size = UDim2.fromOffset(2, s); bars[4].Position = UDim2.fromOffset(0, g + s / 2)
			for _, b in ipairs(bars) do upd(b, "BackgroundColor3", c) end
		end
	end)
end)

task.wait()

-- =====================================================================
-- STAGE 4: aimbot (press-to-assist, humanized, budget-aware, cached)
-- =====================================================================
stage("aim", function()
	local function screenDist(pos)
		local sp, on = Camera:WorldToViewportPoint(pos)
		if not on then return nil end
		return (Vector2.new(sp.X, sp.Y) - fc.half).Magnitude
	end

	local function leadPos(o, part, ld)
		if ld and ld > 0 then return part.Position + o.root.AssemblyLinearVelocity * ld end
		return part.Position
	end

	local function getParts(o)
		if not o.parts or fc.now - o.partsAt > 1 then
			local list = {}
			for _, part in ipairs(o.char:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then list[#list + 1] = part end
			end
			o.parts = list; o.partsAt = fc.now
		end
		return o.parts
	end

	local function visibleCached(part, o)
		local t = o.vt[part]
		if t and fc.now - t < 0.12 then return o.vv[part] end
		local r = los(part, o.char)
		o.vt[part] = fc.now; o.vv[part] = r
		return r
	end

	local bestRaw
	-- returns bestPart, screenDistance, sawInFov (skips far off-screen bodies immediately)
	local function bestPart(o, mode, fov, wall, ld)
		local rd = screenDist(o.root.Position)
		if not rd or rd > fov + 500 then return nil, nil, false end
		return bestRaw(o, mode, fov, wall, ld)
	end
	bestRaw = function(o, mode, fov, wall, ld)
		if mode == "Smart" then
			local first = rt.useHead and "Head" or "Body"
			local second = rt.useHead and "Body" or "Head"
			local p1, d1, s1 = bestRaw(o, first, fov, wall, ld)
			if p1 then return p1, d1, true end
			local p2, d2, s2 = bestRaw(o, second, fov, wall, ld)
			if p2 then return p2, d2, true end
			local p3, d3, s3 = bestRaw(o, "Closest", fov, wall, ld)
			return p3, d3, (s1 or s2 or s3)
		end
		local best, bestD, saw = nil, nil, false
		local function try(part)
			local d = screenDist(leadPos(o, part, ld))
			if d and d <= fov then
				saw = true
				if (not bestD or d < bestD) and (not wall or visibleCached(part, o)) then best, bestD = part, d end
			end
		end
		if mode == "Closest" then
			local any = false
			for _, part in ipairs(getParts(o)) do
				if part.Transparency < 1 then any = true; try(part) end
			end
			if not any then try(o.root) end
		else
			local part
			if mode == "Head" then
				part = o.char:FindFirstChild("Head")
			else
				part = o.char:FindFirstChild("UpperTorso") or o.char:FindFirstChild("Torso")
			end
			try(part or o.root)
		end
		return best, bestD, saw
	end

	local function usable(o)
		if not (o and o.char.Parent and o.root.Parent and o.p and isEnemy(o.p) and hpOf(o) > 0) then return false end
		if S.SkipFF and o.char:FindFirstChildOfClass("ForceField") then return false end
		return true
	end

	local function inRange(o, maxd)
		return (o.root.Position - fc.pos).Magnitude <= maxd
	end

	local function validTarget(o, mode, fov, wall, ld, maxd)
		if not usable(o) or not inRange(o, maxd) then return nil end
		return (bestPart(o, mode, fov, wall, ld))
	end

	local function pick(mode, fov, wall, ld, maxd)
		local bo, bp, bs
		local st = {n = 0, fov = 0, wall = 0}
		for _, o in pairs(objs) do
			if usable(o) then
				st.n += 1
				if inRange(o, maxd) then
					local part, d, saw = bestPart(o, mode, fov, wall, ld)
					if saw then st.fov += 1 end
					if saw and not part then st.wall += 1 end
					if part then
						local score = d
						if S.Priority == "Distance" then
							score = (o.root.Position - fc.pos).Magnitude
						elseif S.Priority == "Health" then
							score = hpOf(o)
						end
						if not bs or score < bs then bo, bp, bs = o, part, score end
					end
				end
			end
		end
		return bo, bp, st
	end

	local function acquire(o)
		rt.current = o
		if o then
			rt.useHead = math.random() < eff.head
			rt.lockAt = os.clock() + (eff.react / 1000) * (0.8 + 0.4 * math.random())
			rt.seed = math.random() * 100
			rt.holdStart = 0
		end
	end

	local function errOffset(now)
		if eff.err <= 0 then return Vector3.zero end
		if now > rt.errAt then
			rt.errAt = now + 0.5 + math.random() * 0.9
			local a = eff.err
			rt.errTarget = Vector3.new((math.random() - 0.5) * 2 * a, (math.random() - 0.5) * 2 * a, (math.random() - 0.5) * 2 * a)
		end
		rt.err = rt.err:Lerp(rt.errTarget, 0.08)
		return rt.err
	end

	local function aimStep(dt, cur, part, ld, now)
		if now < rt.lockAt then return false end
		local camCF = Camera.CFrame
		local pos = leadPos(cur, part, ld) + errOffset(now)
		local desired = CFrame.lookAt(camCF.Position, pos)
		local angle = math.deg(math.acos(math.clamp(camCF.LookVector:Dot(desired.LookVector), -1, 1)))
		if angle < eff.dead then return false end
		local f = math.clamp(eff.str / 100, 0.01, 1)
		local a = 1 - (1 - f) ^ (dt * 60)
		if eff.style ~= "Linear" then
			local ramp = math.clamp((now - rt.lockAt) / 0.25, 0, 1)
			local near = math.clamp(angle / 10, 0, 1)
			a = a * (0.3 + 0.7 * ramp * ramp) * (0.35 + 0.65 * near ^ 0.6)
		end
		if eff.style == "Human" and eff.jit > 0 then
			local amp = eff.jit / 100 * 0.6
			local nx = math.noise(now * 1.7, rt.seed, 0) * amp
			local ny = math.noise(now * 1.3, rt.seed + 7.3, 0) * amp
			desired = desired * CFrame.Angles(math.rad(ny), math.rad(nx), 0)
		end
		local step = math.min(angle * a, eff.speed * dt)
		local t = angle > 0.0001 and math.clamp(step / angle, 0, 1) or 0
		Camera.CFrame = camCF:Lerp(desired, t)
		return true
	end

	-- ===== press / ability detection =====
	local touches, pressUntil = {}, 0
	local MOVE_KEYS = {[Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true, [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true,
		[Enum.KeyCode.Space] = true, [Enum.KeyCode.LeftShift] = true, [Enum.KeyCode.LeftControl] = true,
		[Enum.KeyCode.Tab] = true, [Enum.KeyCode.Escape] = true, [Enum.KeyCode.RightShift] = true,
		[Enum.KeyCode.Up] = true, [Enum.KeyCode.Down] = true, [Enum.KeyCode.Left] = true, [Enum.KeyCode.Right] = true}
	local function overUI(pos)
		for _, r in ipairs(ui.rects) do
			if r.Visible then
				local p, s = r.AbsolutePosition, r.AbsoluteSize
				if pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y then return true end
			end
		end
		return false
	end
	bind(UIS.InputBegan, function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.Touch then
			local x, y = i.Position.X, i.Position.Y
			if x > Camera.ViewportSize.X * 0.35 and not overUI(Vector2.new(x, y)) then touches[i] = os.clock() end
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 then
			if not overUI(Vector2.new(i.Position.X, i.Position.Y)) then touches[i] = os.clock() end
			if t == Enum.UserInputType.MouseButton2 then rt.rmb = true end
		elseif t == Enum.UserInputType.Keyboard and not MOVE_KEYS[i.KeyCode] then
			pressUntil = os.clock() + 0.6
		end
	end)
	bind(UIS.InputEnded, function(i)
		if touches[i] then touches[i] = nil; pressUntil = os.clock() + 0.35 end
		if i.UserInputType == Enum.UserInputType.MouseButton2 then rt.rmb = false; rt.current = nil end
	end)
	local function assistActive(now)
		return next(touches) ~= nil or now < pressUntil
	end
	R.cleanTouches = function(now)
		for i, t in pairs(touches) do if now - t > 10 then touches[i] = nil end end
	end

	local function silentPartOf(o, ld)
		if not (usable(o) and inRange(o, 2500)) then return nil end
		return (bestPart(o, S.SilentPart, S.SilentFOV * 1.4, S.SilentWall, ld))
	end

	local lastDbg, ringFov = 0, -1
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Last.Value, function(dt)
		local now = os.clock()
		Camera = workspace.CurrentCamera
		if now - rt.effAt > 0.1 then rt.effAt = now; computeEff() end

		-- cheap UI state
		local showRing = S.Aim and S.ShowFOV and not rt.pause
		upd(ring, "Visible", showRing)
		if showRing and ringFov ~= eff.fov then ringFov = eff.fov; ring.Size = UDim2.fromOffset(eff.fov * 2, eff.fov * 2) end
		if ui.aimBtn then upd(ui.aimBtn, "Visible", S.Aim and eff.mode == "Button" and not rt.pause) end

		-- nothing to do
		if rt.pause or (not S.Aim and not eff.silent) then
			rt.sOb, rt.silentPart, rt.silentPos = nil, nil, nil
			rt.current = nil; rt.curPart = nil; rt.holdStart = 0
			if not S.Aim then rt.locked = false end
			return
		end

		fc.pos = Camera.CFrame.Position
		fc.half = Camera.ViewportSize / 2
		fc.now = now
		syncRP()
		local ld = (eff.lead + (S.PingComp and getPing() / 2 or 0)) / 1000

		-- silent aim: sticky target, per-target roll, short grace window
		if eff.silent then
			local o = rt.sOb
			local part = o and silentPartOf(o, ld) or nil
			if not part then
				local no, np = pick(S.SilentPart, S.SilentFOV, S.SilentWall, ld, 2500)
				if no then
					if no ~= o then rt.rolled = math.random(1, 100) <= S.HitChance; rt.rollAt = now end
					o, part = no, np
				else
					o = nil
				end
			end
			if part and o then
				rt.sOb = o; rt.silentPart = part; rt.silentPos = leadPos(o, part, ld)
				rt.sLast = now; rt.lastUse = now
				if now - rt.rollAt > 1.5 then rt.rollAt = now; rt.rolled = math.random(1, 100) <= S.HitChance end
			elseif now - rt.sLast > 0.2 then
				rt.sOb, rt.silentPart, rt.silentPos = nil, nil, nil
			end
		else
			rt.sOb, rt.silentPart, rt.silentPos = nil, nil, nil
		end

		if not S.Aim then rt.locked = false; rt.current = nil; rt.curPart = nil; return end

		local active
		if eff.mode == "Always" then
			active = true
		elseif eff.mode == "Press" then
			active = assistActive(now) or rt.rmb
		else
			active = rt.locked or rt.rmb
		end

		if not active then
			rt.current = nil; rt.curPart = nil; rt.holdStart = 0
			if now - lastDbg > 0.4 then
				lastDbg = now
				local _, _, st = pick(eff.part, eff.fov, eff.wall, ld, eff.dist)
				rt.dbg = st
			end
			return
		end

		if now < rt.coolUntil then return end

		local cur = rt.current
		local keep = S.Sticky and cur and validTarget(cur, eff.part, eff.fov * 1.6, eff.wall, ld, eff.dist)
		if not keep then
			local o, _, st = pick(eff.part, eff.fov, eff.wall, ld, eff.dist)
			rt.dbg = st
			if o ~= cur then acquire(o) end
			cur = rt.current
		end

		if cur then
			-- locks are time-limited so tracking never looks perfect forever
			if eff.hold > 0 then
				if rt.holdStart == 0 then
					rt.holdStart = now
					rt.holdLen = eff.hold * (0.6 + 0.4 * math.random())
				end
				if now - rt.holdStart > rt.holdLen then
					rt.coolUntil = now + 0.4 + math.random() * 0.5
					rt.holdStart = 0; rt.current = nil; rt.curPart = nil
					return
				end
			end
			local part = bestPart(cur, eff.part, eff.fov * 1.6, eff.wall, ld)
			if part then
				rt.curPart = part
				if aimStep(dt, cur, part, ld, now) then rt.lastUse = now end
			end
		else
			rt.curPart = nil; rt.holdStart = 0
		end
	end)
end)

-- =====================================================================
-- STAGE 5: tick (legit preset, performance governor, session governor, footer)
-- =====================================================================
stage("tick", function()
	local acc, persistAt = 0, os.clock() + 60
	bind(RunService.Heartbeat, function(dt)
		acc += dt
		if acc < 0.25 then return end
		local step = acc
		acc = 0
		local now = os.clock()

		-- legit preset auto-apply / restore
		if syncLegit() and ui.refreshAll then pcall(ui.refreshAll) end

		-- FPS boost follows the setting
		setBoost(S.FPSBoost)

		-- auto performance governor (steps ESP detail down when FPS stays low, back up when it recovers)
		if S.AutoPerf then
			if rt.fps < 40 then
				rt.low += step; rt.high = 0
			elseif rt.fps > 56 then
				rt.high += step; rt.low = math.max(0, rt.low - step)
			else
				rt.low = math.max(0, rt.low - step * 0.5)
			end
			if rt.low > 4 and rt.tier < 3 then rt.tier += 1; rt.low = 0 end
			if rt.high > 25 and rt.tier > 0 then rt.tier -= 1; rt.high = 0 end
		else
			rt.tier = 0; rt.low = 0; rt.high = 0
		end

		-- silent hook watchdog (hooks only exist once you actually use silent aim)
		if eff.silent and canHook and not hooksInstalled then installHooks() end
		if eff.silent and S.MouseHook and canHook and not indexInstalled then installIndexHook() end

		-- session governor: daily budget + auto rest
		local used = (now - rt.lastUse) < 0.6
		if used then
			usage.secs += step
			rt.cont += step
		elseif now - rt.lastUse > 120 then
			rt.cont = 0
		end
		if S.UseRest and rt.cont >= S.RestEvery * 60 then
			rt.restUntil = now + S.RestFor * 60
			rt.cont = 0
		end
		local newPause
		if S.UseBudget and usage.secs >= S.Budget * 60 then
			newPause = "budget"
		elseif now < rt.restUntil then
			newPause = "rest"
		end
		rt.pause = newPause
		if S.UseBudget and not rt.warned and not newPause and usage.secs >= S.Budget * 60 * 0.9 then
			rt.warned = true
			if ui.flash then ui.flash(loc("w_budget")) end
		end
		if now >= persistAt then
			persistAt = now + 60
			saveUsage()
			if usage.secs == 0 then rt.warned = false end
		end
		if R.cleanTouches then R.cleanTouches(now) end

		-- UI refresh only while the menu is open
		local menu = ui.menu
		if not (menu and menu.Visible) then return end
		for _, f in ipairs(ui.dyn) do pcall(f) end
		local footer = ui.footer
		if footer and now >= (ui.flashUntil or 0) then
			if rt.pause == "budget" then
				footer.Text = loc("f_paused_budget")
			elseif rt.pause == "rest" then
				footer.Text = string.format(loc("f_paused_rest"), math.ceil((rt.restUntil - now) / 60))
			else
				local d = rt.dbg
				local lockTxt = loc("f_idle")
				if rt.current and rt.curPart and rt.current.p then
					lockTxt = string.format(loc("f_lock"), rt.current.p.DisplayName, rt.curPart.Name)
				end
				local extra = (eff.silent and rt.silentPart) and string.format(loc("f_silent"), rt.silentPart.Name) or ""
				if rt.tier > 0 then extra = extra .. string.format(loc("f_perf"), rt.tier) end
				footer.Text = string.format(loc("f_status"), d.n, d.fov, d.wall, lockTxt, extra)
			end
		end
	end)
end)

-- ===== cleanup / unload =====
local function cleanup()
	pcall(saveUsage)
	pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)
	if R.unhook then pcall(R.unhook); R.unhook = nil end
	if R.unhookIndex then pcall(R.unhookIndex); R.unhookIndex = nil end
	rt.silentPos, rt.silentPart = nil, nil
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	for p in pairs(objs) do clear(p) end
	pcall(setBoost, false)
	restoreLighting()
	pcall(function() gui:Destroy() end)
	if mem._rm == R then mem._rm = nil end
end
R.cleanup = cleanup
ui.unloadPending = cleanup
if ui.unload then bind(ui.unload.Activated, cleanup) end
