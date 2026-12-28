'use strict'
const fs=require('node:fs'),path=require('node:path'),os=require('node:os'),assert=require('node:assert/strict')
const {spawnSync}=require('node:child_process')
const root=__dirname, exe=process.env.GODOT_BIN||'godot'
const negative=process.argv.includes('--mutations')
const starter=process.argv.includes('starter')
const script=path.resolve(root,'verify.gd')
function godot(args){
 const p=spawnSync(exe,['--headless',...args],{cwd:root,encoding:'utf8',windowsHide:true,timeout:65000})
 if(p.error) throw p.error
 return {code:p.status,text:(p.stdout+'\n'+p.stderr).trim().replaceAll('\r','')}
}
function verify(dir){return godot(['--path',dir,'--quit-after','240','--script',script])}
function clean(t){return !/SCRIPT ERROR|ERROR:|Parse Error|failed to load/i.test(t)}
function run(){
 const info=godot(['--version'])
 assert.ok(info.code===0 && info.text.includes('4.4.1.'),'Expected Godot 4.4.1, got '+info.text)
 for(const dir of ['starter','reference']){
  const p=godot(['--path',path.join(root,dir),'--quit-after','5'])
  assert.ok(p.code===0 && clean(p.text),p.text)
  console.log('PASS offline main scene',dir)
 }
 const result=verify(path.join(root,starter?'starter':'reference'))
 console.log(result.text)
 if(result.code!==0 || !clean(result.text) || !/^RESULT checks=324 failures=0$/m.test(result.text)){
  console.error('Incomplete submission. Review the first failed requirement above.')
  process.exitCode=1
  return
 }
 cross(result.text)
 if(starter){console.log('PASS candidate automated checks');return}
 const bonus=godot(['--path',path.join(root,'reference'),'--quit-after','240','--script',path.resolve(root,'review.gd')])
 console.log(bonus.text)
 assert.ok(bonus.code===0 && clean(bonus.text) && /BONUS checks=\d+ failures=0/.test(bonus.text),'Viewer regression')
 console.log('PASS reference automated checks')
 if(!negative)return
 const start=verify(path.join(root,'starter'))
 assert.ok(start.code===1 && clean(start.text) && /FAIL /.test(start.text),'Unsolved version should fail a substantive check')
 console.log('PASS unfinished starter rejected by evaluator')
 const src=path.join(root,'reference'),folder=fs.mkdtempSync(path.join(os.tmpdir(),'xg-offline-'))
 const copied=[]
 const name=path.join(folder,'rules.gd')
 try{
  for(const file of fs.readdirSync(src)){
   if(!/^[a-z_]+\.(gd|tscn|godot)$/.test(file))continue
   const dest=path.join(folder,file)
   fs.copyFileSync(path.join(src,file),dest,fs.constants.COPYFILE_EXCL)
   copied.push(dest)
  }
  const original=fs.readFileSync(name,'utf8')
  for(const [title,from,to] of mutations){
   const altered=original.replace(from,to)
   assert.notEqual(original,altered,title+' pattern missing')
   fs.writeFileSync(name,altered)
   const q=verify(folder)
   assert.ok(q.code===1 && clean(q.text) && /FAIL /.test(q.text),title+' did not produce a clean test failure '+q.text.slice(-400))
   console.log('REJECTED',title,'/',q.text.split('\n').find(l=>l.startsWith('FAIL ')))
  }
 }finally{
  for(const file of copied)if(path.dirname(file)===folder&&fs.existsSync(file))fs.unlinkSync(file)
  if(fs.readdirSync(folder).length===0)fs.rmdirSync(folder)
 }
 console.log('Mutation guards '+mutations.length+'/'+mutations.length+' rejected by behavior assertions')
}
const mutations=[
 ['early straight','"open":5','"open":4'],
 ['same punch hits twice','a.action==0 or a.spent','a.action==0'],
 ['cannot hit exact reach','abs(a.x-b.x)>m.reach','abs(a.x-b.x)>=m.reach'],
 ['sweep blocks high','"block":12,"guard":LOW','"block":12,"guard":HIGH'],
 ['meter overdraw','w!=3 or f.charge>=2','w!=3 or f.charge>=1'],
 ['guard break stun','6 if kind==3 else 0','0 if kind==3 else 0'],
 ['no simultaneous damage','strike(s.p[1],s.p[0])','0 if s.p[0].spent else strike(s.p[1],s.p[0])'],
 ['late brake','if s.t==rail[0]:','if s.t>rail[0]:'],
 ['bracing needs seven','f.guard==LOW and f.sp>=6','f.guard==LOW and f.sp>=7'],
 ['no anchor cost','f.sp-=6','f.sp-=0'],
 ['touch is out','a.x<MIN_X','a.x<=MIN_X'],
 ['terminal advances','if s.end!="":return s','if false:return s']
]
function cross(text){
 const read=title=>JSON.parse(text.split('\n').find(x=>x.startsWith(title+' ')).slice(title.length+1))
 const cases=[]
 for(const [n,h,fee,harm,delay] of [[0,4,8,10,7],[1,8,12,15,10],[2,4,18,30,14]]){
  for(const pose of [4,8])for(const stamina of [7,8,11,12,17,18]){
   const proper=pose===h,held=proper&&stamina>=fee
   cases.push([n,pose,stamina,held?100:100-harm,proper?Math.max(0,stamina-fee):stamina,held?0:delay+(proper?6:0),Number(held)])
  }
 }
 assert.deepEqual(read('DEFENCE'),cases)
 const survive=[]
 for(let m=0;m<128;++m){
  const low=Boolean(m&8),priority=(m&64)?'unfunded':(m&48)?'strike':'idle'
  if(low&&priority!=='strike')survive.push(m)
 }
 assert.deepEqual(read('ANCHOR'),survive)
 assert.deepEqual(read('MIRROR'),[9500,323,16])
 console.log('PASS independent table '+cases.length+' defence states, '+survive.length+' / 128 masks survived, 9500 mirrored steps')
}
run()
