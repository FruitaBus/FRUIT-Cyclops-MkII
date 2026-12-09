local root=arg[1] or '/tmp/mkii011'
local function load(p) dofile(root..'/'..p) end
unpack=unpack or table.unpack
UnitDefs={tankheavyassault={name='Cyclops',health=12000,metalcost=2200,speed=57,turnrate=450,objectname='corgol_512.s3o',script='tankheavyassault.lua',weapons={{def='cor_gol'},{def='slowbeam'}},weapondefs={cor_gol={weapontype='Cannon',damage={default=1000.1},range=450,reloadtime=3.5,customparams={burst=1},cegtag='cyclops_plasma_trail',explosiongenerator='custom:TESS',soundstart='weapon/cannon/rhino',soundhit='weapon/cannon/supergun_bass_boost'},slowbeam={weapontype='BeamLaser'}},customparams={}},factorytank={buildoptions={'tankcon','tankheavyassault','tankarty'}}}
load('gamedata/unitdefs_mod.lua')
local d=UnitDefs.fruit_cyclops_mkii
assert(d.health==16500 and d.metalcost==3300 and d.speed==46 and d.turnrate==380 and d.objectname=='corgol_512.s3o')
assert(d.weapondefs.cor_gol.reloadtime==3.5 and d.weapondefs.fruit_mkii_overdrive.reloadtime==1 and d.weapondefs.fruit_mkii_overdrive.damage.default==1000.1)
assert(#d.weapons==2 and d.weapons[2].def=='fruit_mkii_overdrive' and not d.weapondefs.slowbeam and UnitDefs.tankheavyassault.weapondefs.slowbeam)
assert(d.weapondefs.fruit_mkii_overdrive.cegtag==d.weapondefs.cor_gol.cegtag and d.weapondefs.fruit_mkii_overdrive.explosiongenerator==d.weapondefs.cor_gol.explosiongenerator and d.weapondefs.fruit_mkii_overdrive.soundstart==d.weapondefs.cor_gol.soundstart and d.weapondefs.fruit_mkii_overdrive.soundhit==d.weapondefs.cor_gol.soundhit and d.weapondefs.fruit_mkii_overdrive.customparams.reaim_time==5)
assert(#UnitDefs.tankheavyassault.weapons==2 and UnitDefs.tankheavyassault.health==12000 and UnitDefs.factorytank.buildoptions[3]=='fruit_cyclops_mkii')
print('PASS donor isolation, stats, slow beam removal, Redoubt-style cannon effects, factory insertion')
local frame=0;local rules={};local mode=0;local reload=0;local orders={};local desc={};local stun=false;local positions={[1]={0,0,0},[2]={0,0,-100},[3]={100,0,0},[4]={0,0,100},[5]={0,100,-100}}
local targetKind,target=1,2
local recoil=0
local hidden,scales,exploded={},{},{};local created=false
function piece(...) return ... end
function Hide(p) hidden[p]=true end
SFX={SMOKE=1,FALL=2,SHATTER=4,FIRE=8,EXPLODE_ON_HIT=16}
function Explode(p,fx) exploded[p]=fx end
unitID=1;script={};function include(p) assert(p=='tankheavyassault.lua');script.Create=function()created=true end;script.AimFromWeapon=function(n)return n end;script.QueryWeapon=script.AimFromWeapon;script.AimWeapon=function()return true end;script.BlockShot=function()return false end;script.Shot=function(n) if n==1 then recoil=recoil+1 end end end
Spring={UnitScript={Scale=function(p,v)scales[p]=v end},GetGameFrame=function()return frame end,GetUnitRulesParam=function(id,k)return rules[k] end,SetUnitRulesParam=function(id,k,v)rules[k]=v end,GetUnitWeaponTarget=function()return targetKind,true,target end}
load('scripts/fruit_cyclops_mkii.lua')
script.Create();assert(created and hidden.turret2 and hidden.sleeve2 and hidden.gun2 and hidden.firepoint2 and not hidden.turret1)
assert(scales.body==1.12 and scales.turret1==1.035 and scales.sleeve1==1.025 and rules.fruit_mkii_visual_scale==1.12)
assert(script.Killed(20000,16500)==2 and not exploded.gun2 and not exploded.turret2 and exploded.turret1)
assert(script.AimFromWeapon(2)==1 and script.QueryWeapon(2)==1)
assert(script.BlockShot(2,2)==true and script.BlockShot(1,2)==false)
print('PASS upper assembly hidden, native piece scaling, main muzzle routing, no auxiliary death debris')
local collision,rh,collisionCalls;collisionCalls=0
Spring.GetUnitCollisionVolumeData=function()return 64,64,64,0,8,-2,0,1,2 end
Spring.SetUnitCollisionVolumeData=function(id,...)collision={...};collisionCalls=collisionCalls+1 end
Spring.GetUnitRadius=function()return 32 end;Spring.GetUnitHeight=function()return 40 end
Spring.SetUnitRadiusAndHeight=function(id,r,h)rh={r,h} end
local env={SetCyclopsMkIIMode=SetCyclopsMkIIMode}
UnitDefNames={fruit_cyclops_mkii={id=1,weapons={{weaponDef=1},{weaponDef=3}}}}
UnitDefs[2]={canFly=false};UnitDefs[3]={canFly=true};WeaponDefs={[1]={reload=3.5,customParams={}},[2]={customParams={timeslow_onlyslow='1'}},[3]={}}
Game={mapSizeX=4096,mapSizeZ=4096};CMD={STOP=0,ATTACK=20,MOVE=10,FIRE_STATE=45,MOVE_STATE=50,ONOFF=85};CMDTYPE={ICON_UNIT_OR_MAP=5};GG={UpdateUnitAttributes=function()end};gadget={};gadgetHandler={IsSyncedCode=function()return true end,RegisterCMDID=function(_,c)assert(c==39865)end}
local S=Spring
S.GetAllUnits=function()return {1} end;S.GetUnitDefID=function(id)return id==1 and 1 or id==5 and 3 or positions[id] and 2 end;S.GetUnitHealth=function()return 16500,16500,0,0,1 end
S.FindUnitCmdDesc=function()return 1 end;S.EditUnitCmdDesc=function(id,i,v)desc=v end;S.InsertUnitCmdDesc=function(id,v)desc=v end
S.UnitScript.GetScriptEnv=function()return env end;S.UnitScript.CallAsUnit=function(id,f,...)return f(...)end
--[[ S.UnitScript={GetScriptEnv=function()return env end,CallAsUnit=function(id,f,...)return f(...)end} ]]
S.GetUnitWeaponState=function()return reload end;S.SetUnitWeaponState=function(id,n,k,v)reload=v end
S.GetUnitPosition=function(id)if positions[id] then return unpack(positions[id]) end end;S.GetUnitDirection=function()return 0,0,1 end
S.ValidUnitID=function(id)return positions[id]~=nil end;S.GetUnitIsDead=function()return false end;S.GetUnitIsStunned=function()return stun end;S.GetUnitTeam=function(id)return id==1 and 1 or 2 end;S.AreTeamsAllied=function(a,b)return a==b end
S.GiveOrderToUnit=function(id,c,p)assert(gadget:AllowCommand(id,1,1,c,p,{}));orders[#orders+1]=c end
load('luarules/gadgets/unit_fruit_cyclops_mkii.lua');gadget:Initialize()
assert(collisionCalls==1 and math.abs(collision[1]-71.68)<0.0001 and math.abs(rh[1]-35.84)<0.0001 and rules.fruit_mkii_collision_scaled==1)
local function tick(f)frame=f;gadget:GameFrame(f)end
local function activate(p)return gadget:AllowCommand(1,1,1,39865,p,{})end
assert(activate({500,0,500})==false and rules.fruit_mkii_mode==0)
assert(activate({2})==false and rules.fruit_mkii_mode==1 and rules.fruit_mkii_ready==2700 and rules.selfMoveSpeedChange==0)
assert(script.BlockShot(1,2) and script.BlockShot(2,2))
assert(not gadget:AllowCommand(1,1,1,CMD.MOVE,{100,0,100},{}))
tick(1);assert(orders[1]==CMD.STOP and orders[2]==CMD.ATTACK);tick(44);assert(rules.fruit_mkii_mode==1);tick(45);assert(rules.fruit_mkii_mode==2)
assert(script.BlockShot(2,3));assert(not script.BlockShot(2,2));script.Shot(2);assert(script.BlockShot(2,2))
for i=1,3 do tick(45+i*30);assert(not script.BlockShot(2,2));script.Shot(2) end
assert(collisionCalls==1);assert(rules.fruit_mkii_shots==4 and script.BlockShot(2,2) and recoil==4);tick(136);assert(rules.fruit_mkii_mode==0 and rules.selfMoveSpeedChange==1 and reload==241)
assert(activate({2})==false and rules.fruit_mkii_mode==0);tick(2700);assert(activate({2})==false and rules.fruit_mkii_mode==1);assert(not gadget:AllowCommand(1,1,1,CMD.STOP,{},{}));tick(2701);assert(rules.fruit_mkii_mode==0 and rules.fruit_mkii_ready==5400)
print('PASS activation, immobilization, deferred orders, 45-frame brace, four shot gates, recoil, post-burst reload, cooldown, cancellation')
local function dmg(a,ad,w,para)return gadget:UnitPreDamaged(1,1,1,100,para or false,w or 1,nil,a,ad,2)end
assert(dmg(2,2)==125 and dmg(3,2)==100 and dmg(4,2)==100 and dmg(5,3)==100 and dmg(2,2,2)==100 and dmg(2,2,1,true)==100 and dmg(nil,nil)==100)
print('PASS rear-only damage, sides/front/air/status/environment unaffected')
tick(5400);targetKind=2;target={100,0,100};activate(target);tick(5401);tick(5445);assert(not script.BlockShot(2,nil));target={120,0,100};assert(script.BlockShot(2,nil));tick(5685);assert(rules.fruit_mkii_mode==0)
print('PASS ground target gate and timeout')
widget={};local active;local text={};local visible=true;local selected={1};local spectator=false
S.GetSpectatingState=function()return spectator,false end;S.GetSelectedUnits=function()return selected end
S.GetCmdDescIndex=function(c)assert(c==39865);return 9 end;S.SetActiveCommand=function(i)active=i end
S.GetVisibleUnits=function()return {1}end;S.IsUnitAllied=function()return true end;S.GetUnitViewPosition=function()return 0,0,0 end;S.WorldToScreenCoords=function()return 300,300,0.5 end;S.IsGUIHidden=function()return not visible end
gl={GetViewSizes=function()return 800,600 end,GetTextWidth=function(s)return #s/2 end,Color=function()end,Rect=function()end,Text=function(s)table.insert(text,s)end}
load('luaui/widgets/gui_fruit_cyclops_mkii.lua')
tick(8100);assert(widget:KeyPress(98,{alt=true},false) and active==9)
active=nil;assert(not widget:KeyPress(98,{alt=true,ctrl=true},false) and active==nil)
activate({2});widget:DrawScreen();assert(#text==2 and text[1]:find('bracing') and text[2]:find('cooldown'))
text={};visible=false;widget:DrawScreen();assert(#text==0)
print('PASS Alt+B target selection, modifier guard, bracing/cooldown bars, hidden GUI')
