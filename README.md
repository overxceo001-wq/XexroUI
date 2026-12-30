# XexroUI

## เปิดผ่าน loadstring

เปิดเดโม Midnight ทั้ง 8 แท็บ:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/overxceo001-wq/XexroUI/main/Midnight.lua"))()
```

ทดสอบ ConfigManager ในสภาพแวดล้อมที่รองรับไฟล์:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/overxceo001-wq/XexroUI/main/ConfigTest.lua"))()
```

โหลดไลบรารีสำหรับสร้าง UI เอง:

```lua
local Xexro = loadstring(game:HttpGet("https://raw.githubusercontent.com/overxceo001-wq/XexroUI/main/Library.lua"))()
local window = Xexro:CreateWindow({Title="XexroUI",Theme="Midnight",MidnightControls=true,ShowPlayer=false})
local tab = window:AddTab({Title="หน้าหลัก",Icon="house"})
tab:AddToggle({Title="แสดง HUD",Flag="hud",Callback=function(value) window:SetStatsHUD(value) end})
```

## เปิดใน Roblox Studio

`Library.lua` คืนตารางไลบรารี ไม่เปิดหน้าต่างเอง เลือกฉากที่ต้องการแล้วกด **Play** ใน Roblox Studio

| ฉาก | โค้ดตัวอย่าง | สิ่งที่ลองได้ |
|---|---|---|
| `XexroMidnight.rbxlx` | `Midnight.client.lua` | หน้าหลัก ตั้งค่า อุปกรณ์ ธีมและเสียง ฉากหลัง HUD ประวัติ และทดลอง UI |
| `XexroTest.rbxlx` | `Test.client.lua` | ทดสอบ ConfigManager ดู `XEXRO CONFIG PASS` และชนิดที่เก็บใน Output |

ใช้ LocalScript ตัวอย่างทีละตัวกับ `Library` ตัวเดียว ใน Midnight ลอง Ctrl+K ค้นหาคำสั่ง Ctrl+F กรองรายการ ลากมุมปรับขนาด และ Right Ctrl ซ่อนหรือเปิดหน้าต่าง โปรไฟล์ Quick ใน Midnight เป็นแบบชั่วคราว หากต้องการทดสอบการเก็บข้ามเซสชันให้ใช้ฉาก Config กับเกมทดสอบที่เผยแพร่แล้ว

ตัวทดสอบสร้างคอนฟิกชื่อสุ่ม เปลี่ยนค่า Toggle, Slider, Dropdown และ Input โหลดกลับ ตรวจ Callback แล้วลบเฉพาะคอนฟิกทดสอบ ปุ่มด้านล่างใช้ `MyConfig` สำหรับทดสอบด้วยตัวเอง

## ติดตั้งใน Studio

1. ที่ `StarterPlayer > StarterPlayerScripts` สร้าง ModuleScript ชื่อ `Library` แล้ววางเนื้อหา `Library.lua`
2. ที่เดียวกันสร้าง LocalScript ชื่อ `Test` จาก `Test.client.lua` หรือใช้ตัวอย่างด้านล่าง
3. ถ้าจะใช้ DataStore ให้สร้าง Script ใน `ServerScriptService` จาก `XexroConfig.server.lua` เพียงครั้งเดียว สคริปต์นี้สร้าง `ReplicatedStorage.XexroConfig` ให้เอง

```lua
local Xexro = require(script.Parent:WaitForChild("Library"))
local window = Xexro:CreateWindow({
    Title = "XexroUI", Theme = "Midnight", MidnightControls = true,
    Folder = "MyGame", ConfigStorage = "Auto", ShowPlayer = false,
})
local tab = window:AddTab({Title = "ตั้งค่า", Icon = "settings"})
tab:AddToggle({Title = "แสดง HUD", Flag = "hud", Default = false,
    Callback = function(value) print("HUD", value) end})
local manager = window.ConfigManager
local profile = manager:CreateConfig("Main")
tab:AddButton({Title = "บันทึก", Callback = function()
    local ok, info = profile:Save()
    if not ok then warn(info)
    elseif info == "SessionOnly" then print("บันทึกชั่วคราวจนออกจากเกม")
    else print("บันทึกแล้ว") end
end})
tab:AddButton({Title = "โหลด", Callback = function()
    local ok, err = profile:Load()
    if not ok then warn(err) end
end})
```

## ใช้ลิงก์ GitHub

สำหรับสภาพแวดล้อม Luau ที่รองรับ `game:HttpGet` และ `loadstring` หากต้องการตรึงเวอร์ชันให้ใช้รหัส commit แทน `main`:

```lua
local url = "https://raw.githubusercontent.com/overxceo001-wq/XexroUI/main/Library.lua"
local chunk, err = loadstring(game:HttpGet(url), "XexroUI")
assert(chunk, err)
local Xexro = chunk()
```

ใน Studio ใช้ ModuleScript ตามขั้นตอนข้างบน การตั้งค่าไม่ถูกส่งไป GitHub

## ConfigManager

- `ConfigStorage = "Auto"` เลือก `File` เมื่อมีฟังก์ชันไฟล์ครบ มิฉะนั้นเลือก `DataStore` ระบุชื่อโหมดโดยตรงได้ ตรวจที่ `manager.Storage` และ `manager.Persistent` โดยสถานะ Persistent ไม่ได้รับประกันสิทธิ์เขียน ให้ตรวจผล `Save()` ด้วย
- `File` เก็บใน `XexroUI/<Folder>/<ชื่อ>.json` สูงสุด 20 ชุดต่อโฟลเดอร์ ใช้ Folder ต่างกันในแต่ละเกมและบัญชีที่ใช้เครื่องร่วมกัน
- `DataStore` เก็บใน `XexroConfigs_v1` แยกตาม UserId สูงสุด 20 ชุดรวมทุกโฟลเดอร์ต่อผู้เล่นในเกมเดียวกัน จำกัด 10 คำขอติดกัน เติม 1 คำขอทุก 3 วินาที ควรรอคำขอก่อนหน้าจบ
- เกมที่ `GameId == 0` ใช้หน่วยความจำชั่วคราวของเซิร์ฟเวอร์ `Save()` คืน `true, "SessionOnly"` ออกจากเกมแล้วค่าหาย ทดสอบข้ามเซสชันในเกมทดสอบที่เผยแพร่แล้วและเปิดสิทธิ์ Studio เข้าถึง API Services เมื่อทดสอบจาก Studio
- `CreateConfig(name)` สร้างตัวจัดการ ยังไม่เขียนข้อมูลจนเรียก `Save()` ใช้ชื่อและ Folder ยาวไม่เกิน 64 ไบต์ ไม่มีจุด เครื่องหมายพาธ อักขระควบคุม หรือช่องว่างหัวท้าย ขนาด JSON ไม่เกิน 32 KiB ต่อชุด
- `profile:Save()`, `profile:Load()`, `profile:Delete()` คืน `true` เมื่อสำเร็จ หรือ `false, สาเหตุ` เมื่อผิดพลาด `manager:AllConfigs()` คืนรายชื่อเรียงตามชื่อ หรือ `nil, สาเหตุ`
- โหลดหลังสร้างคอนโทรลแล้ว ใช้ `Id` หรือ `Flag` ที่ไม่ซ้ำทั้งหน้าต่าง ถ้าใส่ทั้งคู่ `Id` มาก่อน สำหรับแท็บ lazy ให้ประกาศ `OptionIds` ด้วย `SkipConfig=true` ตัดค่าที่ไม่ต้องเก็บออก เช่น ข้อมูลชั่วคราว เมนู `AddPullDownButton` ไม่บันทึกคำสั่ง
- ค่าใน JSON ที่อ่านไม่ได้จะไม่ถูกโหลด หาก JSON อ่านได้แต่ชื่อหรือชนิดบางค่าไม่ตรง `Load()` จะรายงานชื่อที่ผิด ส่วนที่ใช้ได้อาจเปลี่ยนค่าและเรียก Callback ไปแล้ว ไม่มีการย้อนกลับอัตโนมัติ
- `SaveProfile` เดิมเก็บเฉพาะอายุของหน้าต่าง ส่วน `XexroPreferences` ใช้กับ Input Studio แยกจาก ConfigManager

เครดิตและเงื่อนไขของ Fluent และชุดไอคอนอยู่ต้น `Library.lua`
