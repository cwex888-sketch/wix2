--=========================================================
-- WIX VISUALS v6.9
-- RightShift - меню | RightControl - визуалы вкл/выкл | End - выгрузка
--=========================================================
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local SS = game:GetService("SoundService")
local WS = game:GetService("Workspace")
local TCS = game:GetService("TextChatService")
local HS = game:GetService("HttpService")
local CP = game:GetService("ContentProvider")
local LP = Players.LocalPlayer

local ENV = (getgenv and getgenv()) or _G
local function log(m) pcall(function() warn("[WIX] " .. tostring(m)) end) end

local function guiRoots()
	local t = {}
	pcall(function() local h = gethui and gethui() if h then t[#t + 1] = h end end)
	pcall(function() local pg = LP:FindFirstChildOfClass("PlayerGui") if pg then t[#t + 1] = pg end end)
	pcall(function() t[#t + 1] = game:GetService("CoreGui") end)
	return t
end

local function purge()
	for _, c in ipairs(guiRoots()) do
		for _, o in ipairs(c:GetChildren()) do
			if o:IsA("ScreenGui") and tostring(o.Name):match("^WixVisuals") then
				pcall(function() o:Destroy() end)
			end
		end
	end
end

if ENV.WixUnload then pcall(ENV.WixUnload) end
purge()
ENV.WixVisuals = nil
ENV.WixUnload = nil
for _, s in ipairs({Lighting, WS, SS}) do
	for _, o in ipairs(s:GetChildren()) do
		if tostring(o.Name):sub(1, 3) == "WX_" then pcall(function() o:Destroy() end) end
	end
end

local DEF_W, DEF_H = 1120, 640

local K = {
	FONTS = {"Gotham", "GothamMedium", "GothamBold", "GothamBlack", "SourceSans", "SourceSansBold", "Roboto", "RobotoMono", "Code", "Oswald", "Ubuntu", "Nunito", "Jura", "Sarpanch", "TitilliumWeb", "Michroma", "Merriweather", "Bangers", "Creepster", "FredokaOne"},
	MODES = {"none", "rain", "storm", "snow", "blizzard", "fog"},
	MODE_RU = {none = "Нет", rain = "Дождь", storm = "Гроза", snow = "Снег", blizzard = "Метель", fog = "Туман"},
	TEXTS = {"small", "normal", "large", "huge"},
	TEXT_SCALE = {small = 0.85, normal = 1.0, large = 1.2, huge = 1.45},
	INVIS = {"\226\128\139", "\194\160", "\226\128\140", "\226\128\141"},
	LIST_MARK = {"playerlist", "leaderboard", "scoreboard", "tablist"},
	HEALTH_WORDS = {"health", "здоров", "жизн", "vital", "hitpoint"},
	MANA_WORDS = {"mana", "мана", "энерг", "energy", "stamina", "выносл", "background", "бекграунд"},
	CHAT_WORDS = {"bubble", "chatbubble", "message", "messaging"},
	BAD_WORDS = {hp = true, mp = true, xp = true, lvl = true, level = true, exp = true, coin = true, coins = true, gold = true, time = true, lv = true, mana = true, health = true, alive = true, dead = true},
	EXCLUDE = {TopBarApp = true, TopBar = true, Topbar = true, TopBarContainer = true, TopBarLeft = true, TopBarRight = true, ChatIcon = true, IconButton = true, TopbarButtons = true, ChatInputBar = true, ChatBar = true},
}

local cfg = {
	sky = {enforce = true, clock = 14.5, brightness = 2, exposure = 0, ambient = Color3.fromRGB(70, 70, 80), outdoor = Color3.fromRGB(110, 110, 120), top = Color3.fromRGB(120, 170, 255), bottom = Color3.fromRGB(240, 244, 255), fogStart = 100, fogEnd = 4000, fogColor = Color3.fromRGB(205, 220, 240), density = 0.28, haze = 1, glare = 0, atmoColor = Color3.fromRGB(205, 220, 240), stars = 3000, sunSize = 12, moonSize = 8},
	weather = {mode = "none", intensity = 60, wind = 20, thunder = true},
	post = {bloom = 0.4, bloomSize = 24, threshold = 1.1, rays = 0, dof = 0, focus = 60, ccBright = 0, contrast = 0.06, sat = 0.12, tint = Color3.fromRGB(255, 255, 255), level = 10, bgBlur = 0, flatColor = Color3.fromRGB(150, 150, 150)},
	look = {fakeName = "", tag = "", tagColor = Color3.fromRGB(255, 255, 255), nameColors = false, nameColor = Color3.fromRGB(255, 255, 255), healthColors = false, healthColor = Color3.fromRGB(90, 255, 120), manaColors = false, manaColor = Color3.fromRGB(80, 160, 255), partialNames = true},
	charm = {sway = 3.4, damp = 0.35},
	ui = {menuFont = "Gotham", textSize = "large", transparency = 0, accent = Color3.fromRGB(124, 92, 255), lang = "ru", fontInGame = true, fontInChat = true, autoLoad = true, antiAfk = true, lastConfig = "", binds = {menu = "RightShift", visuals = "RightControl", unload = "End"}},
}

local C = {
	bg = Color3.fromRGB(14, 14, 18),
	bg2 = Color3.fromRGB(21, 21, 27),
	bg3 = Color3.fromRGB(29, 29, 38),
	line = Color3.fromRGB(46, 46, 58),
	text = Color3.fromRGB(232, 232, 242),
	dim = Color3.fromRGB(138, 138, 158),
	acc = cfg.ui.accent,
}

local function inst(cls, props, parent)
	local o = Instance.new(cls)
	if props then
		for k, v in pairs(props) do
			pcall(function() o[k] = v end)
		end
	end
	if parent then pcall(function() o.Parent = parent end) end
	return o
end

local function lerp(a, b, t) return a + (b - a) * t end
local function fmtNum(v, s)
	if type(v) ~= "number" then return "—" end
	if v % 1 == 0 then return tostring(v) .. (s or "") end
	return string.format("%.2f", v) .. (s or "")
end
local function toHex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function keyOf(n)
	if type(n) == "string" and Enum.KeyCode[n] then return Enum.KeyCode[n] end
	return Enum.KeyCode.RightShift
end
local function escPat(s) return (tostring(s):gsub("([^%w])", "%%%1")) end
local function escRich(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function setProp(o, k, v)
	local ok, cur = pcall(function() return o[k] end)
	if ok and cur == v then return end
	pcall(function() o[k] = v end)
end

local function approachNum(obj, prop, target, a, eps)
	local cur = obj[prop]
	if math.abs(cur - target) <= (eps or 0.0015) then
		if cur ~= target then obj[prop] = target end
		return
	end
	obj[prop] = cur + (target - cur) * a
end

local function approachCol(obj, prop, target, a, eps)
	local cur = obj[prop]
	eps = eps or 0.002
	if math.abs(cur.R - target.R) <= eps and math.abs(cur.G - target.G) <= eps and math.abs(cur.B - target.B) <= eps then
		if cur ~= target then obj[prop] = target end
		return
	end
	obj[prop] = cur:Lerp(target, a)
end

local alive = true
local visualsOn = true
local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(function(...) if alive then fn(...) end end)
	conns[#conns + 1] = c
	return c
end

local selfGui, mainBg
local fontTargets, fontBase = {}, {}
local paints, renderers = {}, {}
local function regFont(o) fontTargets[#fontTargets + 1] = o fontBase[o] = o.TextSize return o end
local function paint(fn) paints[#paints + 1] = fn pcall(fn) end
local function repaint() for _, f in ipairs(paints) do pcall(f) end end
local function reg(w) renderers[#renderers + 1] = w return w end
local function rerenderAll() for _, w in ipairs(renderers) do pcall(w.render) end end
local function textScale() return K.TEXT_SCALE[cfg.ui.textSize] or 1.2 end

local function applyMenuFont()
	local f = Enum.Font[cfg.ui.menuFont] or Enum.Font.Gotham
	local s = textScale()
	for _, o in ipairs(fontTargets) do
		pcall(function()
			o.Font = f
			local b = fontBase[o]
			if b and b > 0 then o.TextSize = math.clamp(math.floor(b * s + 0.5), 8, 40) end
		end)
	end
end

local function applyTransparency()
	local t = math.clamp((tonumber(cfg.ui.transparency) or 0) / 100, 0, 0.9)
	if mainBg then pcall(function() mainBg.BackgroundTransparency = 0.03 + t * 0.85 end) end
end

--================= локализация =================
local LANG = {"ru", "en", "es", "de"}
local LANG_NAME = {ru = "Русский", en = "English", es = "Español", de = "Deutsch"}

local TR = {
	["Небо"] = {en = "Sky", es = "Cielo", de = "Himmel"},
	["Погода"] = {en = "Weather", es = "Clima", de = "Wetter"},
	["Пост"] = {en = "Post", es = "Post", de = "Post"},
	["Игрок"] = {en = "Player", es = "Jugador", de = "Spieler"},
	["Интерфейс"] = {en = "Interface", es = "Interfaz", de = "Oberfläche"},
	["Чармы"] = {en = "Charms", es = "Amuletos", de = "Anhänger"},
	["Конфигурация"] = {en = "Config", es = "Configuración", de = "Konfiguration"},
	["Бинды"] = {en = "Binds", es = "Atajos", de = "Tasten"},
	["Чат"] = {en = "Chat", es = "Chat", de = "Chat"},
	["визуалы, погода, пост-обработка"] = {en = "visuals, weather, post-processing", es = "visuales, clima, posprocesado", de = "Visuals, Wetter, Nachbearbeitung"},
	["выгрузить"] = {en = "unload", es = "descargar", de = "entladen"},
	["принудительный визуал"] = {en = "force visuals", es = "forzar visuales", de = "Visuals erzwingen"},
	["время"] = {en = "time", es = "hora", de = "Zeit"},
	["яркость"] = {en = "brightness", es = "brillo", de = "Helligkeit"},
	["экспозиция"] = {en = "exposure", es = "exposición", de = "Belichtung"},
	["туман: начало"] = {en = "fog: start", es = "niebla: inicio", de = "Nebel: Start"},
	["туман: конец"] = {en = "fog: end", es = "niebla: fin", de = "Nebel: Ende"},
	["плотность воздуха"] = {en = "air density", es = "densidad del aire", de = "Luftdichte"},
	["дымка"] = {en = "haze", es = "bruma", de = "Dunst"},
	["блики"] = {en = "glare", es = "destello", de = "Blendung"},
	["звёзды"] = {en = "stars", es = "estrellas", de = "Sterne"},
	["размер солнца"] = {en = "sun size", es = "tamaño del sol", de = "Sonnengröße"},
	["размер луны"] = {en = "moon size", es = "tamaño de la luna", de = "Mondgröße"},
	["цвет неба"] = {en = "sky color", es = "color del cielo", de = "Himmelsfarbe"},
	["цвет тумана"] = {en = "fog color", es = "color del neblina", de = "Nebelfarbe"},
	["режим"] = {en = "mode", es = "modo", de = "Modus"},
	["интенсивность"] = {en = "intensity", es = "intensidad", de = "Intensität"},
	["ветер"] = {en = "wind", es = "viento", de = "Wind"},
	["гром"] = {en = "thunder", es = "trueno", de = "Donner"},
	["Нет"] = {en = "None", es = "Ninguno", de = "Keine"},
	["Дождь"] = {en = "Rain", es = "Lluvia", de = "Regen"},
	["Гроза"] = {en = "Storm", es = "Tormenta", de = "Gewitter"},
	["Снег"] = {en = "Snow", es = "Nieve", de = "Schnee"},
	["Метель"] = {en = "Blizzard", es = "Ventisca", de = "Schneesturm"},
	["Туман"] = {en = "Fog", es = "Niebla", de = "Nebel"},
	["блюр фона"] = {en = "background blur", es = "desenfoque de fondo", de = "Hintergrundunschärfe"},
	["размер bloom"] = {en = "bloom size", es = "tamaño del bloom", de = "Bloom-Größe"},
	["порог bloom"] = {en = "bloom threshold", es = "umbral del bloom", de = "Bloom-Schwelle"},
	["лучи"] = {en = "rays", es = "rayos", de = "Strahlen"},
	["контраст"] = {en = "contrast", es = "contraste", de = "Kontrast"},
	["насыщенность"] = {en = "saturation", es = "saturación", de = "Sättigung"},
	["оттенок"] = {en = "tint", es = "tinte", de = "Farbton"},
	["уровень графики"] = {en = "graphics level", es = "nivel gráfico", de = "Grafikstufe"},
	["плоские текстуры (фаст-мод)"] = {en = "flat textures (fast mode)", es = "texturas planas (modo rápido)", de = "flache Texturen (Fast-Modus)"},
	["цвет плоских мешей"] = {en = "flat mesh color", es = "color de mallas planas", de = "Farbe flacher Meshes"},
	["ник (таб + в игре)"] = {en = "nickname (tab + in-game)", es = "apodo (tab + en juego)", de = "Nickname (Tab + im Spiel)"},
	["сбросить ник"] = {en = "reset nickname", es = "restablecer apodo", de = "Nickname zurücksetzen"},
	["найти имена заново"] = {en = "rescan names", es = "buscar nombres de nuevo", de = "Namen neu suchen"},
	["частичные ники в табе"] = {en = "partial names in tab", es = "nombres parciales en tab", de = "Teilnamen im Tab"},
	["тег (в игре)"] = {en = "tag (in-game)", es = "etiqueta (en juego)", de = "Tag (im Spiel)"},
	["сбросить тег"] = {en = "reset tag", es = "restablecer etiqueta", de = "Tag zurücksetzen"},
	["цвет тега"] = {en = "tag color", es = "color de etiqueta", de = "Tag-Farbe"},
	["введите ник"] = {en = "enter nickname", es = "escribe apodo", de = "Nickname eingeben"},
	["введите тег"] = {en = "enter tag", es = "escribe etiqueta", de = "Tag eingeben"},
	["цвет ников в табе"] = {en = "name colors in tab", es = "colores de nombres en tab", de = "Namensfarben im Tab"},
	["цвет ников"] = {en = "name color", es = "color de nombres", de = "Namensfarbe"},
	["цвет здоровья"] = {en = "health color", es = "color de salud", de = "Lebensfarbe"},
	["цвет полосы здоровья"] = {en = "health bar color", es = "color de barra de salud", de = "Lebensbalkenfarbe"},
	["цвет фона"] = {en = "background color", es = "color de fondo", de = "Hintergrundfarbe"},
	["цвет фона (заливка)"] = {en = "background fill", es = "relleno de fondo", de = "Füllfarbe"},
	["найти полосы и фон"] = {en = "rescan bars and background", es = "buscar barras y fondo", de = "Balken und Hintergrund suchen"},
	["шрифт меню"] = {en = "menu font", es = "fuente del menú", de = "Menüschrift"},
	["размер текста"] = {en = "text size", es = "tamaño del texto", de = "Textgröße"},
	["маленький"] = {en = "small", es = "pequeño", de = "klein"},
	["обычный"] = {en = "normal", es = "normal", de = "normal"},
	["большой"] = {en = "large", es = "grande", de = "groß"},
	["огромный"] = {en = "huge", es = "enorme", de = "riesig"},
	["прозрачность окна"] = {en = "window transparency", es = "transparencia de ventana", de = "Fenstertransparenz"},
	["шрифты в игре"] = {en = "fonts in-game", es = "fuentes en juego", de = "Schriften im Spiel"},
	["шрифт в чате"] = {en = "font in chat", es = "fuente en chat", de = "Schrift im Chat"},
	["вернуть шрифты игры"] = {en = "restore game fonts", es = "restaurar fuentes del juego", de = "Spielschriften zurücksetzen"},
	["акцент"] = {en = "accent", es = "acento", de = "Akzent"},
	["язык"] = {en = "language", es = "idioma", de = "Sprache"},
	["антиафк"] = {en = "anti-afk", es = "anti-afk", de = "Anti-AFK"},
	["игроки"] = {en = "players", es = "jugadores", de = "Spieler"},
	["чат видят только те, у кого есть скрипт"] = {en = "only script users see the chat", es = "solo lo ven los que tienen el script", de = "nur Skript-Nutzer sehen den Chat"},
	["отправить"] = {en = "send", es = "enviar", de = "senden"},
	["сообщение"] = {en = "message", es = "mensaje", de = "Nachricht"},
	["тут будет чат"] = {en = "chat goes here", es = "aquí va el chat", de = "hier kommt der Chat"},
	["w = есть визуалы"] = {en = "w = has visuals", es = "w = tiene visuales", de = "w = hat Visuals"},
	["ник или ID"] = {en = "nickname or ID", es = "apodo o ID", de = "Nickname oder ID"},
	["создать чарм"] = {en = "create charm", es = "crear amuleto", de = "Anhänger erstellen"},
	["раскачать сильно (против часовой)"] = {en = "swing hard (counterclockwise)", es = "balancear fuerte (antihorario)", de = "stark schwingen (gegen Uhrzeigersinn)"},
	["вернуть на место"] = {en = "reset position", es = "restablecer posición", de = "zurücksetzen"},
	["убрать все чармы"] = {en = "remove all charms", es = "quitar todos los amuletos", de = "alle Anhänger entfernen"},
	["активные чармы"] = {en = "active charms", es = "amuletos activos", de = "aktive Anhänger"},
	["пока пусто"] = {en = "empty", es = "vacío", de = "noch leer"},
	["зум превью"] = {en = "preview zoom", es = "zoom de vista previa", de = "Vorschau-Zoom"},
	["ЛКМ по чарму — держи и крути мышкой\nShift + ЛКМ — перетащить чарм"] = {en = "LMB on charm — hold and spin with mouse\nShift + LMB — drag charm", es = "Clic en amuleto — mantén y gira\nShift + clic — arrastrar amuleto", de = "LMB auf Anhänger — halten und drehen\nShift + LMB — Anhänger ziehen"},
	["введи ник или ID\nи нажми Enter\nколесо мыши — зум\nтяни — повернуть"] = {en = "enter nickname or ID\nand press Enter\nmouse wheel — zoom\ndrag — rotate", es = "escribe apodo o ID\ny pulsa Enter\nrueda — zoom\narrastra — girar", de = "Nickname oder ID eingeben\nund Enter drücken\nMausrad — Zoom\nziehen — drehen"},
	["меню (откр/закр)"] = {en = "menu (open/close)", es = "menú (abrir/cerrar)", de = "Menü (auf/zu)"},
	["визуалы вкл/выкл"] = {en = "visuals on/off", es = "visuales on/off", de = "Visuals an/aus"},
	["выгрузить скрипт"] = {en = "unload script", es = "descargar script", de = "Skript entladen"},
	["сбросить бинды"] = {en = "reset binds", es = "atajos restablecidos", de = "Tasten zurücksetzen"},
	["нажмите..."] = {en = "press...", es = "pulsa...", de = "drücke..."},
	["цвет"] = {en = "color", es = "color", de = "Farbe"},
	["визуалы включены"] = {en = "visuals on", es = "visuales activados", de = "Visuals an"},
	["визуалы выключены"] = {en = "visuals off", es = "visuales desactivados", de = "Visuals aus"},
	["антиафк включён"] = {en = "anti-afk on", es = "anti-afk activado", de = "Anti-AFK an"},
	["антиафк выключен"] = {en = "anti-afk off", es = "anti-afk desactivado", de = "Anti-AFK aus"},
	["полос"] = {en = "bars", es = "barras", de = "Balken"},
	["пользователь не найден или аватар закрыт"] = {en = "user not found or avatar is private", es = "usuario no encontrado o avatar privado", de = "Nutzer nicht gefunden oder Avatar privat"},
	["модель не создана"] = {en = "model not created", es = "modelo no creado", de = "Modell nicht erstellt"},
	["не удалось собрать модель"] = {en = "failed to assemble model", es = "no se pudo ensamblar el modelo", de = "Modell konnte nicht zusammengesetzt werden"},
	["модель без частей тела"] = {en = "model has no body parts", es = "el modelo no tiene partes del cuerpo", de = "Modell ohne Körperteile"},
	["не удалось загрузить модель"] = {en = "failed to load model", es = "no se pudo cargar el modelo", de = "Modell konnte nicht geladen werden"},
	["не удалось создать чарм"] = {en = "failed to create charm", es = "no se pudo crear el amuleto", de = "Anhänger konnte nicht erstellt werden"},
	["загрузка модели..."] = {en = "loading model...", es = "cargando modelo...", de = "Modell wird geladen..."},
	["создание чарма..."] = {en = "creating charm...", es = "creando amuleto...", de = "Anhänger wird erstellt..."},
	["сначала загрузите модель"] = {en = "load a model first", es = "carga un modelo primero", de = "zuerst Modell laden"},
	["чарм создан"] = {en = "charm created", es = "amuleto creado", de = "Anhänger erstellt"},
	["чарм удалён"] = {en = "charm removed", es = "amuleto eliminado", de = "Anhänger entfernt"},
	["чармы убраны"] = {en = "charms cleared", es = "amuletos eliminados", de = "Anhänger entfernt"},
	["позиции сброшены"] = {en = "positions reset", es = "posiciones restablecidas", de = "Positionen zurückgesetzt"},
	["игрок не найден"] = {en = "player not found", es = "jugador no encontrado", de = "Spieler nicht gefunden"},
	["модель"] = {en = "model", es = "modelo", de = "Modell"},
	["название конфига"] = {en = "config name", es = "nombre del config", de = "Konfigurationsname"},
	["сохранённые конфиги"] = {en = "saved configs", es = "configs guardados", de = "gespeicherte Konfigurationen"},
	["сохранить конфигурацию"] = {en = "save configuration", es = "guardar configuración", de = "Konfiguration speichern"},
	["загрузить конфигурацию"] = {en = "load configuration", es = "cargar configuración", de = "Konfiguration laden"},
	["обновить список"] = {en = "refresh list", es = "actualizar lista", de = "Liste aktualisieren"},
	["список обновлён"] = {en = "list refreshed", es = "lista actualizada", de = "Liste aktualisiert"},
	["конфигов пока нет"] = {en = "no configs yet", es = "aún no hay configs", de = "noch keine Konfigurationen"},
	["введите название"] = {en = "enter a name", es = "escribe un nombre", de = "Namen eingeben"},
	["выберите конфиг"] = {en = "select a config", es = "selecciona un config", de = "Konfiguration wählen"},
	["конфиг сохранён"] = {en = "config saved", es = "config guardado", de = "Konfiguration gespeichert"},
	["конфиг загружен"] = {en = "config loaded", es = "config cargado", de = "Konfiguration geladen"},
	["конфиг удалён"] = {en = "config deleted", es = "config eliminado", de = "Konfiguration gelöscht"},
	["конфиг не прочитан"] = {en = "failed to read config", es = "no se pudo leer el config", de = "Konfiguration nicht gelesen"},
	["конфиг не сохранён"] = {en = "config not saved", es = "config no guardado", de = "Konfiguration nicht gespeichert"},
	["нет доступа к файлам"] = {en = "no file access", es = "sin acceso a archivos", de = "kein Dateizugriff"},
	["папка конфигов"] = {en = "config folder", es = "carpeta de configs", de = "Konfigurationsordner"},
	["добавить папку"] = {en = "add folder", es = "añadir carpeta", de = "Ordner hinzufügen"},
	["перейти к папке"] = {en = "open folder", es = "abrir carpeta", de = "Ordner öffnen"},
	["папка создана"] = {en = "folder created", es = "carpeta creada", de = "Ordner erstellt"},
	["открыта папка"] = {en = "folder opened", es = "carpeta abierta", de = "Ordner geöffnet"},
	["путь скопирован"] = {en = "path copied", es = "ruta copiada", de = "Pfad kopiert"},
	["автозагрузка конфига"] = {en = "auto-load config", es = "carga automática del config", de = "Konfiguration automatisch laden"},
}

local function T(key)
	local d = TR[key]
	if not d then return key end
	return d[cfg.ui.lang] or key
end

local langLabels, langPlaceholders = {}, {}

local function regLang(lbl, key)
	langLabels[#langLabels + 1] = {lbl = lbl, key = key}
	pcall(function() lbl.Text = T(key) end)
	return lbl
end

local function regPlaceholder(box, key)
	langPlaceholders[#langPlaceholders + 1] = {box = box, key = key}
	pcall(function() box.PlaceholderText = T(key) end)
	return box
end

local function applyLang()
	for _, e in ipairs(langLabels) do
		if e.lbl and e.lbl.Parent then pcall(function() e.lbl.Text = T(e.key) end) end
	end
	for _, e in ipairs(langPlaceholders) do
		if e.box and e.box.Parent then pcall(function() e.box.PlaceholderText = T(e.key) end) end
	end
	rerenderAll()
end

--================= эффекты =================
local FX = {}
local fxReady, wxReady = false, false
local function host(cls, name)
	local o = Lighting:FindFirstChild("WX_" .. name)
	if o then return o end
	return inst(cls, {Name = "WX_" .. name}, Lighting)
end

local function ensureFX()
	if fxReady and FX.CC and FX.CC.Parent then return end
	FX.CC = host("ColorCorrectionEffect", "CC")
	FX.BL = host("BloomEffect", "Bloom")
	FX.SR = host("SunRaysEffect", "Rays")
	FX.DOF = host("DepthOfFieldEffect", "DOF")
	FX.ATM = host("Atmosphere", "Atmo")
	FX.SKY = host("Sky", "Sky")
	pcall(function() FX.SKY.CelestialBodiesShown = true end)
	FX.SR.Enabled = false
	FX.DOF.Enabled = false
	fxReady = true
end

local ORIG = {
	ClockTime = Lighting.ClockTime,
	Brightness = Lighting.Brightness,
	ExposureCompensation = Lighting.ExposureCompensation,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	ColorShift_Top = Lighting.ColorShift_Top,
	ColorShift_Bottom = Lighting.ColorShift_Bottom,
	FogColor = Lighting.FogColor,
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows,
}

local origQuality
pcall(function() origQuality = settings().Rendering.QualityLevel end)
local lastQuality
local function setQuality(l)
	l = math.clamp(math.floor(tonumber(l) or 10), 1, 21)
	if l == lastQuality then return end
	lastQuality = l
	pcall(function() local s = settings() if s and s.Rendering then s.Rendering.QualityLevel = l end end)
end

local rig, rain, snow, splash
local flashLvl, nextBolt = 0, 0
local thunder = inst("Sound", {Name = "WX_Thunder", Volume = 0.55, RollOffMode = Enum.RollOffMode.Inverse, SoundId = "rbxassetid://131961136", Parent = SS})

local function ensureWeather()
	if wxReady and rig and rig.Parent then return end
	rig = inst("Part", {Name = "WX_WeatherRig", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(220, 60, 220), Parent = WS})
	rain = inst("ParticleEmitter", {Name = "WX_Rain", Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Size = NumberSequence.new(0.3, 0.22), Squash = NumberSequence.new(9, 6), Transparency = NumberSequence.new(0.15), Lifetime = NumberRange.new(0.7), Speed = NumberRange.new(160), Rate = 0, SpreadAngle = Vector2.new(0, 0), Acceleration = Vector3.new(0, -220, 0), EmissionDirection = Enum.NormalId.Bottom, LockedToPart = true, LightEmission = 0.5, Drag = 0.1}, rig)
	snow = inst("ParticleEmitter", {Name = "WX_Snow", Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Size = NumberSequence.new(0.45, 0.3), Squash = NumberSequence.new(1), Transparency = NumberSequence.new(0.1), Lifetime = NumberRange.new(6), Speed = NumberRange.new(10), Rate = 0, SpreadAngle = Vector2.new(0, 0), Acceleration = Vector3.new(0, -4, 0), EmissionDirection = Enum.NormalId.Bottom, LockedToPart = true, LightEmission = 0.35, Drag = 1, RotSpeed = NumberRange.new(-35, 35), Rotation = NumberRange.new(0, 360)}, rig)
	splash = inst("ParticleEmitter", {Name = "WX_Splash", Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward, Size = NumberSequence.new(0.22, 0.1), Squash = NumberSequence.new(1), Transparency = NumberSequence.new(0.3), Lifetime = NumberRange.new(0.28), Speed = NumberRange.new(14, 22), Rate = 0, SpreadAngle = Vector2.new(45, 45), Acceleration = Vector3.new(0, -70, 0), EmissionDirection = Enum.NormalId.Top, LockedToPart = true, LightEmission = 0.4, Drag = 1}, rig)
	rain.Enabled, snow.Enabled, splash.Enabled = false, false, false
	wxReady = true
end

local function killFX()
	flashLvl, nextBolt = 0, 0
	pcall(function() thunder:Stop() end)
	for k, v in pairs(ORIG) do pcall(function() Lighting[k] = v end) end
	if origQuality then
		lastQuality = nil
		pcall(function() local s = settings() if s and s.Rendering then s.Rendering.QualityLevel = origQuality end end)
	end
	for _, key in ipairs({"CC", "BL", "SR", "DOF", "ATM", "SKY"}) do
		local o = FX[key]
		if o then pcall(function() o:Destroy() end) end
		FX[key] = nil
	end
	fxReady = false
	if rig then pcall(function() rig:Destroy() end) end
	rig, rain, snow, splash = nil, nil, nil, nil
	wxReady = false
end

local function stepVisuals(dt)
	local s, w = cfg.sky, cfg.weather
	local mode = w.mode
	local isRain = mode == "rain" or mode == "storm"
	local isSnow = mode == "snow" or mode == "blizzard"
	local storm = mode == "storm" or mode == "blizzard"
	local foggy = mode == "fog"
	flashLvl = math.max(0, flashLvl - dt * 4.5)

	if s.enforce then
		local cur = Lighting.ClockTime
		local diff = ((s.clock - cur + 12) % 24) - 12
		if math.abs(diff) > 0.02 then
			Lighting.ClockTime = (cur + diff * 0.18) % 24
		end
		approachNum(Lighting, "Brightness", s.brightness + flashLvl * 7, flashLvl > 0.02 and 0.6 or 0.18, 0.005)
		approachNum(Lighting, "ExposureCompensation", s.exposure + flashLvl * 1.1, 0.3, 0.003)
		approachCol(Lighting, "Ambient", s.ambient:Lerp(Color3.new(1, 1, 1), flashLvl * 0.5), 0.2)
		approachCol(Lighting, "OutdoorAmbient", s.outdoor, 0.18)
		approachCol(Lighting, "ColorShift_Top", s.top, 0.18)
		approachCol(Lighting, "ColorShift_Bottom", s.bottom, 0.18)
		approachCol(Lighting, "FogColor", s.fogColor, 0.18)
		local fogEndT, densT = s.fogEnd, s.density
		if foggy then
			fogEndT, densT = math.min(s.fogEnd, 340), math.min(1, s.density + 0.35)
		elseif storm then
			fogEndT, densT = math.min(s.fogEnd, isRain and 900 or 620), math.min(1, s.density + 0.15)
		end
		approachNum(Lighting, "FogStart", math.min(s.fogStart, fogEndT * 0.3), 0.18, 0.05)
		approachNum(Lighting, "FogEnd", fogEndT, 0.18, 0.5)
		if not Lighting.GlobalShadows then Lighting.GlobalShadows = true end
		approachNum(FX.ATM, "Density", densT, 0.18, 0.002)
		approachNum(FX.ATM, "Haze", s.haze, 0.18, 0.003)
		approachNum(FX.ATM, "Glare", s.glare, 0.18, 0.003)
		approachCol(FX.ATM, "Color", s.atmoColor, 0.18)
		approachNum(FX.ATM, "Offset", 0.25, 0.18, 0.003)
		if FX.SKY and (FX.SKY.StarCount ~= math.floor(s.stars) or FX.SKY.SunAngularSize ~= s.sunSize or FX.SKY.MoonAngularSize ~= s.moonSize) then
			pcall(function()
				FX.SKY.StarCount = math.floor(s.stars)
				FX.SKY.SunAngularSize = s.sunSize
				FX.SKY.MoonAngularSize = s.moonSize
			end)
		end
	end

	local p = cfg.post
	FX.CC.Enabled, FX.BL.Enabled = true, true
	FX.SR.Enabled = p.rays > 0
	approachNum(FX.CC, "Brightness", p.ccBright, 0.18, 0.002)
	approachNum(FX.CC, "Contrast", p.contrast, 0.18, 0.002)
	approachNum(FX.CC, "Saturation", p.sat, 0.18, 0.002)
	approachCol(FX.CC, "TintColor", p.tint, 0.18)
	approachNum(FX.BL, "Intensity", p.bloom, 0.18, 0.002)
	approachNum(FX.BL, "Size", p.bloomSize, 0.18, 0.05)
	approachNum(FX.BL, "Threshold", p.threshold, 0.18, 0.002)
	approachNum(FX.SR, "Intensity", p.rays / 100, 0.18, 0.002)
	setQuality(p.level)

	local cam = WS.CurrentCamera
	if p.bgBlur > 0 then
		local t = math.clamp(p.bgBlur / 100, 0, 1)
		local char = LP.Character
		local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
		local dist = 12
		if hrp and cam then dist = (cam.CFrame.Position - hrp.Position).Magnitude end
		FX.DOF.Enabled = true
		approachNum(FX.DOF, "FocusDistance", math.max(dist, 1), 0.4, 0.1)
		approachNum(FX.DOF, "InFocusRadius", lerp(24, 5, t), 0.2, 0.05)
		approachNum(FX.DOF, "FarIntensity", t, 0.2, 0.003)
		approachNum(FX.DOF, "NearIntensity", t * 0.12, 0.2, 0.003)
	else
		FX.DOF.Enabled = p.dof > 0
		FX.DOF.NearIntensity = p.dof > 0 and (p.dof / 100) * 0.6 or 0
		approachNum(FX.DOF, "FarIntensity", p.dof / 100, 0.18, 0.003)
		approachNum(FX.DOF, "FocusDistance", p.focus, 0.18, 0.1)
	end

	if cam and rig and rig.Parent then
		rig.CFrame = CFrame.new(cam.CFrame.Position + cam.CFrame.LookVector * 55)
	end
	local wm = storm and 2.4 or 1
	rain.Enabled, snow.Enabled, splash.Enabled = isRain, isSnow, isRain
	rain.Rate = isRain and (w.intensity * 11 * (storm and 1.7 or 1)) or 0
	snow.Rate = isSnow and (w.intensity * 3 * (storm and 1.8 or 1)) or 0
	splash.Rate = isRain and (w.intensity * 4) or 0
	rain.Acceleration = Vector3.new(w.wind * 3 * wm, -220, 0)
	snow.Acceleration = Vector3.new(w.wind * 1.4 * wm, -4, 0)
	snow.Speed = NumberRange.new(10, 10 + w.wind * wm * 0.6)

	if mode == "storm" and w.thunder and tick() > nextBolt then
		nextBolt = tick() + math.random(4, 10)
		flashLvl = 1
		task.delay(math.random(4, 14) / 10, function()
			if alive and visualsOn and cfg.weather.mode == "storm" and cfg.weather.thunder then
				pcall(function() thunder:Play() end)
			end
		end)
	end
end

--================= полосы =================
local function inPlayerList(o)
	local p, d = o, 0
	while p and d < 10 do
		local n = tostring(p.Name):lower()
		for _, m in ipairs(K.LIST_MARK) do
			if n:find(m, 1, true) then return true end
		end
		p = p.Parent
		d = d + 1
	end
	return false
end

local Bars = (function()
	local S = {lastRescan = 0}
	local list, map = {}, {}
	local glist, gmap = {}, {}
	local busy, last = {}, {}

	local function isHealthColor(c)
		if typeof(c) ~= "Color3" then return false end
		return c.G >= 0.25 and (c.G - c.R) >= 0.08 and (c.G - c.B) >= 0.03
	end

	local function isManaColor(c)
		if typeof(c) ~= "Color3" then return false end
		return c.B >= 0.3 and (c.B - c.G) >= 0.08 and (c.B - c.R) >= 0.03
	end

	local function nameHas(n, words)
		n = tostring(n or ""):lower()
		for _, w in ipairs(words) do
			if n:find(w, 1, true) then return true end
		end
		return false
	end

	local function treeKind(o)
		local p, d = o, 0
		while p and d <= 5 do
			if nameHas(p.Name, K.MANA_WORDS) then return "mana" end
			if nameHas(p.Name, K.HEALTH_WORDS) then return "health" end
			p = p.Parent
			d = d + 1
		end
		return nil
	end

	local function barLike(o)
		local ok, sz = pcall(function() return o.AbsoluteSize end)
		if not ok or typeof(sz) ~= "Vector2" or sz.Y < 2 then return false end
		return (sz.X / sz.Y) >= 2
	end

	local function nearNumber(o)
		local root = o
		for _ = 1, 3 do
			if root.Parent and root.Parent ~= selfGui then
				root = root.Parent
			else
				break
			end
		end
		local found = false
		pcall(function()
			local n = 0
			for _, d in ipairs(root:GetDescendants()) do
				n = n + 1
				if n > 200 then break end
				if d:IsA("TextLabel") then
					local t = (d.Text or ""):gsub("[%s,%.%%]", "")
					if #t > 0 and #t <= 8 and t:match("^%d+$") then
						found = true
						break
					end
				end
			end
		end)
		return found
	end

	local function seqHas(cs, test)
		if not cs then return false end
		local ok, kps = pcall(function() return cs.Keypoints end)
		if not ok or not kps then return false end
		for _, k in ipairs(kps) do
			if test(k.Value) then return true end
		end
		return false
	end

	local function buildGrad(cs, c, test)
		local kps = {}
		for _, k in ipairs(cs.Keypoints) do
			local v = k.Value
			if test(v) then
				local lum = math.clamp((v.R + v.G + v.B) / 3 * 1.9, 0.5, 1)
				kps[#kps + 1] = ColorSequenceKeypoint.new(k.Time, Color3.new(c.R * lum, c.G * lum, c.B * lum))
			else
				kps[#kps + 1] = ColorSequenceKeypoint.new(k.Time, v)
			end
		end
		return ColorSequence.new(kps)
	end

	local function addBar(o, prop, kind)
		local t = map[o]
		if t then t.kind = kind return end
		local ok, cur = pcall(function() return o[prop] end)
		if not ok or typeof(cur) ~= "Color3" then return end
		map[o] = {prop = prop, kind = kind, orig = cur}
		list[#list + 1] = o
		pcall(function()
			local c = o:GetPropertyChangedSignal(prop):Connect(function()
				if not alive or not visualsOn then return end
				local tt = map[o]
				if not tt then return end
				local now = tick()
				if (last[o] or 0) + 0.15 > now then return end
				last[o] = now
				local want
				if tt.kind == "health" and cfg.look.healthColors then want = cfg.look.healthColor
				elseif tt.kind == "mana" and cfg.look.manaColors then want = cfg.look.manaColor end
				if want then setProp(o, prop, want) end
			end)
			conns[#conns + 1] = c
		end)
	end

	local function addGrad(g, kind)
		local t = gmap[g]
		if t then t.kind = kind return end
		local ok, cs = pcall(function() return g.Color end)
		if not ok or not cs then return end
		gmap[g] = {orig = cs, kind = kind}
		glist[#glist + 1] = g
		pcall(function()
			local c = g:GetPropertyChangedSignal("Color"):Connect(function()
				if not alive or not visualsOn or busy[g] then return end
				local tt = gmap[g]
				if not tt then return end
				local col, test
				if tt.kind == "health" and cfg.look.healthColors then col, test = cfg.look.healthColor, isHealthColor
				elseif tt.kind == "mana" and cfg.look.manaColors then col, test = cfg.look.manaColor, isManaColor end
				if not col then return end
				busy[g] = true
				pcall(function() g.Color = buildGrad(tt.orig, col, test) end)
				busy[g] = nil
			end)
			conns[#conns + 1] = c
		end)
	end

	local function considerBar(o)
		if not o or not o.Parent then return end
		if selfGui and o:IsDescendantOf(selfGui) then return end
		if inPlayerList(o) then return end
		if not (o:IsA("Frame") or o:IsA("ImageLabel")) then return end
		local kind = treeKind(o)
		local prop = o:IsA("Frame") and "BackgroundColor3" or "ImageColor3"
		local g
		pcall(function() g = o:FindFirstChildOfClass("UIGradient") end)
		if g then
			local gok, cs = pcall(function() return g.Color end)
			if gok and cs then
				local hg, mg = seqHas(cs, isHealthColor), seqHas(cs, isManaColor)
				local k = kind
				if not k then
					if hg and not mg then k = "health"
					elseif mg and not hg then k = "mana" end
				end
				if k and (seqHas(cs, k == "health" and isHealthColor or isManaColor) or (kind and barLike(o))) then
					addGrad(g, k)
					return
				end
			end
		end
		local ok, col = pcall(function() return o[prop] end)
		if not ok or typeof(col) ~= "Color3" then return end
		if kind == "health" then
			if isHealthColor(col) or (barLike(o) and nearNumber(o)) then addBar(o, prop, "health") end
			return
		end
		if kind == "mana" then
			if isManaColor(col) or (barLike(o) and nearNumber(o)) then addBar(o, prop, "mana") end
			return
		end
		if isHealthColor(col) and barLike(o) and nearNumber(o) then
			addBar(o, prop, "health")
		end
	end

	local function rescanBars(force)
		local now = tick()
		if not force and now - S.lastRescan < 3 then return end
		S.lastRescan = now
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if pg then
			pcall(function()
				for _, d in ipairs(pg:GetDescendants()) do considerBar(d) end
			end)
		end
		pcall(function()
			local core = game:GetService("CoreGui")
			for _, d in ipairs(core:GetDescendants()) do
				if treeKind(d) then considerBar(d) end
			end
		end)
	end

	local function countKind(kind)
		local n = 0
		for _, o in ipairs(list) do
			local t = map[o]
			if t and t.kind == kind then n = n + 1 end
		end
		for _, g in ipairs(glist) do
			local t = gmap[g]
			if t and t.kind == kind then n = n + 1 end
		end
		return n
	end

	local function applyBarColors(kind)
		local col, test
		if kind == "health" and cfg.look.healthColors then
			col, test = cfg.look.healthColor, isHealthColor
		elseif kind == "mana" and cfg.look.manaColors then
			col, test = cfg.look.manaColor, isManaColor
		end
		if not col then return end
		for _, o in ipairs(list) do
			local t = map[o]
			if t and t.kind == kind and o and o.Parent then setProp(o, t.prop, col) end
		end
		for _, g in ipairs(glist) do
			local t = gmap[g]
			if t and t.kind == kind and g and g.Parent then
				busy[g] = true
				pcall(function() g.Color = buildGrad(t.orig, col, test) end)
				busy[g] = nil
			end
		end
	end

	local function applyLookColors()
		if cfg.look.healthColors then applyBarColors("health") end
		if cfg.look.manaColors then applyBarColors("mana") end
	end

	local function restoreBars(kind)
		for _, o in ipairs(list) do
			local t = map[o]
			if t and (not kind or t.kind == kind) and o and o.Parent then setProp(o, t.prop, t.orig) end
		end
		for _, g in ipairs(glist) do
			local t = gmap[g]
			if t and (not kind or t.kind == kind) and g and g.Parent then
				busy[g] = true
				pcall(function() g.Color = t.orig end)
				busy[g] = nil
			end
		end
	end

	local function prune()
		for o in pairs(map) do
			if not (o and o.Parent) then map[o] = nil end
		end
		for o in pairs(gmap) do
			if not (o and o.Parent) then gmap[o] = nil end
		end
	end

	return {
		S = S,
		consider = considerBar,
		rescan = rescanBars,
		count = countKind,
		apply = applyBarColors,
		applyLook = applyLookColors,
		restore = restoreBars,
		prune = prune,
	}
end)()

--================= ник и тег =================
local seenTags = {}

local function nickText()
	local s = cfg.look.fakeName
	if type(s) ~= "string" then return "" end
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if #s > 24 then s = s:sub(1, 24) end
	return s
end

local function tagText()
	local s = cfg.look.tag
	if type(s) ~= "string" then return "" end
	s = s:gsub("^%s+", ""):gsub("%s+$", "")
	if #s > 24 then s = s:sub(1, 24) end
	return s
end

local function cleanName(t)
	t = tostring(t or "")
	if t:find("<", 1, true) or t:find("\194\160", 1, true) or t:find("\226\128", 1, true) then
		t = t:gsub("<[^>]*>", "")
		for _, c in ipairs(K.INVIS) do t = t:gsub(c, "") end
		t = t:gsub("\194\160", " ")
	end
	return (t:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function stripTagOf(s, tg)
	if not tg or tg == "" or type(s) ~= "string" then return s end
	local e = escPat(tg)
	s = s:gsub('<font[^>]*>%s*%[%s*' .. e .. '%s*%]%s*</font>%s*', "")
	s = s:gsub('%[%s*' .. e .. '%s*%]%s*', "")
	return s
end

local function sanitize(txt, rec)
	if type(txt) ~= "string" then return "" end
	if txt:find("[", 1, true) or txt:find("<", 1, true) then
		for tg in pairs(seenTags) do txt = stripTagOf(txt, tg) end
		if rec and rec.tag and rec.tag ~= "" then txt = stripTagOf(txt, rec.tag) end
	end
	return (txt:gsub("^%s+", ""):gsub("%s+$", ""))
end

local realCache = nil
local function realName()
	if realCache then return realCache end
	local n = cleanName(LP.DisplayName)
	if n == "" then n = cleanName(LP.Name) end
	if n == "" then n = tostring(LP.Name) end
	realCache = n
	return n
end

local function replaceNameIn(s, want)
	local out = tostring(s)
	local done = {}
	for _, nm in ipairs({LP.Name, LP.DisplayName, realName()}) do
		if nm and nm ~= "" and not done[nm] then
			done[nm] = true
			out = out:gsub(escPat(nm), function() return want end)
		end
	end
	return out
end

local ctx = {locals = {}, players = {}, others = {}, alias = {}, dirty = true}

local function addAlias(s)
	s = cleanName(s)
	if s == "" or #s > 32 then return end
	if not (s:find("%a") or s:find("[\208-\209]")) then return end
	local low = s:lower()
	if K.BAD_WORDS[low] then return end
	if low:match("^%d+$") then return end
	ctx.alias[low] = true
end

local function buildCtx()
	local locals, players, others = {}, {}, {}
	local function addLoc(s)
		s = cleanName(s):lower()
		if s ~= "" then locals[s] = true end
	end
	addLoc(LP.Name)
	addLoc(LP.DisplayName)
	addLoc(nickText())
	for k in pairs(ctx.alias) do locals[k] = true end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local a = tostring(p.Name):lower()
			local b = tostring(p.DisplayName):lower()
			if a ~= "" then others[a] = true players[a] = true end
			if b ~= "" and b ~= a then others[b] = true players[b] = true end
		end
	end
	ctx.locals, ctx.players, ctx.others, ctx.dirty = locals, players, others, false
end

local function matchesLocal(text)
	local low = cleanName(text):lower()
	if low == "" then return false end
	if low:sub(1, 1) == "@" then low = low:sub(2) end
	if low == "" then return false end
	if ctx.others[low] then return false end
	if ctx.locals[low] then return true end
	if cfg.look.partialNames then
		for k in pairs(ctx.locals) do
			if #k >= 3 and low:find(k, 1, true) then return true end
		end
		for k in pairs(ctx.locals) do
			if #low >= 3 and #low < #k and k:sub(1, #low) == low then return true end
		end
	end
	return false
end

local function longestLocalIn(s)
	local low = s:lower()
	local best, bl, bs = nil, 0, nil
	for k in pairs(ctx.locals) do
		if #k > bl then
			local p = low:find(k, 1, true)
			if p then best, bl, bs = k, #k, p end
		end
	end
	return best, bs
end

local function compose(rec, want, tag)
	local base = rec.base or ""
	if base == "" then return nil end
	local name = base
	if want ~= "" then
		local rep = replaceNameIn(base, want)
		if rep == base then
			local _, bs = longestLocalIn(base)
			if bs then
				local key = longestLocalIn(base)
				rep = base:sub(1, bs - 1) .. want .. base:sub(bs + #key)
			else
				rep = want
			end
		end
		name = rep
	end
	if tag == "" then return name, false end
	local anchor
	if want ~= "" and name:find(escPat(want), 1) then
		anchor = want
	else
		local key, bs = longestLocalIn(name)
		if key and bs then anchor = name:sub(bs, bs + #key - 1) end
	end
	if not anchor or anchor == "" then return name, false end
	local tagged = string.format('<font color="%s">[%s]</font> %s', toHex(cfg.look.tagColor), escRich(tag), escRich(anchor))
	local out = name:gsub(escPat(anchor), function() return tagged end, 1)
	if out == name then return name, false end
	return out, true
end

local nickTouched, nickWritten, nickWatch = {}, {}, {}
local nickStat = {replaced = 0}
local watchLabel

local function applyLabel(d)
	if not alive or not visualsOn then return end
	if not d or not d.Parent then return end
	if selfGui and d:IsDescendantOf(selfGui) then return end
	local want, tag = nickText(), tagText()
	if want == "" and tag == "" then return end
	local txt = d.Text
	if type(txt) ~= "string" or txt == "" or #txt > 160 then return end
	local rec = nickTouched[d]
	if rec then
		if txt ~= nickWritten[d] then
			local nb = sanitize(txt, rec)
			if nb ~= "" then rec.base = nb end
		end
	else
		local base = sanitize(txt, nil)
		if not matchesLocal(base) then return end
		rec = {rich = d.RichText and true or false, base = base}
		nickTouched[d] = rec
	end
	local finalTxt, useRich = compose(rec, want, tag)
	if not finalTxt then return end
	if txt == finalTxt then
		nickWritten[d] = finalTxt
		watchLabel(d)
		return
	end
	if tag ~= "" then seenTags[tag] = true end
	nickWritten[d] = finalTxt
	rec.fake, rec.tag = want, tag
	local ok = pcall(function()
		if useRich then d.RichText = true else d.RichText = rec.rich end
		d.Text = finalTxt
	end)
	if ok then
		nickStat.replaced = nickStat.replaced + 1
	else
		nickWritten[d] = nil
	end
	watchLabel(d)
end

watchLabel = function(d)
	if nickWatch[d] then return end
	local rec = nickTouched[d]
	if not rec then return end
	local hits, win = 0, 0
	nickWatch[d] = d:GetPropertyChangedSignal("Text"):Connect(function()
		if not alive or not visualsOn then return end
		local t = d.Text
		if nickWritten[d] == t then return end
		if nickText() == "" and tagText() == "" then return end
		local now = tick()
		if now - win > 2 then win, hits = now, 0 end
		hits = hits + 1
		if hits > 25 then
			local c = nickWatch[d]
			if c then pcall(function() c:Disconnect() end) end
			nickWatch[d] = nil
			return
		end
		local nb = sanitize(t, rec)
		if nb == "" then return end
		rec.base = nb
		local nt, ur = compose(rec, nickText(), tagText())
		if not nt or nt == t then return end
		nickWritten[d] = nt
		pcall(function()
			if ur then d.RichText = true else d.RichText = rec.rich end
			d.Text = nt
		end)
	end)
end

local function restoreNick()
	for d, c in pairs(nickWatch) do
		pcall(function() c:Disconnect() end)
	end
	nickWatch = {}
	for d, rec in pairs(nickTouched) do
		if d and d.Parent then
			pcall(function()
				if rec.base and rec.base ~= "" and d.Text ~= rec.base then
					d.Text = rec.base
				end
				d.RichText = rec.rich and true or false
			end)
		end
	end
	nickTouched, nickWritten = {}, {}
	nickStat.replaced = 0
end

--================= цвет ников =================
local nameOrig, nameWatch = {}, {}
local coloredCount = 0
local colorPulse = 0

local function inChatBubble(o)
	local p, d = o, 0
	while p and d < 10 do
		local n = tostring(p.Name):lower()
		for _, w in ipairs(K.CHAT_WORDS) do
			if n:find(w, 1, true) then return true end
		end
		p = p.Parent
		d = d + 1
	end
	return false
end

local function nameMatches(txt)
	local t = cleanName(sanitize(txt, nil)):lower()
	if t == "" then return false end
	if ctx.locals[t] or ctx.players[t] then return true end
	for k in pairs(ctx.locals) do
		if #k >= 3 and t:find(k, 1, true) then return true end
	end
	for k in pairs(ctx.players) do
		if #k >= 3 and t:find(k, 1, true) then return true end
	end
	return false
end

local function watchNameColor(d)
	if nameWatch[d] then return end
	nameWatch[d] = d:GetPropertyChangedSignal("TextColor3"):Connect(function()
		if not alive or not visualsOn or not cfg.look.nameColors then return end
		if nameMatches(d.Text) then
			if d.TextColor3 ~= cfg.look.nameColor then
				setProp(d, "TextColor3", cfg.look.nameColor)
			end
		end
	end)
end

local function paintName(d)
	if nameOrig[d] == nil then nameOrig[d] = d.TextColor3 end
	coloredCount = coloredCount + 1
	watchNameColor(d)
	if colorPulse <= 0 then colorPulse = 0.55 end
end

local function restoreNameColors()
	for o, c in pairs(nameOrig) do
		if o and o.Parent then setProp(o, "TextColor3", c) end
	end
	for o, c in pairs(nameWatch) do
		pcall(function() c:Disconnect() end)
	end
	nameOrig, nameWatch = {}, {}
	coloredCount = 0
	colorPulse = 0
end

local function pulseColors(dt)
	colorPulse = colorPulse - dt
	if colorPulse <= 0 then return end
	if not cfg.look.nameColors then return end
	local target = cfg.look.nameColor
	local k = math.min(1, dt * 9)
	for d in pairs(nameOrig) do
		if d.Parent then
			local c = d.TextColor3
			if c ~= target then
				pcall(function() d.TextColor3 = c:Lerp(target, k) end)
			end
		end
	end
end

local function tryPaint(d)
	if not alive or not visualsOn or not cfg.look.nameColors then return end
	if not d or not d.Parent then return end
	if selfGui and d:IsDescendantOf(selfGui) then return end
	local txt = d.Text
	if type(txt) ~= "string" or txt == "" or #txt > 64 then return end
	if inChatBubble(d) then return end
	if not nameMatches(txt) then return end
	paintName(d)
end

--================= очередь обхода =================
local queue, qi = {}, 1

local function isText(o)
	local cn = o.ClassName
	return cn == "TextLabel" or cn == "TextButton"
end

local function enqueue(root, cap)
	if not root then return end
	local ok, list = pcall(function() return root:GetDescendants() end)
	if not ok or type(list) ~= "table" then return end
	local n = 0
	for _, d in ipairs(list) do
		n = n + 1
		if cap and n > cap then break end
		if isText(d) then queue[#queue + 1] = d end
	end
end

local function processLabel(d)
	if nickText() ~= "" or tagText() ~= "" then applyLabel(d) end
	if cfg.look.nameColors then tryPaint(d) end
end

local function pump(budget, timeBudget)
	if qi > #queue then
		if #queue > 0 then queue, qi = {}, 1 end
		return
	end
	local t0 = os.clock()
	local n = 0
	while qi <= #queue do
		local d = queue[qi]
		qi = qi + 1
		n = n + 1
		if d and d.Parent then pcall(processLabel, d) end
		if n >= budget then break end
		if timeBudget and os.clock() - t0 >= timeBudget then break end
	end
end

--================= хуки =================
local plHook, pgHook = nil, nil

local function onNewText(d)
	if not alive or not visualsOn then return end
	if nickText() == "" and tagText() == "" and not cfg.look.nameColors then return end
	if not d or not d.Parent then return end
	if not isText(d) then return end
	pcall(processLabel, d)
	local ok, list = pcall(function() return d:GetDescendants() end)
	if ok and type(list) == "table" then
		local n = 0
		for _, c in ipairs(list) do
			n = n + 1
			if n > 200 then break end
			if isText(c) then pcall(processLabel, c) end
		end
	end
end

local function hookGui()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	if pg and pgHook ~= pg then
		pgHook = pg
		bind(pg.DescendantAdded, function(d)
			if not alive or not visualsOn then return end
			if nickText() == "" and tagText() == "" and not cfg.look.nameColors then return end
			if isText(d) then
				task.defer(function()
					if alive and visualsOn and d.Parent then pcall(onNewText, d) end
				end)
			end
		end)
	end
end

local function hookPlayerList(pl)
	if not pl or plHook == pl then return end
	plHook = pl
	bind(pl.DescendantAdded, function(d)
		if not alive or not visualsOn then return end
		if nickText() == "" and tagText() == "" and not cfg.look.nameColors then return end
		if isText(d) then
			task.defer(function()
				if alive and visualsOn and d.Parent then pcall(onNewText, d) end
			end)
		end
	end)
end

local function findPlayerList()
	for _, root in ipairs(guiRoots()) do
		local ok, pl = pcall(function() return root:FindFirstChild("PlayerList") end)
		if ok and pl then return pl end
	end
	for _, root in ipairs(guiRoots()) do
		local ok, pl = pcall(function() return root:FindFirstChild("PlayerList", true) end)
		if ok and pl then return pl end
	end
	return nil
end

local function learnAliases()
	local char = LP.Character
	if not char then return end
	local boards, seen = {}, {}
	local function grab(list)
		for _, d in ipairs(list) do
			local cn = d.ClassName
			if (cn == "BillboardGui" or cn == "SurfaceGui") and not seen[d] then
				seen[d] = true
				boards[#boards + 1] = d
			end
		end
	end
	pcall(function() grab(char:GetDescendants()) end)
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	if pg then
		pcall(function()
			for _, d in ipairs(pg:GetDescendants()) do
				local cn = d.ClassName
				if cn == "BillboardGui" or cn == "SurfaceGui" then
					local ad = d.Adornee
					if ad and typeof(ad) == "Instance" and (ad == char or ad:IsDescendantOf(char)) then
						if not seen[d] then seen[d] = true boards[#boards + 1] = d end
					end
				end
			end
		end)
	end
	for _, b in ipairs(boards) do
		pcall(function()
			local labels = {}
			for _, d in ipairs(b:GetDescendants()) do
				if d.ClassName == "TextLabel" and d.Visible and d.Text ~= "" then
					labels[#labels + 1] = d
				end
			end
			if #labels > 0 then
				table.sort(labels, function(a, c) return a.AbsolutePosition.Y < c.AbsolutePosition.Y end)
				addAlias(labels[1].Text)
			end
		end)
	end
end

local function refreshNick()
	if not alive or not visualsOn then return end
	pcall(learnAliases)
	buildCtx()
	hookGui()
	local pl = findPlayerList()
	if pl then hookPlayerList(pl) end
	queue, qi = {}, 1
	nickStat.replaced = 0
	enqueue(LP:FindFirstChildOfClass("PlayerGui"), 40000)
	enqueue(LP.Character, 5000)
	enqueue(WS.CurrentCamera, 4000)
	if pl then enqueue(pl, 8000) end
	pump(4000, 0.05)
	if colorPulse <= 0 then colorPulse = 0.55 end
end

bind(Players.PlayerAdded, function()
	ctx.dirty = true
	task.delay(0.8, function()
		if alive and visualsOn then pcall(refreshNick) end
	end)
end)
bind(Players.PlayerRemoving, function()
	ctx.dirty = true
end)

--================= шрифты игры =================
local gfOrig, gfQueue, gfIndex, gfBusy = {}, {}, 1, false
local gfConn
local chatOrig = {}

local function excluded(o)
	local p, d = o, 0
	while p and d < 10 do
		if K.EXCLUDE[p.Name] then return true end
		p = p.Parent
		d = d + 1
	end
	return false
end

local function hasGlyph(t)
	t = tostring(t or "")
	return t:find("[\238\239]") ~= nil
end

local function gfWorker()
	if gfBusy then return end
	gfBusy = true
	task.spawn(function()
		while alive and gfIndex <= #gfQueue do
			local f = Enum.Font[cfg.ui.menuFont] or Enum.Font.Gotham
			local n = 0
			while gfIndex <= #gfQueue and n < 120 do
				local o = gfQueue[gfIndex]
				gfIndex = gfIndex + 1
				n = n + 1
				if o and o.Parent then pcall(function() o.Font = f end) end
			end
			task.wait()
		end
		gfQueue, gfIndex, gfBusy = {}, 1, false
	end)
end

local function gfPush(o)
	if not o or gfOrig[o] then return end
	local cn = o.ClassName
	if not (cn == "TextLabel" or cn == "TextButton" or cn == "TextBox") then return end
	if selfGui and o:IsDescendantOf(selfGui) then return end
	if excluded(o) or inPlayerList(o) or hasGlyph(o.Text) then return end
	gfOrig[o] = o.Font
	gfQueue[#gfQueue + 1] = o
end

local function gfClear()
	if gfConn then pcall(function() gfConn:Disconnect() end) gfConn = nil end
	for o, f in pairs(gfOrig) do
		if o and o.Parent then pcall(function() o.Font = f end) end
	end
	gfOrig, gfQueue, gfIndex = {}, {}, 1
	for o, f in pairs(chatOrig) do
		if o and o.Parent then pcall(function() o.FontFace = f end) end
	end
	chatOrig = {}
end

local function applyGameFont()
	if not alive then return end
	gfClear()
	if cfg.ui.fontInGame then
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if pg then
			pcall(function()
				for _, d in ipairs(pg:GetDescendants()) do gfPush(d) end
			end)
			gfConn = pg.DescendantAdded:Connect(function(d)
				if not alive or not visualsOn or not cfg.ui.fontInGame then return end
				local cn = d.ClassName
				if cn == "TextLabel" or cn == "TextButton" or cn == "TextBox" then
					gfPush(d)
					gfWorker()
				end
			end)
		end
	end
	if cfg.ui.fontInChat then
		pcall(function()
			local f = Enum.Font[cfg.ui.menuFont] or Enum.Font.Gotham
			for _, o in ipairs(TCS:GetDescendants()) do
				local cn = o.ClassName
				if cn == "ChatWindowConfiguration" or cn == "ChatInputBarConfiguration" or cn == "BubbleConfiguration" then
					if not chatOrig[o] then chatOrig[o] = o.FontFace end
					pcall(function() o.FontFace = Font.fromEnum(f) end)
				end
			end
		end)
	end
	gfWorker()
end

--================= плоские текстуры =================
local flat = {on = false, store = {}}
local flatStack, flatPending = {}, {}

local function flatStore(obj, prop)
	local st = flat.store[obj]
	if not st then st = {} flat.store[obj] = st end
	if st[prop] == nil then st[prop] = obj[prop] end
end

local function flatApply(obj)
	if not obj or not obj.Parent then return end
	if tostring(obj.Name):sub(1, 3) == "WX_" then return end
	if selfGui and obj:IsDescendantOf(selfGui) then return end
	local cn = obj.ClassName
	if cn == "Decal" or cn == "Texture" then
		if obj.Transparency < 1 then
			flatStore(obj, "Transparency")
			obj.Transparency = 1
		end
	elseif cn == "SurfaceAppearance" then
		if obj.ColorMap ~= "" then flatStore(obj, "ColorMap") obj.ColorMap = "" end
		if obj.NormalMap ~= "" then flatStore(obj, "NormalMap") obj.NormalMap = "" end
		if obj.RoughnessMap ~= "" then flatStore(obj, "RoughnessMap") obj.RoughnessMap = "" end
		if obj.MetalnessMap ~= "" then flatStore(obj, "MetalnessMap") obj.MetalnessMap = "" end
	elseif cn == "SpecialMesh" then
		if obj.TextureId ~= "" then flatStore(obj, "TextureId") obj.TextureId = "" end
	elseif cn == "MeshPart" then
		if obj.TextureID ~= "" then
			flatStore(obj, "TextureID") obj.TextureID = ""
			flatStore(obj, "Color") obj.Color = cfg.post.flatColor
		end
	elseif cn == "ParticleEmitter" or cn == "Fire" or cn == "Smoke" or cn == "Sparkles" or cn == "Trail" or cn == "Beam" then
		if obj.Enabled then flatStore(obj, "Enabled") obj.Enabled = false end
	elseif cn == "Clouds" then
		if obj.Enabled then flatStore(obj, "Enabled") obj.Enabled = false end
	elseif cn == "PointLight" or cn == "SpotLight" or cn == "SurfaceLight" then
		if obj.Enabled then flatStore(obj, "Enabled") obj.Enabled = false end
	end
end

local function flatStep(budget)
	local n = 0
	while n < budget and #flatPending > 0 do
		local d = flatPending[#flatPending]
		flatPending[#flatPending] = nil
		n = n + 1
		if d and d.Parent then flatApply(d) end
	end
	while n < budget and #flatStack > 0 do
		local node = flatStack[#flatStack]
		flatStack[#flatStack] = nil
		n = n + 1
		if node and node.Parent and node ~= selfGui and tostring(node.Name):sub(1, 3) ~= "WX_" then
			flatApply(node)
			local kids = node:GetChildren()
			for i = #kids, 1, -1 do
				flatStack[#flatStack + 1] = kids[i]
			end
		end
	end
end

local function flatRestore()
	for obj, st in pairs(flat.store) do
		if obj and obj.Parent then
			for prop, val in pairs(st) do
				pcall(function() obj[prop] = val end)
			end
		end
	end
	flat.store = {}
	flatStack, flatPending = {}, {}
end

local function flatScanStart()
	flatStack = {}
	flatPending = {}
	flatStack[#flatStack + 1] = WS
end

bind(WS.DescendantAdded, function(d)
	if not alive or not flat.on then return end
	if #flatPending > 4000 then return end
	flatPending[#flatPending + 1] = d
end)

--================= очистка мёртвых ссылок =================
local function pruneTables()
	for o in pairs(nickTouched) do
		if not (o and o.Parent) then
			local c = nickWatch[o]
			if c then pcall(function() c:Disconnect() end) end
			nickTouched[o], nickWatch[o], nickWritten[o] = nil, nil, nil
		end
	end
	for o in pairs(nameOrig) do
		if not (o and o.Parent) then
			local c = nameWatch[o]
			if c then pcall(function() c:Disconnect() end) end
			nameOrig[o], nameWatch[o] = nil, nil
		end
	end
	for o in pairs(gfOrig) do
		if not (o and o.Parent) then gfOrig[o] = nil end
	end
	pcall(Bars.prune)
	for o in pairs(flat.store) do
		if not (o and o.Parent) then flat.store[o] = nil end
	end
end

--================= антиафк =================
local afkConn = nil
local afkRun = false

local function svc(name)
	local o
	pcall(function() o = game:GetService(name) end)
	return o
end

local function vim() return svc("VirtualInputManager") end
local function vu() return svc("VirtualUser") end

local function tapKey(v, k)
	pcall(function()
		v:SendKeyEvent(true, k, false, game)
		task.wait(0.04)
		v:SendKeyEvent(false, k, false, game)
	end)
end

local function pokeOnce()
	local cam = WS.CurrentCamera
	local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
	local v = vim()
	if v then
		pcall(function() v:SendMouseMoveEvent(vp.X / 2, vp.Y / 2, false) end)
		pcall(function() v:SendMouseMoveEvent(vp.X / 2 + 7, vp.Y / 2 + 5, false) end)
		tapKey(v, Enum.KeyCode.Space)
		tapKey(v, Enum.KeyCode.LeftControl)
		return
	end
	local u = vu()
	if u then
		pcall(function()
			u:CaptureController()
			u:ClickButton2(Vector2.new(0, 0))
		end)
		return
	end
	if type(keypress) == "function" then pcall(keypress, 0.08) end
end

local function stopAntiAfk()
	if afkConn then pcall(function() afkConn:Disconnect() end) afkConn = nil end
	afkRun = false
end

local function startAntiAfk()
	stopAntiAfk()
	afkRun = true

	afkConn = LP.Idled:Connect(function()
		if not alive or not afkRun then return end
		pcall(pokeOnce)
	end)

	task.spawn(function()
		while alive and afkRun and cfg.ui.antiAfk do
			task.wait(45)
			if not alive or not afkRun or not cfg.ui.antiAfk then break end
			pcall(pokeOnce)
		end
	end)
end

--================= вкл / выкл =================
local function setVisuals(on)
	visualsOn = on and true or false
	if visualsOn then
		fxReady = false
		wxReady = false
		ensureFX()
		ensureWeather()
		Bars.S.lastRescan = 0
		pcall(Bars.rescan, true)
		pcall(Bars.applyLook)
		ctx.dirty = true
		pcall(refreshNick)
		pcall(applyGameFont)
		if flat.on then pcall(flatScanStart) end
		return
	end
	killFX()
	pcall(restoreNameColors)
	pcall(Bars.restore, nil)
	pcall(restoreNick)
	pcall(gfClear)
	if flat.on then pcall(flatRestore) end
	queue, qi = {}, 1
end

--================= конфиг: файлы =================
local FOLDER = "WixVisuals"
local CONFIG_DIR = FOLDER .. "/Configs"
local INDEX_NAME = "_index.json"

local hasWrite = type(writefile) == "function"
local hasRead = type(readfile) == "function"
local hasList = type(listfiles) == "function"

local FS = {}

FS.normDir = function(p)
	p = tostring(p or ""):gsub("\\", "/")
	p = p:gsub("^%s+", ""):gsub("%s+$", "")
	p = p:gsub("/+$", "")
	return p
end

FS.ensurePath = function(p)
	if type(makefolder) ~= "function" then return false end
	local norm = FS.normDir(p)
	if norm == "" then return false end
	local acc = ""
	for part in norm:gmatch("[^/]+") do
		acc = (acc == "" and part) or (acc .. "/" .. part)
		pcall(makefolder, acc)
	end
	return true
end

FS.save = function()
	if not hasWrite then return end
	local ok, raw = pcall(function()
		return HS:JSONEncode({
			configDir = CONFIG_DIR,
			lang = cfg.ui.lang,
			lastConfig = cfg.ui.lastConfig or "",
			autoLoad = cfg.ui.autoLoad ~= false,
		})
	end)
	if ok and type(raw) == "string" then pcall(writefile, FOLDER .. "/_settings.json", raw) end
end

FS.load = function()
	if not hasRead then return end
	local ok, raw = pcall(readfile, FOLDER .. "/_settings.json")
	if not ok or type(raw) ~= "string" or raw == "" then return end
	local ok2, data = pcall(function() return HS:JSONDecode(raw) end)
	if not ok2 or type(data) ~= "table" then return end
	if type(data.configDir) == "string" and FS.normDir(data.configDir) ~= "" then
		CONFIG_DIR = FS.normDir(data.configDir)
	end
	if type(data.lang) == "string" then cfg.ui.lang = data.lang end
	if type(data.lastConfig) == "string" then cfg.ui.lastConfig = data.lastConfig end
	if type(data.autoLoad) == "boolean" then cfg.ui.autoLoad = data.autoLoad end
end

local function ensureDirs()
	FS.ensurePath(FOLDER)
	FS.ensurePath(CONFIG_DIR)
end
ensureDirs()
FS.load()
ensureDirs()

local KNOWN_KEYS = {"sky", "weather", "post", "look", "ui", "charm"}

local function joinPath(d, s)
	s = tostring(s or "")
	if s:find("[/\$$") then return s end
	d = tostring(d or "")
	if d == "" or d == "." then return s end
	if d:sub(-1) == "/" or d:sub(-1) == "\\" then return d .. s end
	return d .. "/" .. s
end

local function decodeFile(path)
	local ok, raw = pcall(readfile, path)
	if not ok or type(raw) ~= "string" or raw == "" or #raw > 300000 then return nil end
	local ok2, data = pcall(function() return HS:JSONDecode(raw) end)
	if ok2 and type(data) == "table" then return data end
	return nil
end

local function looksLikeConfig(path)
	local data = decodeFile(path)
	if not data then return false end
	for _, k in ipairs(KNOWN_KEYS) do
		if type(data[k]) == "table" then return true end
	end
	return false
end

local function indexPaths()
	return {
		CONFIG_DIR .. "/" .. INDEX_NAME,
		FOLDER .. "/" .. INDEX_NAME,
		"_wix_index.json",
	}
end

local function readIndex()
	local t = {}
	if not hasRead then return t end
	for _, p in ipairs(indexPaths()) do
		local ok, raw = pcall(readfile, p)
		if ok and type(raw) == "string" and raw ~= "" then
			local ok2, data = pcall(function() return HS:JSONDecode(raw) end)
			if ok2 and type(data) == "table" then
				for k, v in pairs(data) do
					if type(k) == "string" and k ~= "" and not k:match("^_") then
						t[k] = type(v) == "string" and v or nil
					end
				end
				return t
			end
		end
	end
	return t
end

local function writeIndex(t)
	if not hasWrite then return end
	local ok, raw = pcall(function() return HS:JSONEncode(t) end)
	if not ok then return end
	for _, p in ipairs(indexPaths()) do
		local okw = pcall(writefile, p, raw)
		if okw then
			local ok2, back = pcall(readfile, p)
			if ok2 and back == raw then return end
		end
	end
end

local function saveConfigFile(name, json)
	ensureDirs()
	local paths = {
		CONFIG_DIR .. "/" .. name .. ".json",
		FOLDER .. "/" .. name .. ".json",
		name .. ".json",
	}
	for _, p in ipairs(paths) do
		local ok = pcall(writefile, p, json)
		if ok then
			local ok2, back = pcall(readfile, p)
			if ok2 and back == json then return p end
		end
	end
	return nil
end

local function loadConfigFile(name)
	local idx = readIndex()
	local paths = {}
	if idx[name] then paths[#paths + 1] = idx[name] end
	paths[#paths + 1] = CONFIG_DIR .. "/" .. name .. ".json"
	paths[#paths + 1] = FOLDER .. "/" .. name .. ".json"
	paths[#paths + 1] = name .. ".json"
	local seen = {}
	for _, p in ipairs(paths) do
		if not seen[p] then
			seen[p] = true
			local data = decodeFile(p)
			if data then return data end
		end
	end
	return nil
end

local function deleteConfigFile(name)
	local idx = readIndex()
	local paths = {}
	if idx[name] then paths[#paths + 1] = idx[name] end
	paths[#paths + 1] = CONFIG_DIR .. "/" .. name .. ".json"
	paths[#paths + 1] = FOLDER .. "/" .. name .. ".json"
	paths[#paths + 1] = name .. ".json"
	for _, p in ipairs(paths) do pcall(delfile, p) end
	if idx[name] then
		idx[name] = nil
		writeIndex(idx)
	end
end

local function listConfigs()
	local set, out = {}, {}
	local function add(nm)
		if type(nm) ~= "string" then return end
		nm = nm:match("^%s*(.-)%s*$")
		if nm == "" or nm:sub(1, 1) == "_" then return end
		local low = nm:lower()
		if set[low] then return end
		set[low] = true
		out[#out + 1] = nm
	end

	for k in pairs(readIndex()) do add(k) end

	if hasList then
		for _, d in ipairs({CONFIG_DIR, FOLDER}) do
			local ok, files = pcall(listfiles, d)
			if ok and type(files) == "table" then
				for _, f in ipairs(files) do
					local s = tostring(f):gsub("\\", "/")
					local nm = s:match("([^/]+)%.json$")
					if nm then add(nm) end
				end
			end
		end

		local seen, n = {}, 0
		for _, d in ipairs({".", ""}) do
			local ok, files = pcall(listfiles, d)
			if ok and type(files) == "table" then
				local cnt = 0
				for _, f in ipairs(files) do
					cnt = cnt + 1
					if cnt > 300 then break end
					local s = tostring(f):gsub("\\", "/")
					if not seen[s] then
						seen[s] = true
						local nm = s:match("([^/]+)%.json$")
						if nm and n < 60 then
							n = n + 1
							if looksLikeConfig(joinPath(d, s)) then add(nm) end
						end
					end
				end
			end
		end
	end

	table.sort(out, function(a, b) return a:lower() < b:lower() end)
	return out
end

local function packC(t)
	local o = {}
	for k, v in pairs(t) do
		if typeof(v) == "Color3" then
			o[k] = {r = v.R, g = v.G, b = v.B}
		elseif type(v) == "table" then
			o[k] = packC(v)
		else
			o[k] = v
		end
	end
	return o
end

local function unpackC(t, into)
	for k, v in pairs(t) do
		if type(v) == "table" and v.r then
			into[k] = Color3.new(v.r, v.g, v.b)
		elseif type(v) == "table" and type(into[k]) == "table" then
			unpackC(v, into[k])
		else
			into[k] = v
		end
	end
end

--================= аватар: сборка =================
local STAGE_NAME = "WX_AvatarStage"

local function stageFolder()
	local f = WS:FindFirstChild(STAGE_NAME)
	if not f then f = inst("Folder", {Name = STAGE_NAME}, WS) end
	return f
end

local function medianOf(list)
	local n = #list
	if n == 0 then return 0 end
	local c = {}
	for i = 1, n do c[i] = list[i] end
	table.sort(c)
	if n % 2 == 1 then return c[math.floor((n + 1) / 2)] end
	return (c[math.floor(n / 2)] + c[math.floor(n / 2) + 1]) * 0.5
end

local function gatherParts(model)
	local t = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then t[#t + 1] = d end
	end
	return t
end

local function filterOutliers(parts)
	local n = #parts
	if n <= 2 then return parts end
	local c = Vector3.new(0, 0, 0)
	for _, p in ipairs(parts) do c = c + p.Position end
	c = c / n
	local dist = {}
	for i, p in ipairs(parts) do dist[i] = (p.Position - c).Magnitude end
	local limit = math.max(medianOf(dist) * 5, 8)
	local out = {}
	for i, p in ipairs(parts) do
		if dist[i] <= limit then out[#out + 1] = p end
	end
	if #out < 2 then return parts end
	return out
end

local function boundsOf(parts)
	local mn = Vector3.new(math.huge, math.huge, math.huge)
	local mx = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in ipairs(parts) do
		local pos, half = p.Position, p.Size * 0.5
		mn = Vector3.new(math.min(mn.X, pos.X - half.X), math.min(mn.Y, pos.Y - half.Y), math.min(mn.Z, pos.Z - half.Z))
		mx = Vector3.new(math.max(mx.X, pos.X + half.X), math.max(mx.Y, pos.Y + half.Y), math.max(mx.Z, pos.Z + half.Z))
	end
	return mn, mx
end

local function assembleRig(model)
	local parts, partSet = {}, {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			parts[#parts + 1] = d
			partSet[d] = true
		end
	end
	local total = #parts
	if total == 0 then return false end
	if total == 1 then return true end

	local attByName = {}
	local links, snap = {}, {}
	for _, p in ipairs(parts) do links[p] = {} end

	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Attachment") then
			local p = d.Parent
			if p and partSet[p] then
				local t = attByName[d.Name]
				if not t then t = {} attByName[d.Name] = t end
				t[#t + 1] = d
			end
		elseif d:IsA("Motor6D") or d:IsA("Weld") then
			local a, b = d.Part0, d.Part1
			if a and b and a ~= b and partSet[a] and partSet[b] then
				links[a][#links[a] + 1] = {other = b, joint = d}
				links[b][#links[b] + 1] = {other = a, joint = d}
			end
		elseif d:IsA("WeldConstraint") then
			local a, b = d.Part0, d.Part1
			if a and b and a ~= b and partSet[a] and partSet[b] then
				local ok, rel = pcall(function() return a.CFrame:Inverse() * b.CFrame end)
				if ok then
					if not snap[b] then snap[b] = {ref = a, rel = rel} end
					if not snap[a] then snap[a] = {ref = b, rel = rel:Inverse()} end
				end
				links[a][#links[a] + 1] = {other = b, cons = true}
				links[b][#links[b] + 1] = {other = a, cons = true}
			end
		end
	end

	local function bfs(seed)
		local placed = {[seed] = true}
		local q, head = {seed}, 1
		local guard = 0
		while head <= #q and guard < 900 do
			guard = guard + 1
			local a = q[head]
			head = head + 1
			local acf = a.CFrame
			for _, att in ipairs(a:GetChildren()) do
				if att:IsA("Attachment") then
					local list = attByName[att.Name]
					if list then
						for _, other in ipairs(list) do
							local pb = other.Parent
							if pb and pb ~= a and not placed[pb] then
								local ok = pcall(function()
									pb.CFrame = acf * att.CFrame * other.CFrame:Inverse()
								end)
								if ok then
									placed[pb] = true
									q[#q + 1] = pb
								end
							end
						end
					end
				end
			end
			for _, e in ipairs(links[a]) do
				local pb = e.other
				if not placed[pb] then
					local cf
					if e.joint then
						local j = e.joint
						if j.Part0 == a then
							cf = acf * j.C0 * j.C1:Inverse()
						else
							cf = acf * j.C1 * j.C0:Inverse()
						end
					elseif e.cons and snap[pb] and snap[pb].ref == a then
						cf = acf * snap[pb].rel
					end
					if cf then
						local ok = pcall(function() pb.CFrame = cf end)
						if ok then
							placed[pb] = true
							q[#q + 1] = pb
						end
					end
				end
			end
		end
		return placed, #q
	end

	local seeds, seen = {}, {}
	local function addSeed(p)
		if p and partSet[p] and not seen[p] then
			seen[p] = true
			seeds[#seeds + 1] = p
		end
	end
	addSeed(model:FindFirstChild("HumanoidRootPart"))
	addSeed(model:FindFirstChild("UpperTorso"))
	addSeed(model:FindFirstChild("LowerTorso"))
	addSeed(model:FindFirstChild("Torso"))
	addSeed(model:FindFirstChild("Head"))
	local sorted = {}
	for _, p in ipairs(parts) do sorted[#sorted + 1] = p end
	table.sort(sorted, function(x, y) return x.Size.Magnitude > y.Size.Magnitude end)
	for _, p in ipairs(sorted) do addSeed(p) end

	local bestSeed, bestCount = nil, 0
	for _, s in ipairs(seeds) do
		local _, count = bfs(s)
		if count > bestCount then
			bestCount, bestSeed = count, s
		end
		if bestCount >= total then break end
	end
	if not bestSeed or bestCount < 2 then return false end

	local placed = bfs(bestSeed)

	for _, p in ipairs(parts) do
		if not placed[p] then
			local s = snap[p]
			local done = false
			if s and placed[s.ref] then
				done = pcall(function() p.CFrame = s.ref.CFrame * s.rel end)
				if done then placed[p] = true end
			end
			if not done then pcall(function() p:Destroy() end) end
		end
	end
	return true
end

local function configureHumanoid(hum)
	if not hum then return end
	pcall(function()
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.NameDisplayDistance = 0
		hum.HealthDisplayDistance = 0
		hum.BreakJointsOnDeath = false
		hum.RequiresNeck = false
		hum.AutoRotate = false
		hum.WalkSpeed = 0
		hum.JumpPower = 0
		hum.MaxHealth = 1e9
		hum.Health = 1e9
		hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	end)
end

local function ensureClothing(m, d)
	if not m or not d then return end
	local function addId(className, prop, id)
		id = tonumber(id) or 0
		if id <= 0 then return end
		if m:FindFirstChildOfClass(className) then return end
		local o = Instance.new(className)
		pcall(function() o[prop] = "rbxassetid://" .. tostring(id) end)
		o.Parent = m
	end
	addId("Shirt", "ShirtTemplate", d.Shirt)
	addId("Pants", "PantsTemplate", d.Pants)
	addId("ShirtGraphic", "Graphic", d.GraphicTShirt)
end

local function fetchAvatar(userId)
	local desc
	pcall(function() desc = Players:GetHumanoidDescriptionFromUserId(userId) end)

	local function fromDesc(kind)
		if not desc then return nil end
		local ok, m = pcall(function()
			return Players:CreateHumanoidModelFromDescription(desc, kind)
		end)
		if ok and m then return m end
		return nil
	end

	local model = fromDesc(Enum.HumanoidRigType.R15) or fromDesc(Enum.HumanoidRigType.R6)
	if not model then
		local ok, m = pcall(function() return Players:CreateHumanoidModelFromUserId(userId) end)
		if ok and m then model = m end
	end
	if not model then return nil, "пользователь не найден или аватар закрыт" end

	local hum = model:FindFirstChildOfClass("Humanoid")
	configureHumanoid(hum)
	ensureClothing(model, desc)

	for _, d in ipairs(model:GetDescendants()) do
		local cn = d.ClassName
		if cn == "Script" or cn == "LocalScript" or cn == "Animator"
			or cn == "Animation" or cn == "Sound" or cn == "ForceField"
			or cn == "Tool" or cn == "BillboardGui" or cn == "HumanoidDescription" then
			pcall(function() d:Destroy() end)
		end
	end

	local stage = stageFolder()
	model.Parent = stage
	pcall(function() model:PivotTo(CFrame.new(0, -6000, 0)) end)

	if hum then pcall(function() hum:BuildRigFromAttachments() end) end
	task.wait(0.05)
	pcall(assembleRig, model)
	task.wait(0.03)
	pcall(assembleRig, model)

	local parts = gatherParts(model)
	if #parts < 3 then
		if hum then pcall(function() hum:BuildRigFromAttachments() end) end
		task.wait(0.1)
		pcall(assembleRig, model)
		parts = gatherParts(model)
	end
	if #parts == 0 then
		pcall(function() model:Destroy() end)
		return nil, "модель без частей тела"
	end

	local ref = model:FindFirstChild("HumanoidRootPart")
		or model:FindFirstChild("UpperTorso")
		or model:FindFirstChild("Torso")
		or model:FindFirstChild("Head")
	local yaw = 0
	if ref and ref:IsA("BasePart") then
		local lv = ref.CFrame.LookVector
		if math.abs(lv.X) + math.abs(lv.Z) > 0.01 then
			yaw = math.atan2(lv.X, -lv.Z)
		end
	end

	for _, p in ipairs(parts) do
		if p.Name ~= "HumanoidRootPart" and p.Transparency >= 0.98 then
			pcall(function() p:Destroy() end)
		end
	end
	parts = gatherParts(model)
	if #parts < 2 then
		pcall(function() model:Destroy() end)
		return nil, "модель без частей тела"
	end

	parts = filterOutliers(parts)
	local keep = {}
	for _, p in ipairs(parts) do keep[p] = true end
	local rootPart = model:FindFirstChild("HumanoidRootPart")
	if rootPart then keep[rootPart] = true end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and not keep[d] then
			pcall(function() d:Destroy() end)
		end
	end

	local bodyParts = {}
	for _, p in ipairs(parts) do
		if p.Name ~= "HumanoidRootPart" then bodyParts[#bodyParts + 1] = p end
	end
	if #bodyParts == 0 then bodyParts = parts end
	local mn, mx = boundsOf(bodyParts)
	if mn.X == math.huge then
		pcall(function() model:Destroy() end)
		return nil, "модель не создана"
	end
	local size = mx - mn
	local center = (mn + mx) * 0.5
	if size.Magnitude < 1.0 or size.Magnitude > 400 then
		pcall(function() model:Destroy() end)
		return nil, "не удалось собрать модель"
	end

	for _, p in ipairs(gatherParts(model)) do
		pcall(function()
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Massless = true
		end)
	end

	configureHumanoid(hum)

	model.WorldPivot = CFrame.new(center)
	pcall(function() model:PivotTo(CFrame.Angles(0, yaw, 0)) end)
	model.WorldPivot = CFrame.new(0, 0, 0)

	model.Parent = nil

	pcall(function()
		local list = {}
		for _, d in ipairs(model:GetDescendants()) do
			local cn = d.ClassName
			if cn == "MeshPart" or cn == "Decal" or cn == "Texture" or cn == "SpecialMesh"
				or cn == "Shirt" or cn == "Pants" or cn == "ShirtGraphic" then
				list[#list + 1] = d
			end
		end
		if #list > 0 then CP:PreloadAsync(list) end
	end)

	return {
		model = model,
		size = size,
	}
end

local function framePreview(cam, size, vpSize, zoom)
	local W = math.max(size.X, 0.5)
	local H = math.max(size.Y, 0.5)
	local D = math.max(size.Z, 0.5)
	local R = 0.5 * math.sqrt(W * W + H * H + D * D) * 1.12
	local fov = 38
	cam.FieldOfView = fov
	local aspect = 1.6
	if vpSize and vpSize.X > 1 and vpSize.Y > 1 then aspect = vpSize.X / vpSize.Y end
	local t = math.tan(math.rad(fov) * 0.5)
	local dist = math.max(R / t, R / (t * aspect)) * 1.06
	dist = dist * (zoom or 1)
	cam.CFrame = CFrame.new(Vector3.new(0, 0, -dist), Vector3.new(0, 0, 0))
end

local function charmCamPose(cam, it, aspect)
	local H = math.max(it.H or 1, 0.5)
	local W = math.max(it.W or 1, 0.5)
	local D = math.max(it.D or 1, 0.5)
	local fov = 34
	if cam.FieldOfView ~= fov then cam.FieldOfView = fov end
	local t = math.tan(math.rad(fov) * 0.5)
	local ax = math.max(aspect or 1, 0.1)
	local ca, sa = math.cos(it.angle), math.sin(it.angle)
	local hx, hy, hz = W * 0.5, H * 0.5, D * 0.5
	local d = 0
	for i = 0, 7 do
		local px = (i % 2 == 0) and -hx or hx
		local py = (math.floor(i / 2) % 2 == 0) and -hy or hy
		local pz = (math.floor(i / 4) % 2 == 0) and -hz or hz
		local ly = py - hy
		local rx = px * ca - ly * sa
		local ry = px * sa + ly * ca
		local nx = math.abs(rx) / (t * ax) - pz
		local ny = math.abs(ry) / t - pz
		if nx > d then d = nx end
		if ny > d then d = ny end
	end
	d = math.max(d, 0.5) * 1.06
	cam.CFrame = CFrame.new(Vector3.new(0, 0, -d), Vector3.new(0, 0, 0))
	return d
end

local function resolveUser(text)
	text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then return nil, nil end
	if text:match("^%d+$") then
		local id = tonumber(text)
		local nm
		pcall(function() nm = Players:GetNameFromUserIdAsync(id) end)
		return id, nm
	end
	local id
	local ok = pcall(function() id = Players:GetUserIdFromNameAsync(text) end)
	if ok and id then return id, text end
	return nil, nil
end

--================= конфиг: применение =================
local function sanitizeCfg()
	if type(cfg.look) ~= "table" then cfg.look = {} end
	cfg.look.oldName = nil
	if type(cfg.look.fakeName) ~= "string" then cfg.look.fakeName = "" end
	if type(cfg.look.tag) ~= "string" then cfg.look.tag = "" end
	if typeof(cfg.look.tagColor) ~= "Color3" then cfg.look.tagColor = Color3.fromRGB(255, 255, 255) end
	if typeof(cfg.look.nameColor) ~= "Color3" then cfg.look.nameColor = Color3.fromRGB(255, 255, 255) end
	if typeof(cfg.look.healthColor) ~= "Color3" then cfg.look.healthColor = Color3.fromRGB(90, 255, 120) end
	if typeof(cfg.look.manaColor) ~= "Color3" then cfg.look.manaColor = Color3.fromRGB(80, 160, 255) end
	if typeof(cfg.post.flatColor) ~= "Color3" then cfg.post.flatColor = Color3.fromRGB(150, 150, 150) end
	if type(cfg.look.partialNames) ~= "boolean" then cfg.look.partialNames = true end
	if type(cfg.charm) ~= "table" then cfg.charm = {sway = 3.4, damp = 0.35} end
	if tonumber(cfg.charm.sway) == nil then cfg.charm.sway = 3.4 end
	if tonumber(cfg.charm.damp) == nil then cfg.charm.damp = 0.35 end
	if not K.TEXT_SCALE[cfg.ui.textSize] then cfg.ui.textSize = "large" end
	if not K.MODE_RU[cfg.weather.mode] then cfg.weather.mode = "none" end
	local okLang = false
	for _, l in ipairs(LANG) do if l == cfg.ui.lang then okLang = true break end end
	if not okLang then cfg.ui.lang = "ru" end
	if type(cfg.ui.binds) ~= "table" then cfg.ui.binds = {} end
	if not cfg.ui.binds.menu then cfg.ui.binds.menu = "RightShift" end
	if not cfg.ui.binds.visuals then cfg.ui.binds.visuals = "RightControl" end
	if not cfg.ui.binds.unload then cfg.ui.binds.unload = "End" end
	cfg.ui.transparency = math.clamp(tonumber(cfg.ui.transparency) or 0, 0, 100)
	if typeof(cfg.ui.accent) ~= "Color3" then cfg.ui.accent = Color3.fromRGB(124, 92, 255) end
	if type(cfg.ui.menuFont) ~= "string" or not Enum.Font[cfg.ui.menuFont] then cfg.ui.menuFont = "Gotham" end
	if type(cfg.ui.autoLoad) ~= "boolean" then cfg.ui.autoLoad = true end
	if type(cfg.ui.antiAfk) ~= "boolean" then cfg.ui.antiAfk = true end
	if type(cfg.ui.lastConfig) ~= "string" then cfg.ui.lastConfig = "" end
end

local function applyLoadedConfig(data)
	if type(data) ~= "table" then return false end
	unpackC(data, cfg)
	sanitizeCfg()
	C.acc = cfg.ui.accent
	repaint()
	rerenderAll()
	applyMenuFont()
	applyTransparency()
	applyLang()
	applyGameFont()
	pcall(restoreNameColors)
	pcall(Bars.restore, nil)
	pcall(restoreNick)
	Bars.S.lastRescan = 0
	pcall(Bars.rescan, true)
	pcall(Bars.applyLook)
	ctx.dirty = true
	colorPulse = 0.55
	pcall(refreshNick)
	return true
end

--================= интерфейс =================
local function main()
	local rootGui = guiRoots()[1]
	if not rootGui then error("нет контейнера для GUI") end

	local gui = inst("ScreenGui", {Name = "WixVisuals", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true}, rootGui)
	ENV.WixVisuals = gui
	selfGui = gui

	local root = inst("Frame", {Size = UDim2.fromOffset(DEF_W, DEF_H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10}, gui)
	local bg = inst("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg, BackgroundTransparency = 0.03, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, ZIndex = 1}, root)
	mainBg = bg
	inst("UICorner", {CornerRadius = UDim.new(0, 14)}, bg)
	inst("UIStroke", {Color = C.line, Thickness = 1}, bg)
	local uis = inst("UIScale", {Scale = 1}, root)

	local function viewport()
		local cam = WS.CurrentCamera
		return (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
	end

	local function rescale()
		local vp = viewport()
		if vp.X < 200 or vp.Y < 200 then return end
		local sc = math.min(1, (vp.X - 60) / DEF_W, (vp.Y - 60) / DEF_H)
		uis.Scale = math.max(0.4, sc)
	end
	rescale()
	bind(WS:GetPropertyChangedSignal("CurrentCamera"), rescale)

	local header = inst("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, Active = true, ZIndex = 5}, root)
	regFont(inst("TextLabel", {Size = UDim2.fromOffset(400, 24), Position = UDim2.fromOffset(20, 6), BackgroundTransparency = 1, Text = "WIX VISUALS", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5}, header))
	local subLbl = regFont(inst("TextLabel", {Size = UDim2.fromOffset(400, 16), Position = UDim2.fromOffset(20, 30), BackgroundTransparency = 1, Text = "визуалы, погода, пост-обработка", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5}, header))
	regLang(subLbl, "визуалы, погода, пост-обработка")
	inst("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 52), BackgroundColor3 = C.line, BorderSizePixel = 0, ZIndex = 5}, root)

	local closeBtn = inst("TextButton", {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -38, 0, 13), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "×", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = C.text, AutoButtonColor = false, ZIndex = 6}, header)
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, closeBtn)
	local unloadBtn = regFont(inst("TextButton", {Size = UDim2.fromOffset(100, 26), Position = UDim2.new(1, -146, 0, 13), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "выгрузить", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.fromRGB(235, 120, 120), AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, header))
	regLang(unloadBtn, "выгрузить")
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, unloadBtn)
	inst("UIStroke", {Color = Color3.fromRGB(120, 60, 60), Thickness = 1, Transparency = 0.4}, unloadBtn)

	local dragging, dragStart, startPos = false, nil, nil
	bind(header.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local abs, size = root.AbsolutePosition, root.AbsoluteSize
			local gabs = gui.AbsolutePosition
			startPos = Vector2.new(abs.X - gabs.X + size.X / 2, abs.Y - gabs.Y + size.Y / 2)
			dragStart = Vector2.new(i.Position.X, i.Position.Y)
			root.Position = UDim2.fromOffset(startPos.X, startPos.Y)
			dragging = true
		end
	end)
	bind(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local vp = viewport()
			local sc = math.max(uis.Scale, 0.01)
			local d = (Vector2.new(i.Position.X, i.Position.Y) - dragStart) / sc
			root.Position = UDim2.fromOffset(math.clamp(startPos.X + d.X, 0, vp.X / sc), math.clamp(startPos.Y + d.Y, 0, vp.Y / sc))
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	local sidebar = inst("Frame", {Size = UDim2.new(0, 190, 1, -122), Position = UDim2.fromOffset(14, 62), BackgroundTransparency = 1, ZIndex = 5}, root)
	inst("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)
	local body = inst("Frame", {Size = UDim2.new(1, -230, 1, -122), Position = UDim2.fromOffset(214, 62), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 5}, root)

	local toast = regFont(inst("TextLabel", {Size = UDim2.new(1, -60, 0, 16), Position = UDim2.new(0, 16, 1, -26), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, root))
	local toastN = 0
	local function status(m)
		local raw = tostring(m)
		local base, rest = raw:match("^(.-):%s*(.*)$")
		local txt = (base and TR[base]) and (T(base) .. ": " .. rest) or T(raw)
		log(txt)
		toastN = toastN + 1
		local n = toastN
		pcall(function()
			toast.Text = txt
			toast.TextTransparency = 0
		end)
		task.delay(2.5, function()
			if n == toastN then pcall(function() toast.TextTransparency = 1 end) end
		end)
	end

	local picker, pickerTarget, closePicker, backdrop
	local pH, pS, pV = 0, 1, 1

	local function buildPicker()
		backdrop = inst("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 55}, root)
		backdrop.MouseButton1Click:Connect(function() closePicker() end)
		local p = inst("Frame", {Size = UDim2.fromOffset(240, 300), BackgroundColor3 = C.bg2, BorderSizePixel = 0, Visible = false, Active = true, ZIndex = 60}, root)
		inst("UICorner", {CornerRadius = UDim.new(0, 10)}, p)
		inst("UIStroke", {Color = C.line, Thickness = 1}, p)
		local title = regFont(inst("TextLabel", {Size = UDim2.new(1, -36, 0, 18), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1, Text = "цвет", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 61}, p))
		local xb = inst("TextButton", {Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -26, 0, 6), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "×", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false, ZIndex = 61}, p)
		inst("UICorner", {CornerRadius = UDim.new(0, 6)}, xb)
		xb.MouseButton1Click:Connect(function() closePicker() end)

		local R = 78
		local wheel = inst("Frame", {Size = UDim2.fromOffset(R * 2, R * 2), Position = UDim2.fromOffset(120 - R, 34), BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true, Active = true, ZIndex = 61}, p)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, wheel)
		inst("UIStroke", {Color = C.line, Thickness = 1}, wheel)
		for i = 0, 119 do
			local a = (i / 120) * math.pi * 2
			local hueC = Color3.fromHSV(i / 120, 1, 1)
			local ray = inst("Frame", {Size = UDim2.fromOffset(math.ceil(R * 2 * math.pi / 120) + 2, R), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.cos(a) * R / 2, 0.5, math.sin(a) * R / 2), Rotation = math.deg(a) - 90, BackgroundColor3 = hueC, BorderSizePixel = 0, Active = false, ZIndex = 62}, wheel)
			inst("UIGradient", {Color = ColorSequence.new(Color3.new(1, 1, 1), hueC)}, ray)
		end
		local dot = inst("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false, ZIndex = 64}, wheel)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
		inst("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 2}, dot)
		local catch = inst("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 70}, wheel)
		local centerBtn = inst("TextButton", {Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 74}, wheel)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, centerBtn)

		local vbar = inst("TextButton", {Size = UDim2.new(1, -20, 0, 10), Position = UDim2.fromOffset(10, 220), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 61}, p)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, vbar)
		inst("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(1, 1, 1))}, vbar)
		local vknob = inst("Frame", {Size = UDim2.fromOffset(8, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 62}, vbar)
		inst("UICorner", {CornerRadius = UDim.new(0, 4)}, vknob)

		local prev = inst("Frame", {Size = UDim2.fromOffset(44, 26), Position = UDim2.fromOffset(10, 242), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 61}, p)
		inst("UICorner", {CornerRadius = UDim.new(0, 6)}, prev)
		inst("UIStroke", {Color = C.line, Thickness = 1}, prev)
		local hex = regFont(inst("TextBox", {Size = UDim2.new(1, -64, 0, 26), Position = UDim2.fromOffset(60, 242), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "#FFFFFF", Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, ZIndex = 61}, p))
		inst("UICorner", {CornerRadius = UDim.new(0, 6)}, hex)
		inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, hex)

		local function paintUI()
			local c = Color3.fromHSV(pH, pS, pV)
			prev.BackgroundColor3 = c
			vbar.BackgroundColor3 = Color3.fromHSV(pH, pS, 1)
			vknob.Position = UDim2.new(pV, 0, 0.5, 0)
			local ang = pH * math.pi * 2
			local r = pS * R
			dot.Position = UDim2.new(0.5, math.cos(ang) * r, 0.5, math.sin(ang) * r)
			if not hex:IsFocused() then hex.Text = toHex(c) end
		end

		local function commit()
			if not pickerTarget then return end
			pickerTarget.set(Color3.fromHSV(pH, pS, pV))
			if pickerTarget.sw then pcall(function() pickerTarget.sw.BackgroundColor3 = pickerTarget.get() end) end
			if pickerTarget.sync then
				for _, r in ipairs(pickerTarget.sync) do pcall(r.render) end
			end
		end

		centerBtn.MouseButton1Click:Connect(function()
			pS, pV = 0, 1
			paintUI()
			commit()
		end)

		local held, vheld = false, false
		local wPos, wSize, vPos, vSize = nil, nil, nil, nil

		local function wheelApply(pos)
			local base = wPos or wheel.AbsolutePosition
			local size = wSize or wheel.AbsoluteSize
			local cx, cy = size.X / 2, size.Y / 2
			local dx, dy = (pos.X - base.X) - cx, (pos.Y - base.Y) - cy
			pH = (math.atan2(dy, dx) / (math.pi * 2)) % 1
			pS = math.clamp(math.sqrt(dx * dx + dy * dy) / math.max(cx, 1), 0, 1)
			paintUI()
			commit()
		end

		catch.MouseButton1Down:Connect(function(x, y)
			held = true
			wPos, wSize = wheel.AbsolutePosition, wheel.AbsoluteSize
			wheelApply(Vector2.new(x, y))
		end)
		bind(UIS.InputChanged, function(i)
			if held and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				wheelApply(i.Position)
			end
		end)

		local function vApply(pos)
			local base = vPos or vbar.AbsolutePosition
			local sizeX = (vSize and vSize.X) or vbar.AbsoluteSize.X
			pV = math.clamp((pos.X - base.X) / math.max(sizeX, 1), 0, 1)
			paintUI()
			commit()
		end

		vbar.MouseButton1Down:Connect(function(x, y)
			vheld = true
			vPos, vSize = vbar.AbsolutePosition, vbar.AbsoluteSize
			vApply(Vector2.new(x, y))
		end)
		bind(UIS.InputChanged, function(i)
			if vheld and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				vApply(i.Position)
			end
		end)
		bind(UIS.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				local wasWheel = held
				held, vheld = false, false
				wPos, wSize, vPos, vSize = nil, nil, nil, nil
				if wasWheel then closePicker() end
			end
		end)

		hex.FocusLost:Connect(function()
			local t = hex.Text:gsub("#", ""):upper()
			if #t == 6 and t:match("^%x%x%x%x%x%x$") then
				local c = Color3.fromRGB(tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16))
				pH, pS, pV = Color3.toHSV(c)
				commit()
			end
			paintUI()
		end)

		picker = {frame = p, paint = paintUI, title = title}
		return picker
	end

	closePicker = function()
		if picker then picker.frame.Visible = false end
		if backdrop then backdrop.Visible = false end
		pickerTarget = nil
	end

	local function openPicker(sw, label, get, set, sync)
		if not picker then buildPicker() end
		pickerTarget = {get = get, set = set, sw = sw, sync = sync}
		pH, pS, pV = Color3.toHSV(get())
		picker.title.Text = T(tostring(label))
		picker.paint()
		if backdrop then backdrop.Visible = true end
		local ap, rp = sw.AbsolutePosition, root.AbsolutePosition
		local sc = math.max(uis.Scale, 0.01)
		picker.frame.Position = UDim2.fromOffset(
			math.clamp((ap.X - rp.X) / sc - 210, 8, math.max(8, DEF_W - 248)),
			math.clamp((ap.Y - rp.Y) / sc + 22, 8, math.max(8, DEF_H - 308))
		)
		picker.frame.Visible = true
	end

	local pages, tabs = {}, {}
	local currentPage = 1
	local pageHook = nil

	local function show(i)
		closePicker()
		currentPage = i
		for k, p in ipairs(pages) do
			p.frame.Visible = (k == i)
			for _, c in ipairs(p.cols) do
				pcall(function() c.ScrollingEnabled = true end)
			end
		end
		for k, t in ipairs(tabs) do
			local on = (k == i)
			t.lbl.TextColor3 = on and C.text or C.dim
			t.btn.BackgroundColor3 = on and C.bg3 or C.bg2
			t.bar.Visible = on
		end
		if pageHook then pcall(pageHook, i) end
	end

	local function newTab(text)
		local b = inst("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.bg2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Active = true, ZIndex = 5}, sidebar)
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
		local bar = inst("Frame", {Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(5, 9), BackgroundColor3 = C.acc, BorderSizePixel = 0, Visible = false, ZIndex = 9}, b)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
		paint(function() bar.BackgroundColor3 = C.acc end)
		local lbl = regFont(inst("TextLabel", {Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(16, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, b))
		regLang(lbl, text)
		tabs[#tabs + 1] = {btn = b, bar = bar, lbl = lbl}
		local idx = #tabs
		b.MouseButton1Click:Connect(function() show(idx) end)
		return b
	end

	local function newPage()
		local fr = inst("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Visible = false, ZIndex = 5}, body)
		local cols = {}
		for i = 1, 2 do
			local c = inst("ScrollingFrame", {
				Size = UDim2.new(0.5, -8, 1, 0),
				Position = UDim2.new(i == 1 and 0 or 0.5, i == 1 and 0 or 8, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollingEnabled = true,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = C.dim,
				ScrollBarImageTransparency = 0.35,
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ZIndex = 5,
			}, fr)
			inst("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, c)
			inst("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12)}, c)
			cols[i] = c
		end
		local pg = {frame = fr, cols = cols, n = 0}
		pages[#pages + 1] = pg
		return pg
	end

	local function slot(pg)
		pg.n = pg.n + 1
		return pg.cols[(pg.n % 2) + 1]
	end

	local function unload()
		if not alive then return end
		alive = false
		stopAntiAfk()
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		pcall(gfClear)
		pcall(restoreNameColors)
		pcall(Bars.restore, nil)
		pcall(restoreNick)
		pcall(flatRestore)
		for k, v in pairs(ORIG) do pcall(function() Lighting[k] = v end) end
		if origQuality then
			pcall(function() local s = settings() if s and s.Rendering then s.Rendering.QualityLevel = origQuality end end)
		end
		for _, svc in ipairs({Lighting, WS, SS}) do
			for _, o in ipairs(svc:GetChildren()) do
				if tostring(o.Name):sub(1, 3) == "WX_" then pcall(function() o:Destroy() end) end
			end
		end
		pcall(purge)
		ENV.WixVisuals = nil
		ENV.WixUnload = nil
	end

	unloadBtn.MouseButton1Click:Connect(unload)
	ENV.WixUnload = unload

	local open = true
	local fab
	local capture = nil

	local function setOpen(v)
		open = v
		root.Visible = v
		if fab then fab.Visible = not v end
		if not v then closePicker() end
	end

	closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

	fab = inst("TextButton", {Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(20, 0), BackgroundColor3 = C.acc, BorderSizePixel = 0, Text = "W", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = C.text, AutoButtonColor = false, Visible = false, ZIndex = 20}, gui)
	inst("UICorner", {CornerRadius = UDim.new(1, 0)}, fab)
	inst("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.75}, fab)
	paint(function() fab.BackgroundColor3 = C.acc end)

	local function placeFab()
		local vp = viewport()
		fab.Position = UDim2.fromOffset(20, math.max(4, vp.Y / 2 - 23))
	end
	placeFab()
	bind(WS:GetPropertyChangedSignal("CurrentCamera"), placeFab)
	fab.MouseButton1Click:Connect(function() setOpen(true) end)

	bind(UIS.InputBegan, function(i)
		if capture then
			if i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode ~= Enum.KeyCode.Unknown then
				local f = capture
				capture = nil
				f(i.KeyCode)
			end
			return
		end
		if UIS:GetFocusedTextBox() then return end
		local k = i.KeyCode
		if k == Enum.KeyCode.Unknown then return end
		if k == keyOf(cfg.ui.binds.menu) then
			setOpen(not open)
		elseif k == keyOf(cfg.ui.binds.visuals) then
			setVisuals(not visualsOn)
			status(visualsOn and "визуалы включены" or "визуалы выключены")
		elseif k == keyOf(cfg.ui.binds.unload) then
			unload()
		end
	end)

	local function rowLabel(parent, text, reserve)
		local lbl = regFont(inst("TextLabel", {Size = UDim2.new(1, -(reserve or 60), 0, 20), BackgroundTransparency = 1, Text = tostring(text), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, parent))
		if TR[tostring(text)] then regLang(lbl, tostring(text)) end
		return lbl
	end

	local function slider(parent, label, min, max, get, set, suffix, step)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label)
		local val = regFont(inst("TextLabel", {Size = UDim2.fromOffset(56, 20), Position = UDim2.new(1, -56, 0, 0), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 6}, row))
		local bar = inst("TextButton", {Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 28), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 6}, row)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
		local fill = inst("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.acc, BorderSizePixel = 0, ZIndex = 6}, bar)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
		local held, gPos, gSize = false, nil, nil
		local function render()
			local v = get()
			local a = (max > min) and math.clamp((v - min) / (max - min), 0, 1) or 0
			fill.Size = UDim2.new(a, 0, 1, 0)
			val.Text = fmtNum(v, suffix)
		end
		local function apply(pos)
			local base = gPos or bar.AbsolutePosition
			local sizeX = (gSize and gSize.X) or bar.AbsoluteSize.X
			local a = math.clamp((pos.X - base.X) / math.max(sizeX, 1), 0, 1)
			local v = min + (max - min) * a
			if step then v = math.floor(v / step + 0.5) * step end
			set(math.clamp(v, min, max))
			render()
		end
		bar.MouseButton1Down:Connect(function(x, y)
			held = true
			gPos, gSize = bar.AbsolutePosition, bar.AbsoluteSize
			apply(Vector2.new(x, y))
		end)
		bind(UIS.InputChanged, function(i)
			if held and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				apply(i.Position)
			end
		end)
		bind(UIS.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				held, gPos, gSize = false, nil, nil
			end
		end)
		paint(function() fill.BackgroundColor3 = C.acc end)
		render()
		return reg({render = render})
	end

	local function toggle(parent, label, get, set)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label)
		local pill = inst("TextButton", {Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -44, 0, 5), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 6}, row)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, pill)
		local dot = inst("Frame", {Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 7}, pill)
		inst("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
		local function render()
			local on = get() and true or false
			pill.BackgroundColor3 = on and C.acc or C.bg3
			dot.Position = UDim2.fromOffset(on and 25 or 3, 3)
		end
		pill.MouseButton1Click:Connect(function()
			set(not get())
			render()
		end)
		paint(render)
		render()
		return reg({render = render})
	end

	local function cycle(parent, label, list, get, set, disp)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label, 148)
		local btn = regFont(inst("TextButton", {Size = UDim2.fromOffset(140, 26), Position = UDim2.new(1, -140, 0, 3), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, row))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
		local function render()
			local v = get()
			btn.Text = disp and disp(v) or tostring(v)
		end
		btn.MouseButton1Click:Connect(function()
			local idx = 1
			for k, v in ipairs(list) do
				if v == get() then
					idx = k
					break
				end
			end
			set(list[(idx % #list) + 1])
			render()
		end)
		render()
		return reg({render = render})
	end

	local function keybind(parent, label, get, set)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label, 148)
		local btn = regFont(inst("TextButton", {Size = UDim2.fromOffset(140, 26), Position = UDim2.new(1, -140, 0, 3), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, row))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, btn)
		inst("UIStroke", {Color = C.line, Thickness = 1}, btn)
		local listening = false
		local function render()
			btn.Text = listening and T("нажмите...") or tostring(get())
			btn.TextColor3 = listening and C.acc or C.text
		end
		btn.MouseButton1Click:Connect(function()
			listening = true
			render()
			capture = function(k)
				listening = false
				set(k.Name)
				render()
			end
		end)
		render()
		return reg({render = render})
	end

	local function textInput(parent, label, get, set, placeholder, onChange)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label)
		local box = regFont(inst("TextBox", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", PlaceholderText = tostring(placeholder or ""), PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, row))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, box)
		inst("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.5}, box)
		inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, box)
		if TR[tostring(placeholder)] then regPlaceholder(box, tostring(placeholder)) end
		local syncing = false
		local function norm(t)
			t = tostring(t or ""):gsub("^%s+", ""):gsub("%s+$", "")
			if #t > 24 then t = t:sub(1, 24) end
			return t
		end
		local function render()
			local cur = tostring(get() or "")
			if box.Text ~= cur then
				syncing = true
				box.Text = cur
				syncing = false
			end
		end
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if not alive or syncing then return end
			set(norm(box.Text))
			if onChange then onChange() end
		end)
		box.FocusLost:Connect(function()
			if not alive then return end
			local t = norm(box.Text)
			if box.Text ~= t then
				syncing = true
				box.Text = t
				syncing = false
			end
			set(t)
			if onChange then onChange(true) end
		end)
		render()
		return reg({render = render})
	end

	local function colorRow(parent, label, get, set)
		local row = inst("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, ZIndex = 6}, parent)
		rowLabel(row, label)
		local sw = inst("TextButton", {Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, -30, 0, 5), BackgroundColor3 = get(), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 6}, row)
		inst("UICorner", {CornerRadius = UDim.new(0, 4)}, sw)
		inst("UIStroke", {Color = C.line, Thickness = 1}, sw)
		reg({render = function() sw.BackgroundColor3 = get() end})
		local rgb = {}
		sw.MouseButton1Click:Connect(function() openPicker(sw, label, get, set, rgb) end)
		for i, ch in ipairs({"R", "G", "B"}) do
			rgb[#rgb + 1] = slider(parent, "   " .. ch, 0, 255, function()
				local c = get()
				return c[ch] * 255
			end, function(v)
				local c = get()
				local t = {c.R * 255, c.G * 255, c.B * 255}
				t[i] = v
				set(Color3.fromRGB(t[1], t[2], t[3]))
				sw.BackgroundColor3 = get()
			end, "", 1)
		end
	end

	local function button(parent, label, fn, color)
		local b = regFont(inst("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = tostring(label), Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = color or C.text, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, parent))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, b)
		if TR[tostring(label)] then regLang(b, tostring(label)) end
		b.MouseButton1Click:Connect(fn)
		return b
	end

	local function W(fn, ...)
		local ok, e = pcall(fn, ...)
		if not ok then log(e) end
	end

	local pSky = newPage() newTab("Небо")
	local pWx = newPage() newTab("Погода")
	local pPost = newPage() newTab("Пост")
	local pPlayer = newPage() newTab("Игрок")
	local pUi = newPage() newTab("Интерфейс")
	local pCharm = newPage() newTab("Чармы")
	local pConfig = newPage() newTab("Конфигурация")
	local pKeys = newPage() newTab("Бинды")
	local pChat = newPage() newTab("Чат")

	-- НЕБО
	W(toggle, slot(pSky), "принудительный визуал", function() return cfg.sky.enforce end, function(v) cfg.sky.enforce = v end)
	W(slider, slot(pSky), "время", 0, 24, function() return cfg.sky.clock end, function(v) cfg.sky.clock = v end, " ч", 0.5)
	W(slider, slot(pSky), "яркость", 0, 6, function() return cfg.sky.brightness end, function(v) cfg.sky.brightness = v end, "", 0.1)
	W(slider, slot(pSky), "экспозиция", -3, 3, function() return cfg.sky.exposure end, function(v) cfg.sky.exposure = v end, "", 0.1)
	W(slider, slot(pSky), "туман: начало", 0, 500, function() return cfg.sky.fogStart end, function(v) cfg.sky.fogStart = v end, "", 5)
	W(slider, slot(pSky), "туман: конец", 200, 8000, function() return cfg.sky.fogEnd end, function(v) cfg.sky.fogEnd = v end, "", 50)
	W(slider, slot(pSky), "плотность воздуха", 0, 1, function() return cfg.sky.density end, function(v) cfg.sky.density = v end, "", 0.01)
	W(slider, slot(pSky), "дымка", 0, 4, function() return cfg.sky.haze end, function(v) cfg.sky.haze = v end, "", 0.05)
	W(slider, slot(pSky), "блики", 0, 2, function() return cfg.sky.glare end, function(v) cfg.sky.glare = v end, "", 0.05)
	W(slider, slot(pSky), "звёзды", 0, 10000, function() return cfg.sky.stars end, function(v) cfg.sky.stars = v end, "", 50)
	W(slider, slot(pSky), "размер солнца", 0, 30, function() return cfg.sky.sunSize end, function(v) cfg.sky.sunSize = v end, "", 0.5)
	W(slider, slot(pSky), "размер луны", 0, 30, function() return cfg.sky.moonSize end, function(v) cfg.sky.moonSize = v end, "", 0.5)
	W(colorRow, slot(pSky), "цвет неба", function() return cfg.sky.top end, function(c) cfg.sky.top = c end)
	W(colorRow, slot(pSky), "цвет тумана", function() return cfg.sky.fogColor end, function(c)
		cfg.sky.fogColor = c
		cfg.sky.atmoColor = c
	end)

	-- ПОГОДА
	W(cycle, slot(pWx), "режим", K.MODES, function() return cfg.weather.mode end, function(v) cfg.weather.mode = v end, function(v) return T(K.MODE_RU[v] or tostring(v)) end)
	W(slider, slot(pWx), "интенсивность", 0, 100, function() return cfg.weather.intensity end, function(v) cfg.weather.intensity = v end, " %", 1)
	W(slider, slot(pWx), "ветер", -100, 100, function() return cfg.weather.wind end, function(v) cfg.weather.wind = v end, "", 1)
	W(toggle, slot(pWx), "гром", function() return cfg.weather.thunder end, function(v) cfg.weather.thunder = v end)

	-- ПОСТ
	W(slider, slot(pPost), "блюр фона", 0, 100, function() return cfg.post.bgBlur end, function(v) cfg.post.bgBlur = v end, "", 1)
	W(slider, slot(pPost), "bloom", 0, 3, function() return cfg.post.bloom end, function(v) cfg.post.bloom = v end, "", 0.01)
	W(slider, slot(pPost), "размер bloom", 0, 56, function() return cfg.post.bloomSize end, function(v) cfg.post.bloomSize = v end, "", 1)
	W(slider, slot(pPost), "порог bloom", 0, 3, function() return cfg.post.threshold end, function(v) cfg.post.threshold = v end, "", 0.01)
	W(slider, slot(pPost), "лучи", 0, 100, function() return cfg.post.rays end, function(v) cfg.post.rays = v end, "", 1)
	W(slider, slot(pPost), "яркость", -1, 1, function() return cfg.post.ccBright end, function(v) cfg.post.ccBright = v end, "", 0.01)
	W(slider, slot(pPost), "контраст", -1, 1, function() return cfg.post.contrast end, function(v) cfg.post.contrast = v end, "", 0.01)
	W(slider, slot(pPost), "насыщенность", -1, 1, function() return cfg.post.sat end, function(v) cfg.post.sat = v end, "", 0.01)
	W(colorRow, slot(pPost), "оттенок", function() return cfg.post.tint end, function(c) cfg.post.tint = c end)
	W(slider, slot(pPost), "уровень графики", 1, 21, function() return cfg.post.level end, function(v)
		cfg.post.level = v
		setQuality(v)
	end, "", 1)
	W(toggle, slot(pPost), "плоские текстуры (фаст-мод)", function() return flat.on end, function(v)
		flat.on = v
		if not v then
			flatRestore()
		elseif visualsOn then
			flatScanStart()
		end
	end)
	W(colorRow, slot(pPost), "цвет плоских мешей", function() return cfg.post.flatColor end, function(c) cfg.post.flatColor = c end)

	-- ИГРОК
	local nickDebounce = 0
	local function nickKick()
		nickDebounce = tick()
		local my = nickDebounce
		task.delay(0.2, function()
			if not alive or my ~= nickDebounce then return end
			if nickText() == "" and tagText() == "" then
				pcall(restoreNick)
				status("ник и тег очищены")
				return
			end
			ctx.dirty = true
			pcall(refreshNick)
			if nickText() ~= "" then
				status("ник применён: " .. nickText() .. (tagText() ~= "" and (" [" .. tagText() .. "]") or ""))
			else
				status("тег применён: " .. tagText())
			end
		end)
	end

	W(textInput, slot(pPlayer), "ник (таб + в игре)", function() return cfg.look.fakeName end, function(v) cfg.look.fakeName = v end, "введите ник", function() nickKick() end)
	W(button, slot(pPlayer), "сбросить ник", function()
		cfg.look.fakeName = ""
		rerenderAll()
		pcall(restoreNick)
		ctx.dirty = true
		pcall(refreshNick)
		status("ник сброшен")
	end)
	W(button, slot(pPlayer), "найти имена заново", function()
		if nickText() == "" and tagText() == "" then
			status("ник и тег пустые")
			return
		end
		pcall(restoreNick)
		ctx.dirty = true
		pcall(refreshNick)
		status("переименовано меток: " .. tostring(nickStat.replaced))
	end)
	W(toggle, slot(pPlayer), "частичные ники в табе", function() return cfg.look.partialNames end, function(v)
		cfg.look.partialNames = v
		if nickText() ~= "" or tagText() ~= "" then
			pcall(restoreNick)
			ctx.dirty = true
			pcall(refreshNick)
		end
	end)
	W(textInput, slot(pPlayer), "тег (в игре)", function() return cfg.look.tag end, function(v) cfg.look.tag = v end, "введите тег", function() nickKick() end)
	W(button, slot(pPlayer), "сбросить тег", function()
		cfg.look.tag = ""
		rerenderAll()
		pcall(restoreNick)
		ctx.dirty = true
		pcall(refreshNick)
		status("тег сброшен")
	end)
	W(colorRow, slot(pPlayer), "цвет тега", function() return cfg.look.tagColor end, function(c)
		cfg.look.tagColor = c
		if tagText() ~= "" then nickKick() end
	end)

	-- ИНТЕРФЕЙС
	W(toggle, slot(pUi), "антиафк", function() return cfg.ui.antiAfk ~= false end, function(v)
		cfg.ui.antiAfk = v
		if v then
			startAntiAfk()
			status("антиафк включён")
		else
			stopAntiAfk()
			status("антиафк выключен")
		end
	end)

	W(cycle, slot(pUi), "язык", LANG, function() return cfg.ui.lang end, function(v)
		cfg.ui.lang = v
		applyLang()
	end, function(v) return LANG_NAME[v] or v end)

	W(toggle, slot(pUi), "цвет ников в табе", function() return cfg.look.nameColors end, function(v)
		cfg.look.nameColors = v
		if v then
			ctx.dirty = true
			colorPulse = 0.55
			pcall(refreshNick)
			status("покрашено ников: " .. tostring(coloredCount))
		else
			pcall(restoreNameColors)
		end
	end)
	W(colorRow, slot(pUi), "цвет ников", function() return cfg.look.nameColor end, function(c)
		cfg.look.nameColor = c
		if cfg.look.nameColors then
			colorPulse = 0.55
			ctx.dirty = true
			pcall(refreshNick)
		end
	end)
	W(toggle, slot(pUi), "цвет здоровья", function() return cfg.look.healthColors end, function(v)
		cfg.look.healthColors = v
		if v then
			pcall(Bars.rescan, true)
			pcall(Bars.apply, "health")
		else
			pcall(Bars.restore, "health")
		end
		status(string.format("%s: %d / %d", T("полос"), Bars.count("health"), Bars.count("mana")))
	end)
	W(colorRow, slot(pUi), "цвет полосы здоровья", function() return cfg.look.healthColor end, function(c)
		cfg.look.healthColor = c
		if cfg.look.healthColors then pcall(Bars.apply, "health") end
	end)
	W(toggle, slot(pUi), "цвет фона", function() return cfg.look.manaColors end, function(v)
		cfg.look.manaColors = v
		if v then
			pcall(Bars.rescan, true)
			pcall(Bars.apply, "mana")
		else
			pcall(Bars.restore, "mana")
		end
		status(string.format("%s: %d / %d", T("полос"), Bars.count("health"), Bars.count("mana")))
	end)
	W(colorRow, slot(pUi), "цвет фона (заливка)", function() return cfg.look.manaColor end, function(c)
		cfg.look.manaColor = c
		if cfg.look.manaColors then pcall(Bars.apply, "mana") end
	end)
	W(button, slot(pUi), "найти полосы и фон", function()
		pcall(Bars.rescan, true)
		pcall(Bars.applyLook)
		status(string.format("%s: %d / %d", T("полос"), Bars.count("health"), Bars.count("mana")))
	end)
	W(cycle, slot(pUi), "шрифт меню", K.FONTS, function() return cfg.ui.menuFont end, function(v)
		cfg.ui.menuFont = v
		applyMenuFont()
		applyGameFont()
	end)
	W(cycle, slot(pUi), "размер текста", K.TEXTS, function() return cfg.ui.textSize end, function(v)
		cfg.ui.textSize = v
		applyMenuFont()
	end, function(v)
		if v == "small" then return T("маленький") end
		if v == "normal" then return T("обычный") end
		if v == "large" then return T("большой") end
		return T("огромный")
	end)
	W(slider, slot(pUi), "прозрачность окна", 0, 100, function() return cfg.ui.transparency end, function(v)
		cfg.ui.transparency = v
		applyTransparency()
	end, " %", 1)
	W(toggle, slot(pUi), "шрифты в игре", function() return cfg.ui.fontInGame end, function(v)
		cfg.ui.fontInGame = v
		applyGameFont()
	end)
	W(toggle, slot(pUi), "шрифт в чате", function() return cfg.ui.fontInChat end, function(v)
		cfg.ui.fontInChat = v
		applyGameFont()
	end)
	W(button, slot(pUi), "вернуть шрифты игры", function()
		gfClear()
		applyMenuFont()
	end)
	W(colorRow, slot(pUi), "акцент", function() return cfg.ui.accent end, function(c)
		cfg.ui.accent = c
		C.acc = c
		repaint()
	end)

	-- ЧАРМЫ
	local charmItems = {}
	local dragItem = nil
	local previewItem = {model = nil, size = nil}
	local previewZoom = 1
	local previewYaw = 0
	local previewT = 0
	local previewDragging = false
	local previewLastX = 0
	local previewHolder, hoverPreview = nil, false
	local previewVP, previewCam, previewWorld, previewHint
	local lastUser = {id = nil, name = nil}
	local charmListScroll, charmListEmpty
	local refreshCharmList
	local charmSize = 380
	local rowH = 380
	local GRAB_K = 0.012

	local charmCol = pCharm.cols[1]
	local charmPageIdx = #pages

	local function autoPos(i)
		local vp = viewport()
		local perCol = math.max(1, math.floor((vp.Y - 12) / (rowH + 8)))
		local perRow = math.max(1, math.floor((vp.X - 16) / (charmSize + 12)))
		local idx = math.max(0, i - 1)
		local colIdx = math.floor(idx / perCol)
		local row = idx % perCol
		local block = math.floor(colIdx / perRow)
		local cc = colIdx % perRow
		local x = vp.X - charmSize - 12 - cc * (charmSize + 12)
		local y = 12 + row * (rowH + 8) + block * (perCol * (rowH + 8) + 12)
		return x, y
	end

	local function previewVpSize()
		local s = previewVP and previewVP.AbsoluteSize or Vector2.new(0, 0)
		if s.X < 10 or s.Y < 10 then return Vector2.new(520, 258) end
		return s
	end

	local function clearPreview()
		if previewItem.model then
			pcall(function() previewItem.model:Destroy() end)
		end
		previewItem.model = nil
		previewItem.size = nil
	end

	local function loadPreview(text)
		task.spawn(function()
			local id, name = resolveUser(text)
			if not id then
				status("игрок не найден")
				return
			end
			status("загрузка модели...")
			clearPreview()
			local rig, err = fetchAvatar(id)
			if not rig then
				status(err or "не удалось загрузить модель")
				return
			end
			lastUser.id, lastUser.name = id, name
			rig.model.Parent = previewWorld
			previewItem.model = rig.model
			previewItem.size = rig.size
			previewYaw = 0
			previewT = 0
			previewZoom = 1
			previewHint.Visible = false
			pcall(function() rig.model:PivotTo(CFrame.new(0, 0, 0)) end)
			framePreview(previewCam, rig.size, previewVpSize(), previewZoom)
			status("модель: " .. tostring(name or id))
		end)
	end

	local function removeCharm(idx)
		local it = charmItems[idx]
		if not it then return end
		table.remove(charmItems, idx)
		if it.frame then pcall(function() it.frame:Destroy() end) end
		if dragItem and dragItem.item == it then dragItem = nil end
		refreshCharmList()
		status("чарм удалён (" .. #charmItems .. ")")
	end

	local function createCharm(userId, name)
		status("создание чарма...")
		task.spawn(function()
			local rig, err = fetchAvatar(userId)
			if not rig then
				status(err or "не удалось создать чарм")
				return
			end
			local size = rig.size
			local H = math.max(size.Y, 0.5)

			local frame = inst("Frame", {Name = "WixCharm", Size = UDim2.fromOffset(charmSize, rowH), BackgroundTransparency = 1, ZIndex = 50}, gui)
			local vp = inst("ViewportFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 51}, frame)
			vp.Ambient = Color3.fromRGB(150, 150, 160)
			vp.LightColor = Color3.fromRGB(255, 255, 255)
			vp.LightDirection = Vector3.new(-0.4, -1, -0.6)
			local cam = inst("Camera", {FieldOfView = 34}, vp)
			vp.CurrentCamera = cam
			local world = inst("WorldModel", {}, vp)
			rig.model.Parent = world

			local item = {
				model = rig.model, H = H,
				W = math.max(size.X, 0.5), D = math.max(size.Z, 0.5),
				angle = -math.rad(8), angVel = 0,
				stiff = cfg.charm.sway, damp = cfg.charm.damp,
				frame = frame, cam = cam, vp = vp,
				held = false,
				name = tostring(name or userId), id = userId,
			}
			item.x, item.y = autoPos(#charmItems + 1)
			frame.Position = UDim2.fromOffset(item.x, item.y)

			pcall(function()
				rig.model:PivotTo(CFrame.Angles(0, 0, item.angle) * CFrame.new(0, -H * 0.5, 0))
			end)
			pcall(function() charmCamPose(cam, item, 1) end)

			local catch = inst("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 55}, frame)
			catch.MouseButton1Down:Connect(function(x, y)
				local shift = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
				if shift then
					dragItem = {item = item, mode = "move", lastX = x, lastY = y}
					return
				end
				item.held = true
				item.grabLastX = x
				item.grabT = os.clock()
				item.angVel = 0
				dragItem = {item = item, mode = "swing"}
			end)

			charmItems[#charmItems + 1] = item
			refreshCharmList()
			status("чарм создан: " .. tostring(name or userId) .. " (" .. #charmItems .. ")")
		end)
	end

	refreshCharmList = function()
		if not charmListScroll then return end
		for _, c in ipairs(charmListScroll:GetChildren()) do
			if c:IsA("Frame") then pcall(function() c:Destroy() end) end
		end
		if #charmItems == 0 then
			if charmListEmpty then charmListEmpty.Visible = true end
			return
		end
		if charmListEmpty then charmListEmpty.Visible = false end
		for i, it in ipairs(charmItems) do
			local row = inst("Frame", {Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = C.bg3, BorderSizePixel = 0, LayoutOrder = i, ZIndex = 7}, charmListScroll)
			inst("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
			regFont(inst("TextLabel", {Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Text = string.format("%d. %s", i, it.name), Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8}, row))
			local del = inst("TextButton", {Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -26, 0, 2), BackgroundColor3 = Color3.fromRGB(60, 26, 32), BorderSizePixel = 0, Text = "×", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(255, 130, 130), AutoButtonColor = false, ZIndex = 9}, row)
			inst("UICorner", {CornerRadius = UDim.new(0, 6)}, del)
			del.MouseButton1Click:Connect(function()
				local at
				for k, v in ipairs(charmItems) do
					if v == it then at = k break end
				end
				if at then removeCharm(at) end
			end)
		end
	end

	do
		previewHolder = inst("Frame", {Size = UDim2.new(1, 0, 0, 260), BackgroundColor3 = C.bg2, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 6}, charmCol)
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, previewHolder)
		inst("UIStroke", {Color = C.line, Thickness = 1}, previewHolder)
		previewVP = inst("ViewportFrame", {Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, ZIndex = 7}, previewHolder)
		previewVP.Ambient = Color3.fromRGB(150, 150, 160)
		previewVP.LightColor = Color3.fromRGB(255, 255, 255)
		previewVP.LightDirection = Vector3.new(-0.4, -1, -0.6)
		previewCam = inst("Camera", {}, previewVP)
		previewVP.CurrentCamera = previewCam
		previewWorld = inst("WorldModel", {}, previewVP)
		previewHint = regFont(inst("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "введи ник или ID\nи нажми Enter\nколесо мыши — зум\nтяни — повернуть", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.dim, ZIndex = 8}, previewHolder))
		regLang(previewHint, "введи ник или ID\nи нажми Enter\nколесо мыши — зум\nтяни — повернуть")

		local catcher = inst("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 20}, previewHolder)
		catcher.MouseEnter:Connect(function()
			hoverPreview = true
			for _, c in ipairs(pCharm.cols) do pcall(function() c.ScrollingEnabled = false end) end
		end)
		catcher.MouseLeave:Connect(function()
			hoverPreview = false
			for _, c in ipairs(pCharm.cols) do pcall(function() c.ScrollingEnabled = true end) end
		end)
		catcher.MouseButton1Down:Connect(function(x)
			previewDragging = true
			previewLastX = x
		end)
		catcher.MouseWheelForward:Connect(function()
			previewZoom = math.clamp(previewZoom - 0.12, 0.35, 3.0)
			if previewItem.model and previewItem.size then
				framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
			end
		end)
		catcher.MouseWheelBackward:Connect(function()
			previewZoom = math.clamp(previewZoom + 0.12, 0.35, 3.0)
			if previewItem.model and previewItem.size then
				framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
			end
		end)
	end

	pageHook = function(i)
		if i == charmPageIdx and previewItem.model and previewItem.size then
			framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
		end
	end

	bind(previewVP:GetPropertyChangedSignal("AbsoluteSize"), function()
		if previewItem.model and previewItem.size then
			framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
		end
	end)

	bind(UIS.InputChanged, function(i)
		if previewDragging then
			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				local dx = i.Position.X - previewLastX
				previewLastX = i.Position.X
				previewYaw = previewYaw + dx * 0.012
			end
			return
		end
		if i.UserInputType ~= Enum.UserInputType.MouseWheel then return end
		if not hoverPreview then return end
		if currentPage ~= charmPageIdx then return end
		local step = tonumber(i.Position.Z) or 0
		if step == 0 then return end
		previewZoom = math.clamp(previewZoom - step * 0.12, 0.35, 3.0)
		if previewItem.model and previewItem.size then
			framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
		end
	end)

	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			previewDragging = false
		end
	end)

	local charmRow = inst("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 6}, charmCol)
	rowLabel(charmRow, "ник или ID")
	local charmBox = regFont(inst("TextBox", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", PlaceholderText = "builderman / 156", PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, charmRow))
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, charmBox)
	inst("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.5}, charmBox)
	inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, charmBox)

	charmBox.FocusLost:Connect(function(enter)
		if not alive then return end
		local t = charmBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if t ~= charmBox.Text then charmBox.Text = t end
		if enter then loadPreview(t) end
	end)

	W(button, charmCol, "создать чарм", function()
		if not lastUser.id then
			status("сначала загрузите модель")
			return
		end
		createCharm(lastUser.id, lastUser.name)
	end)
	W(button, charmCol, "раскачать сильно (против часовой)", function()
		for _, it in ipairs(charmItems) do
			it.angVel = -22
		end
	end)
	W(button, charmCol, "вернуть на место", function()
		for i, it in ipairs(charmItems) do
			it.x, it.y = autoPos(i)
			it.angle, it.angVel = -math.rad(8), 0
			if it.frame then it.frame.Position = UDim2.fromOffset(it.x, it.y) end
		end
		status("позиции сброшены")
	end)
	W(button, charmCol, "убрать все чармы", function()
		for _, it in ipairs(charmItems) do
			if it.frame then pcall(function() it.frame:Destroy() end) end
		end
		charmItems = {}
		dragItem = nil
		refreshCharmList()
		status("чармы убраны")
	end)

	W(slider, charmCol, "зум превью", 35, 300, function() return previewZoom * 100 end, function(v)
		previewZoom = math.clamp(v / 100, 0.35, 3.0)
		if previewItem.model and previewItem.size then
			framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom)
		end
	end, " %", 1)

	regFont(inst("TextLabel", {Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Text = "ЛКМ по чарму — держи и крути мышкой\nShift + ЛКМ — перетащить чарм", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6}, charmCol))

	local listFrame = inst("Frame", {Size = UDim2.new(1, 0, 0, 200), BackgroundTransparency = 1, ZIndex = 6}, charmCol)
	rowLabel(listFrame, "активные чармы")
	charmListScroll = inst("ScrollingFrame", {Size = UDim2.new(1, 0, 0, 172), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg2, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true, ScrollBarThickness = 3, ScrollBarImageColor3 = C.dim, ScrollBarImageTransparency = 0.35, VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.Never, ZIndex = 6}, listFrame)
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, charmListScroll)
	inst("UIStroke", {Color = C.line, Thickness = 1}, charmListScroll)
	inst("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, charmListScroll)
	inst("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, charmListScroll)
	charmListEmpty = regFont(inst("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "пока пусто", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, ZIndex = 7}, charmListScroll))
	regLang(charmListEmpty, "пока пусто")

	refreshCharmList()

	bind(RS.RenderStepped, function(dt)
		dt = math.min(dt, 0.05)

		if previewItem.model and previewItem.model.Parent then
			previewT = previewT + dt
			local sway = math.sin(previewT * 1.6) * 0.04
			pcall(function()
				previewItem.model:PivotTo(CFrame.Angles(0, previewYaw, sway))
			end)
		end

		for _, it in ipairs(charmItems) do
			if it.model and it.model.Parent then
				if not it.held then
					it.angVel = it.angVel + (-it.stiff * math.sin(it.angle) - it.damp * it.angVel) * dt
					it.angle = it.angle + it.angVel * dt
				end
				pcall(function()
					it.model:PivotTo(CFrame.Angles(0, 0, it.angle) * CFrame.new(0, -it.H * 0.5, 0))
				end)
				if math.abs((it.lastCamAngle or 0) - it.angle) > 0.002 then
					it.lastCamAngle = it.angle
					pcall(function() charmCamPose(it.cam, it, 1) end)
				end
			end
		end
	end)

	bind(UIS.InputChanged, function(i)
		if not dragItem then return end
		if not (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then return end
		local it = dragItem.item
		if not it or not it.frame or not it.frame.Parent then
			dragItem = nil
			return
		end
		if dragItem.mode == "move" then
			local dx = i.Position.X - dragItem.lastX
			local dy = i.Position.Y - dragItem.lastY
			dragItem.lastX, dragItem.lastY = i.Position.X, i.Position.Y
			it.x = (it.x or 0) + dx
			it.y = (it.y or 0) + dy
			it.frame.Position = UDim2.fromOffset(it.x, it.y)
		elseif it.held then
			local now = os.clock()
			local dt = math.clamp(now - (it.grabT or now), 1 / 240, 0.05)
			it.grabT = now
			local dx = i.Position.X - (it.grabLastX or i.Position.X)
			it.grabLastX = i.Position.X
			it.angle = it.angle + dx * GRAB_K
			it.angVel = (dx * GRAB_K) / dt
		end
	end)

	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			if dragItem and dragItem.mode == "swing" then
				local it = dragItem.item
				if it then it.held = false end
			end
			dragItem = nil
		end
	end)

	bind(WS:GetPropertyChangedSignal("CurrentCamera"), function()
		if previewItem.model and previewItem.size then
			pcall(function() framePreview(previewCam, previewItem.size, previewVpSize(), previewZoom) end)
		end
	end)

	-- КОНФИГУРАЦИЯ
	local cfgCol = pConfig.cols[1]
	local cfgSelected = nil
	local cfgRows = {}
	local cfgListScroll, cfgNameBox
	local refreshCfgList

	local function cfgSanName(s)
		s = tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
		s = s:gsub('[<>:"/\\|%?%*]', "")
		s = s:gsub("%.%.", "")
		if #s > 40 then s = s:sub(1, 40) end
		return s
	end

	local cfgNameRow = inst("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 6}, cfgCol)
	rowLabel(cfgNameRow, "название конфига")
	cfgNameBox = regFont(inst("TextBox", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", PlaceholderText = "my config", PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, cfgNameRow))
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, cfgNameBox)
	inst("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.5}, cfgNameBox)
	inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, cfgNameBox)

	local dirRow = inst("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, ZIndex = 6}, cfgCol)
	rowLabel(dirRow, "папка конфигов")
	local dirBox = regFont(inst("TextBox", {Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = CONFIG_DIR, PlaceholderText = "WixVisuals/Configs", PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, dirRow))
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, dirBox)
	inst("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.5}, dirBox)
	inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, dirBox)
	regPlaceholder(dirBox, "папка конфигов")

	local cfgListFrame = inst("Frame", {Size = UDim2.new(1, 0, 0, 230), BackgroundTransparency = 1, ZIndex = 6}, cfgCol)
	rowLabel(cfgListFrame, "сохранённые конфиги")
	cfgListScroll = inst("ScrollingFrame", {Size = UDim2.new(1, 0, 0, 202), Position = UDim2.fromOffset(0, 24), BackgroundColor3 = C.bg2, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true, ScrollBarThickness = 3, ScrollBarImageColor3 = C.dim, ScrollBarImageTransparency = 0.35, VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.Never, ZIndex = 6}, cfgListFrame)
	inst("UICorner", {CornerRadius = UDim.new(0, 8)}, cfgListScroll)
	inst("UIStroke", {Color = C.line, Thickness = 1}, cfgListScroll)
	inst("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, cfgListScroll)
	inst("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, cfgListScroll)

	refreshCfgList = function()
		if not cfgListScroll then return end
		for _, r in ipairs(cfgRows) do
			if r and r.Parent then pcall(function() r:Destroy() end) end
		end
		cfgRows = {}
		local names = listConfigs()
		if #names == 0 then
			local e = regFont(inst("TextLabel", {Size = UDim2.new(1, -8, 0, 24), BackgroundTransparency = 1, Text = "конфигов пока нет", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, LayoutOrder = 1, ZIndex = 7}, cfgListScroll))
			regLang(e, "конфигов пока нет")
			cfgRows[#cfgRows + 1] = e
			return
		end
		for i, nm in ipairs(names) do
			local on = (cfgSelected == nm)
			local row = inst("TextButton", {Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = on and C.bg3 or C.bg2, BorderSizePixel = 0, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 7}, cfgListScroll)
			inst("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
			local sel = inst("Frame", {Size = UDim2.fromOffset(3, 14), Position = UDim2.fromOffset(5, 6), BackgroundColor3 = C.acc, BorderSizePixel = 0, Visible = on, ZIndex = 9}, row)
			inst("UICorner", {CornerRadius = UDim.new(1, 0)}, sel)
			regFont(inst("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = nm, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = on and C.text or C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8}, row))
			local del = inst("TextButton", {Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -24, 0, 3), BackgroundColor3 = Color3.fromRGB(60, 26, 32), BorderSizePixel = 0, Text = "×", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(255, 130, 130), AutoButtonColor = false, ZIndex = 9}, row)
			inst("UICorner", {CornerRadius = UDim.new(0, 6)}, del)
			row.MouseButton1Click:Connect(function()
				cfgSelected = nm
				refreshCfgList()
			end)
			del.MouseButton1Click:Connect(function()
				deleteConfigFile(nm)
				if cfgSelected == nm then cfgSelected = nil end
				refreshCfgList()
				status("конфиг удалён")
			end)
			cfgRows[#cfgRows + 1] = row
		end
	end

	W(button, cfgCol, "сохранить конфигурацию", function()
		if not hasWrite then status("нет доступа к файлам") return end
		local nm = cfgSanName(cfgNameBox.Text)
		if nm == "" then status("введите название") return end
		local keepDir, keepLast = cfg.ui.configDir, cfg.ui.lastConfig
		cfg.ui.configDir, cfg.ui.lastConfig = nil, nil
		local ok, json = pcall(function() return HS:JSONEncode(packC(cfg)) end)
		cfg.ui.configDir, cfg.ui.lastConfig = keepDir, keepLast
		if not ok or type(json) ~= "string" then status("конфиг не сохранён") return end
		local p = saveConfigFile(nm, json)
		if not p then status("конфиг не сохранён") return end
		local idx = readIndex()
		idx[nm] = p
		writeIndex(idx)
		cfg.ui.lastConfig = nm
		FS.save()
		cfgSelected = nm
		refreshCfgList()
		status("конфиг сохранён: " .. nm)
	end)
	W(button, cfgCol, "загрузить конфигурацию", function()
		if not hasRead then status("нет доступа к файлам") return end
		if not cfgSelected then status("выберите конфиг") return end
		local data = loadConfigFile(cfgSelected)
		if not data then status("конфиг не прочитан") return end
		local good = false
		for _, k in ipairs(KNOWN_KEYS) do
			if type(data[k]) == "table" then good = true break end
		end
		if not good then status("конфиг не прочитан") return end
		applyLoadedConfig(data)
		cfg.ui.lastConfig = cfgSelected
		FS.save()
		status("конфиг загружен: " .. cfgSelected)
	end)
	W(button, cfgCol, "обновить список", function()
		refreshCfgList()
		status("список обновлён")
	end)
	W(button, cfgCol, "добавить папку", function()
		local p = FS.normDir(dirBox.Text)
		if p == "" then status("введите название") return end
		if type(makefolder) ~= "function" then status("нет доступа к файлам") return end
		FS.ensurePath(p)
		CONFIG_DIR = p
		dirBox.Text = p
		FS.save()
		cfgSelected = nil
		refreshCfgList()
		status("папка создана: " .. p)
	end)
	W(button, cfgCol, "перейти к папке", function()
		local p = FS.normDir(dirBox.Text)
		if p == "" then p = CONFIG_DIR end
		local full = p
		local base
		pcall(function() base = getworkspace and getworkspace() end)
		if type(base) == "string" and base ~= "" then
			full = base:gsub("\\", "/"):gsub("/+$", "") .. "/" .. p
		end
		local opened = false
		if type(openfolder) == "function" then
			opened = pcall(openfolder, full)
		end
		if not opened and type(os) == "table" and type(os.execute) == "function" then
			opened = pcall(os.execute, 'explorer.exe "' .. full:gsub("/", "\\") .. '"')
		end
		if opened then
			status("открыта папка: " .. full)
		else
			if type(setclipboard) == "function" then pcall(setclipboard, full) end
			status("путь скопирован: " .. full)
		end
	end)
	W(toggle, cfgCol, "автозагрузка конфига", function() return cfg.ui.autoLoad ~= false end, function(v)
		cfg.ui.autoLoad = v
		FS.save()
	end)

	regFont(inst("TextLabel", {Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Text = "папка: WixVisuals/Configs\nклик по строке — выбрать, крестик — удалить", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6}, cfgCol))

	refreshCfgList()

	-- ЧАТ
	local CHAT_PREFIX = "[WIX]"
	local chatScroll, chatEmpty, chatBox, chatCount
	local chatHistory, seenIds, scriptUsers, chatNick
	local playerListScroll, refreshPlayerList, transportLbl
	local httpCall
	do
		if type(request) == "function" then httpCall = request
		elseif type(syn) == "table" and type(syn.request) == "function" then httpCall = syn.request
		elseif type(http_request) == "function" then httpCall = http_request
		elseif type(http) == "table" and type(http.request) == "function" then httpCall = http.request
		end
	end
	local function hashStr(s)
		local h = 5381
		for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
		return string.format("%x", h)
	end
	local TOPIC = "wixv_" .. hashStr(tostring(game.JobId) .. "|" .. tostring(game.PlaceId))
	local lastNet = ""
	local function chatId() return string.format("%x%x", math.random(1, 1048575), math.random(1, 1048575)) end
	local function chatBottom()
		task.defer(function() pcall(function() chatScroll.CanvasPosition = Vector2.new(0, chatScroll.AbsoluteCanvasSize.Y) end) end)
	end
	local function chatAdd(author, text, id)
		if not chatScroll then return end
		if id and id ~= "" then
			if seenIds[id] then return end
			seenIds[id] = true
			chatHistory[#chatHistory + 1] = {id = id, author = author, text = text}
			if #chatHistory > 60 then table.remove(chatHistory, 1) end
		end
		if chatEmpty and chatEmpty.Visible then chatEmpty.Visible = false end
		chatCount = chatCount + 1
		if chatCount > 140 then
			local first = chatScroll:FindFirstChildOfClass("Frame")
			if first then pcall(function() first:Destroy() end) end
		end
		local row = inst("Frame", {Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = chatCount, ZIndex = 7}, chatScroll)
		inst("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, RichText = true, Text = string.format('<font color="%s">%s</font>: %s', toHex(C.acc), escRich(author), escRich(text)), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 8}, row)
		chatBottom()
	end
	local function chatClear()
		chatHistory, seenIds = {}, {}
		chatCount = 0
		if not chatScroll then return end
		for _, c in ipairs(chatScroll:GetChildren()) do
			if c:IsA("Frame") then pcall(function() c:Destroy() end) end
		end
		if chatEmpty then chatEmpty.Visible = true end
	end
	local function chatChannel()
		local ch
		pcall(function()
			local tc = TCS:FindFirstChild("TextChannels")
			if tc then
				ch = tc:FindFirstChild("RBXGeneral") or tc:FindFirstChildOfClass("TextChannel")
			end
			if not ch then
				for _, d in ipairs(TCS:GetDescendants()) do
					if d:IsA("TextChannel") then ch = d break end
				end
			end
		end)
		return ch
	end
	local function barSend(payload)
		local box
		pcall(function()
			local roots = {}
			local core = game:GetService("CoreGui")
			local g1 = core:FindFirstChild("Chat")
			if g1 then roots[#roots + 1] = g1 end
			local pg = LP:FindFirstChildOfClass("PlayerGui")
			local g2 = pg and pg:FindFirstChild("Chat")
			if g2 then roots[#roots + 1] = g2 end
			for _, r in ipairs(roots) do
				for _, d in ipairs(r:GetDescendants()) do
					if d:IsA("TextBox") and d.TextEditable and d.Visible then box = d break end
				end
				if box then break end
			end
		end)
		if not box then return false end
		return pcall(function()
			box:CaptureFocus()
			box.Text = payload
			task.wait(0.06)
			box:ReleaseFocus(true)
		end)
	end
	local function rawSend(payload)
		local used
		if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
			local ch = chatChannel()
			if ch then
				pcall(function() ch:Join() end)
				if pcall(function() ch:SendAsync(payload) end) then used = "канал" end
			end
			if not used then
				local bar = TCS:FindFirstChild("ChatInputBarConfiguration")
				local tc = bar and bar.TargetTextChannel
				if tc and pcall(function() tc:SendAsync(payload) end) then used = "канал" end
			end
			if not used and pcall(function() TCS:SendAsync(payload) end) then used = "сервис" end
		else
			if pcall(function()
				local rs = game:GetService("ReplicatedStorage")
				local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
				local say = ev and ev:FindFirstChild("SayMessageRequest")
				if not say then error("нет") end
				say:FireServer(payload, "All")
			end) then used = "старый" end
		end
		if not used and barSend(payload) then used = "строка" end
		return used
	end
	local function netPost(data)
		if not httpCall then return false end
		local ok, body = pcall(function() return HS:JSONEncode(data) end)
		if not ok or type(body) ~= "string" then return false end
		return pcall(function()
			httpCall({
				Url = "https://ntfy.sh/" .. TOPIC,
				Method = "POST",
				Body = body,
				Headers = {["Content-Type"] = "text/plain"},
			})
		end)
	end
	local function markUser(u)
		if type(u) ~= "number" then return end
		scriptUsers[u] = tick()
	end
	local function netHi()
		if not httpCall then return end
		task.spawn(netPost, {t = "hi", u = LP.UserId, n = chatNick})
	end
	local function netIn(d)
		if type(d) ~= "table" then return end
		if d.t == "hi" then
			markUser(d.u)
			if refreshPlayerList then task.defer(refreshPlayerList) end
			return
		end
		if d.t ~= "m" then return end
		markUser(d.u)
		if refreshPlayerList then task.defer(refreshPlayerList) end
		chatAdd(tostring(d.n or "?"), tostring(d.x or ""), tostring(d.i or ""))
	end
	local function netPoll(since)
		if not httpCall then return false end
		local ok, res = pcall(function()
			return httpCall({
				Url = "https://ntfy.sh/" .. TOPIC .. "/json?poll=1&since=" .. tostring(since),
				Method = "GET",
			})
		end)
		if not ok or type(res) ~= "table" then return false end
		local body = res.Body or res.body
		if type(body) ~= "string" then return false end
		for line in body:gmatch("[^\r\n]+") do
			local ok2, obj = pcall(function() return HS:JSONDecode(line) end)
			if ok2 and type(obj) == "table" then
				if obj.id then lastNet = tostring(obj.id) end
				if obj.message then
					local ok3, d = pcall(function() return HS:JSONDecode(tostring(obj.message)) end)
					if ok3 and type(d) == "table" then pcall(netIn, d) end
				end
			end
		end
		return true
	end
	local function chatSend(text)
		local id = chatId()
		chatAdd(chatNick, text, id)
		task.spawn(function()
			local okNet = netPost({t = "m", i = id, u = LP.UserId, n = chatNick, x = text})
			if okNet then
				if transportLbl then transportLbl.Text = "транспорт: сеть" end
				return
			end
			local used = rawSend(CHAT_PREFIX .. " " .. id .. ":" .. chatNick .. ":" .. text)
			if transportLbl then transportLbl.Text = "транспорт: " .. (used or "нет") end
		end)
	end
	local function chatParse(text, sender)
		if type(text) ~= "string" or text == "" then return end
		local at = text:sub(1, 14):find(CHAT_PREFIX, 1, true)
		if not at then return end
		local body = text:sub(at + #CHAT_PREFIX):gsub("^%s+", "")
		if sender and sender ~= "" then
			local low = tostring(sender):lower()
			for _, p in ipairs(Players:GetPlayers()) do
				if tostring(p.Name):lower() == low or tostring(p.DisplayName):lower() == low then
					scriptUsers[p.UserId] = tick()
				end
			end
			if refreshPlayerList then task.defer(refreshPlayerList) end
		end
		if body == "!hi" then return end
		if body == "!sync" then
			task.spawn(function()
				for i = math.max(1, #chatHistory - 20), #chatHistory do
					local h = chatHistory[i]
					if h then
						rawSend(CHAT_PREFIX .. " " .. h.id .. ":" .. h.author .. ":" .. h.text)
						task.wait(1.1)
					end
				end
			end)
			return
		end
		local id, author, msg = body:match("^(%w+):([^:]*):(.*)$")
		if not id or not msg or msg == "" then return end
		chatAdd(author ~= "" and author or (sender or "?"), msg, id)
	end

	refreshPlayerList = function()
		if not playerListScroll then return end
		for _, c in ipairs(playerListScroll:GetChildren()) do
			if c:IsA("Frame") then pcall(function() c:Destroy() end) end
		end
		local now = tick()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local seen = scriptUsers[p.UserId]
			local on = seen and (now - seen) < 35
			local disp = p.DisplayName
			if disp == nil or disp == "" then disp = p.Name end
			list[#list + 1] = {name = tostring(disp), on = on and true or false}
		end
		table.sort(list, function(a, b)
			if a.on ~= b.on then return a.on end
			return a.name:lower() < b.name:lower()
		end)
		for i, e in ipairs(list) do
			local row = inst("Frame", {Size = UDim2.new(1, -6, 0, 20), BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 7}, playerListScroll)
			inst("TextLabel", {Size = UDim2.new(1, -18, 1, 0), BackgroundTransparency = 1, Text = e.name, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = e.on and C.text or C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8}, row)
			if e.on then
				inst("TextLabel", {Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -14, 0, 0), BackgroundTransparency = 1, Text = "w", Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = C.acc, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 8}, row)
			end
		end
	end

	chatNick = cleanName(LP.DisplayName)
	if chatNick == "" then chatNick = tostring(LP.Name) end
	chatNick = chatNick:gsub(":", ""):gsub("|", "")
	if #chatNick > 16 then chatNick = chatNick:sub(1, 16) end
	chatHistory, seenIds, scriptUsers = {}, {}, {}
	chatCount = 0
	scriptUsers[LP.UserId] = tick()

	do
		local chatPage = pChat.frame
		local chatWrap = inst("Frame", {Size = UDim2.new(1, -152, 1, 0), BackgroundTransparency = 1, ZIndex = 6}, chatPage)
		local headLbl = regFont(inst("TextLabel", {Size = UDim2.new(1, -110, 0, 16), BackgroundTransparency = 1, Text = "чат видят только те, у кого есть скрипт", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, chatWrap))
		regLang(headLbl, "чат видят только те, у кого есть скрипт")
		transportLbl = regFont(inst("TextLabel", {Size = UDim2.fromOffset(110, 16), Position = UDim2.new(1, -110, 0, 0), BackgroundTransparency = 1, Text = "транспорт: —", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, chatWrap))
		chatScroll = inst("ScrollingFrame", {Size = UDim2.new(1, 0, 1, -58), Position = UDim2.fromOffset(0, 18), BackgroundColor3 = C.bg2, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true, ScrollBarThickness = 3, ScrollBarImageColor3 = C.dim, ScrollBarImageTransparency = 0.35, VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.Never, ZIndex = 6}, chatWrap)
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, chatScroll)
		inst("UIStroke", {Color = C.line, Thickness = 1}, chatScroll)
		inst("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, chatScroll)
		inst("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, chatScroll)
		chatEmpty = regFont(inst("TextLabel", {Size = UDim2.new(1, -8, 0, 16), BackgroundTransparency = 1, Text = "тут будет чат", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 7}, chatScroll))
		regLang(chatEmpty, "тут будет чат")
		local chatInput = inst("Frame", {Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(0, 0, 1, -34), BackgroundTransparency = 1, ZIndex = 6}, chatWrap)
		chatBox = regFont(inst("TextBox", {Size = UDim2.new(1, -70, 1, 0), BackgroundColor3 = C.bg3, BorderSizePixel = 0, Text = "", PlaceholderText = "сообщение", PlaceholderColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.text, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, chatInput))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, chatBox)
		inst("UIStroke", {Color = C.line, Thickness = 1, Transparency = 0.5}, chatBox)
		inst("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}, chatBox)
		regPlaceholder(chatBox, "сообщение")
		local sendBtn = regFont(inst("TextButton", {Size = UDim2.fromOffset(62, 34), Position = UDim2.new(1, -62, 0, 0), BackgroundColor3 = C.acc, BorderSizePixel = 0, Text = "отправить", Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.text, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, chatInput))
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, sendBtn)
		regLang(sendBtn, "отправить")
		paint(function() sendBtn.BackgroundColor3 = C.acc end)
		local function doSend()
			local txt = chatBox.Text
			if txt:gsub("%s", "") == "" then return end
			chatBox.Text = ""
			chatSend(txt)
		end
		sendBtn.MouseButton1Click:Connect(doSend)
		chatBox.FocusLost:Connect(function(enter) if enter then doSend() end end)
		local listWrap = inst("Frame", {Size = UDim2.new(0, 144, 1, 0), Position = UDim2.new(1, -144, 0, 0), BackgroundTransparency = 1, ZIndex = 6}, chatPage)
		local listHead = regFont(inst("TextLabel", {Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "игроки", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6}, listWrap))
		regLang(listHead, "игроки")
		playerListScroll = inst("ScrollingFrame", {Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 18), BackgroundColor3 = C.bg2, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollingEnabled = true, ScrollBarThickness = 3, ScrollBarImageColor3 = C.dim, ScrollBarImageTransparency = 0.35, VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.Never, ZIndex = 6}, listWrap)
		inst("UICorner", {CornerRadius = UDim.new(0, 8)}, playerListScroll)
		inst("UIStroke", {Color = C.line, Thickness = 1}, playerListScroll)
		inst("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, playerListScroll)
		inst("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}, playerListScroll)
		local listFoot = regFont(inst("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -16), BackgroundTransparency = 1, Text = "w = есть визуалы", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, listWrap))
		regLang(listFoot, "w = есть визуалы")
	end

	local function hookChatted(p)
		bind(p.Chatted, function(txt)
			chatParse(txt, p.Name)
		end)
	end

	bind(TCS.MessageReceived, function(m)
		if m.TextSource then
			chatParse(m.Text, m.TextSource.Name)
		end
	end)
	pcall(function()
		local rs = game:GetService("ReplicatedStorage")
		local ev = rs:FindFirstChild("DefaultChatSystemChatEvents")
		local done = ev and ev:FindFirstChild("OnMessageDoneFiltering")
		if done then
			bind(done.OnClientEvent, function(data)
				if type(data) ~= "table" then return end
				local sp = data.Speaker
				local nm
				if type(sp) == "table" then nm = sp.DisplayName or sp.Name
				elseif type(sp) == "Instance" then nm = sp.Name
				elseif type(sp) == "string" then nm = sp end
				chatParse(data.MessageText, nm)
			end)
		end
	end)
	for _, p in ipairs(Players:GetPlayers()) do hookChatted(p) end
	bind(Players.PlayerAdded, hookChatted)

	bind(Players.PlayerAdded, function()
		task.defer(function()
			if not alive then return end
			if httpCall then netHi() else pcall(function() rawSend(CHAT_PREFIX .. " !hi") end) end
			pcall(refreshPlayerList)
		end)
	end)
	bind(Players.PlayerRemoving, function(p)
		scriptUsers[p.UserId] = nil
		task.defer(function() pcall(refreshPlayerList) end)
		task.delay(1.5, function()
			if #Players:GetPlayers() <= 1 then chatClear() end
		end)
	end)

	task.spawn(function()
		if transportLbl then transportLbl.Text = httpCall and "транспорт: сеть" or "транспорт: чат" end
		task.wait(1)
		if not alive then return end
		if httpCall then
			netPoll("30m")
			task.wait(0.5)
			if alive then netHi() end
		else
			pcall(function() rawSend(CHAT_PREFIX .. " !hi") end)
			task.wait(1)
			pcall(function() rawSend(CHAT_PREFIX .. " !sync") end)
		end
		local fails = 0
		while alive do
			task.wait(httpCall and 2.5 or 20)
			if not alive then break end
			scriptUsers[LP.UserId] = tick()
			if httpCall then
				local okp = netPoll(lastNet ~= "" and lastNet or "10m")
				if okp then
					fails = 0
				else
					fails = fails + 1
				end
				if fails >= 5 then
					httpCall = nil
					fails = 0
					if transportLbl then transportLbl.Text = "транспорт: чат" end
					pcall(function() rawSend(CHAT_PREFIX .. " !hi") end)
					pcall(function() rawSend(CHAT_PREFIX .. " !sync") end)
				end
			else
				pcall(function() rawSend(CHAT_PREFIX .. " !hi") end)
			end
		end
	end)

	task.spawn(function()
		while alive do
			task.wait(10)
			if not alive then break end
			scriptUsers[LP.UserId] = tick()
			if httpCall then netHi() end
		end
	end)

	task.spawn(function()
		task.wait(0.5)
		while alive do
			pcall(refreshPlayerList)
			task.wait(0.6)
		end
	end)

	refreshPlayerList()

	-- БИНДЫ
	W(keybind, slot(pKeys), "меню (откр/закр)", function() return cfg.ui.binds.menu end, function(v) cfg.ui.binds.menu = v end)
	W(keybind, slot(pKeys), "визуалы вкл/выкл", function() return cfg.ui.binds.visuals end, function(v) cfg.ui.binds.visuals = v end)
	W(keybind, slot(pKeys), "выгрузить скрипт", function() return cfg.ui.binds.unload end, function(v) cfg.ui.binds.unload = v end)
	W(button, slot(pKeys), "сбросить бинды", function()
		cfg.ui.binds.menu = "RightShift"
		cfg.ui.binds.visuals = "RightControl"
		cfg.ui.binds.unload = "End"
		rerenderAll()
		status("бинды сброшены")
	end)

	-- планировщик
	local tVis, tList, tFlat, tPrune = 0, 0, 0, 0
	bind(RS.Heartbeat, function(dt)
		if not visualsOn then return end
		dt = math.min(dt, 0.1)

		tVis = tVis + dt
		if tVis >= 0.05 then
			local step = tVis
			tVis = 0
			ensureFX()
			ensureWeather()
			local ok, err = pcall(stepVisuals, step)
			if not ok then log(err) end
		end

		if qi <= #queue then
			pcall(pump, 900, 0.008)
		end

		if colorPulse > 0 then
			pcall(pulseColors, dt)
		end

		tList = tList + dt
		if tList >= 3 then
			tList = 0
			if cfg.look.nameColors or nickText() ~= "" or tagText() ~= "" then
				local pl = findPlayerList()
				if pl then
					hookPlayerList(pl)
					enqueue(pl, 8000)
				end
				if nickText() ~= "" or tagText() ~= "" then
					pcall(learnAliases)
				end
			end
		end

		if flat.on then
			tFlat = tFlat + dt
			if tFlat >= 0.05 then
				tFlat = 0
				pcall(flatStep, 90)
			end
		end

		tPrune = tPrune + dt
		if tPrune >= 10 then
			tPrune = 0
			pcall(pruneTables)
		end
	end)

	bind(LP.CharacterAdded, function()
		task.wait(0.5)
		if not alive or not visualsOn then return end
		Bars.S.lastRescan = 0
		pcall(Bars.rescan, true)
		pcall(Bars.applyLook)
		ctx.dirty = true
		pcall(refreshNick)
		rerenderAll()
	end)

	show(1)
	applyMenuFont()
	applyTransparency()
	W(applyGameFont)
	ctx.dirty = true
	W(refreshNick)

	if cfg.ui.antiAfk ~= false then startAntiAfk() end

	if cfg.ui.autoLoad ~= false and cfg.ui.lastConfig and cfg.ui.lastConfig ~= "" then
		local data = loadConfigFile(cfg.ui.lastConfig)
		if data then
			applyLoadedConfig(data)
			status("конфиг загружен: " .. cfg.ui.lastConfig)
		end
	end

	status("wix visuals загружен")
end

local okk, errr = xpcall(main, function(e)
	return tostring(e) .. "\n" .. debug.traceback()
end)

if not okk then
	warn("[WIX] ошибка запуска:\n" .. tostring(errr))
	pcall(function()
		local pg = LP and LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local sg = Instance.new("ScreenGui")
		sg.Name = "WixVisualsError"
		sg.IgnoreGuiInset = true
		sg.DisplayOrder = 10000
		local fr = Instance.new("Frame")
		fr.Size = UDim2.fromOffset(560, 190)
		fr.Position = UDim2.fromOffset(20, 20)
		fr.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
		fr.Parent = sg
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(120, 60, 60)
		stroke.Parent = fr
		local tb = Instance.new("TextLabel")
		tb.Size = UDim2.fromScale(1, 1)
		tb.BackgroundTransparency = 1
		tb.TextWrapped = true
		tb.Font = Enum.Font.Code
		tb.TextSize = 12
		tb.TextColor3 = Color3.fromRGB(255, 145, 145)
		tb.TextXAlignment = Enum.TextXAlignment.Left
		tb.TextYAlignment = Enum.TextYAlignment.Top
		tb.Text = "WIX VISUALS: ошибка запуска\n\n" .. tostring(errr)
		tb.Parent = fr
		sg.Parent = pg
	end)
end
