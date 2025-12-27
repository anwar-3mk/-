-- Local Script: يوضع داخل الجزء (Part) المراد سرقته
-- هذا السكريبت يربط ProximityPrompt مع نظام السرقة

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- انتظار تحميل اللاعب
local player = Players.LocalPlayer
if not player then
	player = Players.PlayerAdded:Wait()
end

-- الانتظار على RemoteEvents
local LockPickCheckEvent = ReplicatedStorage:WaitForChild("LockPickCheck")
local StartStealingEvent = ReplicatedStorage:WaitForChild("StartStealing")

-- الحصول على الجزء
local part = script.Parent

-- التحقق من وجود ProximityPrompt (من النوع ProximityPrompt) أو إنشائه
local proximityPrompt = part:FindFirstChildOfClass("ProximityPrompt")
if not proximityPrompt then
	-- التحقق أيضاً بالاسم في حالة وجود واحد
	proximityPrompt = part:FindFirstChild("ProximityPrompt")
	if proximityPrompt and not proximityPrompt:IsA("ProximityPrompt") then
		proximityPrompt = nil
	end
end

-- إذا لم يوجد، أنشئ واحد جديد
if not proximityPrompt then
	proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.Name = "StealingPrompt" -- اسم مختلف لتجنب التضارب
	proximityPrompt.Parent = part
	print("تم إنشاء ProximityPrompt على جزء: " .. part.Name)
else
	print("تم العثور على ProximityPrompt موجود على جزء: " .. part.Name)
end

-- إعداد ProximityPrompt
proximityPrompt.ActionText = "سرقة البقالة"
proximityPrompt.KeyboardKeyCode = Enum.KeyCode.E
proximityPrompt.HoldDuration = 0
proximityPrompt.MaxActivationDistance = 10
proximityPrompt.Enabled = true
proximityPrompt.RequiresLineOfSight = false
proximityPrompt.AutoLocalize = false

-- التأكد من أن ProximityPrompt يعمل
wait(0.1) -- انتظر قليلاً للتأكد من التحميل
print("ProximityPrompt مفعل: " .. tostring(proximityPrompt.Enabled))
print("ProximityPrompt المسافة: " .. tostring(proximityPrompt.MaxActivationDistance))
print("ProximityPrompt النص: " .. proximityPrompt.ActionText)

-- عند الضغط على E
proximityPrompt.Triggered:Connect(function(player)
	-- التحقق من وجود lock pick
	LockPickCheckEvent:FireServer()
	
	-- الانتظار على رد من Server
	local hasLockPick = LockPickCheckEvent.OnClientEvent:Wait()
	
	if hasLockPick then
		-- بدء السرقة
		StartStealingEvent:FireServer(part.Name)
	else
		-- عرض رسالة للمستخدم
		local character = player.Character
		if character then
			local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				-- هنا يمكنك إضافة رسالة نصية فوق رأس اللاعب
				-- أو استخدام NotificationService
				warn("لا يوجد لديك lock pick!")
			end
		end
	end
end)

print("ProximityPrompt Script جاهز - جزء: " .. part.Name)

