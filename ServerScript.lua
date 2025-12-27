-- Server Script: يوضع في ServerScriptService
-- هذا السكريبت يتحقق من وجود lock pick ويدير عملية السرقة

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- إنشاء RemoteEvent للتواصل بين Client و Server
local LockPickCheckEvent = Instance.new("RemoteEvent")
LockPickCheckEvent.Name = "LockPickCheck"
LockPickCheckEvent.Parent = ReplicatedStorage

local StartStealingEvent = Instance.new("RemoteEvent")
StartStealingEvent.Name = "StartStealing"
StartStealingEvent.Parent = ReplicatedStorage

local StopStealingEvent = Instance.new("RemoteEvent")
StopStealingEvent.Name = "StopStealing"
StopStealingEvent.Parent = ReplicatedStorage

-- دالة للتحقق من وجود lock pick في مخزون اللاعب
local function HasLockPick(player)
	-- التحقق من Backpack
	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		for _, tool in ipairs(backpack:GetChildren()) do
			if tool.Name == "lock pick" or tool.Name == "Lock Pick" then
				return true, tool
			end
		end
	end
	
	-- التحقق من Character (إذا كان يحمل الأداة)
	local character = player.Character or player.CharacterAdded:Wait()
	if character then
		local humanoid = character:FindFirstChild("Humanoid")
		if humanoid then
			local tool = humanoid:FindFirstChildOfClass("Tool")
			if tool and (tool.Name == "lock pick" or tool.Name == "Lock Pick") then
				return true, tool
			end
		end
		
		-- التحقق من اليد اليمنى
		local rightHand = character:FindFirstChild("RightHand")
		if rightHand then
			for _, tool in ipairs(rightHand:GetChildren()) do
				if tool.Name == "lock pick" or tool.Name == "Lock Pick" then
					return true, tool
				end
			end
		end
	end
	
	return false, nil
end

-- معالجة طلب التحقق من lock pick
LockPickCheckEvent.OnServerEvent:Connect(function(player)
	local hasLockPick = HasLockPick(player)
	LockPickCheckEvent:FireClient(player, hasLockPick)
end)

-- معالجة بدء السرقة
StartStealingEvent.OnServerEvent:Connect(function(player, partName)
	local hasLockPick, tool = HasLockPick(player)
	
	if hasLockPick then
		-- السماح للاعب ببدء السرقة
		StartStealingEvent:FireClient(player, true, partName)
		
		-- هنا يمكنك إضافة منطق السرقة (مثل خصم lock pick بعد الاستخدام، إضافة المال، إلخ)
		-- مثال: يمكنك حذف lock pick بعد استخدامه
		-- tool:Destroy()
	else
		-- رفض السرقة - لا يوجد lock pick
		StartStealingEvent:FireClient(player, false, "لا يوجد لديك lock pick!")
	end
end)

-- معالجة إيقاف السرقة (إذا انقطع الاتصال أو ترك اللاعب)
StopStealingEvent.OnServerEvent:Connect(function(player)
	StopStealingEvent:FireClient(player)
end)

print("Server Script جاهز - نظام سرقة البقالة")

