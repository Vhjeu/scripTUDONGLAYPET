local Players = game:GetService("Players")

local RunService = game:GetService("RunService")

local ProximityPromptService = game:GetService("ProximityPromptService")



local LocalPlayer = Players.LocalPlayer



-- =========================

-- CÀI ĐẶT

-- =========================



-- HITBOX

local HITBOX_ENABLED = true

local HITBOX_SIZE = Vector3.new(12, 12, 12)

local HITBOX_TRANSPARENCY = 0.85

local HITBOX_COLOR = Color3.fromRGB(0, 100, 255)

local ONLY_ENEMY = false



-- AUTO PROMPT (MOBILE FIX)

local AUTO_PROMPT = true

local REMOVE_HOLD = true

local PROMPT_DISTANCE = 20

local PROMPT_SPAM_INTERVAL = 0.1 -- càng nhỏ càng spam nhanh



local lastPromptFire = {}



-- =========================

-- TEAM CHECK

-- =========================

local function isEnemy(player)

	if player == LocalPlayer then

		return false

	end



	if not ONLY_ENEMY then

		return true

	end



	if LocalPlayer.Team and player.Team then

		return LocalPlayer.Team ~= player.Team

	end



	return true

end



-- =========================

-- LẤY NHÂN VẬT

-- =========================

local function getCharacter()

	local char = LocalPlayer.Character

	if not char then return nil end

	local hrp = char:FindFirstChild("HumanoidRootPart")

	if not hrp then return nil end

	return char, hrp

end



-- =========================

-- PROMPT = BỎ GIỮ

-- =========================

local function makePromptInstant(prompt)

	if not prompt or not prompt:IsA("ProximityPrompt") then return end



	if REMOVE_HOLD then

		prompt.HoldDuration = 0

		prompt.RequiresLineOfSight = false



		if prompt.MaxActivationDistance < PROMPT_DISTANCE then

			prompt.MaxActivationDistance = PROMPT_DISTANCE

		end

	end

end



-- prompt hiện có

for _, obj in ipairs(workspace:GetDescendants()) do

	if obj:IsA("ProximityPrompt") then

		makePromptInstant(obj)

	end

end



-- prompt mới spawn

workspace.DescendantAdded:Connect(function(obj)

	if obj:IsA("ProximityPrompt") then

		makePromptInstant(obj)

	end

end)



-- =========================

-- CHECK PROMPT CÓ GẦN KHÔNG

-- =========================

local function getPromptWorldPosition(prompt)

	if not prompt or not prompt.Parent then return nil end



	local parent = prompt.Parent



	if parent:IsA("BasePart") then

		return parent.Position

	end



	if parent:IsA("Attachment") and parent.Parent and parent.Parent:IsA("BasePart") then

		return parent.Parent.Position

	end



	if parent:IsA("Model") then

		local pp = parent.PrimaryPart

		if pp then

			return pp.Position

		end

	end



	return nil

end



local function tryTriggerPrompt(prompt)

	if not AUTO_PROMPT then return end

	if not prompt or not prompt:IsA("ProximityPrompt") then return end

	if not prompt.Enabled then return end



	local _, myHRP = getCharacter()

	if not myHRP then return end



	makePromptInstant(prompt)



	local promptPos = getPromptWorldPosition(prompt)

	if not promptPos then return end



	local dist = (myHRP.Position - promptPos).Magnitude

	if dist > (prompt.MaxActivationDistance + 2) then

		return

	end



	local now = tick()

	if lastPromptFire[prompt] and (now - lastPromptFire[prompt] < PROMPT_SPAM_INTERVAL) then

		return

	end

	lastPromptFire[prompt] = now



	pcall(function()

		prompt:InputHoldBegin()

	end)



	task.delay(0.03, function()

		pcall(function()

			prompt:InputHoldEnd()

		end)

	end)

end



-- Khi prompt hiện -> thử ngay

ProximityPromptService.PromptShown:Connect(function(prompt)

	tryTriggerPrompt(prompt)

end)



-- =========================

-- XÓA HITBOX CŨ

-- =========================

local function removeFakeHitbox(character)

	if not character then return end

	local old = character:FindFirstChild("FakeHitbox")

	if old then

		old:Destroy()

	end

end



-- =========================

-- TẠO / UPDATE HITBOX

-- =========================

local function addOrUpdateFakeHitbox(player)

	if not HITBOX_ENABLED then return end

	if player == LocalPlayer then return end

	if not isEnemy(player) then return end



	local character = player.Character

	if not character then return end



	local hrp = character:FindFirstChild("HumanoidRootPart")

	if not hrp then return end



	local hitbox = character:FindFirstChild("FakeHitbox")



	if not hitbox then

		hitbox = Instance.new("Part")

		hitbox.Name = "FakeHitbox"

		hitbox.Parent = character

	end



	hitbox.Size = HITBOX_SIZE

	hitbox.Transparency = HITBOX_TRANSPARENCY

	hitbox.Color = HITBOX_COLOR

	hitbox.Material = Enum.Material.Neon

	hitbox.CanCollide = false

	hitbox.CanTouch = true

	pcall(function()

		hitbox.CanQuery = true

	end)

	hitbox.Anchored = true

	hitbox.Massless = true

	hitbox.CastShadow = false

	hitbox.CFrame = hrp.CFrame

end



-- =========================

-- SETUP PLAYER

-- =========================

local function setupPlayer(player)

	if player == LocalPlayer then return end



	player.CharacterAdded:Connect(function(character)

		task.wait(0.5)

		removeFakeHitbox(character)

		addOrUpdateFakeHitbox(player)

	end)

end



for _, player in ipairs(Players:GetPlayers()) do

	setupPlayer(player)

end



Players.PlayerAdded:Connect(setupPlayer)



Players.PlayerRemoving:Connect(function(player)

	if player.Character then

		removeFakeHitbox(player.Character)

	end

end)



-- =========================

-- LOOP CHÍNH

-- =========================

RunService.RenderStepped:Connect(function()

	-- hitbox

	if HITBOX_ENABLED then

		for _, player in ipairs(Players:GetPlayers()) do

			if player ~= LocalPlayer then

				addOrUpdateFakeHitbox(player)

			end

		end

	end



	-- mobile auto prompt spam gần nhất

	if AUTO_PROMPT then

		for _, obj in ipairs(workspace:GetDescendants()) do

			if obj:IsA("ProximityPrompt") then

				tryTriggerPrompt(obj)

			end

		end

	end

end)



print("Mobile Auto Prompt + Hitbox loaded!")
