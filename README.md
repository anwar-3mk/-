# نظام سرقة البقالة في Roblox

نظام كامل لسرقة البقالة يتضمن ProximityPrompt وواجهة برتقالية مع شريط تقدم.

## الملفات المطلوبة

1. **ServerScript.lua** - يوضع في `ServerScriptService`
2. **ClientScript.lua** - يوضع في `StarterPlayer > StarterPlayerScripts` أو `StarterGui`
3. **ProximityPromptScript.lua** - يوضع داخل كل جزء (Part) تريد سرقته

## خطوات الإعداد

### 1. إعداد Server Script
- افتح Roblox Studio
- اذهب إلى `ServerScriptService`
- أنشئ `Script` جديد وسمه `StealingSystem`
- انسخ محتوى `ServerScript.lua` والصقه في السكريبت

### 2. إعداد Client Script
- اذهب إلى `StarterPlayer > StarterPlayerScripts`
- أنشئ `LocalScript` جديد وسمه `StealingGUI`
- انسخ محتوى `ClientScript.lua` والصقه في السكريبت

### 3. إعداد ProximityPrompt على الجزء
- اختر الجزء (Part) الذي تريد سرقته
- أضف `ProximityPrompt` إليه من قسم "Explorer" (انقر بالزر الأيمن > Insert Object > ProximityPrompt)
- أضف `LocalScript` جديد داخل الجزء نفسه
- انسخ محتوى `ProximityPromptScript.lua` والصقه في السكريبت

### 4. إعداد عنصر lock pick
- أنشئ `Tool` جديد في Workspace
- سمه `lock pick` أو `Lock Pick` (يجب أن يطابق الاسم تماماً)
- يمكنك إضافة موديل للـ Tool حسب رغبتك
- احفظ Tool في `ServerStorage` أو `ReplicatedStorage` لتوزيعه على اللاعبين

## المميزات

- ✅ ProximityPrompt يظهر حرف E ونص "سرقة البقالة" عند الاقتراب
- ✅ التحقق التلقائي من وجود lock pick قبل السماح بالسرقة
- ✅ واجهة برتقالية جميلة مع شريط تقدم
- ✅ عداد نسبة الإنجاز
- ✅ نقاط متحركة تظهر التقدم

## التخصيص

### تغيير مدة السرقة
في ملف `ClientScript.lua`، ابحث عن السطر:
```lua
local stealingDuration = 10
```
وغير الرقم `10` إلى المدة المطلوبة (بالثواني).

### تغيير لون الواجهة
في ملف `ClientScript.lua`، يمكنك تغيير الألوان:
- `BackgroundColor3` - لون الخلفية الرئيسي
- `Color3.fromRGB(255, 140, 0)` - اللون البرتقالي الحالي

### تغيير عدد نقاط التقدم
في ملف `ClientScript.lua`، ابحث عن:
```lua
local totalDots = 12
```
وغير الرقم حسب رغبتك.

## ملاحظات

- تأكد من أن اسم Tool هو `lock pick` بالضبط
- يمكن تعديل المسافة القصوى للتفعيل في `ProximityPromptScript.lua`
- يمكن إضافة منطق إضافي بعد انتهاء السرقة (مثل إضافة المال) في `ServerScript.lua`

