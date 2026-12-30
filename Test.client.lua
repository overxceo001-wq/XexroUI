local Xexro=require(script.Parent:WaitForChild("Library",10))
assert(type(Xexro)=="table" and Xexro.CreateWindow,"Expected Library.lua")
local window=Xexro:CreateWindow({
    Title="XexroUI",Theme="Midnight",MidnightControls=true,ShowPlayer=false,
    Folder="ConfigTest",ConfigStorage="Auto",
})
local tab=window:AddTab({Title="ทดสอบ Config",Icon="settings"})
local enabled=tab:AddToggle({Title="แสดงข้อมูล",Flag="enabled",Default=false})
local amount=tab:AddSlider({Title="ความเข้ม",Id="amount",Min=0,Max=100,Step=1,Default=35})
local mode=tab:AddDropdown({Title="คุณภาพ",Flag="quality",Values={"Lite","Balanced","Ultra"},Default="Balanced"})
local lastText
local text=tab:AddInput({Title="ชื่อชุดทดสอบ",Flag="label",Default="Midnight",Callback=function(v) lastText=v end})
local manager=window.ConfigManager
local function report(ok,message)
    window:Notify({Title=ok and "สำเร็จ" or "ทำรายการไม่ได้",Content=tostring(message),Type=ok and "Success" or "Error"})
end
local profile=manager:CreateConfig("MyConfig")
tab:AddButton({Title="บันทึก MyConfig",Callback=function()
    local ok,err=profile:Save()
    report(ok,err=="SessionOnly" and "บันทึกชั่วคราวจนออกจากเกม" or err or "บันทึก MyConfig แล้ว")
end})
tab:AddButton({Title="โหลด MyConfig",Callback=function()
    local ok,err=profile:Load()
    report(ok,err or "โหลด MyConfig แล้ว")
end})
tab:AddButton({Title="ดูรายชื่อคอนฟิก",Callback=function()
    local names,err=manager:AllConfigs()
    report(names~=nil,err or (#names==0 and "ยังไม่มีคอนฟิก" or table.concat(names,", ")))
end})
tab:AddButton({Title="ลบ MyConfig",Callback=function()
    local ok,err=profile:Delete()
    report(ok,err or "ลบ MyConfig แล้ว")
end})
if manager.Storage=="DataStore" then
    assert(game:GetService("ReplicatedStorage"):WaitForChild("XexroConfig",10),"Install XexroConfig.server.lua")
end
local probe=manager:CreateConfig("probe_"..game:GetService("HttpService"):GenerateGUID(false))
assert(probe:Save())
local passed,reason=pcall(function()
    enabled:SetValue(true)
    amount:SetValue(80)
    mode:SetValue("Ultra")
    text.Text="changed"
    assert(probe:Load())
    assert(not enabled.Value and amount.Value==35 and mode.Value=="Balanced","Options did not restore")
    assert(text.Text=="Midnight" and lastText=="Midnight","Input did not restore")
    assert(table.find(assert(manager:AllConfigs()),probe.Name),"Missing saved config")
end)
assert(probe:Delete())
assert(passed,reason)
assert(not table.find(assert(manager:AllConfigs()),probe.Name),"Delete failed")
local backend=manager.Storage
if backend=="DataStore" and game.GameId==0 then backend="Studio session" end
print("XEXRO CONFIG PASS",backend)
report(true,"ทดสอบการบันทึกและโหลดผ่าน: "..backend)
