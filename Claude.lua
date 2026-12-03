local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

math.randomseed(os.clock() * 1000000 % 2147483647)

-- ===== VERSÃO / ATUALIZAÇÃO =====
local VERSION = "1.2.0"
-- Link (raw) de um arquivo de texto que contém só o número da versão mais nova, ex: "1.2.0".
-- Deixe vazio para desativar a verificação.
local UPDATE_URL = ""

-- ===== RE-EXECUTAR: remove a instância antiga =====
local env = (getgenv and getgenv()) or _G
if env.ClaudeHubUnload then
	pcall(env.ClaudeHubUnload)
end

local unloaded = false
local conns = {}
local function track(c)
	table.insert(conns, c)
	return c
end

local PINK = Color3.fromRGB(255, 105, 180)
local LOGO_ID = 10149736886
local LOGO = "rbxassetid://" .. LOGO_ID

-- tempo da tela de carregamento: aleatório entre 10 e 40 segundos
local LOADING_MIN, LOADING_MAX = 10, 40
local LOADING_TIME = math.random(LOADING_MIN, LOADING_MAX)

-- ===== ARQUIVOS =====
local ROOT = "ClaudeHub"
local CFG_DIR = ROOT .. "/configs"
local LANG_FILE = ROOT .. "/lang.txt"
local AUTO_FILE = ROOT .. "/autoload.txt"

local function has(f) return type(f) == "function" end
local FS = {
	ok = has(writefile) and has(readfile) and has(isfile),
	folders = has(makefolder) and has(isfolder),
	list = has(listfiles),
	del = has(delfile),
}

local function ensureDirs()
	if not FS.folders then return end
	pcall(function()
		if not isfolder(ROOT) then makefolder(ROOT) end
		if not isfolder(CFG_DIR) then makefolder(CFG_DIR) end
	end)
end
ensureDirs()

local function readText(path)
	if not FS.ok then return nil end
	local ok, r = pcall(function()
		if isfile(path) then return readfile(path) end
		return nil
	end)
	if ok then return r end
	return nil
end

local function writeText(path, text)
	if not FS.ok then return false end
	ensureDirs()
	local ok = pcall(function() writefile(path, text) end)
	return ok
end

local function trim(s)
	return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- ===== IDIOMA =====
local LANG = (trim(readText(LANG_FILE)) == "pt") and "pt" or "en"

local PT = {
	-- tela de carregamento
	["Good morning"] = "Bom dia",
	["Good afternoon"] = "Boa tarde",
	["Good evening"] = "Boa noite",
	["Starting..."] = "Iniciando...",
	["Almost there..."] = "Quase lá...",
	["Warming up Rayfield..."] = "Aquecendo o Rayfield...",
	["Done!"] = "Pronto!",
	["All done, sweetie. Go have fun~"] = "Tudo pronto, docinho. Vai se divertir~",
	["Sounds"] = "Sons",
	["Images"] = "Imagens",
	["Record"] = "Recorde",
	["Players"] = "Jogadores",
	["Defaults"] = "Padrões",
	["sounds"] = "sons",
	["Save"] = "Salvar",
	["OK"] = "OK",
	["NO"] = "NÃO",
	["Aimlock"] = "Aimlock",
	["Visual / ESP"] = "Visual / ESP",
	["HP Display"] = "Exibir HP",
	["Kill Sounds"] = "Sons de Kill",
	["Multi Kill"] = "Multi Kill",
	["Streak HUD"] = "HUD de Sequência",
	["BunnyHop"] = "BunnyHop",
	["Crosshair"] = "Crosshair",
	["Interface"] = "Interface",
	-- abas
	["Custom"] = "Personalizar",
	["Others"] = "Outros",
	["Settings"] = "Ajustes",
	-- Aimlock
	["Main"] = "Principal",
	["Aimlock Keybind"] = "Atalho do Aimlock",
	["Aim Priority"] = "Prioridade da Mira",
	["Aim Target"] = "Alvo da Mira",
	["Smoothness"] = "Suavização",
	["Aim FOV"] = "Aim FOV",
	["FOV Size"] = "Tamanho do FOV",
	["FOV Color"] = "Cor do FOV",
	["FOV RGB"] = "FOV RGB",
	["Checks"] = "Verificações",
	["Wallcheck"] = "Wallcheck",
	["Teamcheck"] = "Teamcheck",
	-- Visual
	["Highlights"] = "Destaques",
	["Chams"] = "Chams",
	["Box"] = "Caixa",
	["Line"] = "Linha",
	["Tracers"] = "Traçadores",
	["FOV Arrows"] = "Setas de FOV",
	["HP"] = "HP",
	["HP Style"] = "Estilo do HP",
	["Color"] = "Cor",
	["ESP Color"] = "Cor do ESP",
	["ESP RGB"] = "ESP RGB",
	-- Custom
	["Crosshair Style"] = "Estilo do Crosshair",
	["Crosshair Size"] = "Tamanho do Crosshair",
	["Kill Sound"] = "Som de Kill",
	["Volume"] = "Volume",
	["Test Sound"] = "Testar Som",
	["Multi Kill (Double / Triple)"] = "Multi Kill (Double / Triple)",
	["Multi Kill Time"] = "Tempo do Multi Kill",
	["Kill Streak"] = "Sequência de Kills",
	["Kill Streak HUD"] = "HUD de Sequência",
	-- Others
	["BunnyHop Keybind"] = "Atalho do BunnyHop",
	["BunnyHop Style"] = "Estilo do BunnyHop",
	["BunnyHop Mode"] = "Modo do BunnyHop",
	["Call of Duty"] = "Call of Duty",
	["Speed Gain per Hop"] = "Ganho de Velocidade por Pulo",
	["Max Speed"] = "Velocidade Máxima",
	["Performance"] = "Desempenho",
	["FPS & Ping"] = "FPS e Ping",
	["Floating Icon"] = "Ícone Flutuante",
	["Fade Floating Icon"] = "Ícone Flutuante Transparente",
	-- Aimlock extra
	["Targets"] = "Alvos",
	["Ignore Friends"] = "Ignorar Amigos",
	["Ignored Players"] = "Jogadores Ignorados",
	["Update Player List"] = "Atualizar Lista",
	["Prediction"] = "Previsão",
	["Ping Prediction"] = "Previsão por Ping",
	["Prediction Strength"] = "Força da Previsão",
	["Player list updated: %d players, %d friends."] = "Lista atualizada: %d jogadores, %d amigos.",
	-- Visual extra
	["Name"] = "Nome",
	["Distance"] = "Distância",
	["Skeleton"] = "Esqueleto",
	["Camera"] = "Câmera",
	["Custom Camera FOV"] = "FOV da Câmera Personalizado",
	["Camera FOV"] = "FOV da Câmera",
	-- More
	["Fly Keybind"] = "Atalho do Fly",
	["Fly Speed"] = "Velocidade do Fly",
	["Speed"] = "Velocidade",
	["Speed Value"] = "Valor da Velocidade",
	["Movement"] = "Movimento",
	["Infinite Jump"] = "Pulo Infinito",
	["Misc"] = "Diversos",
	-- Servidor
	["Server Hop"] = "Trocar de Servidor",
	["Rejoin"] = "Reentrar",
	["Hopping to another server..."] = "Trocando de servidor...",
	["Rejoining..."] = "Reentrando...",
	["No other server found."] = "Nenhum outro servidor encontrado.",
	["Server Hop doesn't work in private servers."] = "Server Hop não funciona em servidor privado.",
	["Could not get the server list."] = "Não foi possível obter a lista de servidores.",
	-- Ajustes
	["Language"] = "Idioma",
	["Configs"] = "Configurações Salvas",
	["Config Name"] = "Nome da Configuração",
	["Type a name..."] = "Digite um nome...",
	["Save Config"] = "Salvar Configuração",
	["Saved Configs"] = "Configurações Salvas",
	["Load Config"] = "Carregar Configuração",
	["Delete Config"] = "Excluir Configuração",
	["Set as AutoLoad"] = "Definir como AutoLoad",
	["Clear AutoLoad"] = "Limpar AutoLoad",
	["AutoLoad"] = "AutoLoad",
	["none"] = "nenhuma",
	["Script"] = "Script",
	["Reset All Settings"] = "Resetar Tudo",
	["Unload Hub"] = "Descarregar Hub",
	["Check for Updates"] = "Verificar Atualizações",
	["Version"] = "Versão",
	-- notificações
	["Welcome, "] = "Bem-vindo, ",
	["Claude Hub loaded successfully. Enjoy!"] = "Claude Hub carregado com sucesso. Aproveite!",
	["Heads up"] = "Atenção",
	["Your executor has no Drawing API. Box, Line, Tracers and Arrows won't show, but Highlights, Chams and HP still work."] =
		"Seu executor não tem Drawing API. Caixa, Linha, Traçadores e Setas não vão aparecer, mas Destaques, Chams e HP continuam funcionando.",
	["Language saved! It will apply the next time the Hub loads."] = "Idioma salvo! Será aplicado na próxima vez que o Hub carregar.",
	["Could not save: your executor has no file support."] = "Não foi possível salvar: seu executor não tem suporte a arquivos.",
	["Type a config name first."] = "Digite o nome da configuração primeiro.",
	['Config "%s" saved!'] = 'Configuração "%s" salva!',
	["Select a config first."] = "Selecione uma configuração primeiro.",
	['Your config "%s" was loaded successfully!'] = 'Sua configuração "%s" foi carregada com sucesso!',
	['Could not load config "%s".'] = 'Não foi possível carregar a configuração "%s".',
	['Config "%s" deleted.'] = 'Configuração "%s" excluída.',
	['"%s" will load automatically next time.'] = '"%s" será carregada automaticamente da próxima vez.',
	["AutoLoad cleared."] = "AutoLoad removido.",
	['AutoLoad config "%s" was not found.'] = 'A configuração de AutoLoad "%s" não foi encontrada.',
	["All settings were reset to default."] = "Todas as configurações voltaram ao padrão.",
	["Update check is not set up. Put a link in UPDATE_URL at the top of the script."] =
		"A verificação de atualização não está configurada. Coloque um link em UPDATE_URL no topo do script.",
	["Could not check for updates."] = "Não foi possível verificar atualizações.",
	["Update available: v%s (you have v%s)."] = "Atualização disponível: v%s (você tem v%s).",
	["You are on the latest version."] = "Você está na versão mais recente.",
}

local function T(s, lang)
	if (lang or LANG) == "pt" then
		return PT[s] or s
	end
	return s
end

-- ===== SONS =====
local WELCOME_SOUNDS = {
	104820311651633,
	128178107375076,
	94572127759299,
	70980314860060,
	128073060018573,
}

local DOUBLE_KILL_SOUND = 937894293
local TRIPLE_KILL_SOUND = 6410923021

local KILL_ORDER = {
	"Girl Laugh",
	"Bark Fart",
	"Screaming Chicken",
	"Venci do Alan",
	"Senhor Farofa",
	"Chora Não",
	"Sei Lá",
	"Zelda Clock",
	"Risadas Gulosas",
	"Chama Outra Sombra Sukuna",
	"Olha o Beta",
	"Jacaré Vá Pra Casa!",
	"Nice Fight Boy",
}

local KILL_SOUNDS = {
	["Girl Laugh"] = 82719020266339,
	["Bark Fart"] = 70833715990270,
	["Screaming Chicken"] = 140505775566543,
	["Venci do Alan"] = 123187802093895,
	["Senhor Farofa"] = 78677856436480,
	["Chora Não"] = 118295983849392,
	["Sei Lá"] = 137887059021698,
	["Zelda Clock"] = 18908230491,
	["Risadas Gulosas"] = 139711563713822,
	["Chama Outra Sombra Sukuna"] = 124535869243566,
	["Olha o Beta"] = 135522917021560,
	["Jacaré Vá Pra Casa!"] = 102271362353212,
	["Nice Fight Boy"] = 91860169873689,
}

-- sons que começam depois de X segundos (pula o início do áudio)
local KILL_START = {
	["Bark Fart"] = 0.5,
	["Screaming Chicken"] = 0.5,
}

-- ===== DICAS DA TELA DE CARREGAMENTO (versão Mommy) =====
local TIPS_EN = {
	"Mommy is getting everything ready for you, sweetie~",
	"Tip: press Q to toggle Aimlock. Good kids use shortcuts~",
	"Drink some water, sweetie. Mommy worries about you.",
	"Tip: drag my little icon anywhere on the screen.",
	"Don't sit too close to the screen, okay? Mommy is watching~",
	"Tip: set Smoothness higher if you want to look more legit.",
	"Such a good player. Mommy is so proud of you!",
	"Tip: turn Aim FOV off for a full 360 lock.",
	"Take a break after a few matches, honey. Stretch a little~",
	"Tip: Multi Kill gets you Double and Triple sounds. Show off a little!",
	"Did you eat today? Mommy made you a snack, so don't skip meals.",
	"Tip: BunnyHop in Call of Duty style gains speed on every jump.",
	"Mommy believes in you. Go get them, champ!",
	"Tip: keep Wallcheck on so you only lock onto what you can see.",
	"Don't rage if you lose. Mommy still loves you~",
	"Tip: save your setup in the Settings tab and set it as AutoLoad.",
}

local TIPS_PT = {
	"A mamãe está deixando tudo pronto pra você, docinho~",
	"Dica: aperte Q para ligar/desligar o Aimlock. Crianças boazinhas usam atalhos~",
	"Beba um pouco de água, docinho. A mamãe se preocupa com você.",
	"Dica: arraste meu ícone pra qualquer lugar da tela.",
	"Não sente muito perto da tela, tá? A mamãe está de olho~",
	"Dica: aumente a Suavização se quiser parecer mais legítimo.",
	"Que jogador bom. A mamãe tem tanto orgulho de você!",
	"Dica: desligue o Aim FOV para travar a mira em 360°.",
	"Faça uma pausa depois de algumas partidas, querido. Se alongue um pouquinho~",
	"Dica: o Multi Kill toca os sons de Double e Triple. Se exiba um pouquinho!",
	"Você comeu hoje? A mamãe fez um lanchinho pra você, então não pule refeições.",
	"Dica: o BunnyHop estilo Call of Duty ganha velocidade a cada pulo.",
	"A mamãe acredita em você. Vai lá pegar eles, campeão!",
	"Dica: deixe o Wallcheck ligado pra só travar no que você consegue ver.",
	"Não fique com raiva se perder. A mamãe ainda te ama~",
	"Dica: salve seu setup na aba Ajustes e defina como AutoLoad.",
}

local STATUS_EN = {
	"Brushing Mommy's hair...",
	"Counting your headshots...",
	"Polishing the crosshair...",
	"Feeding the kill sounds...",
	"Tucking the bugs into bed...",
	"Asking Mommy for permission...",
	"Teaching the hearts to fall...",
	"Warming up the cookies...",
	"Tying the ribbon on the Hub...",
	"Putting on the cute outfit...",
}

local STATUS_PT = {
	"Penteando o cabelo da mamãe...",
	"Contando seus headshots...",
	"Polindo a mira...",
	"Alimentando os kill sounds...",
	"Colocando os bugs pra dormir...",
	"Pedindo permissão pra mamãe...",
	"Ensinando os corações a cair...",
	"Esquentando os biscoitos...",
	"Amarrando o laço no Hub...",
	"Vestindo a roupinha fofa...",
}

local LOADING_TIPS = (LANG == "pt") and TIPS_PT or TIPS_EN
local STATUS_LINES = (LANG == "pt") and STATUS_PT or STATUS_EN

-- ===== IMAGENS =====
local CROSSHAIRS = {
	["One Piece"]   = "rbxassetid://11759198682",
	["Heart"]       = "rbxassetid://11754490323",
	["Rinnegan"]    = "rbxassetid://11915618891",
	["Dragon Ball"] = "rbxassetid://11759192985",
	["Anime Girl"]  = "rbxassetid://7831350554",
}

local HEART = {
	full  = "rbxassetid://71982775577774",
	half  = "rbxassetid://112532643693600",
	empty = "rbxassetid://72490262317198",
}

-- ===== AIM TARGET (R6 e R15) =====
local PART_MAP = {
	Humanoid = {"HumanoidRootPart"},
	Head     = {"Head"},
	Torso    = {"UpperTorso", "Torso"},
	Arms     = {"LeftUpperArm", "RightUpperArm", "Left Arm", "Right Arm"},
	Legs     = {"LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg"},
}

-- ===== AUTOLOAD (lido cedo pra aparecer na tela de carregamento) =====
local function getAutoload()
	local n = trim(readText(AUTO_FILE))
	if n == "" then return nil end
	return n
end
local autoloadName = getAutoload()

-- ===== SOUND =====
local function playSound(id, volume, startAt)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. id
	s.Volume = volume or 1
	s.Parent = SoundService
	Debris:AddItem(s, 15)
	s.Ended:Connect(function() s:Destroy() end)

	if startAt and startAt > 0 then
		task.spawn(function()
			local t0 = tick()
			while not s.IsLoaded and s.Parent and tick() - t0 < 3 do
				task.wait()
			end
			if not s.Parent then return end
			s.TimePosition = startAt
			s:Play()
		end)
	else
		s:Play()
	end
end

local function randomWelcomeId()
	return WELCOME_SOUNDS[math.random(1, #WELCOME_SOUNDS)]
end

local function playWelcome(volume)
	playSound(randomWelcomeId(), volume or 1.5)
end

-- toca e ESPERA terminar
local function playSoundAndWait(id, volume)
	local s = Instance.new("Sound")
	s.SoundId = "rbxassetid://" .. id
	s.Volume = volume or 1
	s.Parent = SoundService

	local done = false
	s.Ended:Connect(function() done = true end)
	s:Play()

	local t0 = tick()
	while not done and tick() - t0 < 20 do
		if not s.IsLoaded and tick() - t0 > 3 then break end
		task.wait(0.05)
	end
	s:Destroy()
end

-- som do ícone: UM som por clique, SEM fila
local welcomeBusy = false
local function playWelcomeOnce(volume)
	if welcomeBusy then return end
	welcomeBusy = true
	task.spawn(function()
		playSoundAndWait(randomWelcomeId(), volume or 1)
		welcomeBusy = false
	end)
end

-- ===== PARENT DAS GUIS =====
local function guiParent()
	local ok, parent = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if ok and parent then return parent end
	return player:WaitForChild("PlayerGui")
end

-- ===== TELA DE CARREGAMENTO =====
local Rayfield
local rfFailed = false
local uiReady = false
local loadingDone = false
local loadGuiRef

task.spawn(function()
	local loadGui = Instance.new("ScreenGui")
	loadGui.Name = "ClaudeHubLoading"
	loadGui.ResetOnSpawn = false
	loadGui.IgnoreGuiInset = true
	loadGui.DisplayOrder = 1000000
	loadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local okP = pcall(function() loadGui.Parent = guiParent() end)
	if not okP or not loadGui.Parent then
		loadGui.Parent = player:WaitForChild("PlayerGui")
	end
	loadGuiRef = loadGui

	local root = Instance.new("CanvasGroup")
	root.Size = UDim2.new(1, 0, 1, 0)
	root.BackgroundColor3 = Color3.fromRGB(14, 10, 20)
	root.BorderSizePixel = 0
	root.Active = true
	root.Parent = loadGui

	-- ---------- FUNDO: CORAÇÕES CAINDO ----------
	local bgHearts = {}
	for i = 1, 18 do
		local h = Instance.new("TextLabel")
		h.BackgroundTransparency = 1
		h.Font = Enum.Font.SourceSansBold
		h.Text = "♥"
		h.TextColor3 = PINK
		h.TextSize = math.random(14, 30)
		h.TextTransparency = 0.55 + math.random() * 0.3
		h.Size = UDim2.new(0, 30, 0, 30)
		h.ZIndex = 1
		h.Parent = root
		bgHearts[i] = {
			obj = h,
			x = math.random(),
			y = math.random(),
			speed = 0.05 + math.random() * 0.08,
			phase = math.random() * 6.28,
			sway = 0.01 + math.random() * 0.015,
		}
	end

	-- ---------- COLUNA ESQUERDA ----------
	local left = Instance.new("Frame")
	left.AnchorPoint = Vector2.new(0.5, 0.5)
	left.Position = UDim2.new(0.27, 0, 0.46, 0)
	left.Size = UDim2.new(0, 300, 0, 270)
	left.BackgroundTransparency = 1
	left.ZIndex = 2
	left.Parent = root

	local hour = tonumber(os.date("%H")) or 12
	local greetKey = hour < 12 and "Good morning" or (hour < 18 and "Good afternoon" or "Good evening")
	local greeting = Instance.new("TextLabel")
	greeting.Size = UDim2.new(1, 0, 0, 22)
	greeting.BackgroundTransparency = 1
	greeting.Font = Enum.Font.GothamMedium
	greeting.TextSize = 16
	greeting.TextColor3 = Color3.new(1, 1, 1)
	greeting.Text = T(greetKey) .. ", " .. player.DisplayName .. "~"
	greeting.Parent = left

	local logoFrame = Instance.new("Frame")
	logoFrame.AnchorPoint = Vector2.new(0.5, 0)
	logoFrame.Position = UDim2.new(0.5, 0, 0, 34)
	logoFrame.Size = UDim2.new(0, 104, 0, 104)
	logoFrame.BackgroundTransparency = 1
	logoFrame.Parent = left

	local glow = Instance.new("Frame")
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0.5, 0)
	glow.Size = UDim2.new(1.35, 0, 1.35, 0)
	glow.BackgroundColor3 = PINK
	glow.BackgroundTransparency = 0.8
	glow.BorderSizePixel = 0
	glow.Parent = logoFrame
	Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)

	local logo = Instance.new("ImageLabel")
	logo.AnchorPoint = Vector2.new(0.5, 0.5)
	logo.Position = UDim2.new(0.5, 0, 0.5, 0)
	logo.Size = UDim2.new(1, 0, 1, 0)
	logo.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
	logo.Image = LOGO
	logo.ScaleType = Enum.ScaleType.Fit
	logo.Parent = logoFrame
	Instance.new("UICorner", logo).CornerRadius = UDim.new(1, 0)
	local logoStroke = Instance.new("UIStroke", logo)
	logoStroke.Color = PINK
	logoStroke.Thickness = 3

	local title = Instance.new("TextLabel")
	title.Position = UDim2.new(0, 0, 0, 148)
	title.Size = UDim2.new(1, 0, 0, 28)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 24
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Text = "Claude Hub"
	title.Parent = left

	local status = Instance.new("TextLabel")
	status.Position = UDim2.new(0, 0, 0, 178)
	status.Size = UDim2.new(1, 0, 0, 18)
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.GothamMedium
	status.TextSize = 14
	status.TextColor3 = PINK
	status.Text = T("Starting...")
	status.Parent = left

	local barBg = Instance.new("Frame")
	barBg.AnchorPoint = Vector2.new(0.5, 0)
	barBg.Position = UDim2.new(0.5, 0, 0, 206)
	barBg.Size = UDim2.new(0, 240, 0, 8)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 32, 50)
	barBg.BorderSizePixel = 0
	barBg.Parent = left
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = PINK
	barFill.BorderSizePixel = 0
	barFill.ClipsDescendants = true
	barFill.Parent = barBg
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(0, 36, 1, 0)
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BackgroundTransparency = 0.65
	shine.BorderSizePixel = 0
	shine.Parent = barFill

	local tipHeart = Instance.new("TextLabel")
	tipHeart.AnchorPoint = Vector2.new(0.5, 0.5)
	tipHeart.Position = UDim2.new(0, 0, 0.5, 0)
	tipHeart.Size = UDim2.new(0, 22, 0, 22)
	tipHeart.BackgroundTransparency = 1
	tipHeart.Font = Enum.Font.SourceSansBold
	tipHeart.Text = "♥"
	tipHeart.TextSize = 22
	tipHeart.TextColor3 = Color3.fromRGB(255, 200, 225)
	tipHeart.ZIndex = 3
	tipHeart.Parent = barBg

	local percent = Instance.new("TextLabel")
	percent.Position = UDim2.new(0, 0, 0, 220)
	percent.Size = UDim2.new(1, 0, 0, 16)
	percent.BackgroundTransparency = 1
	percent.Font = Enum.Font.GothamMedium
	percent.TextSize = 12
	percent.TextColor3 = Color3.fromRGB(190, 170, 195)
	percent.Text = "0%"
	percent.Parent = left

	-- ---------- COLUNA DIREITA ----------
	local right = Instance.new("Frame")
	right.AnchorPoint = Vector2.new(0.5, 0.5)
	right.Position = UDim2.new(0.73, 0, 0.46, 0)
	right.Size = UDim2.new(0, 300, 0, 270)
	right.BackgroundTransparency = 1
	right.ZIndex = 2
	right.Parent = root

	local function makeInfo(y, h)
		local l = Instance.new("TextLabel")
		l.Position = UDim2.new(0, 0, 0, y)
		l.Size = UDim2.new(1, 0, 0, h)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamMedium
		l.TextSize = 13
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.TextColor3 = Color3.fromRGB(235, 215, 235)
		l.Parent = right
		return l
	end

	local counters = makeInfo(0, 18)

	local checkFrame = Instance.new("Frame")
	checkFrame.Position = UDim2.new(0, 0, 0, 24)
	checkFrame.Size = UDim2.new(1, 0, 0, 100)
	checkFrame.BackgroundTransparency = 1
	checkFrame.Parent = right
	local grid = Instance.new("UIGridLayout", checkFrame)
	grid.CellSize = UDim2.new(0, 146, 0, 20)
	grid.CellPadding = UDim2.new(0, 6, 0, 0)
	grid.SortOrder = Enum.SortOrder.LayoutOrder

	local checkNames = {
		"Aimlock", "Visual / ESP", "HP Display", "Kill Sounds", "Multi Kill",
		"Streak HUD", "BunnyHop", "Crosshair", "Interface",
	}
	local checkItems = {}
	for i, name in ipairs(checkNames) do
		local l = Instance.new("TextLabel")
		l.LayoutOrder = i
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.SourceSansSemibold
		l.TextSize = 16
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = Color3.fromRGB(150, 135, 160)
		l.Text = "○ " .. T(name)
		l.Parent = checkFrame
		checkItems[i] = {label = l, name = T(name), done = false}
	end

	local drawOk = pcall(function() return Drawing.new end)
	local saveOk = (type(writefile) == "function") and (type(readfile) == "function")
	local guiOk = (type(gethui) == "function")
	local function yn(v) return v and T("OK") or T("NO") end
	local execLabel = makeInfo(132, 18)
	execLabel.Text = "Drawing: " .. yn(drawOk) .. "  •  " .. T("Save") .. ": " .. yn(saveOk) .. "  •  GUI: " .. yn(guiOk)
	execLabel.TextColor3 = (drawOk and saveOk and guiOk) and PINK or Color3.fromRGB(255, 190, 120)

	local recordPreview = 0
	pcall(function()
		if isfile and isfile("ClaudeHub_best.txt") then
			recordPreview = tonumber(readfile("ClaudeHub_best.txt")) or 0
		end
	end)
	local statsLabel = makeInfo(154, 18)

	local configLabel = makeInfo(176, 52)
	configLabel.Text = T("Defaults") .. ": Wallcheck ON  •  HP ON  •  " .. T("Kill Sound") .. ": " .. #KILL_ORDER .. " " .. T("sounds")
		.. "\nAutoLoad: " .. (autoloadName or T("none"))
	configLabel.TextColor3 = Color3.fromRGB(190, 170, 195)

	-- ---------- DICAS (embaixo) ----------
	local tipLabel = Instance.new("TextLabel")
	tipLabel.AnchorPoint = Vector2.new(0.5, 1)
	tipLabel.Position = UDim2.new(0.5, 0, 1, -14)
	tipLabel.Size = UDim2.new(0, 520, 0, 34)
	tipLabel.BackgroundTransparency = 1
	tipLabel.Font = Enum.Font.GothamMedium
	tipLabel.TextSize = 14
	tipLabel.TextWrapped = true
	tipLabel.TextColor3 = Color3.fromRGB(235, 215, 235)
	tipLabel.TextTransparency = 1
	tipLabel.Text = ""
	tipLabel.ZIndex = 2
	tipLabel.Parent = root

	local showingTips = true

	local function shuffled(n)
		local order = {}
		for i = 1, n do order[i] = i end
		for i = n, 2, -1 do
			local j = math.random(1, i)
			order[i], order[j] = order[j], order[i]
		end
		return order
	end

	task.spawn(function()
		local order = shuffled(#LOADING_TIPS)
		local idx = 1
		while showingTips and loadGui.Parent do
			tipLabel.Text = LOADING_TIPS[order[idx]]
			TweenService:Create(tipLabel, TweenInfo.new(0.35), {TextTransparency = 0}):Play()
			task.wait(2.5)
			if not showingTips then break end
			TweenService:Create(tipLabel, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
			task.wait(0.4)
			idx = idx % #order + 1
		end
	end)

	task.spawn(function()
		local order = shuffled(#STATUS_LINES)
		local idx = 1
		while showingTips and loadGui.Parent do
			status.Text = STATUS_LINES[order[idx]]
			idx = idx % #order + 1
			task.wait(1.3)
		end
	end)

	-- ---------- PRÉ-CARREGAMENTO (áudio baixo) ----------
	local soundsTotal, soundsLoaded = 0, 0
	local imagesTotal, imagesLoaded = 0, 0
	local preloaded = false

	task.spawn(function()
		local ids, seen = {}, {}
		local function add(id)
			if not seen[id] then
				seen[id] = true
				table.insert(ids, id)
			end
		end
		for _, id in ipairs(WELCOME_SOUNDS) do add(id) end
		for _, id in pairs(KILL_SOUNDS) do add(id) end
		add(DOUBLE_KILL_SOUND)
		add(TRIPLE_KILL_SOUND)

		local sounds = {}
		for _, id in ipairs(ids) do
			local s = Instance.new("Sound")
			s.SoundId = "rbxassetid://" .. id
			s.Volume = 0.02
			s.Parent = SoundService
			table.insert(sounds, s)
		end

		local images = {LOGO}
		for _, v in pairs(CROSSHAIRS) do table.insert(images, v) end
		for _, v in pairs(HEART) do table.insert(images, v) end

		soundsTotal = #sounds
		imagesTotal = #images

		pcall(function()
			ContentProvider:PreloadAsync(images, function()
				imagesLoaded = math.min(imagesLoaded + 1, imagesTotal)
			end)
		end)
		imagesLoaded = imagesTotal

		pcall(function()
			ContentProvider:PreloadAsync(sounds, function()
				soundsLoaded = math.min(soundsLoaded + 1, soundsTotal)
			end)
		end)
		soundsLoaded = soundsTotal

		for _, s in ipairs(sounds) do
			pcall(function() s:Play() end)
			task.wait(0.12)
			pcall(function() s:Stop() end)
			s:Destroy()
		end

		preloaded = true
	end)

	-- ---------- ANIMAÇÃO POR FRAME ----------
	local t0 = tick()
	local finished = false
	local spin = RunService.RenderStepped:Connect(function(dt)
		local now = tick()
		local elapsed = now - t0

		logo.Rotation = (logo.Rotation + dt * 220) % 360
		glow.BackgroundTransparency = 0.78 + math.sin(now * 3) * 0.1

		local p = finished and 1 or math.clamp(elapsed / LOADING_TIME, 0, 0.97)
		barFill.Size = UDim2.new(p, 0, 1, 0)
		tipHeart.Position = UDim2.new(p, 0, 0.5, 0)
		shine.Position = UDim2.new(0, ((now * 180) % 300) - 40, 0, 0)
		percent.Text = math.floor(p * 100) .. "%"

		for _, h in ipairs(bgHearts) do
			h.y += h.speed * dt
			if h.y > 1.08 then
				h.y = -0.08
				h.x = math.random()
			end
			h.obj.Position = UDim2.new(h.x + math.sin(now * 1.5 + h.phase) * h.sway, 0, h.y, 0)
		end

		counters.Text = T("Sounds") .. " " .. soundsLoaded .. "/" .. soundsTotal .. "  •  " .. T("Images") .. " " .. imagesLoaded .. "/" .. imagesTotal
		statsLabel.Text = T("Record") .. ": " .. recordPreview .. "  •  " .. T("Players") .. ": " .. #Players:GetPlayers()

		for i, it in ipairs(checkItems) do
			if not it.done then
				local ready
				if i < #checkItems then
					ready = elapsed >= (i / #checkItems) * LOADING_TIME * 0.75
				else
					ready = uiReady and elapsed >= LOADING_TIME * 0.8
				end
				if ready then
					it.done = true
					it.label.Text = "✔ " .. it.name
					it.label.TextColor3 = PINK
				end
			end
		end
	end)

	while (tick() - t0 < LOADING_TIME) or ((not preloaded or not uiReady) and tick() - t0 < LOADING_TIME + 25) do
		task.wait(0.1)
		if tick() - t0 > LOADING_TIME and not (preloaded and uiReady) then
			showingTips = false
			status.Text = T("Almost there...")
		end
	end

	showingTips = false

	if Rayfield then
		status.Text = T("Warming up Rayfield...")
		pcall(function() Rayfield:SetVisibility(false) end)
		task.wait(0.35)
		pcall(function() Rayfield:SetVisibility(true) end)
		task.wait(0.35)
	end

	finished = true
	status.Text = T("Done!")
	tipLabel.Text = T("All done, sweetie. Go have fun~")
	tipLabel.TextTransparency = 0
	task.wait(0.5)

	playWelcome(1.5)
	TweenService:Create(logo, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Size = UDim2.new(2.6, 0, 2.6, 0),
	}):Play()
	TweenService:Create(glow, TweenInfo.new(0.55), {
		Size = UDim2.new(4, 0, 4, 0),
		BackgroundTransparency = 1,
	}):Play()
	TweenService:Create(root, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.15), {
		GroupTransparency = 1,
	}):Play()
	task.wait(0.75)

	spin:Disconnect()
	loadGui:Destroy()
	loadingDone = true
end)

-- carrega o Rayfield sem travar a animação da tela de carregamento
task.spawn(function()
	local ok, res = pcall(function()
		return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
	end)
	if ok and res then
		Rayfield = res
	else
		rfFailed = true
		warn("Claude Hub: could not load Rayfield")
	end
end)

while not Rayfield and not rfFailed do
	task.wait(0.05)
end
if not Rayfield then return end

-- ===== SETTINGS (padrão) =====
local Settings = {
	Aimlock = false,
	Priority = "Default",
	Smoothness = 0,
	UseFOV = false,
	FOV = 200,
	WallCheck = true,
	TeamCheck = false,
	TargetPart = "Head",
	FovColor = PINK,
	FovRGB = false,

	ESP = false,
	Highlights = false,
	Chams = false,
	Box = false,
	Line = false,
	Tracers = false,
	Arrows = false,
	ESPColor = PINK,
	ESPRGB = false,

	HP = true,
	HPText = true,
	HPHearts = false,

	Crosshair = false,
	CrosshairStyle = "One Piece",
	CrosshairSize = 30,

	KillSound = true,
	KillSoundSelected = table.clone(KILL_ORDER),
	KillSoundVolume = 1,

	MultiKill = false,
	MultiWindow = 5,
	StreakHUD = false,

	Bhop = false,
	BhopStyle = "Call of Duty",
	BhopMode = "Auto",
	BhopGain = 2,
	BhopMax = 40,

	IconFade = true,
	PerfHUD = false,

	IgnoreFriends = false,
	IgnoreList = {},
	Prediction = false,
	PredStrength = 1,

	ESPName = false,
	ESPDistance = false,
	Skeleton = false,
	CamFOVOn = false,
	CamFOV = 70,

	Fly = false,
	FlySpeed = 60,
	SpeedOn = false,
	SpeedVal = 32,
	InfJump = false,
	Noclip = false,
	AntiAFK = false,
}

local function rainbow()
	return Color3.fromHSV((tick() % 5) / 5, 1, 1)
end

local function pickKillSound()
	local pool = {}
	for _, name in ipairs(Settings.KillSoundSelected) do
		if KILL_SOUNDS[name] then
			table.insert(pool, name)
		end
	end
	if #pool == 0 then return nil end
	local name = pool[math.random(1, #pool)]
	return KILL_SOUNDS[name], KILL_START[name]
end

-- ===== FOV CIRCLE =====
local gui = Instance.new("ScreenGui")
gui.Name = "ClaudeHubFOV"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.new(0, Settings.FOV * 2, 0, Settings.FOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = gui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color = PINK
fovStroke.Thickness = 1.5

local function updateCircle()
	fovCircle.Visible = Settings.Aimlock and Settings.UseFOV
end

-- ===== CROSSHAIR (por cima de tudo) =====
local crossGui = Instance.new("ScreenGui")
crossGui.Name = "ClaudeHubCrosshairGui"
crossGui.ResetOnSpawn = false
crossGui.IgnoreGuiInset = true
crossGui.DisplayOrder = 10000
crossGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
local okParent = pcall(function() crossGui.Parent = guiParent() end)
if not okParent or not crossGui.Parent then
	crossGui.Parent = player:WaitForChild("PlayerGui")
end

local crosshair = Instance.new("ImageLabel")
crosshair.Name = "ClaudeHubCrosshair"
crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Position = UDim2.new(0.5, 0, 0.5, 0)
crosshair.BackgroundTransparency = 1
crosshair.ScaleType = Enum.ScaleType.Fit
crosshair.ZIndex = 100
crosshair.Visible = false
crosshair.Image = CROSSHAIRS[Settings.CrosshairStyle]
crosshair.Size = UDim2.new(0, Settings.CrosshairSize, 0, Settings.CrosshairSize)
crosshair.Parent = crossGui

local function updateCrosshair()
	crosshair.Image = CROSSHAIRS[Settings.CrosshairStyle] or ""
	crosshair.Size = UDim2.new(0, Settings.CrosshairSize, 0, Settings.CrosshairSize)
	crosshair.Visible = Settings.Crosshair
end

-- ===== FPS E PING (HUD no topo, centralizado) =====
local perfFrame = Instance.new("Frame")
perfFrame.Name = "ClaudeHubPerf"
perfFrame.AnchorPoint = Vector2.new(0.5, 0)
perfFrame.Position = UDim2.new(0.5, 0, 0, 8)
perfFrame.Size = UDim2.new(0, 170, 0, 26)
perfFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
perfFrame.BackgroundTransparency = 0.25
perfFrame.BorderSizePixel = 0
perfFrame.Visible = false
perfFrame.Parent = crossGui
Instance.new("UICorner", perfFrame).CornerRadius = UDim.new(0, 10)
local perfStroke = Instance.new("UIStroke", perfFrame)
perfStroke.Color = PINK
perfStroke.Thickness = 1.2

local perfLabel = Instance.new("TextLabel")
perfLabel.BackgroundTransparency = 1
perfLabel.Size = UDim2.new(1, 0, 1, 0)
perfLabel.Font = Enum.Font.GothamBold
perfLabel.TextSize = 13
perfLabel.RichText = true
perfLabel.TextColor3 = Color3.new(1, 1, 1)
perfLabel.Text = "FPS --  Ping -- ms"
perfLabel.Parent = perfFrame

local function getPing()
	local ok, v = pcall(function()
		return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and v then return math.floor(v + 0.5) end
	local ok2, p = pcall(function() return player:GetNetworkPing() end)
	if ok2 and p then return math.floor(p * 2000 + 0.5) end
	return 0
end

local cachedPing = 0
local lastFps = 0
local function updatePerf()
	perfFrame.Visible = Settings.PerfHUD
	if not Settings.PerfHUD then return end
	local ping = getPing()
	local fc = lastFps >= 50 and "90,255,140" or (lastFps >= 30 and "255,210,90" or "255,100,100")
	local pc = ping <= 80 and "90,255,140" or (ping <= 150 and "255,210,90" or "255,100,100")
	perfLabel.Text = string.format('<font color="rgb(%s)">FPS %d</font>   <font color="rgb(%s)">Ping %d ms</font>', fc, lastFps, pc, ping)
end

do
	local frames, acc = 0, 0
	track(RunService.RenderStepped:Connect(function(dt)
		frames += 1
		acc += dt
		if acc >= 0.5 then
			lastFps = math.floor(frames / acc + 0.5)
			frames, acc = 0, 0
			cachedPing = getPing()
			if Settings.PerfHUD then updatePerf() end
		end
	end))
end

-- ===== ESTADO DAS KILLS =====
local BEST_FILE = "ClaudeHub_best.txt"
local streak = 0
local best = 0
local serverBest = 0
local multiCount = 0
local lastKillTime = 0
local lastKillReg = 0
local lockedHum = nil
local lockedPlr = nil

pcall(function()
	if isfile and isfile(BEST_FILE) then
		best = tonumber(readfile(BEST_FILE)) or 0
	end
end)

local function saveBest()
	pcall(function()
		if writefile then writefile(BEST_FILE, tostring(best)) end
	end)
end

-- ===== KILL STREAK HUD (canto superior direito) =====
local hud = Instance.new("Frame")
hud.Name = "ClaudeHubStreak"
hud.AnchorPoint = Vector2.new(1, 0)
hud.Position = UDim2.new(1, -12, 0, 12)
hud.Size = UDim2.new(0, 92, 0, 80)
hud.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
hud.BackgroundTransparency = 0.25
hud.BorderSizePixel = 0
hud.Visible = false
hud.Parent = crossGui
Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 12)
local hudStroke = Instance.new("UIStroke", hud)
hudStroke.Color = PINK
hudStroke.Thickness = 1.5

local function makeHudLabel(y, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.new(0, 12, 0, y)
	l.Size = UDim2.new(1, -24, 0, 22)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 17
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = color
	l.Parent = hud
	return l
end

local streakLabel = makeHudLabel(5, Color3.new(1, 1, 1))
local bestLabel = makeHudLabel(28, PINK)
local serverLabel = makeHudLabel(51, Color3.fromRGB(255, 200, 80))

local function updateHUD()
	streakLabel.Text = "K: " .. streak
	bestLabel.Text = "R: " .. best
	serverLabel.Text = "S: " .. serverBest
	hud.Visible = Settings.StreakHUD
end
updateHUD()

-- ===== BLOQUEIOS (Lobby / morto) =====
local function inLobby(p)
	local t = p and p.Team
	return t ~= nil and string.find(string.lower(t.Name), "lobby") ~= nil
end

local function iAmDead()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return (not hum) or hum.Health <= 0
end

local function killBlocked(victim)
	if iAmDead() then return true end
	if inLobby(player) then return true end
	if victim and inLobby(victim) then return true end
	return false
end

local function hookSelf(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	hum.Died:Connect(function()
		streak = 0
		multiCount = 0
		updateHUD()
	end)
end
if player.Character then task.spawn(hookSelf, player.Character) end
track(player.CharacterAdded:Connect(hookSelf))

-- ===== REGISTRO DE KILL =====
local function registerKill(victim)
	if killBlocked(victim) then return end

	local now = tick()
	if now - lastKillReg < 0.4 then return end
	lastKillReg = now

	streak += 1
	if streak > serverBest then serverBest = streak end
	if streak > best then
		best = streak
		saveBest()
	end
	updateHUD()

	if Settings.MultiKill then
		if multiCount >= 1 and (now - lastKillTime) <= Settings.MultiWindow then
			multiCount += 1
		else
			multiCount = 1
		end
		lastKillTime = now

		if multiCount == 2 then
			playSound(DOUBLE_KILL_SOUND, Settings.KillSoundVolume)
			return
		elseif multiCount >= 3 then
			playSound(TRIPLE_KILL_SOUND, Settings.KillSoundVolume)
			return
		end
	end

	if Settings.KillSound then
		local id, startAt = pickKillSound()
		if id then playSound(id, Settings.KillSoundVolume, startAt) end
	end
end

local function checkLockEnd()
	local hum, plr = lockedHum, lockedPlr
	lockedHum, lockedPlr = nil, nil
	if hum and hum.Health <= 0 then
		registerKill(plr)
	end
end

-- ===== AIMLOCK LOGIC =====
local currentTarget = nil
local visibleSince = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local frontParams = RaycastParams.new()
frontParams.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(part)
	if not Settings.WallCheck then return true end
	rayParams.FilterDescendantsInstances = {player.Character, part.Parent}
	local origin = camera.CFrame.Position
	return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local function score(part)
	if Settings.UseFOV then
		local pos, onScreen = camera:WorldToViewportPoint(part.Position)
		if not onScreen or pos.Z < 0 then return nil end
		local vp = camera.ViewportSize
		local d = (Vector2.new(pos.X, pos.Y) - Vector2.new(vp.X / 2, vp.Y / 2)).Magnitude
		if d > Settings.FOV then return nil end
		return d
	else
		local dir = (part.Position - camera.CFrame.Position).Unit
		return math.deg(math.acos(math.clamp(camera.CFrame.LookVector:Dot(dir), -1, 1)))
	end
end

local function inRange(part)
	if Settings.UseFOV then return score(part) ~= nil end
	return true
end

local function angleTo(part)
	local dir = (part.Position - camera.CFrame.Position).Unit
	return math.deg(math.acos(math.clamp(camera.CFrame.LookVector:Dot(dir), -1, 1)))
end

local function resolvePart(char)
	local names = PART_MAP[Settings.TargetPart] or PART_MAP.Head
	local camPos, look = camera.CFrame.Position, camera.CFrame.LookVector
	local bestPart, bestDot = nil, -2
	for _, n in ipairs(names) do
		local part = char:FindFirstChild(n)
		if part and part:IsA("BasePart") then
			local dir = part.Position - camPos
			local dot = dir.Magnitude > 0 and look:Dot(dir.Unit) or 1
			if dot > bestDot then
				bestDot, bestPart = dot, part
			end
		end
	end
	return bestPart
end

-- ===== IGNORAR AMIGOS / JOGADORES =====
local friendCache = {}

local function checkFriend(p)
	task.spawn(function()
		local ok, res = pcall(function() return player:IsFriendsWith(p.UserId) end)
		friendCache[p.UserId] = (ok and res) and true or false
	end)
end

local function refreshFriends()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then checkFriend(p) end
	end
end

local function isIgnored(p)
	if Settings.IgnoreList[p.Name] then return true end
	if Settings.IgnoreFriends and friendCache[p.UserId] then return true end
	return false
end

track(Players.PlayerAdded:Connect(checkFriend))
refreshFriends()

local function validTarget(p)
	if p == player or not p.Character then return nil end
	if isIgnored(p) then return nil end
	if Settings.TeamCheck and player.Team ~= nil and p.Team == player.Team then return nil end
	local hum = p.Character:FindFirstChildOfClass("Humanoid")
	local part = resolvePart(p.Character)
	if hum and hum.Health > 0 and part then return part end
	return nil
end

local function getDefault()
	if currentTarget and currentTarget.Parent then
		local p = Players:GetPlayerFromCharacter(currentTarget.Parent)
		local part = p and validTarget(p)
		if part and isVisible(part) then
			if not Settings.UseFOV or score(part) then
				currentTarget = part
				return part
			end
		end
	end

	local closest, bestScore = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local part = validTarget(p)
		if part then
			local s = score(part)
			if s and s < bestScore and isVisible(part) then
				bestScore, closest = s, part
			end
		end
	end
	currentTarget = closest
	return closest
end

local function getClosest()
	local origin = camera.CFrame.Position
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then origin = hrp.Position end

	local closest, bestD = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local part = validTarget(p)
		if part and inRange(part) and isVisible(part) then
			local d = (part.Position - origin).Magnitude
			if d < bestD then bestD, closest = d, part end
		end
	end
	currentTarget = closest
	return closest
end

local function getRayTarget()
	local origin, look = camera.CFrame.Position, camera.CFrame.LookVector
	frontParams.FilterDescendantsInstances = player.Character and {player.Character} or {}
	local hit = workspace:Raycast(origin, look * 2000, frontParams)
	local hitModel = hit and hit.Instance:FindFirstAncestorOfClass("Model")
	local hitPlayer = hitModel and Players:GetPlayerFromCharacter(hitModel)

	local closest, bestKey = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local part = validTarget(p)
		if part and inRange(part) and isVisible(part) then
			local key
			if p == hitPlayer then
				key = -1
			else
				local v = part.Position - origin
				local along = v:Dot(look)
				if along > 0 then
					key = (v - look * along).Magnitude
				else
					key = 1e5 + v.Magnitude
				end
			end
			if key < bestKey then bestKey, closest = key, part end
		end
	end
	currentTarget = closest
	return closest
end

local function focusVisible(part)
	local pos, onScreen = camera:WorldToViewportPoint(part.Position)
	if not (onScreen and pos.Z > 0) then return false end
	if Settings.UseFOV and score(part) == nil then return false end
	return isVisible(part)
end

local function getFocus()
	local now = tick()
	local candidates = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local part = validTarget(p)
		if part and focusVisible(part) then
			visibleSince[p] = visibleSince[p] or now
			candidates[p] = part
		else
			visibleSince[p] = nil
		end
	end

	if currentTarget and currentTarget.Parent then
		local p = Players:GetPlayerFromCharacter(currentTarget.Parent)
		if p and candidates[p] then
			currentTarget = candidates[p]
			return currentTarget
		end
	end

	local pickPart, pickKey = nil, math.huge
	for p, part in pairs(candidates) do
		local key = visibleSince[p] + angleTo(part) * 1e-5
		if key < pickKey then pickKey, pickPart = key, part end
	end
	currentTarget = pickPart
	return pickPart
end

local function getTarget()
	local mode = Settings.Priority
	if mode == "Closest" then return getClosest()
	elseif mode == "Raycast" then return getRayTarget()
	elseif mode == "Focus" then return getFocus()
	end
	return getDefault()
end

-- posição prevista: desloca a mira pra onde o alvo vai estar (ping + velocidade)
local function predictedPos(part)
	local pos = part.Position
	if not Settings.Prediction then return pos end
	local root = part.Parent and part.Parent:FindFirstChild("HumanoidRootPart")
	if not root then return pos end
	local v = root.AssemblyLinearVelocity
	local t = math.clamp((cachedPing / 1000) * Settings.PredStrength, 0, 0.5)
	return pos + Vector3.new(v.X, v.Y * 0.4, v.Z) * t
end

RunService:BindToRenderStep("ClaudeHubAim", Enum.RenderPriority.Camera.Value + 1, function()
	fovStroke.Color = Settings.FovRGB and rainbow() or Settings.FovColor

	if not Settings.Aimlock then return end
	camera = workspace.CurrentCamera
	local target = getTarget()
	local newHum = target and target.Parent and target.Parent:FindFirstChildOfClass("Humanoid") or nil
	local newPlr = target and target.Parent and Players:GetPlayerFromCharacter(target.Parent) or nil

	if lockedHum and lockedHum ~= newHum then
		checkLockEnd()
	end
	lockedHum, lockedPlr = newHum, newPlr

	if target then
		local alpha = math.clamp(1 - Settings.Smoothness, 0.03, 1)
		local goal = CFrame.new(camera.CFrame.Position, predictedPos(target))
		camera.CFrame = camera.CFrame:Lerp(goal, alpha)
	end
end)

-- ===== MOVIMENTO: FLY / SPEED / NOCLIP / PULO INFINITO / ANTI-AFK / FOV DA CÂMERA =====
local flyBV, flyBG
local flyKeys = {up = false, down = false}
local origWalkSpeed = nil
local noclipOrig = {}

-- botões ▲ ▼ na tela (celular) enquanto o Fly está ligado
local flyGui = Instance.new("Frame")
flyGui.Name = "ClaudeHubFlyButtons"
flyGui.AnchorPoint = Vector2.new(1, 0.5)
flyGui.Position = UDim2.new(1, -16, 0.5, 0)
flyGui.Size = UDim2.new(0, 56, 0, 124)
flyGui.BackgroundTransparency = 1
flyGui.Visible = false
flyGui.Parent = crossGui

local function makeFlyBtn(text, y, key)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, 56, 0, 56)
	b.Position = UDim2.new(0, 0, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
	b.BackgroundTransparency = 0.2
	b.AutoButtonColor = false
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 24
	b.TextColor3 = PINK
	b.Parent = flyGui
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 14)
	local s = Instance.new("UIStroke", b)
	s.Color = PINK
	s.Thickness = 1.5
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			flyKeys[key] = true
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			flyKeys[key] = false
		end
	end)
end
makeFlyBtn("▲", 0, "up")
makeFlyBtn("▼", 68, "down")

local function stopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly(hrp)
	if flyBV then flyBV:Destroy() end
	if flyBG then flyBG:Destroy() end
	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	flyBV.Velocity = Vector3.zero
	flyBV.Parent = hrp
	flyBG = Instance.new("BodyGyro")
	flyBG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	flyBG.P = 1e4
	flyBG.D = 500
	flyBG.CFrame = hrp.CFrame
	flyBG.Parent = hrp
end

local function moveStep()
	camera = workspace.CurrentCamera
	if Settings.CamFOVOn then
		camera.FieldOfView = Settings.CamFOV
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	flyGui.Visible = Settings.Fly and UIS.TouchEnabled

	-- Speed
	if Settings.SpeedOn and hum and hum.Health > 0 then
		hum.WalkSpeed = Settings.SpeedVal
	end

	-- Fly (personagem duro: PlatformStand + BodyGyro, sem animação)
	if Settings.Fly and hum and hrp and hum.Health > 0 then
		if not flyBV or flyBV.Parent ~= hrp then
			startFly(hrp)
		end
		hum.PlatformStand = true

		local cf = camera.CFrame
		local look, right = cf.LookVector, cf.RightVector
		local md = hum.MoveDirection
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(right.X, 0, right.Z)
		local fwd = flatLook.Magnitude > 0.001 and md:Dot(flatLook.Unit) or 0
		local side = flatRight.Magnitude > 0.001 and md:Dot(flatRight.Unit) or 0

		-- frente = direção real da câmera (olhou pra cima, sobe)
		local dir = look * fwd + right * side

		local vertical = 0
		if UIS:IsKeyDown(Enum.KeyCode.Space) or flyKeys.up then vertical += 1 end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or flyKeys.down then vertical -= 1 end
		dir += Vector3.new(0, vertical, 0)
		if dir.Magnitude > 1 then dir = dir.Unit end

		flyBV.Velocity = dir * Settings.FlySpeed
		local flat = flatLook.Magnitude > 0.001 and flatLook.Unit or Vector3.new(0, 0, -1)
		flyBG.CFrame = CFrame.new(hrp.Position, hrp.Position + flat)
	elseif flyBV then
		stopFly()
	end
end

RunService:BindToRenderStep("ClaudeHubMove", Enum.RenderPriority.Camera.Value + 4, moveStep)

-- Noclip
track(RunService.Stepped:Connect(function()
	if Settings.Noclip then
		local char = player.Character
		if char then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and d.CanCollide then
					noclipOrig[d] = true
					d.CanCollide = false
				end
			end
		end
	elseif next(noclipOrig) then
		for part in pairs(noclipOrig) do
			if part.Parent then part.CanCollide = true end
		end
		table.clear(noclipOrig)
	end
end))

-- Pulo infinito (PC e celular)
track(UIS.JumpRequest:Connect(function()
	if not Settings.InfJump then return end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

-- Anti-AFK
track(player.Idled:Connect(function()
	if not Settings.AntiAFK then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end))

local function moveCleanup()
	stopFly()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and origWalkSpeed then hum.WalkSpeed = origWalkSpeed end
	origWalkSpeed = nil
	for part in pairs(noclipOrig) do
		if part.Parent then part.CanCollide = true end
	end
	table.clear(noclipOrig)
	flyGui.Visible = false
end

-- ===== BUNNYHOP =====
local bhopSpeed = 0

track(RunService.Heartbeat:Connect(function()
	if not Settings.Bhop then
		bhopSpeed = 0
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp) or hum.Health <= 0 then
		bhopSpeed = 0
		return
	end

	local md = hum.MoveDirection
	local moving = md.Magnitude > 0.1
	local cod = Settings.BhopStyle == "Call of Duty"
	local grounded = hum.FloorMaterial ~= Enum.Material.Air

	local wantJump
	if Settings.BhopMode == "Hold Space" then
		wantJump = UIS:IsKeyDown(Enum.KeyCode.Space) and (moving or not cod)
	else
		wantJump = (not cod) or moving
	end

	if not cod then
		bhopSpeed = 0
		if grounded and wantJump then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
		return
	end

	local ws = hum.WalkSpeed
	local maxSpeed = math.max(Settings.BhopMax, ws)

	if grounded then
		if wantJump then
			local base = bhopSpeed > 0 and bhopSpeed or ws
			bhopSpeed = math.min(math.max(base + Settings.BhopGain, ws), maxSpeed)
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		else
			bhopSpeed = 0
		end
	else
		if wantJump and bhopSpeed > 0 then
			local v = hrp.AssemblyLinearVelocity
			hrp.AssemblyLinearVelocity = Vector3.new(md.X * bhopSpeed, v.Y, md.Z * bhopSpeed)
		end
	end
end))

-- ===== ESP =====
local hasDrawing = pcall(function() return Drawing.new end)
local espObjects = {}

local function newDrawings()
	if not hasDrawing then return {} end
	local box = Drawing.new("Square")
	box.Thickness = 1.5
	box.Filled = false
	local line = Drawing.new("Line")
	line.Thickness = 1.5
	local tracer = Drawing.new("Line")
	tracer.Thickness = 1.5
	local arrow = Drawing.new("Triangle")
	arrow.Filled = true
	local bones = {}
	for i = 1, 14 do
		local l = Drawing.new("Line")
		l.Thickness = 1.5
		l.Visible = false
		bones[i] = l
	end
	return {box = box, line = line, tracer = tracer, arrow = arrow, bones = bones}
end

local function getESP(p)
	if not espObjects[p] then
		espObjects[p] = newDrawings()
	end
	return espObjects[p]
end

local function hideAll(o)
	if o.highlight then o.highlight.Enabled = false end
	if o.info then o.info.Enabled = false end
	for _, k in ipairs({"box", "line", "tracer", "arrow"}) do
		if o[k] then o[k].Visible = false end
	end
	if o.bones then
		for _, l in ipairs(o.bones) do l.Visible = false end
	end
end

local function removeESP(p)
	local o = espObjects[p]
	if not o then return end
	if o.highlight then o.highlight:Destroy() end
	if o.info then o.info:Destroy() end
	for _, k in ipairs({"box", "line", "tracer", "arrow"}) do
		if o[k] then o[k]:Remove() end
	end
	if o.bones then
		for _, l in ipairs(o.bones) do l:Remove() end
	end
	espObjects[p] = nil
end

-- pares de ossos (R15 e R6)
local BONES_R15 = {
	{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
	{"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
	{"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
	{"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
	{"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
local BONES_R6 = {
	{"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
	{"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function drawSkeleton(o, char, hum, color)
	if not o.bones then return end
	if not Settings.Skeleton then
		for _, l in ipairs(o.bones) do l.Visible = false end
		return
	end
	local defs = (hum.RigType == Enum.HumanoidRigType.R15) and BONES_R15 or BONES_R6
	for i, l in ipairs(o.bones) do
		local def = defs[i]
		local show = false
		if def then
			local a, b = char:FindFirstChild(def[1]), char:FindFirstChild(def[2])
			if a and b then
				local pa, oa = camera:WorldToViewportPoint(a.Position)
				local pb, ob = camera:WorldToViewportPoint(b.Position)
				if oa and ob and pa.Z > 0 and pb.Z > 0 then
					l.From = Vector2.new(pa.X, pa.Y)
					l.To = Vector2.new(pb.X, pb.Y)
					l.Color = color
					show = true
				end
			end
		end
		l.Visible = show
	end
end

-- nome e distância (abaixo do personagem, não precisa de Drawing API)
local function updateInfo(o, p, hrp, color)
	if not (Settings.ESPName or Settings.ESPDistance) then
		if o.info then o.info.Enabled = false end
		return
	end
	if not o.info or o.info.Parent ~= hrp then
		if o.info then o.info:Destroy() end
		local b = Instance.new("BillboardGui")
		b.Name = "ClaudeHubInfo"
		b.Adornee = hrp
		b.AlwaysOnTop = true
		b.LightInfluence = 0
		b.Size = UDim2.new(0, 170, 0, 34)
		b.StudsOffset = Vector3.new(0, -3.6, 0)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 1, 0)
		l.Font = Enum.Font.GothamBold
		l.TextSize = 13
		l.TextStrokeTransparency = 0.4
		l.Parent = b
		b.Parent = hrp
		o.info = b
		o.infoLabel = l
	end
	o.info.Enabled = true
	local lines = {}
	if Settings.ESPName then
		table.insert(lines, p.DisplayName)
	end
	if Settings.ESPDistance then
		local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local origin = myHrp and myHrp.Position or camera.CFrame.Position
		table.insert(lines, math.floor((hrp.Position - origin).Magnitude + 0.5) .. " studs")
	end
	o.infoLabel.Text = table.concat(lines, "\n")
	o.infoLabel.TextColor3 = color
end

RunService:BindToRenderStep("ClaudeHubESP", Enum.RenderPriority.Camera.Value + 2, function()
	camera = workspace.CurrentCamera
	local vp = camera.ViewportSize
	local center = Vector2.new(vp.X / 2, vp.Y / 2)
	local color = Settings.ESPRGB and rainbow() or Settings.ESPColor

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local o = getESP(p)
			local char = p.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			local ok = Settings.ESP and hrp and hum and hum.Health > 0
			if ok and Settings.TeamCheck and player.Team ~= nil and p.Team == player.Team then
				ok = false
			end

			if not ok then
				hideAll(o)
			else
				if Settings.Highlights or Settings.Chams then
					if not o.highlight or o.highlight.Parent ~= char then
						if o.highlight then o.highlight:Destroy() end
						local h = Instance.new("Highlight")
						h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						h.Parent = char
						o.highlight = h
					end
					o.highlight.Enabled = true
					o.highlight.OutlineColor = color
					o.highlight.OutlineTransparency = Settings.Highlights and 0 or 1
					o.highlight.FillColor = color
					o.highlight.FillTransparency = Settings.Chams and 0.4 or 1
				elseif o.highlight then
					o.highlight.Enabled = false
				end

				updateInfo(o, p, hrp, color)

				if hasDrawing then
					local pos, onScreen = camera:WorldToViewportPoint(hrp.Position)
					local visible = onScreen and pos.Z > 0

					drawSkeleton(o, char, hum, color)

					if Settings.Box and visible then
						local top = camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
						local bottom = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.5, 0))
						local h = math.abs(bottom.Y - top.Y)
						local w = h / 1.8
						o.box.Size = Vector2.new(w, h)
						o.box.Position = Vector2.new(pos.X - w / 2, top.Y)
						o.box.Color = color
						o.box.Visible = true
					else
						o.box.Visible = false
					end

					if Settings.Line and visible then
						o.line.From = center
						o.line.To = Vector2.new(pos.X, pos.Y)
						o.line.Color = color
						o.line.Visible = true
					else
						o.line.Visible = false
					end

					if Settings.Tracers and visible then
						o.tracer.From = Vector2.new(vp.X / 2, vp.Y)
						o.tracer.To = Vector2.new(pos.X, pos.Y)
						o.tracer.Color = color
						o.tracer.Visible = true
					else
						o.tracer.Visible = false
					end

					if Settings.Arrows and not visible then
						local rel = camera.CFrame:PointToObjectSpace(hrp.Position)
						local dir = Vector2.new(rel.X, rel.Z)
						if dir.Magnitude > 0 then
							dir = dir.Unit
							local radius = math.min(vp.X, vp.Y) / 2 - 50
							local p0 = center + dir * radius
							local perp = Vector2.new(-dir.Y, dir.X)
							o.arrow.PointA = p0 + dir * 14
							o.arrow.PointB = p0 - dir * 8 + perp * 9
							o.arrow.PointC = p0 - dir * 8 - perp * 9
							o.arrow.Color = color
							o.arrow.Visible = true
						else
							o.arrow.Visible = false
						end
					else
						o.arrow.Visible = false
					end
				end
			end
		end
	end
end)

-- ===== HP =====
local HEART_COUNT = 10
local HEART_SIZE = 11
local hpObjects = {}

local function createHPGui(head)
	local b = Instance.new("BillboardGui")
	b.Name = "ClaudeHubHP"
	b.Adornee = head
	b.AlwaysOnTop = true
	b.LightInfluence = 0
	b.Size = UDim2.new(0, 130, 0, 32)
	b.StudsOffset = Vector3.new(0, 2.5, 0)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 16)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Parent = b

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Position = UDim2.new(0, 0, 0, 18)
	frame.Size = UDim2.new(1, 0, 0, HEART_SIZE + 1)
	frame.Parent = b

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 1)
	layout.Parent = frame

	local hearts = {}
	for i = 1, HEART_COUNT do
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Size = UDim2.new(0, HEART_SIZE, 0, HEART_SIZE)
		img.LayoutOrder = i
		img.ScaleType = Enum.ScaleType.Fit
		img.Image = HEART.full
		img.Parent = frame
		hearts[i] = img
	end

	b.Parent = head
	return {gui = b, label = label, frame = frame, hearts = hearts}
end

local function removeHP(p)
	local o = hpObjects[p]
	if o and o.gui then o.gui:Destroy() end
	hpObjects[p] = nil
end

track(Players.PlayerRemoving:Connect(function(p)
	removeESP(p)
	removeHP(p)
	visibleSince[p] = nil
end))

RunService:BindToRenderStep("ClaudeHubHP", Enum.RenderPriority.Camera.Value + 3, function()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local char = p.Character
			local head = char and char:FindFirstChild("Head")
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			local ok = Settings.HP and (Settings.HPText or Settings.HPHearts)
				and head and hum and hum.Health > 0
			if ok and Settings.TeamCheck and player.Team ~= nil and p.Team == player.Team then
				ok = false
			end

			if not ok then
				removeHP(p)
			else
				local o = hpObjects[p]
				if not o or o.gui.Parent ~= head then
					removeHP(p)
					o = createHPGui(head)
					hpObjects[p] = o
				end

				local hp = hum.Health
				local maxHp = math.max(hum.MaxHealth, 1)
				local ratio = math.clamp(hp / maxHp, 0, 1)

				o.label.Visible = Settings.HPText
				o.label.Text = math.floor(hp + 0.5) .. "/" .. math.floor(maxHp + 0.5)
				o.label.TextColor3 = Color3.fromHSV(ratio * 0.33, 1, 1)

				o.frame.Visible = Settings.HPHearts
				if Settings.HPHearts then
					local halves = math.ceil(ratio * HEART_COUNT * 2)
					for i = 1, HEART_COUNT do
						local img
						if halves >= i * 2 then
							img = HEART.full
						elseif halves == i * 2 - 1 then
							img = HEART.half
						else
							img = HEART.empty
						end
						if o.hearts[i].Image ~= img then
							o.hearts[i].Image = img
						end
					end
				end
			end
		end
	end
end)

-- ===== REGISTRO DE ELEMENTOS (pra salvar / carregar / resetar) =====
local Elements = {}   -- flag -> elemento do Rayfield
local State = {}      -- flag -> valor atual
local Defaults = {}   -- flag -> valor padrão

local function copyVal(v)
	if type(v) == "table" then return table.clone(v) end
	return v
end

local function reg(flag, el, default)
	Elements[flag] = el
	Defaults[flag] = copyVal(default)
	State[flag] = copyVal(default)
end

local function addToggle(tab, name, flag, default, cb)
	local el = tab:CreateToggle({
		Name = T(name),
		CurrentValue = default,
		Flag = flag,
		Callback = function(v)
			State[flag] = v
			if cb then cb(v) end
		end,
	})
	reg(flag, el, default)
	return el
end

local function addSlider(tab, name, flag, range, inc, suffix, default, cb)
	local el = tab:CreateSlider({
		Name = T(name),
		Range = range,
		Increment = inc,
		Suffix = suffix or "",
		CurrentValue = default,
		Flag = flag,
		Callback = function(v)
			State[flag] = v
			if cb then cb(v) end
		end,
	})
	reg(flag, el, default)
	return el
end

local function addDropdown(tab, name, flag, options, default, multi, cb)
	local el = tab:CreateDropdown({
		Name = T(name),
		Options = options,
		CurrentOption = copyVal(default),
		MultipleOptions = multi,
		Flag = flag,
		Callback = function(opt)
			State[flag] = copyVal(opt)
			if cb then cb(opt) end
		end,
	})
	reg(flag, el, default)
	return el
end

local function addColor(tab, name, flag, default, cb)
	local el = tab:CreateColorPicker({
		Name = T(name),
		Color = default,
		Flag = flag,
		Callback = function(c)
			State[flag] = c
			if cb then cb(c) end
		end,
	})
	reg(flag, el, default)
	return el
end

-- ===== UI =====
local Window = Rayfield:CreateWindow({
	Name = "Claude Hub",
	Icon = LOGO_ID,
	LoadingTitle = "Claude Hub",
	LoadingSubtitle = T("Welcome, ") .. player.DisplayName .. "!",
	Theme = "Bloom",
	ConfigurationSaving = { Enabled = false },
	KeySystem = false,
})

local setIconActive -- definido no ícone flutuante
local notify        -- definido na aba Ajustes

-- ---------- AIMLOCK TAB ----------
local AimTab = Window:CreateTab("Aimlock", "crosshair")

AimTab:CreateSection(T("Main"))

local AimToggle = addToggle(AimTab, "Aimlock", "AimlockToggle", false, function(v)
	Settings.Aimlock = v
	if not v then checkLockEnd() end
	currentTarget = nil
	table.clear(visibleSince)
	updateCircle()
end)

AimTab:CreateKeybind({
	Name = T("Aimlock Keybind"),
	CurrentKeybind = "Q",
	HoldToInteract = false,
	Flag = "AimlockKey",
	Callback = function()
		AimToggle:Set(not Settings.Aimlock)
	end,
})

addDropdown(AimTab, "Aim Priority", "AimPriority", {"Default", "Closest", "Raycast", "Focus"}, {"Default"}, false, function(opt)
	Settings.Priority = opt[1] or "Default"
	currentTarget = nil
	table.clear(visibleSince)
end)

addDropdown(AimTab, "Aim Target", "AimTarget", {"Humanoid", "Head", "Torso", "Arms", "Legs"}, {"Head"}, false, function(opt)
	Settings.TargetPart = opt[1] or "Head"
	currentTarget = nil
end)

addSlider(AimTab, "Smoothness", "SmoothSlider", {0, 1}, 0.01, "", 0, function(v)
	Settings.Smoothness = v
end)

AimTab:CreateSection("FOV")

addToggle(AimTab, "Aim FOV", "UseFov", false, function(v)
	Settings.UseFOV = v
	currentTarget = nil
	updateCircle()
end)

addSlider(AimTab, "FOV Size", "FovSlider", {20, 600}, 5, "px", 200, function(v)
	Settings.FOV = v
	fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
end)

addColor(AimTab, "FOV Color", "FovColor", PINK, function(c)
	Settings.FovColor = c
end)

addToggle(AimTab, "FOV RGB", "FovRGB", false, function(v)
	Settings.FovRGB = v
end)

AimTab:CreateSection(T("Checks"))

addToggle(AimTab, "Wallcheck", "WallToggle", true, function(v) Settings.WallCheck = v end)
addToggle(AimTab, "Teamcheck", "TeamToggle", false, function(v) Settings.TeamCheck = v end)

AimTab:CreateSection(T("Targets"))

addToggle(AimTab, "Ignore Friends", "IgnoreFriends", false, function(v)
	Settings.IgnoreFriends = v
	currentTarget = nil
end)

local function playerNames()
	local out = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then table.insert(out, p.Name) end
	end
	table.sort(out)
	return out
end

local ignoreDropdown = addDropdown(AimTab, "Ignored Players", "IgnoreList", playerNames(), {}, true, function(opt)
	local set = {}
	for _, n in ipairs(opt) do set[n] = true end
	Settings.IgnoreList = set
	currentTarget = nil
end)

AimTab:CreateButton({
	Name = T("Update Player List"),
	Callback = function()
		refreshFriends()
		pcall(function() ignoreDropdown:Refresh(playerNames()) end)
		task.spawn(function()
			task.wait(1.5)
			local total, friends = 0, 0
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player then
					total += 1
					if friendCache[p.UserId] then friends += 1 end
				end
			end
			notify(string.format(T("Player list updated: %d players, %d friends."), total, friends), "check")
		end)
	end,
})

AimTab:CreateSection(T("Prediction"))

addToggle(AimTab, "Ping Prediction", "PredToggle", false, function(v) Settings.Prediction = v end)
addSlider(AimTab, "Prediction Strength", "PredStrength", {0.1, 2}, 0.1, "x", 1, function(v) Settings.PredStrength = v end)

-- ---------- VISUAL TAB ----------
local VisualTab = Window:CreateTab("Visual", "eye")

VisualTab:CreateSection("ESP")

addToggle(VisualTab, "ESP", "ESPMaster", false, function(v) Settings.ESP = v end)
addToggle(VisualTab, "Highlights", "ESPHighlights", false, function(v) Settings.Highlights = v end)
addToggle(VisualTab, "Chams", "ESPChams", false, function(v) Settings.Chams = v end)
addToggle(VisualTab, "Box", "ESPBox", false, function(v) Settings.Box = v end)
addToggle(VisualTab, "Line", "ESPLine", false, function(v) Settings.Line = v end)
addToggle(VisualTab, "Tracers", "ESPTracers", false, function(v) Settings.Tracers = v end)
addToggle(VisualTab, "FOV Arrows", "ESPArrows", false, function(v) Settings.Arrows = v end)
addToggle(VisualTab, "Name", "ESPName", false, function(v) Settings.ESPName = v end)
addToggle(VisualTab, "Distance", "ESPDistance", false, function(v) Settings.ESPDistance = v end)
addToggle(VisualTab, "Skeleton", "ESPSkeleton", false, function(v) Settings.Skeleton = v end)

VisualTab:CreateSection("HP")

addToggle(VisualTab, "HP", "HPMaster", true, function(v) Settings.HP = v end)

addDropdown(VisualTab, "HP Style", "HPStyle", {"Text", "Hearts"}, {"Text"}, true, function(opt)
	Settings.HPText = table.find(opt, "Text") ~= nil
	Settings.HPHearts = table.find(opt, "Hearts") ~= nil
end)

VisualTab:CreateSection(T("Color"))

addColor(VisualTab, "ESP Color", "ESPColor", PINK, function(c) Settings.ESPColor = c end)
addToggle(VisualTab, "ESP RGB", "ESPRGB", false, function(v) Settings.ESPRGB = v end)

VisualTab:CreateSection(T("Camera"))

addToggle(VisualTab, "Custom Camera FOV", "CamFOVToggle", false, function(v)
	Settings.CamFOVOn = v
	if not v then
		local cam = workspace.CurrentCamera
		if cam then cam.FieldOfView = 70 end
	end
end)

addSlider(VisualTab, "Camera FOV", "CamFOVSlider", {30, 120}, 1, "", 70, function(v)
	Settings.CamFOV = v
end)

-- ---------- CUSTOM TAB ----------
local CustomTab = Window:CreateTab(T("Custom"), "palette")

CustomTab:CreateSection("Crosshair")

addToggle(CustomTab, "Crosshair", "CrosshairToggle", false, function(v)
	Settings.Crosshair = v
	updateCrosshair()
end)

addDropdown(CustomTab, "Crosshair Style", "CrosshairStyle", {"One Piece", "Heart", "Rinnegan", "Dragon Ball", "Anime Girl"}, {"One Piece"}, false, function(opt)
	Settings.CrosshairStyle = opt[1] or "One Piece"
	updateCrosshair()
end)

addSlider(CustomTab, "Crosshair Size", "CrosshairSize", {16, 200}, 2, "px", 30, function(v)
	Settings.CrosshairSize = v
	updateCrosshair()
end)

CustomTab:CreateSection(T("Kill Sound"))

addToggle(CustomTab, "Kill Sound", "KillSoundToggle", true, function(v) Settings.KillSound = v end)

addDropdown(CustomTab, "Sounds", "KillSoundStyle", KILL_ORDER, KILL_ORDER, true, function(opt)
	Settings.KillSoundSelected = opt
end)

addSlider(CustomTab, "Volume", "KillSoundVolume", {0, 10}, 0.5, "", 1, function(v)
	Settings.KillSoundVolume = v
end)

CustomTab:CreateButton({
	Name = T("Test Sound"),
	Callback = function()
		local id, startAt = pickKillSound()
		if id then playSound(id, Settings.KillSoundVolume, startAt) end
	end,
})

CustomTab:CreateSection(T("Multi Kill"))

addToggle(CustomTab, "Multi Kill (Double / Triple)", "MultiKillToggle", false, function(v)
	Settings.MultiKill = v
	multiCount = 0
end)

addSlider(CustomTab, "Multi Kill Time", "MultiWindow", {2, 15}, 1, "s", 5, function(v)
	Settings.MultiWindow = v
end)

CustomTab:CreateSection(T("Kill Streak"))

addToggle(CustomTab, "Kill Streak HUD", "StreakHUDToggle", false, function(v)
	Settings.StreakHUD = v
	updateHUD()
end)

-- ---------- OTHERS TAB ----------
local OthersTab = Window:CreateTab(T("Others"), "zap")

OthersTab:CreateSection("BunnyHop")

local BhopToggle = addToggle(OthersTab, "BunnyHop", "BhopToggle", false, function(v)
	Settings.Bhop = v
	bhopSpeed = 0
end)

OthersTab:CreateKeybind({
	Name = T("BunnyHop Keybind"),
	CurrentKeybind = "B",
	HoldToInteract = false,
	Flag = "BhopKey",
	Callback = function()
		BhopToggle:Set(not Settings.Bhop)
	end,
})

addDropdown(OthersTab, "BunnyHop Style", "BhopStyle", {"Normal", "Call of Duty"}, {"Call of Duty"}, false, function(opt)
	Settings.BhopStyle = opt[1] or "Call of Duty"
	bhopSpeed = 0
end)

addDropdown(OthersTab, "BunnyHop Mode", "BhopMode", {"Auto", "Hold Space"}, {"Auto"}, false, function(opt)
	Settings.BhopMode = opt[1] or "Auto"
	bhopSpeed = 0
end)

OthersTab:CreateSection(T("Call of Duty"))

addSlider(OthersTab, "Speed Gain per Hop", "BhopGain", {0, 10}, 0.5, "", 2, function(v) Settings.BhopGain = v end)
addSlider(OthersTab, "Max Speed", "BhopMax", {16, 120}, 2, "", 40, function(v) Settings.BhopMax = v end)

OthersTab:CreateSection(T("Performance"))

addToggle(OthersTab, "FPS & Ping", "PerfHUD", false, function(v)
	Settings.PerfHUD = v
	updatePerf()
end)

OthersTab:CreateSection(T("Floating Icon"))

addToggle(OthersTab, "Fade Floating Icon", "IconFade", true, function(v)
	Settings.IconFade = v
	if not v and setIconActive then setIconActive(true) end
end)

-- ---------- MORE TAB ----------
local MoreTab = Window:CreateTab("More", "layers")

MoreTab:CreateSection("Fly")

local FlyToggle = addToggle(MoreTab, "Fly", "FlyToggle", false, function(v)
	Settings.Fly = v
	if not v then stopFly() end
end)

MoreTab:CreateKeybind({
	Name = T("Fly Keybind"),
	CurrentKeybind = "F",
	HoldToInteract = false,
	Flag = "FlyKey",
	Callback = function()
		FlyToggle:Set(not Settings.Fly)
	end,
})

addSlider(MoreTab, "Fly Speed", "FlySpeed", {10, 300}, 5, "", 60, function(v)
	Settings.FlySpeed = v
end)

MoreTab:CreateSection(T("Speed"))

addToggle(MoreTab, "Speed", "SpeedToggle", false, function(v)
	Settings.SpeedOn = v
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if v then
		if hum and not origWalkSpeed then origWalkSpeed = hum.WalkSpeed end
	else
		if hum and origWalkSpeed then hum.WalkSpeed = origWalkSpeed end
		origWalkSpeed = nil
	end
end)

addSlider(MoreTab, "Speed Value", "SpeedSlider", {16, 200}, 2, "", 32, function(v)
	Settings.SpeedVal = v
end)

MoreTab:CreateSection(T("Movement"))

addToggle(MoreTab, "Infinite Jump", "InfJump", false, function(v) Settings.InfJump = v end)
addToggle(MoreTab, "Noclip", "Noclip", false, function(v) Settings.Noclip = v end)

MoreTab:CreateSection(T("Misc"))

addToggle(MoreTab, "Anti-AFK", "AntiAFK", false, function(v) Settings.AntiAFK = v end)

-- ---------- AJUSTES TAB (idioma, configs, script) ----------
local SetTab = Window:CreateTab(T("Settings"), "settings")

notify = function(content, image, dur, lang)
	pcall(function()
		Rayfield:Notify({
			Title = "Claude Hub",
			Content = content,
			Duration = dur or 5,
			Image = image or "info",
		})
	end)
end

-- idioma
SetTab:CreateSection(T("Language"))

local savedLang = LANG
SetTab:CreateDropdown({
	Name = T("Language"),
	Options = {"English", "Português"},
	CurrentOption = {LANG == "pt" and "Português" or "English"},
	MultipleOptions = false,
	Flag = "LangDropdown",
	Callback = function(opt)
		local newLang = (opt[1] == "Português") and "pt" or "en"
		if newLang == savedLang then return end
		if writeText(LANG_FILE, newLang) then
			savedLang = newLang
			notify(T("Language saved! It will apply the next time the Hub loads.", newLang), "check", 6)
		else
			notify(T("Could not save: your executor has no file support.", newLang), "x", 6)
		end
	end,
})

-- configurações
SetTab:CreateSection(T("Configs"))

local function sanitizeName(s)
	s = trim(s):gsub("[^%w_%- ]", "")
	s = trim(s)
	return s:sub(1, 30)
end

local knownConfigs = {}
local function cfgPath(name) return CFG_DIR .. "/" .. name .. ".json" end

local function listConfigs()
	local set = {}
	for n in pairs(knownConfigs) do set[n] = true end
	if FS.list and FS.ok then
		pcall(function()
			for _, path in ipairs(listfiles(CFG_DIR)) do
				local n = tostring(path):match("([^/\\]+)%.json$")
				if n then set[n] = true end
			end
		end)
	end
	local out = {}
	for n in pairs(set) do table.insert(out, n) end
	table.sort(out, function(a, b) return a:lower() < b:lower() end)
	return out
end

local function encodeState()
	local out = {}
	for flag, v in pairs(State) do
		if typeof(v) == "Color3" then
			out[flag] = {__c = true, r = v.R, g = v.G, b = v.B}
		else
			out[flag] = v
		end
	end
	return HttpService:JSONEncode(out)
end

local function saveConfig(name)
	local ok = writeText(cfgPath(name), encodeState())
	if ok then knownConfigs[name] = true end
	return ok
end

local function loadConfig(name)
	local raw = readText(cfgPath(name))
	if not raw or raw == "" then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(data) ~= "table" then return false end
	for flag, val in pairs(data) do
		local el = Elements[flag]
		if el then
			if type(val) == "table" and val.__c then
				val = Color3.new(val.r, val.g, val.b)
			end
			pcall(function() el:Set(val) end)
		end
	end
	return true
end

local function deleteConfig(name)
	if FS.del then
		pcall(function() delfile(cfgPath(name)) end)
	else
		writeText(cfgPath(name), "")
	end
	knownConfigs[name] = nil
end

local function setAutoload(name)
	writeText(AUTO_FILE, name or "")
	autoloadName = name
end

-- ===== PRESETS (criados na 1ª vez; podem ser apagados) =====
local PRESET_ORDER = {"Legit", "Medium", "Full Power"}
local PRESETS = {
	["Legit"] = {
		AimPriority = {"Default"}, AimTarget = {"Torso"}, SmoothSlider = 0.9,
		UseFov = true, FovSlider = 70, WallToggle = true, TeamToggle = false,
		PredToggle = true, PredStrength = 0.4, IgnoreFriends = true,
		ESPMaster = false, SpeedToggle = false, FlyToggle = false, Noclip = false,
		InfJump = false, BhopToggle = false, CamFOVToggle = false, AntiAFK = true,
	},
	["Medium"] = {
		AimPriority = {"Default"}, AimTarget = {"Head"}, SmoothSlider = 0.5,
		UseFov = true, FovSlider = 200, WallToggle = true,
		PredToggle = true, PredStrength = 0.8, IgnoreFriends = true,
		ESPMaster = true, ESPHighlights = true, ESPChams = false, ESPBox = true,
		ESPLine = false, ESPTracers = false, ESPName = true, ESPDistance = true, ESPSkeleton = false,
		SpeedToggle = false, FlyToggle = false, Noclip = false, InfJump = false,
		BhopToggle = false, CamFOVToggle = false, AntiAFK = true,
	},
	["Full Power"] = {
		AimPriority = {"Default"}, AimTarget = {"Head"}, SmoothSlider = 0,
		UseFov = false, WallToggle = false,
		PredToggle = true, PredStrength = 1.2, IgnoreFriends = false,
		ESPMaster = true, ESPHighlights = true, ESPChams = true, ESPBox = true,
		ESPLine = false, ESPTracers = true, ESPName = true, ESPDistance = true, ESPSkeleton = true,
		SpeedToggle = true, SpeedSlider = 50, BhopToggle = true, InfJump = true,
		FlyToggle = false, Noclip = false, CamFOVToggle = true, CamFOVSlider = 90, AntiAFK = true,
	},
}

do
	local marker = ROOT .. "/presets_v1.txt"
	if FS.ok and readText(marker) == nil then
		for _, name in ipairs(PRESET_ORDER) do
			local okJson, json = pcall(function() return HttpService:JSONEncode(PRESETS[name]) end)
			if okJson and writeText(cfgPath(name), json) then
				knownConfigs[name] = true
			end
		end
		writeText(marker, "1")
	end
end

local cfgNameInput = ""
local selectedConfig = nil
local cfgDropdown
local autoLabel

local function updateAutoLabel()
	if autoLabel then
		pcall(function() autoLabel:Set(T("AutoLoad") .. ": " .. (autoloadName or T("none"))) end)
	end
end

local function refreshConfigs(select)
	local list = listConfigs()
	pcall(function() cfgDropdown:Refresh(list) end)
	if select then
		selectedConfig = select
		pcall(function() cfgDropdown:Set({select}) end)
	elseif selectedConfig and not table.find(list, selectedConfig) then
		selectedConfig = nil
	end
end

SetTab:CreateInput({
	Name = T("Config Name"),
	CurrentValue = "",
	PlaceholderText = T("Type a name..."),
	RemoveTextAfterFocusLost = false,
	Flag = "CfgNameInput",
	Callback = function(text)
		cfgNameInput = text
	end,
})

SetTab:CreateButton({
	Name = T("Save Config"),
	Callback = function()
		local name = sanitizeName(cfgNameInput)
		if name == "" then name = selectedConfig or "" end
		if name == "" then
			notify(T("Type a config name first."), "x")
			return
		end
		if not FS.ok then
			notify(T("Could not save: your executor has no file support."), "x", 6)
			return
		end
		if saveConfig(name) then
			refreshConfigs(name)
			notify(string.format(T('Config "%s" saved!'), name), "check")
		else
			notify(T("Could not save: your executor has no file support."), "x", 6)
		end
	end,
})

cfgDropdown = SetTab:CreateDropdown({
	Name = T("Saved Configs"),
	Options = listConfigs(),
	CurrentOption = {},
	MultipleOptions = false,
	Flag = "SavedConfigs",
	Callback = function(opt)
		selectedConfig = opt and opt[1] or nil
	end,
})

SetTab:CreateButton({
	Name = T("Load Config"),
	Callback = function()
		if not selectedConfig then
			notify(T("Select a config first."), "x")
			return
		end
		if loadConfig(selectedConfig) then
			notify(string.format(T('Your config "%s" was loaded successfully!'), selectedConfig), "check")
		else
			notify(string.format(T('Could not load config "%s".'), selectedConfig), "x")
		end
	end,
})

SetTab:CreateButton({
	Name = T("Delete Config"),
	Callback = function()
		if not selectedConfig then
			notify(T("Select a config first."), "x")
			return
		end
		local name = selectedConfig
		deleteConfig(name)
		if autoloadName == name then
			setAutoload(nil)
			updateAutoLabel()
		end
		selectedConfig = nil
		refreshConfigs()
		notify(string.format(T('Config "%s" deleted.'), name), "trash-2")
	end,
})

SetTab:CreateButton({
	Name = T("Set as AutoLoad"),
	Callback = function()
		if not selectedConfig then
			notify(T("Select a config first."), "x")
			return
		end
		if not FS.ok then
			notify(T("Could not save: your executor has no file support."), "x", 6)
			return
		end
		setAutoload(selectedConfig)
		updateAutoLabel()
		notify(string.format(T('"%s" will load automatically next time.'), selectedConfig), "check")
	end,
})

SetTab:CreateButton({
	Name = T("Clear AutoLoad"),
	Callback = function()
		setAutoload(nil)
		updateAutoLabel()
		notify(T("AutoLoad cleared."), "check")
	end,
})

autoLabel = SetTab:CreateLabel(T("AutoLoad") .. ": " .. (autoloadName or T("none")))

-- script
SetTab:CreateSection(T("Script"))

local function resetAll()
	for flag, el in pairs(Elements) do
		pcall(function() el:Set(copyVal(Defaults[flag])) end)
	end
	notify(T("All settings were reset to default."), "check")
end

local function checkUpdate(manual)
	if UPDATE_URL == "" then
		if manual then notify(T("Update check is not set up. Put a link in UPDATE_URL at the top of the script."), "info", 7) end
		return
	end
	local ok, res = pcall(function() return game:HttpGet(UPDATE_URL) end)
	if not ok or type(res) ~= "string" then
		if manual then notify(T("Could not check for updates."), "x") end
		return
	end
	local latest = trim(res)
	if latest ~= "" and latest ~= VERSION then
		notify(string.format(T("Update available: v%s (you have v%s)."), latest, VERSION), "download", 8)
	elseif manual then
		notify(T("You are on the latest version."), "check")
	end
end

SetTab:CreateButton({
	Name = T("Reset All Settings"),
	Callback = resetAll,
})

SetTab:CreateButton({
	Name = T("Check for Updates"),
	Callback = function() task.spawn(checkUpdate, true) end,
})

local function rejoin()
	notify(T("Rejoining..."), "refresh-cw", 4)
	task.spawn(function()
		pcall(function()
			local isPrivate = game.PrivateServerId ~= ""
			if #Players:GetPlayers() <= 1 and not isPrivate then
				TeleportService:Teleport(game.PlaceId, player)
			else
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
			end
		end)
	end)
end

local function serverHop()
	if game.PrivateServerId ~= "" then
		notify(T("Server Hop doesn't work in private servers."), "x", 6)
		return
	end
	notify(T("Hopping to another server..."), "shuffle", 4)
	task.spawn(function()
		local ok, body = pcall(function()
			return game:HttpGet(("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId))
		end)
		if not ok then
			notify(T("Could not get the server list."), "x", 6)
			return
		end
		local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then
			notify(T("Could not get the server list."), "x", 6)
			return
		end
		local candidates = {}
		for _, s in ipairs(data.data) do
			if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 0) then
				table.insert(candidates, s)
			end
		end
		if #candidates == 0 then
			notify(T("No other server found."), "x", 6)
			return
		end
		local pick = candidates[math.random(1, #candidates)]
		pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, player)
		end)
	end)
end

SetTab:CreateButton({
	Name = T("Server Hop"),
	Callback = serverHop,
})

SetTab:CreateButton({
	Name = T("Rejoin"),
	Callback = rejoin,
})

SetTab:CreateLabel(T("Version") .. ": v" .. VERSION)

-- o botão Unload é criado depois que a função unload existir (mais abaixo)

-- ===== ÍCONE FLUTUANTE =====
task.spawn(function()
	for _ = 1, 60 do
		if unloaded then return end
		for _, d in ipairs(CoreGui:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text:find("Show Rayfield") then
				d.Visible = false
				if d.Parent and d.Parent:IsA("GuiObject") then
					d.Parent.Visible = false
				end
			end
		end
		task.wait(0.25)
	end
end)

local toggleGui = Instance.new("ScreenGui")
toggleGui.Name = "ClaudeHubToggle"
toggleGui.ResetOnSpawn = false
toggleGui.IgnoreGuiInset = true
toggleGui.DisplayOrder = 999
toggleGui.Parent = player:WaitForChild("PlayerGui")

local iconBtn = Instance.new("ImageButton")
iconBtn.Size = UDim2.new(0, 48, 0, 48)
iconBtn.Position = UDim2.new(0, 14, 0, math.floor(camera.ViewportSize.Y * 0.4))
iconBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
iconBtn.AutoButtonColor = false
iconBtn.Image = LOGO
iconBtn.ScaleType = Enum.ScaleType.Fit
iconBtn.Parent = toggleGui
Instance.new("UICorner", iconBtn).CornerRadius = UDim.new(1, 0)

local iconStroke = Instance.new("UIStroke", iconBtn)
iconStroke.Color = PINK
iconStroke.Thickness = 2

-- transparência quando ninguém está mexendo
local ICON_IDLE = 0.6
local iconActive = true
local lastTouch = tick()

setIconActive = function(active)
	if iconActive == active then return end
	iconActive = active
	local t = active and 0 or ICON_IDLE
	local info = TweenInfo.new(0.35)
	TweenService:Create(iconBtn, info, {BackgroundTransparency = t, ImageTransparency = t}):Play()
	TweenService:Create(iconStroke, info, {Transparency = t}):Play()
end

local function poke()
	lastTouch = tick()
	setIconActive(true)
end

local hubVisible = true
local function toggleHub()
	hubVisible = not hubVisible
	Rayfield:SetVisibility(hubVisible)
	playWelcomeOnce(1)
end

local dragging, moved = false, false
local dragStart, startPos

task.spawn(function()
	while not unloaded do
		task.wait(0.3)
		if Settings.IconFade and not dragging and tick() - lastTouch > 3 then
			setIconActive(false)
		end
	end
end)

track(iconBtn.MouseEnter:Connect(poke))

track(iconBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, moved = true, false
		dragStart, startPos = i.Position, iconBtn.Position
		poke()
	end
end))

track(UIS.InputChanged:Connect(function(i)
	if not dragging then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
		local d = i.Position - dragStart
		if d.Magnitude > 6 then moved = true end
		if moved then
			poke()
			local vp = workspace.CurrentCamera.ViewportSize
			local x = math.clamp(startPos.X.Offset + d.X, 0, vp.X - 48)
			local y = math.clamp(startPos.Y.Offset + d.Y, 0, vp.Y - 48)
			iconBtn.Position = UDim2.new(0, x, 0, y)
		end
	end
end))

track(UIS.InputEnded:Connect(function(i)
	if not dragging then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		lastTouch = tick()
		if not moved then
			toggleHub()
			iconBtn.Size = UDim2.new(0, 40, 0, 40)
			TweenService:Create(iconBtn, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Size = UDim2.new(0, 48, 0, 48)}):Play()
		end
	end
end))

-- ===== UNLOAD =====
local function unload()
	if unloaded then return end
	unloaded = true

	for _, name in ipairs({"ClaudeHubAim", "ClaudeHubESP", "ClaudeHubHP", "ClaudeHubMove"}) do
		pcall(function() RunService:UnbindFromRenderStep(name) end)
	end
	for _, c in ipairs(conns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(conns)

	for p in pairs(espObjects) do removeESP(p) end
	for p in pairs(hpObjects) do removeHP(p) end

	Settings.Aimlock = false
	Settings.Bhop = false
	Settings.Fly = false
	Settings.Noclip = false
	Settings.SpeedOn = false
	pcall(moveCleanup)

	for _, g in ipairs({gui, crossGui, toggleGui, loadGuiRef}) do
		pcall(function() g:Destroy() end)
	end
	pcall(function() Rayfield:Destroy() end)

	if env.ClaudeHubUnload == unload then
		env.ClaudeHubUnload = nil
	end
end
env.ClaudeHubUnload = unload

SetTab:CreateButton({
	Name = T("Unload Hub"),
	Callback = unload,
})

-- ===== PRONTO =====
uiReady = true

task.spawn(function()
	while not loadingDone and not unloaded do
		task.wait(0.2)
	end
	if unloaded then return end

	lastTouch = tick()

	pcall(function()
		Rayfield:Notify({
			Title = T("Welcome, ") .. player.DisplayName .. "!",
			Content = T("Claude Hub loaded successfully. Enjoy!"),
			Duration = 8,
			Image = "hand",
		})
	end)

	if not hasDrawing then
		pcall(function()
			Rayfield:Notify({
				Title = T("Heads up"),
				Content = T("Your executor has no Drawing API. Box, Line, Tracers and Arrows won't show, but Highlights, Chams and HP still work."),
				Duration = 8,
			})
		end)
	end

	-- AutoLoad: carrega a configuração escolhida
	local name = getAutoload()
	if name then
		task.wait(1)
		if loadConfig(name) then
			refreshConfigs(name)
			notify(string.format(T('Your config "%s" was loaded successfully!'), name), "check", 6)
		else
			notify(string.format(T('AutoLoad config "%s" was not found.'), name), "x", 6)
		end
	end

	-- verifica atualização
	checkUpdate(false)
end)
