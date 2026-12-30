local players=game:GetService("Players")
local http=game:GetService("HttpService")
local store
if game.GameId~=0 then
    store=game:GetService("DataStoreService"):GetDataStore("XexroConfigs_v1")
end
local limits,session={},{}
players.PlayerRemoving:Connect(function(player)
    limits[player]=nil
    session[player]=nil
end)
local function valid(s: string?)
    return type(s)=="string" and #s>0 and #s<=64 and utf8.len(s)
        and not s:find('[%c<>:"/\\|?*.]') and not s:find("^%s") and not s:find("%s$")
end
local function validate(json: string)
    assert(type(json)=="string" and #json<=32768 and utf8.len(json),"Invalid config size")
    assert(json:match("^%s*{") or json:match("^%s*%[%s*%]%s*$"),"Expected settings object")
    assert(type(http:JSONDecode(json))=="table","Invalid JSON")
end
local function handle(player,action,folder,name,json)
    assert(valid(folder) and (action=="list" or valid(name)),"Invalid config path")
    assert(action=="save" or action=="load" or action=="delete" or action=="list","Invalid operation")
    local key="user_"..player.UserId
    local prefix=folder.."/"
    local id=prefix..(name or "")
    if action=="save" or action=="delete" then
        if action=="save" then validate(json) end
        local function update(previous)
            local entries=table.clone(previous or {})
            if action=="delete" then
                assert(entries[id],"Config not found")
                entries[id]=nil
            else
                local count=0
                for _ in pairs(entries) do count+=1 end
                assert(entries[id] or count<20,"Maximum 20 configs per player")
                entries[id]=json
            end
            return entries
        end
        if store then store:UpdateAsync(key,update) else session[player]=update(session[player]) end
        return true
    end
    local entries
    if store then entries=store:GetAsync(key) else entries=session[player] end
    entries=entries or {}
    if action=="load" then return assert(entries[id],"Config not found") end
    local names={}
    for path in pairs(entries) do
        if path:sub(1,#prefix)==prefix then table.insert(names,path:sub(#prefix+1)) end
    end
    table.sort(names)
    return names
end
local remote=Instance.new("RemoteFunction")
remote.Name="XexroConfig"
remote.OnServerInvoke=function(player,...)
    local now=os.clock()
    local state=limits[player] or {tokens=10,last=now}
    limits[player]=state
    state.tokens=math.min(10,state.tokens+(now-state.last)/3)
    state.last=now
    if state.busy or state.tokens<1 then return false,"Busy, try again later" end
    state.tokens-=1
    state.busy=true
    local ok,value=pcall(handle,player,...)
    state.busy=false
    return ok,value
end
remote.Parent=game:GetService("ReplicatedStorage")
