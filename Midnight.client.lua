local Xexro = require(script.Parent:WaitForChild("Library"))
local window = Xexro:CreateWindow({
    Title = "XexroUI", SubTitle = "", MidnightControls=true,
    Theme = "Midnight", Accent = "Violet", Icon = "gamepad-2",
    Size = Vector2.new(1000, 680), StatsHUD = true, BlurSize = 6,
    Columns = 2, ShowPlayer = false,
})
window:EnableNavigation()
local home = window:AddTab({Title = "หน้าหลัก", Icon = "gravity:house", Columns=1})
local settings = window:AddTab({Title = "ตั้งค่า", Icon = "gravity:gear",Category="ระบบ"})
local devices = window:AddInputStudio({Bindings={
    W="เดินหน้า", A="เดินซ้าย", S="ถอยหลัง", D="เดินขวา", Space="กระโดด",
    RightControl="เปิดหรือย่อ Xexro", MouseButton1="เลือก / ลาก", MouseButton2="หมุนกล้อง",
    MouseButton3="คลิกล้อเมาส์", MouseWheel="ซูมกล้อง",
}})

window:AddMapSummary(home)
window:AddDashboard(home)
home:AddToggle({Id = "stats", Title = "แสดง FPS และ Ping นอกหน้าต่าง", Icon = "gravity:display-pulse",
    Description = "ลากแถบตัวเลขเพื่อย้ายตำแหน่ง", Default = true,
    Callback = function(value) window:SetStatsHUD(value) end})
local render=settings:AddForm("ภาพและประสิทธิภาพ")
window:AddPerformanceSettings(render,settings)
window.PerformanceLabel.Parent.LayoutOrder=1
render:AddToggle({Id="transparent",Title="กระจกโปร่งแสง",Icon="layers",Default=true,
    Callback=function(value) window:SetTransparency(value) end})
local layout=settings:AddForm("หน้าต่างและอุปกรณ์")
layout:AddToggle({Id="editHUD",Title="จัดตำแหน่ง HUD",Description="ลากแถบ FPS และอุปกรณ์ ปิดเพื่อล็อก",Icon="move",
    Default=window.HUDEditMode,Callback=function(value) window:SetHUDEditMode(value) end})
window:AddTab({Title="ธีมและเสียง",Icon="gravity:palette",Category="ปรับแต่ง",OptionIds={
    "presetTheme","soundOpen","soundClose","soundClick","soundNotify","studioName","studioSurface",
    "studioRow","studioHover","studioText","studioSubText","studioAccent",
},SearchTitles={
    "ธีมสำเร็จรูป",
    "เปิดหน้าต่าง","ปิดหน้าต่าง","คลิกปุ่ม","แจ้งเตือน","ชื่อธีม","พื้นหน้าต่าง","พื้นรายการ",
    "เมื่อชี้เมาส์","ข้อความ","คำอธิบาย","สีเน้น","บันทึกและใช้ธีม",
},Load=function(tab)
    tab:AddDropdown({Title="ธีมสำเร็จรูป",Id="presetTheme",Default="Midnight",Icon="gravity:brush",
        Values={"Midnight","Obsidian","Nebula","Arctic","Crimson","Titanium","Emerald"},
        Callback=function(name) window:SetTheme(name,true) end})
    window:AddSoundSettings(tab)
    window:AddThemeStudio(tab)
end})
layout:AddButton({Title = "คืนตำแหน่ง FPS และ Ping", Icon = "gravity:pin", Callback = function() window:ResetStatsHUD() end})
layout:AddButton({Title = "คีย์บอร์ด เมาส์ และความเบลอ", Icon = "gravity:sliders", Callback = devices.Open})
layout:AddDropdown({Id = "accentPreset", Title = "สีเน้น", Icon = "gravity:bucket-paint", Default = "Violet",
    Values = {"ตามธีม","Violet", "Sky", "Blue", "Mint", "Amber", "Rose"}, OptionColors = Xexro.AccentPresets,
    Callback = function(value) window:SetAccent(Xexro.AccentPresets[value]) end})
window:AddCommand({Id="page.filter",Title="ค้นหาในหน้านี้",Keywords="filter search",Icon="search",Callback=function()
    window:SearchPage()
end})
window:AddCommand({Id = "profile.save", Title = "บันทึกโปรไฟล์ชั่วคราว", Keywords = "save profile", Icon = "gravity:file-check",
    Callback = function()
        window:SaveProfile("Quick")
        window:Notify({Type = "Success", Title = "บันทึกโปรไฟล์แล้ว", Content = "ใช้ได้จนกว่าจะออกจากเกม"})
    end})
window:AddCommand({Id = "profile.load", Title = "เรียกคืนโปรไฟล์ชั่วคราว", Keywords = "load profile", Icon = "gravity:folder-open",
    Callback = function()
        local ok, failed = window:LoadProfile("Quick")
        local message = ok and "เรียกคืนโปรไฟล์แล้ว" or (#failed > 0 and "คืนค่าได้บางส่วน" or "ยังไม่ได้บันทึกโปรไฟล์")
        window:Notify({Type = ok and "Success" or "Warning", Title = message, Content = table.concat(failed, ", ")})
    end})
local shortcuts=settings:AddParagraph({Title = "ปุ่มลัด", Content = "Ctrl+F ค้นหาในหน้านี้     Ctrl+K ค้นหาคำสั่ง     Right Ctrl ซ่อนหรือเปิดหน้าต่าง\nพิมพ์ profile ในช่องคำสั่งเพื่อบันทึกหรือเรียกคืนค่าชั่วคราว"})
shortcuts.Parent.LayoutOrder=2
local visual=window:AddTab({Title="ฉากหลัง",Icon="gravity:picture",Category="ปรับแต่ง"})
window:AddVisualSettings(visual)
local overlays=window:AddTab({Title="HUD",Icon="gravity:display",Category="ระบบ"})
window:AddOverlaySettings(overlays)
local studio=window:AddTab({Title="ประวัติ",Icon="gravity:clock-arrow-rotate-left",Category="ระบบ"})
window:AddStudioSettings(studio)
window:AddTab({Title="ทดลอง UI",Icon="gravity:code",Category="ปรับแต่ง",SearchTitles={
    "หัวข้อ","ประเภท","ป้ายกำกับ","แสดงจนกว่าจะปิด","สัดส่วนเวลา","เวลา (วินาที)","ปุ่มส่งตัวอย่าง",
    "ส่งตัวอย่าง","เปิดกล่องโต้ตอบ","สี ภาพ และวิดีโอ","ตัวอย่างสีสามมิติ","สีวัตถุ","ภาพตัวอย่าง",
    "วิดีโอจาก Roblox","วิดีโอ","เล่นซ้ำ","รหัสวิดีโอ","เล่น / หยุดชั่วคราว","ตัวอย่าง Luau",
},Load=function(tab)
    window:AddPlayground(tab)
end})
