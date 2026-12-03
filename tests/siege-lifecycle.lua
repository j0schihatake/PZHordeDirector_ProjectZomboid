local loaded = true
package.preload['PZHordeDirector/Settings'] = function()
 return {infectRadius=function() return 10 end, housesToInfect=function() return 2 end}
end
Events = {OnGameStart={Add=function() end}}
function getCell()
 return {getGridSquare=function() return loaded and {} or nil end}
end
local raw=assert(io.open('common/media/lua/client/PZHordeDirector/Director.lua')):read('*a')
local api=assert(load(raw..'\nreturn {siegeStep=siegeStep, store=store}'))()
local p={getX=function() return 0 end,getY=function() return 0 end}
local squads={{id=1,x=0,y=0},{id=2,x=1,y=1}}
local function add(s,key,source,x)
 s.infectionSeq=s.infectionSeq+1
 s.infected[key]={x=x or 1,y=1,squad=source,seq=s.infectionSeq}
end
local s={squads=squads,infected={legacy={x=1,y=1}},attack=true}
local md={PZHordeDirector=s}
function getSpecificPlayer() return {getModData=function() return md end} end
assert(api.store()==s and not s.attack)
api.siegeStep(s,p,{1,1},squads);assert(not s.attack)
add(s,'far',1,100);api.siegeStep(s,p,{1,1},squads);assert(not s.attack)
add(s,'near',2);api.siegeStep(s,p,{1,1},squads);assert(s.attack and s.siegeSquad==2)
api.siegeStep(s,p,{0,1},squads);assert(s.attack)
loaded=false
api.siegeStep(s,p,{0,0},squads);api.siegeStep(s,p,{0,0},squads);assert(s.attack)
loaded=true
add(s,'during',1)
api.siegeStep(s,p,{1,0},squads);assert(s.attack)
api.siegeStep(s,p,{1,0},squads);assert(not s.attack)
api.siegeStep(s,p,{1,1},squads);assert(not s.attack)
add(s,'fresh',1);api.siegeStep(s,p,{1,1},squads);assert(s.attack and s.siegeSquad==1)
print('Horde Director: 9 siege assertions passed')
