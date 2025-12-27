-- Local Script: يوضع في StarterPlayer > StarterPlayerScripts أو StarterGui
-- هذا السكريبت يعرض واجهة السرقة البرتقالية مع شريط التقدم

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- الانتظار على RemoteEvents
local LockPickCheckEvent = ReplicatedStorage:WaitForChild("LockPickCheck")
local StartStealingEvent = ReplicatedStorage:WaitForChild("StartStealing")
local StopStealingEvent = ReplicatedStorage:WaitForChild("StopStealing")

-- إنشاء ScreenGui للواجهة
local stealingGui = Instance.new("ScreenGui")
stealingGui.Name = "StealingGui"
stealingGui.ResetOnSpawn = false
stealingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
stealingGui.Parent = playerGui

-- Frame الرئيسي (لون برتقالي)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 140, 0) -- برتقالي
mainFrame.BorderSizePixel = 0
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -75)
mainFrame.Size = UDim2.new(0, 400, 0, 150)
mainFrame.Visible = false
mainFrame.Parent = stealingGui

-- إضافة Corner
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- إضافة Stroke
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 200, 100)
stroke.Thickness = 2
stroke.Parent = mainFrame

-- الأيقونة (أيسر)
local iconFrame = Instance.new("Frame")
iconFrame.Name = "IconFrame"
iconFrame.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- برتقالي فاتح
iconFrame.BorderSizePixel = 0
iconFrame.Position = UDim2.new(0, 15, 0, 15)
iconFrame.Size = UDim2.new(0, 50, 0, 50)
iconFrame.Parent = mainFrame

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(0, 8)
iconCorner.Parent = iconFrame

-- رمز الأيقونة (C-shape أو سهم دائري)
local iconLabel = Instance.new("TextLabel")
iconLabel.Name = "IconLabel"
iconLabel.BackgroundTransparency = 1
iconLabel.Size = UDim2.new(1, 0, 1, 0)
iconLabel.Font = Enum.Font.GothamBold
iconLabel.Text = "⟳"
iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
iconLabel.TextScaled = true
iconLabel.Parent = iconFrame

-- نص "جاري السرقة"
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0, 80, 0, 15)
titleLabel.Size = UDim2.new(0, 200, 0, 30)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "جاري السرقة"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextScaled = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- Frame لشريط التقدم
local progressFrame = Instance.new("Frame")
progressFrame.Name = "ProgressFrame"
progressFrame.BackgroundTransparency = 1
progressFrame.Position = UDim2.new(0, 80, 0, 50)
progressFrame.Size = UDim2.new(0, 250, 0, 30)
progressFrame.Parent = mainFrame

-- إنشاء نقاط شريط التقدم
local dots = {}
local dotSize = 15
local dotSpacing = 5
local totalDots = 12

for i = 1, totalDots do
	local dot = Instance.new("Frame")
	dot.Name = "Dot" .. i
	dot.BackgroundColor3 = Color3.fromRGB(100, 100, 100) -- رمادي (غير مكتمل)
	dot.BorderSizePixel = 0
	dot.Size = UDim2.new(0, dotSize, 0, dotSize)
	dot.Position = UDim2.new(0, (i - 1) * (dotSize + dotSpacing), 0.5, -dotSize/2)
	dot.Parent = progressFrame
	
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(0, dotSize/2)
	dotCorner.Parent = dot
	
	table.insert(dots, dot)
end

-- نسبة الإنجاز
local percentageLabel = Instance.new("TextLabel")
percentageLabel.Name = "PercentageLabel"
percentageLabel.BackgroundTransparency = 1
percentageLabel.Position = UDim2.new(1, -80, 0, 15)
percentageLabel.Size = UDim2.new(0, 70, 0, 60)
percentageLabel.Font = Enum.Font.GothamBold
percentageLabel.Text = "0%"
percentageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
percentageLabel.TextScaled = true
percentageLabel.TextXAlignment = Enum.TextXAlignment.Right
percentageLabel.Parent = mainFrame

-- متغيرات
local isStealing = false
local currentProgress = 0
local stealingConnection = nil

-- ========== واجهة الاختبار (Minigame) ==========
-- Frame الرئيسي للاختبار (برتقالي)
local testGui = Instance.new("ScreenGui")
testGui.Name = "TestGui"
testGui.ResetOnSpawn = false
testGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
testGui.Parent = playerGui

local testFrame = Instance.new("Frame")
testFrame.Name = "TestFrame"
testFrame.BackgroundColor3 = Color3.fromRGB(255, 140, 0) -- برتقالي
testFrame.BorderSizePixel = 0
testFrame.Position = UDim2.new(0.5, -250, 0.5, -60)
testFrame.Size = UDim2.new(0, 500, 0, 120)
testFrame.Visible = false
testFrame.Parent = testGui

local testCorner = Instance.new("UICorner")
testCorner.CornerRadius = UDim.new(0, 10)
testCorner.Parent = testFrame

local testStroke = Instance.new("UIStroke")
testStroke.Color = Color3.fromRGB(255, 200, 100)
testStroke.Thickness = 2
testStroke.Parent = testFrame

-- Frame للأزرار والحقول
local buttonsFrame = Instance.new("Frame")
buttonsFrame.Name = "ButtonsFrame"
buttonsFrame.BackgroundTransparency = 1
buttonsFrame.Position = UDim2.new(0, 20, 0, 20)
buttonsFrame.Size = UDim2.new(1, -40, 0, 80)
buttonsFrame.Parent = testFrame

-- إنشاء 3 أزرار E
local testButtons = {}
local buttonSize = 60
local buttonSpacing = 10
local totalButtons = 3

for i = 1, totalButtons do
	local button = Instance.new("TextButton")
	button.Name = "Button" .. i
	button.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- برتقالي فاتح
	button.BorderSizePixel = 0
	button.Size = UDim2.new(0, buttonSize, 0, buttonSize)
	button.Position = UDim2.new(0, (i - 1) * (buttonSize + buttonSpacing), 0, 0)
	button.Font = Enum.Font.GothamBold
	button.Text = "E"
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextScaled = true
	button.Visible = false -- غير مرئي في البداية
	button.Parent = buttonsFrame
	
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 8)
	buttonCorner.Parent = button
	
	table.insert(testButtons, button)
end

-- حقل فارغ (على اليمين)
local emptyField = Instance.new("Frame")
emptyField.Name = "EmptyField"
emptyField.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
emptyField.BorderSizePixel = 0
emptyField.Position = UDim2.new(0, totalButtons * (buttonSize + buttonSpacing) + 10, 0, 0)
emptyField.Size = UDim2.new(0, 200, 0, buttonSize)
emptyField.Parent = buttonsFrame

local emptyFieldCorner = Instance.new("UICorner")
emptyFieldCorner.CornerRadius = UDim.new(0, 8)
emptyFieldCorner.Parent = emptyField

local emptyFieldStroke = Instance.new("UIStroke")
emptyFieldStroke.Color = Color3.fromRGB(255, 255, 255)
emptyFieldStroke.Thickness = 2
emptyFieldStroke.Parent = emptyField

-- متغيرات الاختبار
local currentButtonIndex = 1
local testActive = false
local testConnection = nil

-- دالة لتحديث شريط التقدم
local function updateProgress(percentage)
	percentage = math.clamp(percentage, 0, 100)
	currentProgress = percentage
	
	-- تحديث النص
	percentageLabel.Text = math.floor(percentage) .. "%"
	
	-- تحديث النقاط
	local filledDots = math.ceil((percentage / 100) * totalDots)
	for i, dot in ipairs(dots) do
		if i <= filledDots then
			-- نقاط مكتملة - برتقالي فاتح
			dot.BackgroundColor3 = Color3.fromRGB(255, 200, 100)
		else
			-- نقاط غير مكتملة - رمادي
			dot.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
		end
	end
end

-- دالة لبدء السرقة
local function startStealing(duration)
	if isStealing then return end
	
	isStealing = true
	mainFrame.Visible = true
	currentProgress = 0
	updateProgress(0)
	
	local startTime = tick()
	local elapsed = 0
	
	-- حلقة تحديث التقدم
	stealingConnection = game:GetService("RunService").Heartbeat:Connect(function()
		elapsed = tick() - startTime
		local progress = (elapsed / duration) * 100
		
		if progress >= 100 then
			progress = 100
			updateProgress(progress)
			
			-- انتهت السرقة - ابدأ الاختبار
			wait(0.5)
			stopStealing()
			startTest()
		else
			updateProgress(progress)
		end
	end)
end

-- دالة لإيقاف السرقة
local function stopStealing()
	if stealingConnection then
		stealingConnection:Disconnect()
		stealingConnection = nil
	end
	
	isStealing = false
	mainFrame.Visible = false
	currentProgress = 0
	updateProgress(0)
end

-- الاستماع لبدء السرقة من Server
StartStealingEvent.OnClientEvent:Connect(function(success, message)
	if success then
		-- مدة السرقة (بالثواني) - يمكنك تعديلها
		local stealingDuration = 10
		startStealing(stealingDuration)
	else
		-- رسالة خطأ
		print(message or "فشلت العملية")
	end
end)

-- الاستماع لإيقاف السرقة
StopStealingEvent.OnClientEvent:Connect(function()
	stopStealing()
end)

-- ========== دوال الاختبار ==========

local buttonStartTime = 0
local buttonTimer = nil
local currentFlashTween = nil

-- دالة لإظهار زر معين
local function showButton(index)
	if index > #testButtons then return end
	
	currentButtonIndex = index
	buttonStartTime = tick()
	
	-- إخفاء جميع الأزرار
	for i, button in ipairs(testButtons) do
		button.Visible = false
		if currentFlashTween then
			currentFlashTween:Cancel()
		end
	end
	
	-- إظهار الزر الحالي
	local currentButton = testButtons[index]
	currentButton.Visible = true
	currentButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- برتقالي فاتح
	
	-- تأثير وميض
	currentFlashTween = TweenService:Create(
		currentButton,
		TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true),
		{BackgroundColor3 = Color3.fromRGB(255, 200, 100)}
	)
	currentFlashTween:Play()
	
	-- مؤقت 3 ثوانٍ
	if buttonTimer then
		buttonTimer:Disconnect()
	end
	
	buttonTimer = game:GetService("RunService").Heartbeat:Connect(function()
		if not testActive then
			buttonTimer:Disconnect()
			return
		end
		
		local elapsed = tick() - buttonStartTime
		if elapsed >= 3 then
			-- انتهى الوقت - فشل الاختبار
			buttonTimer:Disconnect()
			resetTest()
		end
	end)
end

-- دالة لإعادة الاختبار
local function resetTest()
	testActive = false
	
	if testConnection then
		testConnection:Disconnect()
		testConnection = nil
	end
	
	if buttonTimer then
		buttonTimer:Disconnect()
		buttonTimer = nil
	end
	
	if currentFlashTween then
		currentFlashTween:Cancel()
		currentFlashTween = nil
	end
	
	-- إخفاء جميع الأزرار مع لون أحمر (خطأ)
	for i, button in ipairs(testButtons) do
		button.BackgroundColor3 = Color3.fromRGB(255, 0, 0) -- أحمر
	end
	
	wait(0.5)
	
	-- إعادة الاختبار
	testFrame.Visible = false
	wait(0.3)
	startTest()
end

-- دالة لبدء الاختبار
local function startTest()
	testActive = true
	currentButtonIndex = 1
	testFrame.Visible = true
	
	-- إعادة تعيين جميع الأزرار
	for i, button in ipairs(testButtons) do
		button.Visible = false
		button.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- برتقالي فاتح (افتراضي)
	end
	
	-- إظهار الزر الأول
	showButton(1)
	
	-- الاستماع للضغط على E
	if testConnection then
		testConnection:Disconnect()
	end
	
	testConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		
		if input.KeyCode == Enum.KeyCode.E and testActive then
			-- التحقق من الزر الصحيح
			if currentButtonIndex <= #testButtons then
				local currentButton = testButtons[currentButtonIndex]
				
				-- إيقاف المؤقت
				if buttonTimer then
					buttonTimer:Disconnect()
					buttonTimer = nil
				end
				
				if currentFlashTween then
					currentFlashTween:Cancel()
					currentFlashTween = nil
				end
				
				-- تغيير لون الزر عند الضغط (نجاح)
				currentButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0) -- أخضر
				wait(0.2)
				currentButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0) -- عودة للبرتقالي
				
				-- إخفاء الزر الحالي
				currentButton.Visible = false
				
				-- الانتقال للزر التالي
				currentButtonIndex = currentButtonIndex + 1
				
				if currentButtonIndex <= #testButtons then
					-- إظهار الزر التالي
					wait(0.3)
					showButton(currentButtonIndex)
				else
					-- نجح الاختبار!
					testActive = false
					testFrame.Visible = false
					
					if testConnection then
						testConnection:Disconnect()
						testConnection = nil
					end
					
					if buttonTimer then
						buttonTimer:Disconnect()
						buttonTimer = nil
					end
					
					if currentFlashTween then
						currentFlashTween:Cancel()
						currentFlashTween = nil
					end
					
					-- هنا يمكنك إضافة ما يحدث بعد نجاح الاختبار
					-- مثل: إضافة المال، رسالة نجاح، إلخ
					print("نجح الاختبار!")
					
					-- يمكنك إضافة RemoteEvent لإعلام Server بالنجاح
					-- SuccessEvent:FireServer()
				end
			end
		end
	end)
end

-- تنظيف عند مغادرة اللاعب
Players.PlayerRemoving:Connect(function(leavingPlayer)
	if leavingPlayer == player then
		stopStealing()
		if testConnection then
			testConnection:Disconnect()
		end
		testActive = false
		testFrame.Visible = false
	end
end)

print("Client Script جاهز - واجهة السرقة والاختبار")

