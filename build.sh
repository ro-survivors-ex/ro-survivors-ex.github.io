#!/usr/bin/env bash
set -eu
sha=a980a0894cfcc4843c033995b739cd71fab65a7c
root=ro-survivors-frontend-2026-12-02
git init -q upstream
git -C upstream remote add origin https://github.com/Unknown-ai-game/ro-survivors-github-page.git
git -C upstream config remote.origin.promisor true
git -C upstream config remote.origin.partialclonefilter blob:none
git -C upstream fetch --depth=1 --filter=blob:none origin "$sha"
git -C upstream sparse-checkout set --no-cone "/$root/" "!/$root/assets/bgm/" "!/$root/backup-info/"
git -C upstream checkout --detach "$sha"
mv "upstream/$root" dist
printf '{}' | tee dist/cloud-save-config.json >dist/standalone-party-config.json
printf '/* private, no offline cache */' >dist/sw.js
python3 - <<'PY'
import re,pathlib
p=pathlib.Path('dist/index.html')
s=re.sub('<link[^>]*https://fonts[^>]*>','',p.read_text())
s=s.replace('<head>', """<head>
<meta http-equiv="Content-Security-Policy" content="default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval' blob:; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; media-src 'self' data: blob:; connect-src 'self' data: blob:; worker-src 'self' blob:; form-action 'none'; object-src 'none'; base-uri 'self'">
<style>.sp-tabs,#sp-town,#lobby-town,#btn-town,[data-legacy-account-copy]{display:none!important}</style><meta name="referrer" content="no-referrer">
<script>const privateURL=new URL(location.href);privateURL.searchParams.set('nop2p','1');history.replaceState(history.state,'',privateURL.href)</script>""")
p.write_text(s)
for url in re.findall('(?:src|href)="([^"]+)"',s):
 if url.startswith('./'): assert (p.parent/url).exists(),url
PY

# legendary
python3 - <<'PY'
from pathlib import Path
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
for old,new in [
 ('A5=[35,30,20,11.5,3.5]','A5=[0,0,0,0,100]'),
 ('V=F?na(`${F}.0`):null,J=A5.map((fe,De)=>{','V=F?na(`${F}.4`):null,J=A5.map((fe,De)=>{if(!fe)return "";'),
 ('<div class="jw-odds">${J}', '<div class="jw-odds" style="grid-template-columns:1fr">${J}'),
 ('o=A5.map((i,r)=>`${s(r)} ${Re(i)}%`).join','o=A5.map((i,r)=>i?`${s(r)} ${Re(i)}%`:"").filter(Boolean).join')
]:
 assert s.count(old)==1,old
 s=s.replace(old,new)
p.write_text(s)

PY

# refine
python3 - <<'PY'
from pathlib import Path
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
old='zs=10,I5=[100,100,100,100,90,80,60,40,30,20]'
assert s.count(old)==1
p.write_text(s.replace(old,'zs=10,I5=[100,100,100,100,100,100,100,100,100,100]'))

PY

# no-idle-exit
python3 - <<'PY'
from pathlib import Path
p=Path("dist/build/main-B5fPZH1M.js")
s=p.read_text()
start='e.dev||(Dv=window.setInterval(()=>{if(ce!==i||XB()<CV)return;'
end='},TV)),'
assert s.count(start)==s.count(end)==1
a=s.index(start)
b=s.index(end,a)+len(end)
assert 'Has estado 5 minutos sin moverte' in s[a:b] and b-a<550
s=s[:a]+s[b:]
for old,new in [('const CV=5*6e4,TV=15e3;let Dv=0,yt=null','let yt=null'),('clearInterval(Dv),Dv=0,',''),('function XB(){return Date.now()-mw}','')]:
 assert s.count(old)==1
 s=s.replace(old,new)
p.write_text(s)

PY

# earth
python3 - <<'PY'
from pathlib import Path
lib=Path('dist/build/soul_linker-JI7_ZzFw.js')
game=Path('dist/build/main-B5fPZH1M.js')
s=lib.read_text()
def one(s,old,new):
 assert s.count(old)==1,old
 return s.replace(old,new)
s=one(s,'LC("Campo de púas","earth_spike",1,2,"objetivo")','LC("Campo de púas","earth_spike",2,1,"objetivo")')
spec="""function withEarthConduit(tree){
 tree.talents.push(pt.at(2,0,"earth_conduit",{path:"earth_spike.a",
 name:"Conducto terrestre",icon:"dr_truth_of_earth",maxRank:1,
 start:{skill:"earth_spike",level:1},
 stat:stats=>{stats.boltConduit|=8},
 desc:()=>eX(
 "Empiezas con Earth Spike. También recibe las mejoras de la partida, los talentos, el daño de equipo y la Deity de Fire Bolt, Cold Bolt y Lightning Bolt.",
 "Start with Earth Spike. It also gains the run upgrades, talents, equipment damage and Deity bonuses of Fire Bolt, Cold Bolt and Lightning Bolt.",
 "開局即擁有地震術。地震術也會獲得火箭術、冰箭術與雷擊術的強化，包括本局升級（傷害、目標、投射物、冷卻等）、天賦、裝備傷害與神祇效果。",
 "Comece com Earth Spike. Receba também as melhorias da partida, talentos, dano de equipamento e efeitos de Divindade de Fire Bolt, Cold Bolt e Lightning Bolt.",
 "開始時にアーススパイクを習得。ファイアーボルト、コールドボルト、ライトニングボルトのラン中の強化、才能、装備ダメージ、神格効果も得る。")
 },"s1a1"));
 return tree;
}
"""
s=one(s,'g$(Kh,[Oa(Kh,',spec+'g$(Kh,[Oa(Kh,')
s=one(s,'Oa(Kh,{name:"Tierra"','withEarthConduit(Oa(Kh,{name:"Tierra"')
s=one(s,'},Ta),Oa(Kh,{name:"Erudito"','},Ta)),Oa(Kh,{name:"Erudito"')
for original,name in [('火焰導管','大地導管'),('Fire Conduit','Earth Conduit'),('炎の導管','大地の導管'),('Conduto Ígneo','Conduto Terrestre')]:
 anchor='"Conducto ígneo":"'+original+'"'
 s=one(s,anchor,'"Conducto terrestre":"'+name+'",'+anchor)

# Keep the original localized descriptions, including the frost conversion note.
start=s.index('desc:()=>`Empiezas la partida con ${Su(o)}.')
end=s.index('`}},U0=',start)+1
original=s[start+len('desc:()=>'):end]
s=s[:start]+"""desc:()=>ga("""+original+""")+eX(" También recibe las mejoras de Earth Spike."," It also gains Earth Spike’s upgrades.","同樣也會獲得地震術的強化。"," Também recebe as melhorias de Earth Spike.","アーススパイクの強化も引き継ぐ。")"""+s[end:]
lib.write_text(s)
g=game.read_text()
i=g.index('conduitOthers(e){var n;const t=this.modKey(e),s=Zh.findIndex')
j=g.index('sharedUpgrades(e){',i)
# Use the three original bits and bit 8 for Earth. Read only direct sources.
g=g[:i]+"""conduitOthers(e){
 const skills=[...Zh.map(element=>wk[element]),"earth_spike"];
 const key=this.modKey(e),index=skills.indexOf(key);
 return index>=0&&(this.stats?.boltConduit&(1<<index))?skills.filter(id=>id!==key):[];
}"""+g[j:]
game.write_text(g)

PY

# bolt
python3 - <<'PY'
from pathlib import Path
lib=Path('dist/build/soul_linker-JI7_ZzFw.js')
game=Path('dist/build/main-B5fPZH1M.js')
s=lib.read_text()
g=game.read_text()
def change(old,new,n=1):
 global s
 assert s.count(old)==n,(old,s.count(old))
 s=s.replace(old,new)
change('qw=["firebolt","coldbolt","lightning"]','qw=["firebolt","coldbolt","lightning","earth_spike"]')
change('QP=new Set(["firebolt","coldbolt","lightning"])','QP=new Set(qw)')
change('count:F(1),target:"nearest",range:420,delay:.2,burst:e=>e,burstGap:.12,sound:"ef_hit4"','count:F(1),targetStep:$f,target:"random",range:N1,delay:.45,burst:O1,sound:"ef_hit4"')
assert g.count('Fp=["firebolt","lightning"]')==1
g=g.replace('Fp=["firebolt","lightning"]','Fp=["firebolt","lightning","earth_spike"]')
change('Púas de roca brotan bajo el enemigo más cercano y lo lanzan por los aires. Cada nivel añade una púa.','Púas de roca lanzan por los aires a enemigos cercanos al azar. Una púa más cada 4 mejoras, sin cartas de daño.',5)
change('Rock spikes erupt under the nearest enemy and launch it into the air. Each level adds a spike.','Rock spikes launch random nearby enemies into the air. Gain a spike every 4 upgrades. No damage cards.')
change('最近敵人的腳下冒出岩刺並將其擊飛。每級多一根尖刺。','隨機從附近敵人腳下冒出岩刺，將其擊飛。每 4 次強化多一根尖刺，不會出現傷害強化卡。')
change('最も近い敵の足元から岩の棘が突き出し、宙に打ち上げる。レベルごとに棘+1。','近くの敵をランダムに岩の棘で打ち上げる。強化4回ごとに棘+1。ダメージカードは出現しない。')
change('Espinhos de rocha brotam sob o inimigo mais próximo e o lançam pelos ares. Cada nível adiciona um espinho.','Espinhos lançam inimigos próximos aleatórios ao ar. Um espinho a cada 4 melhorias, sem cartas de dano.')
# Scope wording to the conversion rule and its note in the water conduit.
for old,new in [
 ('Fire Bolt y Lightning Bolt se convierten','Fire Bolt, Lightning Bolt y Earth Spike se convierten'),
 ('pero los tres comparten las mejoras de la partida','pero los cuatro comparten las mejoras de la partida'),
 ('Fire Bolt y Lightning Bolt convertidos','Fire Bolt, Lightning Bolt y Earth Spike convertidos')]:
 change(old,new,5)
for old,new in [
 ('Fire Bolt and Lightning Bolt become Cold Bolt','Fire Bolt, Lightning Bolt and Earth Spike become Cold Bolt'),
 ('but all three share the run upgrades','but all four share the run upgrades'),
 ('Fire Bolt and Lightning Bolt turned into','Fire Bolt, Lightning Bolt and Earth Spike turned into'),
 ('火箭術與雷擊術變成冰箭術','火箭術、雷擊術與地震術變成冰箭術'),
 ('但三者共享本局強化','但四者共享本局強化'),
 ('變成冰箭術的火箭術與雷擊術','變成冰箭術的火箭術、雷擊術與地震術'),
 ('ファイアーボルトとライトニングボルトがコールドボルトになる','ファイアーボルト、ライトニングボルト、アーススパイクがコールドボルトになる'),
 ('3つともラン中の強化','4つともラン中の強化'),
 ('ファイアーボルトとライトニングボルトもこれら','ファイアーボルト、ライトニングボルト、アーススパイクもこれら'),
 ('Lanças de Fogo e Relâmpago viram','Lanças de Fogo, Relâmpago e Earth Spike viram'),
 ('mas as três compartilham as melhorias da partida','mas as quatro compartilham as melhorias da partida'),
 ('Lanças de Fogo e Relâmpago transformadas','Lanças de Fogo, Relâmpago e Earth Spike transformadas')]:
 change(old,new)
lib.write_text(s)
game.write_text(g)

PY

# difficulty
python3 - <<'PY'
from pathlib import Path
import re
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
def replace(old,new):
 global s
 assert s.count(old)==1,old
 s=s.replace(old,new)
# Keep the old solo breakpoint for each slider so existing rewards do not change.
for key,old,new in [('count','3.5',10),('damage','1.75',3),('hp','2.5',5),('speed','1.75',3),('events','2.5',5)]:
 row,=re.findall(r'{key:"'+key+r'",[^{}]*soloMax:'+re.escape(old)+r'}',s)
 replace(row,row.replace('soloMax:'+old,f'baseSoloMax:{old},soloMax:{new}'))
replace('function DT(a){const e=1/Fi.length;', '''function soloLootBonus(s,n){
 return (MN-2)*(Math.min(n,s.soloMax)-s.max)/(s.baseSoloMax-s.max);
}
function DT(a){const e=1/Fi.length;''')
replace('e*(MN-2)*(Math.min(n,s.soloMax)-s.max)/(s.soloMax-s.max)','e*soloLootBonus(s,n)')
replace('it(1.5/Fi.length)','it((1+soloLootBonus(s,s.soloMax))/Fi.length)')
i=s.index('Oe(S("Antes de salir puedes subir la dificultad.')
j=s.index('+Wa([S("Control","Slider"',i)
replace(s[i:j],'''Oe(S("Cada control aumenta el botín. Máximo en solitario ×5,8 y en grupo ×2.","Each slider increases loot. Maximum loot is ×5.8 solo and ×2 in a party.","提高各項難度可增加戰利品。五項拉滿時，單人最高 ×5.8，組隊最高 ×2。","Cada controle aumenta o saque. Máximo de ×5,8 solo e ×2 em grupo.","各項目の難易度を上げると戦利品が増えます。ソロでは最大5.8倍、パーティでは最大2倍です。"))''')
p.write_text(s)
css=Path('dist/build/main-hOcO6pzu.css')
s=css.read_text()
replace('.diff-row{display:grid;grid-template-columns:1fr 110px 44px;', '.diff-row{display:grid;grid-template-columns:minmax(0,1fr) 110px max(54px,5ch);')
replace('.diff-row{grid-template-columns:1fr 44px}', '.diff-row{grid-template-columns:1fr max(54px,5ch)}')
css.write_text(s)

PY

# rush
python3 - <<'PY'
from pathlib import Path
p=Path("dist/build/soul_linker-JI7_ZzFw.js")
s=p.read_text()
def splice(start,end,body):
 global s
 assert s.count(start)==1,start
 i=s.index(start)
 j=s.index(end,i)
 s=s[:i]+body+s[j:]
splice('Cr={step:.05,perRank:.01,max:10,secs:3}',',Pp=', 'Cr={step:.03,perRank:.01,secs:10}')
splice('_(this,"rushStep",Cr.step);_(this,"rushLeft",0)', ';_(this,"heat"', '_(this,"rushStep",Cr.step);_(this,"rushUntil",0)')
splice('tickRush(e,a){','cdFraction(){','''tickRush(game){
 if(!this.rush)return;
 const rank=game.runItems.deityLevel(this.id);
 if(!rank||game.time+1e-9>=this.rushUntil){
  this.rush=this.rushUntil=this.heat=0;
  if(game.buffs.get("basicRush")?.skill===this.id)game.clearBuff("basicRush");
 }else if(this.rushStep!==Pp(rank)){
  this.rushStep=Pp(rank);
  this.showRush(game);
 }
}
showRush(game){
 game.buffs.set("basicRush",{value:this.rush*this.rushStep,until:this.rushUntil,total:Cr.secs,skill:this.id,stacks:this.rush});
}
fireBasic(game,aim){
 this.tickRush(game);
 const rank=game.runItems.deityLevel(this.id);
 if(!rank)return this.fire(game,aim);
 // Include this attack in damage and cooldown, but commit only on successful release.
 this.rushStep=Pp(rank);
 this.rush++;
 const previous=rr.v;
 rr.v=Math.max(0,this.rush-zG+1);
 let fired=false;
 try{fired=this.fire(game,aim)}
 finally{rr.v=previous;if(!fired)this.rush--}
 if(!fired)return false;
 if(this.rush===1)this.rushUntil=game.time+Cr.secs;
 this.heat=Math.max(0,this.rush-zG+1);
 this.showRush(game);
 return true;
}
''')
splice('this.tickRush(e,a),rr.v=', 'rr.v=this.heat','this.tickRush(a),')
splice('release(e,a){if(this.shot=a,!this.fire(e,a))','return!1;', 'release(e,a){if(this.shot=a,!(On(this)?this.fireBasic(e,a):this.fire(e,a)))')
splice('const T7=[{text:t=>`Cada ', ',mod:()=>{}}];function dM', '''const T7=[{text:t=>{
 const v=Math.round(Pp(t)*100);
 return eX(
 `Cada ataque básico suma una carga sin límite (+${v} de Celeridad y +${v}% de daño al ataque básico). Todas expiran 10 s después de la primera, sin renovar el tiempo.`,
 `Each basic attack adds one stack of +${v} Haste and +${v}% damage to basic attacks. No stack limit. All stacks expire 10s after the first. Attacks do not refresh the timer.`,
 `每次普通攻擊疊加 1 層，無層數上限。每層使普通攻擊冷卻縮減 +${v}、傷害 +${v}%。從第 1 層起計時 10 秒，期間疊層不延長時間，到期清空所有層數。`,
 `Cada ataque básico soma uma carga sem limite (+${v} de Aceleração e +${v}% de dano ao ataque básico). Todas expiram 10 s após a primeira, sem renovar o tempo.`,
 `通常攻撃ごとに1スタック。上限なし。1スタックにつき通常攻撃のヘイスト+${v}、ダメージ+${v}%。最初の1回から10秒で全て消滅し、追加攻撃で延長されない。`);
}''')
p.write_text(s)

PY

# hide-shield
python3 - <<'PY'
from pathlib import Path
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
# Keep the old quick action, sharing the new eye control's per-character flag.
anchor='    if (TE.includes(he)) cells.push'
click='        const id = cell.dataset.cos;'
assert s.count(anchor)==s.count(click)==1
s=s.replace(anchor,'''    if (shieldTab) cells.push(cellMarkup("toggle-shield", '<span class="cos-mark">✕</span>', wardrobe.hideShield ? "顯示盾牌" : "隱藏盾牌", wardrobe.hideShield ? " sel" : ""));
'''+anchor).replace(click,click+'''
        if (shieldTab && id === "toggle-shield") {
          VP(t.id, "hideShield", wardrobe.hideShield ? null : true);
          yl();
          return;
        }''')
p.write_text(s)

PY

# double
python3 - <<'PY'
from pathlib import Path
p=Path("dist/standalone-advanced-skills.js")
s=p.read_text()
def patch(old,new):
 global s
 assert s.count(old)==1,old
 s=s.replace(old,new)
patch('const skills = {','''function doubleCastCharges(rank) {
  return rank >= 5 ? 4 : rank >= 3 ? 3 : 2;
}
const skills = {''')
patch('description: ["For 10 seconds, your next two offensive casts each repeat once.", "10 秒內，接下來兩次攻擊技能施放會各追加一次施放。"],',
'''description: ["Refill 2/3/4 charges at talent ranks 1–2/3–4/5. Each eligible offensive cast consumes one charge to repeat once. Charges do not expire.", "施放可重複施放的攻擊技能時消耗一層並追加施放1次。"],''')
patch('range: 430, duration: 10, cooldown: 17,\n    color: 0x9fd4e8','range: 430, cooldown: 17,\n    color: 0x9fd4e8')
patch('cast({ charge }) { charge("windWalk", 2); }','''cast({ game, charge }) {
      charge("sageDoubleCast", doubleCastCharges(game.stats.ext.doubleCastingRank));
    }''')
patch('const ward = skill.type === "buff";','''const ward = skill.type === "buff";
        const doubleCast = skill.id === "advanced_double_casting";''')
patch('mod: { skill: skill.id, per: ward ?', '''...(doubleCast ? { stat(stats, rank) { stats.ext.doubleCastingRank = rank; } } : {}),
          mod: { skill: skill.id, per: doubleCast ? { cd: 0.03 } : ward ?''')
patch('const bonus = (ward ? 10 : 8) * rank;', '''if (doubleCast) {
              const n = doubleCastCharges(rank);
              return text(
                `Refills ${n} charges without a time limit. Each repeats one eligible offensive cast. Cooldown haste +${3 * rank}.`,
                `追加次數+${n - 1}，冷卻加速+${3 * rank}`
              );
            }
            const bonus = (ward ? 10 : 8) * rank;''')
patch('if (this.type === "buff") return ["cd", "duration"];','''if (this.id === "advanced_double_casting") return ["cd"];
      if (this.type === "buff") return ["cd", "duration"];''')
patch('game.buffs.get(key).until = game.time + duration;', 'if (skill.duration != null) game.buffs.get(key).until = game.time + duration;')
p.write_text(s)
# Keep the independent Retreat charges intact.
p=Path('dist/build/soul_linker-JI7_ZzFw.js')
s=p.read_text()
patch('s=o&&!On(this)&&e.spendBuff("windWalk")','s=o&&!On(this)&&(e.spendBuff("windWalk")||e.spendBuff("sageDoubleCast"))')
p.write_text(s)
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
label='windWalk:{color:13628415,text:a=>Lt(`Doble casteo seguro (quedan ${Math.round(a)})`)}'
patch(label,label+','+label.replace('windWalk','sageDoubleCast'))
p.write_text(s)

PY

# double-upgrades
python3 - <<'PY'
from pathlib import Path
p=Path("dist/standalone-advanced-skills.js")
s=p.read_text()
def patch(old,new):
 global s
 assert s.count(old)==1,old
 s=s.replace(old,new)
patch('cast({ game, charge }) {\n      charge("sageDoubleCast", doubleCastCharges(game.stats.ext.doubleCastingRank));','''cast({ game, charge, bonusCasts }) {
      charge("sageDoubleCast", doubleCastCharges(game.stats.ext.doubleCastingRank) + bonusCasts);''')
patch('skill.cast({ game, id: this.id, duration,','''skill.cast({ game, id: this.id, duration,
        bonusCasts: skill.id === "advanced_double_casting" ? this.eff("extraCasts") : 0,''')
patch('this.skill = skill;', '''this.skill = skill;
      if (skill.id === "advanced_double_casting") {
        this.effects = [{ key: "extraCasts", get label() { return text("Extra casts", "追加次數"); },
          base: 0, step: 1, max: 4, byRarity: [1,1,1,1,1] }];
      }''')
patch('    aspects() {','''    rollPart(rarity, first, paired, room, skipDamage, banned, game) {
      // A two-part legendary card can only grant the extra charge once.
      if (this.id === "advanced_double_casting" && first?.effect === "extraCasts") {
        banned = new Set(banned);
        banned.add("effect:extraCasts");
      }
      const part = super.rollPart(rarity, first, paired, room, skipDamage, banned, game);
      if (this.id === "advanced_double_casting" && part?.effect === "extraCasts") {
        part.text = text("Extra casts +1", "追加次數 +1");
      }
      return part;
    }

    aspects() {''')
patch('Charges do not expire.', 'Charges do not expire. Run upgrades grant +1 extra charge each, up to +4.')
p.write_text(s)

PY

# zh
python3 - <<'PY'
from pathlib import Path
import re,html,json
root=Path('dist')
def cut(a,b,repl=''):
 global s
 assert s.count(a)==1,a
 i=s.index(a); j=s.index(b,i)
 s=s[:i]+repl+s[j:]
def one(a,b):
 global s
 assert s.count(a)==1,a
 s=s.replace(a,b)
p=root/'build/soul_linker-JI7_ZzFw.js'
s=p.read_text()
cut('function aD(t){','const kA="ro-survivors:settings"')
cut('lang:aD(((u2=',',uiScale:','lang:"zh-TW"')
one('if(t)return{...Vv,...JSON.parse(t)}','if(t)return{...Vv,...JSON.parse(t),lang:"zh-TW"}')
one('Object.assign(sa, patch);','Object.assign(sa, patch, {lang:"zh-TW"});')
# Keep cl as the intermediate dictionary used by the Chinese name fallback.
cut('QY=[{id:"es",name:"Español"}',',sN={','QY=[{id:"zh-TW",name:"繁體中文"}],DE={"zh-TW":oN}')
zh=s[s.index(',oN={"Mucha vida'):s.index('QY=[{id:"zh-TW"')]
p.write_text(s)
p=root/'build/main-B5fPZH1M.js'
s=p.read_text()
cut('function XK(a){const e=a.querySelector(".sp-lang-btn")','function YK(a,e,t)')
one('XK(mn("sp-lang")),','')
one('{id:"lang",label:"Idioma"}','{id:"lang",label:"Canales de chat"}')
cut('else if(ki==="lang")a.innerHTML=', 'K7.map(e=>rn(e.key', 'else if(ki==="lang")a.innerHTML=')
one('[data-scale], [data-lang], [data-level]', '[data-scale], [data-level]')
one('Eo({lang:t.dataset.lang})','void 0')
p.write_text(s)
for name,title in [('index','RO Survivors · 仙境傳說風格生存遊戲'),('legal','法律聲明、規則與隱私 · RO Survivors'),('credits','製作名單 · RO Survivors'),('talents','職業天賦 · RO Survivors')]:
 p=root/(name+'.html')
 s=p.read_text().replace('<html lang="en"','<html lang="zh-TW"')
 s=re.sub('<title>.*?</title>','<title>'+title+'</title>',s)
 s=re.sub('<div class="lang">.*?</div>','',s)
 if name=='index':
  cut('<div class="sp-lang" id="sp-lang">','</div>\n\n    <dialog id="game-guild"')
  s=re.sub('((?:name="description"|property="og:description") content=")[^"]*"',r'\1選擇職業、準備武器，迎戰怪物群。免下載的非官方免費同人遊戲。"',s)
  # Localize the splash before module downloads finish.
  for a in ['Un survivors inspirado en Ragnarok Online','Geffen te espera','Elige job, empuña tu arma y aguanta la horda. Sin descargas.','Cargando…','Aviso legal, normas y privacidad',html.unescape(re.search('<p class="sp-legal">(.*?)</p>',s)[1])]:
   b=json.JSONDecoder().raw_decode(zh.split('"'+a+'":',1)[1])[0]
   s=s.replace('>'+html.escape(a)+'<','>'+html.escape(b)+'<')
  s=s.replace('>Talentos</a>','>天賦</a>').replace('>Novedades</button>','>最新消息</button>')
 if name=='talents':
  s=s.replace('>Árboles de talentos<','>職業天賦<').replace('>Jugar<','>開始遊戲<')
 if name in ('legal','credits'):
  s=re.sub(r'<(article|span) data-lang="(?:es|en)">.*?</\1>','',s,flags=re.S)
  if name=='legal':
   cut('var params = new URLSearchParams(location.search);','var es =')
   cut('// un enlace en inglés','var ids =', 'var lang = "zh-TW";\n        ')
  else:
   s=re.sub(r'<script>\s*// idioma:.*?</script>','',s,flags=re.S)
 p.write_text(s)

PY

# slots
python3 - <<'PY'
from pathlib import Path
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
# One limit for the selection grid, allocation, moving and save imports.
# Slot occupancy is a JS 32-bit mask. Keep this below 32.
old='const bg=20,Cw="ro-survivors.characters.v1"'
assert s.count(old)==1
p.write_text(s.replace(old,old.replace('bg=20','bg=24')))

PY

# recorder
python3 - <<'PY'
from pathlib import Path
import re
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
# The same arrays drive the recorder UI, purchases, spent points and run charges.
# Leave the old cost prefixes intact so existing saves keep their points.
for perk,old,extra in [
 ('reroll','3,4,5,6,7,8,9','10'),
 ('banish','3,4,6,8','10,12'),
 ('banish_up','4,7','10,13'),
 ('focus','4,7,10','13'),
]:
 pat=r'(\{id:"'+perk+r'",name:[^{}]*?cost:\['+old+r')\]'
 s,n=re.subn(pat,lambda m:m[1]+','+extra+']',s)
 assert n==1,(perk,n)
p.write_text(s)

PY

# grimoire
python3 - <<'PY'
from pathlib import Path
import json
p=Path("dist/build/soul_linker-JI7_ZzFw.js")
s=p.read_text()
def change(old,new,count=1):
 global s
 assert s.count(old)==count,(old,s.count(old))
 s=s.replace(old,new)

# Use the live weapon and the same free-cast path as the other reflection talents.
change('ha.hit.push((t,e,a,o)=>{if(!o.src||!fc(o.src)||o.part||t.buffValue("hindsight")<=0&&!ie(t,"hindAlways")||Ha()>=w5+ie(t,"hindChance"))return;', '''
function triggerGrimoire(game){
 if(Ha()>=.12+ie(game,"hindChance"))return;
 const pool=game.weapons.filter(w=>w.id==="firebolt"||w.id==="coldbolt"||w.id==="lightning");
 if(!pool.length||!K0(game,"auto.hindsight",.4/(1+(ie(game,"hindHaste")||0)/100)))return;
 const scale=.6*(1+ie(game,"hindDmg"));
 const count=ie(game,"hindTwice")?2:1;
 for(let i=0;i<count;i++)a$(game,pool[Math.floor(Ha()*pool.length)],scale);
}
ha.hit.push((t,e,a,o)=>{
 if(!o.src||!fc(o.src)||o.part)return;
 if(ie(t,"hindAlways"))return triggerGrimoire(t);
 if(t.buffValue("hindsight")<=0||Ha()>=w5+ie(t,"hindChance"))return;''')
description='自動念咒永久生效，並且不會出現在強化選擇中。\n普攻命中時有12%機率免費施放火箭術、冰箭術或雷擊術，造成其60%的傷害。'
old='自動念咒永久生效：普通攻擊無需使用技能即可施放箭術'
change(old+'。',description.replace('\n',r'\n'))
change(old,description.replace('\n',r'\n'))
# This talent's shared formatter appends an ASCII period. Use the complete zh-TW sentence.
start=s.index('Le("Gran grimorio",')
talent=s[start:s.index(',1)',start)+3]
assert '"hindAlways"' in talent and len(talent)<260
change(talent,'{...'+talent+',desc:()=>'+json.dumps(description,ensure_ascii=False)+'}')
reading='FC("Lectura atenta","wl_reading_sb","hindsight",{duration:.15},t=>`Hindsight dura un ${15*t}% más.`,3)'
change(reading,'{...'+reading+r''',desc:r=>`自動念咒持續時間延長${15*Math.max(r,1)}%。\n大魔導書啟用後，改為+${5*Math.max(r,1)}冷卻縮減。` }''')
p.write_text(s)

p=Path("dist/build/main-B5fPZH1M.js")
s=p.read_text()
# Both expedition and tower use the character's learned list. Derive the
# conversion from talent IDs, independent of saved point insertion order.
change('function yg(a){', '''function grimoireLoadout(talents,jobs){
  return jobs.includes("sage") && talents["sage.2.s1af"]>0;
}
function yg(a){''')
change('const advancedTalents = activeAdvancedTalents(a);','''const advancedTalents = activeAdvancedTalents(a);
  const grimoire=grimoireLoadout(a.talents,i);''')
change('k.learn&&n.push(k.learn)','k.learn&&!(grimoire&&k.learn==="hindsight")&&n.push(k.learn)')
change('if(k.stat&&o.push(M=>k.stat(M,x)),','''if(grimoire&&v==="sage.2.s1a2"){
       o.push(stats=>{stats.ext.hindHaste=5*x});
       continue;
    }
    if(k.stat&&o.push(M=>k.stat(M,x)),''')
# Also guard existing weapons on resumed runs and alternative skill pools.
change('if(this.banished.has(t.id))continue;', 'if(this.banished.has(t.id)||(t.id==="hindsight"&&this.stats.ext.hindAlways))continue;')
change('of VE(this.classDef.id,this.loadout.learned))we[s].needsShield','of VE(this.classDef.id,this.loadout.learned))s==="hindsight"&&this.stats.ext.hindAlways||we[s].needsShield')
change('canRerollCard(e){return!e.isNew','canRerollCard(e){return !(e.id==="hindsight"&&this.stats.ext.hindAlways)&&!e.isNew')
# Derive permanent status from stats; never serialize infinite time in a save.
change('buffValue(e){return effectiveBuff(this,e)?.value??0}', 'buffValue(e){return e==="hindsight"&&this.stats.ext.hindAlways?1:effectiveBuff(this,e)?.value??0}')
change('  const perfection = groups.get("weapon_perfection");','''  if(this.stats.ext.hindAlways){
    groups.set("hindsight",{key:"hindsight",skill:"hindsight",permanent:true,
      left:Infinity,total:Infinity,charges:false,stacks:0,color:0x91baff,
      text:["自動念咒永久生效。","普攻命中時有"+Math.round(12+100*(this.stats.ext.hindChance||0))+"%機率免費施放火箭術、冰箭術或雷擊術，造成其60%的傷害。"]});
  }
  const perfection = groups.get("weapon_perfection");''')
change('(1-k.left/Math.max(.01,k.total)).toFixed(3)','k.permanent?"0":(1-k.left/Math.max(.01,k.total)).toFixed(3)')
change('E?"":String(Math.ceil(k.left))','k.permanent?"∞":E?"":String(Math.ceil(k.left))')
change('i?"":t.charges?d("quedan {n} cargas"','t.permanent?"永久 ∞":i?"":t.charges?d("quedan {n} cargas"')
for arg in ['t','1','t+1']:
 old='ot(e.desc('+arg+'))'
 change(old,old+r'.replaceAll("\n","<br>")')
p.write_text(s)

PY

test -f dist/index.html
test ! -d dist/assets/bgm
for js in dist/build/*.js; do node --input-type=module --check < "$js"; done
touch dist/.nojekyll

# Grant the skill identified by each specialization's final path.
cat >> dist/build/soul_linker-JI7_ZzFw.js <<'JS'

;for (const node of Object.values(Js)) {
  if (node.row !== 9 || !node.path) continue;
  const skill = node.path.split(".")[0];
  const def = rt[skill];
  if (!def?.create) continue;
  const original = node.desc;
  node.desc = function(rank) {
    return "開局即擁有" + def.name + "。\n" + original.call(this,rank);
  };
  // Grand Grimoire already provides permanent Hindsight outside the slots.
  if (node.id !== "sage.2.s1af") {
    node.start = {skill, level:1};
  }
}
JS
python3 - <<'PY'
from pathlib import Path
p=Path("dist/build/main-B5fPZH1M.js")
s=p.read_text()
old="k.start&&s.push(k.start)"
assert s.count(old)==1
p.write_text(s.replace(old,"""if(k.start && (k.row!==9 || AE(we[k.start.skill],c,u))){
  const prior=s.find(entry=>entry.skill===k.start.skill);
  if(!prior) s.push({...k.start});
  else prior.level=Math.max(prior.level,k.start.level);
}"""))
PY
for js in dist/build/{main-B5fPZH1M,soul_linker-JI7_ZzFw}.js; do
  node --input-type=module --check < "$js"
done

# EX: Mage first-job spells plus Earth Spike share Lingering Frost.
python3 - <<'PY'
from pathlib import Path
main=Path('dist/build/main-B5fPZH1M.js')
lib=Path('dist/build/soul_linker-JI7_ZzFw.js')
g,s=main.read_text(),lib.read_text()
def swap(text,old,new,count=1):
    assert text.count(old)==count,old
    return text.replace(old,new)
mage='["firebolt","coldbolt","lightning","soul_strike","napalm","fire_wall","frost_diver","sight","thunderstorm"]'
assert s.count('mage:'+mage)==1
g=swap(g,'Fp=["firebolt","lightning","earth_spike"]',
       'Fp=[...'+mage+'.filter(id=>id!=="coldbolt"),"earth_spike"]')
# Classify the created Cold Bolt instance, never the original non-bolt spell.
s=swap(s,'const i=s(r);i.type=uf(t)','const i=s(r);if(t==="coldbolt")i.isBolt=true;i.type=uf(t)')
s=swap(s,'qw.includes(this.id)','this.isBolt',2)
s=swap(s,'a.stats.allColdBolt&&QP.has(this.id)?KU:1','a.stats.allColdBolt&&this.isBolt?KU:1')
s=swap(s,'火箭術、雷擊術與地震術變成冰箭術：它們仍是獨立技能，但四者共享本局強化',
         '魔法師一轉全部技能與地震術變成冰箭術：它們仍是獨立技能，但十者共享本局強化')
s=swap(s,'變成冰箭術的火箭術、雷擊術與地震術也會獲得這些','所有變成冰箭術的技能也會獲得這些')
main.write_text(g)
lib.write_text(s)
PY
for js in dist/build/*.js; do node --input-type=module --check < "$js"; done

# EX: New Moon Kick uses the standard melee deity splash.
python3 - <<'PY'
from pathlib import Path
p=Path('dist/build/soul_linker-JI7_ZzFw.js')
s=p.read_text()
start='Ae("new_moon_kick",'
assert s.count(start)==1
i=s.index(start)
j=s.index('Ae("falling_star",',i)
block=s[i:j]
old='const s=e.player,n=e.enemiesInRadius(s.x,s.y,320)'
hit='e.damageEnemy(n,Do(e,o,58),Wo(e,o,{knock:200,fromX:i,fromY:l,...Ba.FIST})),!0'
assert block.count(old)==block.count(hit)==1
assert 'function ZP(t,e,a,o,s={})' in s and 'function Iu(t,e)' in s
block=block.replace(old,'const m=o.mod(e),dmg=Do(e,o,58),s=e.player,n=e.enemiesInRadius(s.x,s.y,320*e.stats.areaMult*(1+m.area))')
block=block.replace(hit,'e.damageEnemy(n,dmg,Wo(e,o,{knock:200,fromX:i,fromY:l,...Ba.FIST})),m.splash>0&&ZP(e,n,dmg*m.splash,Iu(e,m),Wo(e,o)),!0')
p.write_text(s[:i]+block+s[j:])
PY
node --input-type=module --check < dist/build/soul_linker-JI7_ZzFw.js

# EX P0/P1: preserve native effects and apply the missing deity components.
python3 - <<'PY'
from pathlib import Path
lib=Path('dist/build/soul_linker-JI7_ZzFw.js')
adv=Path('dist/standalone-advanced-skills.js')
s=lib.read_text()
def sub(a,b):
    global s
    if s.count(a)!=1: raise ValueError(a)
    s=s.replace(a,b)
sub('class Mn{constructor(e){','''class Mn{
exMark(g,t,h){
 if(h.mark)g.applyStatus(t,{src:this.id+":deity",mark:h.mark,markTime:h.markTime});
}
exStrike(g,t,d,h){
 g.damageEnemy(t,d,h);
 this.exSplash(g,t,d,this.mod(g));
}
exSplash(g,t,d,m){
 if(m.splash>0)ZP(g,t,d*m.splash,Iu(g,m),Wo(g,this));
}
constructor(e){''')
for target,damage in [('i','Do(e,o,60)*(1+p)'),('l','p'),('n','Do(e,o,62)')]:
    a='e.damageEnemy('+target+','+damage+',Wo(e,o,'
    sub(a,a.replace('e.damageEnemy(','o.exStrike(e,'))
for a,t in [('markTime:Fd,src:"detecting"})','n'),('u.stunUntil=Math.max(u.stunUntil,e.time+m)','u'),('l.stunUntil=Math.max(l.stunUntil,e.time+i*(l.def.boss?.5:1))','l'),('e.applyStatus(d,{blind:.7,weaken:.5,weakenTime:.7})','d'),('weakenTime:ZC+ie(e,"divestTime")})','r')]:
    i=s.rindex('(e,a,o)=>{',0,s.index(a))+len('(e,a,o)=>{')
    b=s[i:s.index(a)+len(a)]
    sub(b,'const exMod=o.mod(e);'+b.replace('o.mod(e)','exMod')+',o.exMark(e,'+t+',exMod.hit)')
sub('e.applyStatus(d,{src:o.id,poison:i,power:e.stats.powerMelee,tags:{poison:"Venom Dust"}})', '''{
 const h=n.hit;
 e.applyStatus(d,{...h,src:o.id,poison:i,power:e.stats.powerMelee,tags:{poison:"Venom Dust"}});
 // One poison application uses its base power, never the total of stacked poisons.
 if(h.bleed>0&&!d.dead){
  const rate=i*e.stats.powerMelee*e.damageMultiplier()*h.bleed*(1+e.stats.dotDmg)/3;
  if(rate>0){
   if(!(d.bleedUntil>e.time&&d.bleedDps>rate)){
    d.bleedDps=rate;
    d.bleedSrc={src:o.id,part:"Sangrado (Deity)"};
   }
   d.bleedUntil=e.time+3;
  }
 }
}''')
lib.write_text(s)
s=adv.read_text()
sub('game.healPlayer(amount);','''game.healPlayer(amount);
        if (mod.hit.mark) for (const target of game.enemiesInRadius(origin.x, origin.y, radius))
          this.exMark(game, target, mod.hit);''')
sub('''game.damageEnemy(recipient, damage * ratio, {
              ...mod.hit, ...status, fromX: impactFrom.x, fromY: impactFrom.y,
            });''','''const opts = { ...mod.hit, ...status, fromX: impactFrom.x, fromY: impactFrom.y };
            if (status?.freeze && mod.hit.freezeChance && !recipient.def.boss) {
              delete opts.freezeChance;
              if (random() < mod.hit.freezeChance) opts.freeze = Math.max(status.freeze, mod.hit.freeze);
            }
            game.damageEnemy(recipient, damage * ratio, opts);
            if (status?.mark && mod.hit.mark) this.exMark(game, recipient, mod.hit);
            if (this.type === "single") this.exSplash(game, recipient, damage * ratio, mod);''')
adv.write_text(s)
PY
for js in dist/build/soul_linker-JI7_ZzFw.js dist/standalone-advanced-skills.js; do node --input-type=module --check < "$js"; done

# EX P2/P3
python3 - <<'PY'
from pathlib import Path
def sub(a,b):
    global s
    if s.count(a)!=1: raise ValueError(a)
    s=s.replace(a,b)
p=Path('dist/build/main-B5fPZH1M.js')
s=p.read_text()
a='strongestVisibleEnemies(e){return this.enemies.filter(t=>!t.dead&&t.hiddenUntil<=this.time&&this.inView(t.x,t.y))'
sub(a,a.replace('(e)','(e,scale=1)').replace('this.inView(t.x,t.y)','((t.x-this.player.x)**2+(t.y-this.player.y)**2<=n7*scale*scale)'))
p.write_text(s)
p=Path('dist/build/soul_linker-JI7_ZzFw.js')
s=p.read_text()
sub('s=e.player,n=e.nearestEnemy(300)','s=e.player,n=e.nearestEnemy(300*e.stats.areaMult*(1+o.mod(e).area))')
sub('strongestVisibleEnemies(3+exMod.count)','strongestVisibleEnemies(3+exMod.count,e.stats.areaMult*(1+exMod.area))')
sub('260).filter(r=>!r.dead).sort((r,i)=>+!!i.def.boss','260*e.stats.areaMult*(1+exMod.area)).filter(r=>!r.dead).sort((r,i)=>+!!i.def.boss')
sub('range:230,dash','range:230*e.stats.areaMult*(1+s.area),dash')
sub('1/(1+ie(e,"homunHaste"))','1/(1+ie(e,"homunHaste")+s.speed)')
i=s.index('s=e.player,n=e.enemiesInRadius(s.x,s.y,420)')
a=s[i:s.index('return!0}',i)]
b='exR=e.stats.areaMult*(1+o.mod(e).area),'+a
for r in (65,180,160,220):
    b=b.replace(','+str(r)+')',','+str(r)+'*exR)').replace(','+str(r)+',',','+str(r)+'*exR,')
sub(a,b)
sub('aT={heal:','''exNote=text=>({text,mod:()=>{}}),exGuard=[pn(.12),exNote(n=>"額外抵擋 "+n+" 次攻擊")],aT={
safety_wall:exGuard,kaupe:exGuard,
advanced_double_casting:[pn(.12),exNote(n=>"每次消耗雙倍投擲層數時，有 "+(18+2*n)+"% 機率改為施放三次")],
potion_pitcher:[pn(.12),exNote(n=>"治療量 +"+20*n+"%（含再生）")],
call_homunculus:[Qa(.15),{...Rd(""),text:n=>"生命體數量 +"+$w(n)},{...Q8(.1),text:n=>"生命體攻擊速度 +"+10*n+"%"},Yl("neutral")],
advanced_sphere_mine:[Qa(.15),{text:n=>"爆炸傷害 +"+(20+5*n)+"%",mod:(m,n)=>m.dmg+=.2+.05*n},_o(.1,.02),Yl("neutral")],
heal:''')
for k in ['wallHits','kaupeCharges']:
    a='3+ie(e,"'+k+'")'
    sub(a,a+'+e.runItems.deityLevel(o.id)')
sub('const partyPotionPick=partyPotionTarget(e)','const exHeal=1+.2*e.runItems.deityLevel("potion_pitcher"),partyPotionPick=partyPotionTarget(e)')
sub('e.stats.potionMult,skillHealing(e,e.stats.maxHp*ie(e,"pitcherRegen"))','e.stats.potionMult*exHeal,skillHealing(e,e.stats.maxHp*ie(e,"pitcherRegen")*exHeal)')
sub('e.spendBuff("sageDoubleCast")','this.exSpend(e)')
sub('fireEcho(e){const a=this.echo.aim;if(this.echo=null,','''exSpend(e){
 if(!e.spendBuff("sageDoubleCast"))return false;
 const n=e.runItems.deityLevel("advanced_double_casting"),aim=this.shot;
 if(n&&Ha()<(18+2*n)/100)e.schedule(2*XU,()=>{if(!e.player.dead)this.exEcho(e,aim)});
 return true;
}
fireEcho(e){const a=this.echo.aim;this.echo=null;this.exEcho(e,a)}
exEcho(e,a){if(''')
p.write_text(s)
p=Path('dist/standalone-advanced-skills.js')
s=p.read_text()
sub('const duration = (count - 1) * spacing','''const pulses = spacing ? Math.round(count * (1 + mod.duration) * 1e8) / 1e8 : count;
        count = Math.ceil(pulses);
        const duration = (count - 1) * spacing''')
sub('repeat(count, spacing, () => area(at, ratioFor, status, false), delay);','''repeat(count, spacing, index => {
          const weight = Math.min(1, pulses - index);
          const effects = status.poison ? { ...status, poison: status.poison * weight } : status;
          area(at, target => ratioFor(target) * weight, effects, false);
        }, delay);''')
p.write_text(s)
PY
for js in dist/build/*.js dist/standalone-advanced-skills.js; do node --input-type=module --check < "$js"; done
