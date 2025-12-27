-- Server Script: يوضع في ServerScriptService
-- هذا السكريبت ينشئ ProximityPrompt على الأجزاء المطلوبة

-- يمكنك تحديد أسماء الأجزاء التي تريد إضافة ProximityPrompt لها
-- أو اتركه فارغاً لإنشاء ProximityPrompt على جميع الأجزاء التي تحتوي على LocalScript

local partName = "ProximityPrompt" -- اسم الجزء (غير مطلوب - يمكن حذفه لتفعيله على جميع الأجزاء)

-- إذا كان partName فارغاً، سيتم البحث عن جميع الأجزاء
if partName == "" then partName = nil end

-- دالة لإنشاء ProximityPrompt على جزء
local function setupProximityPrompt(part)
	if not part or not part:IsA("BasePart") then
		return
	end
	
	-- التحقق من وجود ProximityPrompt
	local existingPrompt = part:FindFirstChildOfClass("ProximityPrompt")
	if existingPrompt then
		print("ProximityPrompt موجود بالفعل على: " .. part.Name)
		return existingPrompt
	end
	
	-- إنشاء ProximityPrompt جديد
	local proximityPrompt = Instance.new("ProximityPrompt")
	proximityPrompt.Name = "StealingPrompt"
	proximityPrompt.ActionText = "سرقة البقالة"
	proximityPrompt.KeyboardKeyCode = Enum.KeyCode.E
	proximityPrompt.HoldDuration = 0
	proximityPrompt.MaxActivationDistance = 10
	proximityPrompt.Enabled = true
	proximityPrompt.RequiresLineOfSight = false
	proximityPrompt.AutoLocalize = false
	proximityPrompt.Parent = part
	
	print("تم إنشاء ProximityPrompt على Server للجزء: " .. part.Name)
	return proximityPrompt
end

-- البحث عن الجزء/الأجزاء
if partName then
	-- البحث عن جزء محدد
	local function findPart()
		local workspace = game:GetService("Workspace")
		
		-- البحث في Workspace
		local part = workspace:FindFirstChild(partName)
		if part and part:IsA("BasePart") then
			setupProximityPrompt(part)
			return
		end
		
		-- البحث في جميع الأماكن
		for _, descendant in ipairs(workspace:GetDescendants()) do
			if descendant.Name == partName and descendant:IsA("BasePart") then
				setupProximityPrompt(descendant)
				return
			end
		end
		
		warn("لم يتم العثور على جزء باسم: " .. partName)
	end
	
	-- المحاولة فوراً
	findPart()
	
	-- الانتظار على جزء قد يتم إنشاؤه لاحقاً
	game:GetService("Workspace").DescendantAdded:Connect(function(descendant)
		if descendant.Name == partName and descendant:IsA("BasePart") then
			setupProximityPrompt(descendant)
		end
	end)
else
	-- إنشاء ProximityPrompt على جميع الأجزاء التي تحتوي على LocalScript باسم ProximityPromptScript
	local workspace = game:GetService("Workspace")
	
	for _, descendant in ipairs(workspace:GetDescendants()) do
		if descendant:IsA("BasePart") then
			local script = descendant:FindFirstChild("ProximityPromptScript")
			if script or descendant:FindFirstChildOfClass("LocalScript") then
				setupProximityPrompt(descendant)
			end
		end
	end
	
	-- مراقبة الأجزاء الجديدة
	workspace.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("BasePart") then
			local script = descendant:FindFirstChild("ProximityPromptScript")
			if script or descendant:FindFirstChildOfClass("LocalScript") then
				setupProximityPrompt(descendant)
			end
		end
	end)
end

print("Server Script لـ ProximityPrompt جاهز")

