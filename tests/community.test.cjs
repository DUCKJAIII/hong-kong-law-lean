"use strict";
const test=require("node:test");
const assert=require("node:assert/strict");
const fs=require("node:fs");
const path=require("node:path");
const B=require("../contribute/web/board.js");
const V=require("../contribute/web/response.js");
const root=path.resolve(__dirname,"..");
const read=p=>fs.readFileSync(path.join(root,p),"utf8");
const html=read("site/contribute.html");
const block=id=>{
  const prefix='id="'+id+'">';
  const start=html.indexOf(prefix);
  assert.ok(start>=0,"No data block "+id);
  return html.slice(start+prefix.length,html.indexOf("</script>",start));
};
const info=JSON.parse(block("deskData"));
const data=B.unpack(block("catalogue"),info.hash);
const entries=fs.readdirSync(path.join(root,"contribute/entries")).filter(x=>x.endsWith(".json"))
  .map(x=>JSON.parse(read("contribute/entries/"+x)));
async function book(c){return B.unpack(block("book-"+c),(await data).chapters[c].digest);}
async function context(r){
  const b=await book(r.chapter);
  const q=Object.fromEntries(["chapter","anchor","release","credit","version","source","task","pinpoint","quote"].map(k=>[k,r[k]]));
  const body=Object.fromEntries(B.languages.map(l=>[l,B.source(b,r.anchor,l)]));
  return {q,body,onlyQuestion:false};
}

test("board inventory and compressed copies are self-contained",async()=>{
  const {chapters}=await data;
  const ids=Object.keys(chapters);
  assert.equal(ids.length,3174);
  assert.equal(info.gaps,48438);
  assert.equal(info.paired,48550);
  assert.equal(info.desk.filter(t=>!t.worked).length,15);
  assert.equal(Object.keys(chapters.A101.anchors).filter(x=>x.startsWith("BL")).length,160);
  for(const c of ids)assert.equal(chapters[c].anchors.doc,"A");
  const local=Array.from(html.matchAll(/id="book-([0-9A-Za-z]+)"/g),m=>m[1]);
  assert.equal(local.length,8);
  for(const c of local)assert.equal((await book(c)).chapter,c);
  await assert.rejects(B.unpack(block("book-59"),"0".repeat(64)),/Digest/);
  assert.doesNotMatch(html,/<script[^>]+src=|<link[^>]+stylesheet|\bfetch\(|XMLHttpRequest/);
  for(const m of html.matchAll(/\bdata-t="([^"]+)"/g))assert.equal(info.labels[m[1]].length,2,m[1]);
  const idsUsed=[...html.matchAll(/\bid="([^"]+)"/g)].map(m=>m[1]);
  assert.equal(new Set(idsUsed).size,idsUsed.length);
});

test("reading the source and returning retain the bookmarked task and language",()=>{
  const links=[...html.matchAll(/<a\b[^>]*href="#(top|passage)"/g)].map(([,id])=>({
    id, getAttribute:()=>"#"+id, addEventListener(event,fn){assert.equal(event,"click");this.click=fn;}
  }));
  assert.deepEqual(links.map(a=>a.id),["top","passage","top"]);
  const moved=[];
  B.bindSectionLinks({
    querySelectorAll:selector=>links.filter(a=>selector.includes('href="#'+a.id+'"')),
    getElementById:id=>({focus:()=>moved.push(id),scrollIntoView:()=>moved.push(id)})
  });
  for(const link of links){
    const event=new Event("click",{cancelable:true});
    link.click(event);
    assert.equal(event.defaultPrevented,true);
    assert.deepEqual(moved.splice(0),[link.id,link.id]);
  }
});

test("search, local assignment and cautions stay separate",async()=>{
  const {chapters}=await data;
  for(const q of ["Cap. 622","第 622 章","622"])assert.equal(B.search(chapters,q)[0],"622");
  assert.ok(B.search(chapters,"工廠及工業").includes("59"));
  assert.ok(B.search(chapters,"basic law").includes("A101"));
  assert.deepEqual(B.search(chapters,"definitely no chapter by this name"),[]);
  const pool=B.candidates(chapters,c=>true);
  assert.ok(pool.length>47000);
  for(const [c,k] of pool){
    const item=chapters[c];
    assert.equal(item.marked,false);
    assert.equal(item.enOnly,false);
    assert.equal(item.status,"InEffect");
    assert.match(item.anchors[k],/^[PN]$/);
  }
  assert.ok(!pool.some(([c,k])=>c==="59"&&k==="s6BA"));
  const local=B.candidates(chapters,c=>c==="1014A");
  assert.ok(local.length>0&&local.every(([c,k])=>c==="1014A"&&k!=="s3"));
  assert.equal(B.mark(chapters["139B"],null,"s5A"),"E");
  assert.equal(B.mark(chapters.A101,null,"BL75"),"B");
});

test("source windows use UTF-8 offsets and distinguish main, appendix and nested paragraphs",async()=>{
  const r=await book("1014A"),entry=await book("228"),basic=await book("A101");
  assert.match(B.source(r,"s3","zh"),/平信徒代表的選舉/);
  assert.match(B.source(r,"app0_s3","zh"),/開會通知/);
  assert.match(B.source(entry,"s37","zh"),/規例/);
  assert.doesNotMatch(B.source(entry,"s37~1","zh"),/行政長官/);
  assert.match(B.source(basic,"BL75","zh"),/二分之一/);
  assert.doesNotMatch(B.source(basic,"BL75","zh"),/第七十六條/);
  const b=await book("59");
  for(const t of info.desk){
    for(const l of B.languages)assert.equal(B.source(b,t.anchor,l),info.passages[t.anchor][l]);
  }
});

test("all 55 printed scenarios and eight proposal files validate in both interface languages",async()=>{
  let count=0;
  for(const r of entries){
    const cur=await context(r);
    for(const t of r.tests){assert.equal(V.outcome(r,t),t.expect,r.pinpoint);count++;}
    for(const tc of [true,false]){
      assert.deepEqual(V.verify("```json\n"+JSON.stringify(r)+"\n```",cur,tc),r);
    }
  }
  assert.equal(count,55);
  assert.equal(entries.length,8);
});

test("return field rejects duplicate keys, unverified quotations, script fields and invented outcomes",async()=>{
  const r=info.example,c=await context(r);
  for(const [change,pattern] of [
    [x=>x.anchor="s6BA_8",/anchor/],[x=>x.pinpoint="",/pinpoint/],
    [x=>x.quote.en="Proposition absent from either source",/quotation/],
    [x=>x.facts.scope="do not accept",/variable/],
    [x=>x.tests[0].facts.day=1,/invalid input/],
    [x=>x.tests[0].expect="outside",/gives/],
    [x=>x.tests.push(x.tests[0]),/duplicates/],
    [x=>x.when=["eval","foo"],/Check when/],
    [x=>x.lean="#eval anything",/extra/]
  ]){const x=structuredClone(r);change(x);assert.throws(()=>V.verify(JSON.stringify(x),c,false),pattern);}
  assert.throws(()=>V.parse('{"facts":{"x":true,"\\u0078":false}}',false),/Duplicate/);
  assert.throws(()=>V.parse("bad json",true),/JSON/);
  assert.throws(()=>V.parse("a".repeat(50000),false),/48,000/);
  assert.throws(()=>V.verify(JSON.stringify(r),{...c,onlyQuestion:true},false),/source question/);
  const q={...B.question(c.q),issue:"Is the relevant demand identified?",example:"Only a colleague asked.",resolve:"Check the authority of the agent."};
  assert.deepEqual(V.verify(JSON.stringify(q),c,false),q);
});

test("guard unknowns, exceptions and precise arithmetic",()=>{
  const ev=(g,f={},n={})=>V.evaluate(g,f,n);
  assert.equal(ev(["any","a","b"],{a:true}),true);
  assert.equal(ev(["any","a","b"],{a:false}),undefined);
  assert.equal(ev(["all","a","b"],{a:false}),false);
  assert.equal(ev(["not","a"]),undefined);
  assert.equal(ev(["majority","p","t"],{},{p:2,t:4}),false);
  assert.equal(ev(["atMostShare","p","t",1,2],{},{p:2,t:4}),true);
  assert.equal(ev(["share","p","t",999999999999,1000000000000],{},{p:999999999998,t:999999999999}),false);
  assert.equal(ev(["atLeast","days",3],{},{days:3}),true);
  for(const [y,u,want] of [[false,true,"engaged"],[true,true,"excluded"],[undefined,true,"unknown"],[true,false,"outside"],[undefined,false,"outside"]]){
    const r=info.example;
    assert.equal(V.outcome(r,{facts:{...r.tests[0].facts,yesterday:y,unable:u},numbers:{}}),want);
  }
});

test("one task prompts preserve identity and request a file with no publication",async()=>{
  const c=await context(info.example);
  for(const tc of [false,true]){
    const fields={...c,quotes:[c.body.en,c.body.zh],link:"source",focus:"pilot",alerts:[],credit:"credit",titles:"59",tc,onlyQuestion:false};
    const prompt=B.chatPrompt(fields);
    assert.ok(prompt.includes(info.example.source)&&prompt.includes("unknown")&&prompt.includes(c.body.zh));
    assert.ok(prompt.includes(tc?"法院、引註、段落及判案理由":"court, citation, paragraph and holding"));
    assert.match(B.localPrompt(c.q,"pilot",tc,false),/start --task statement/);
    assert.match(B.localPrompt({...c.q,task:"open"},"pilot",tc,true),/start 59 s6BA_7 --question/);
    const only=B.chatPrompt({...fields,onlyQuestion:true});
    assert.ok(only.includes('"type":"question"')&&!only.includes("lowerCamelCase"));
  }
});

test("all guided starter handouts include a selected target and the pinned credit",async()=>{
  const starter=require("../scripts/starter_prompt.cjs");
  const {chapters,credit}=await data;
  for(const t of info.desk.filter(t=>!t.worked)){
    for(const lang of ["en","tc"]){
      const prompt=starter(t.id,lang);
      assert.ok(prompt.includes(chapters[t.chapter].digest)&&prompt.includes(credit));
      assert.ok(prompt.includes(info.passages[t.anchor].en)&&prompt.includes(info.passages[t.anchor].zh));
      assert.ok(prompt.includes('"task":"'+t.id+'"'));
    }
  }
  assert.throws(()=>starter("statement","en"),/open starter/);
});

test("browser exports have the same canonical bytes and filenames as the Python packer",async()=>{
  const summary=JSON.parse(read("results/community.json"));
  for(const [name,meta] of Object.entries(summary.examples)){
    const expected=read("contribute/entries/"+name+".json");
    const obj=JSON.parse(expected);
    const shuffled=Object.fromEntries(Object.entries(obj).reverse());
    const body=V.serialize(shuffled);
    assert.equal(body,expected);
    assert.equal(await V.filename(shuffled,body),"rule-"+obj.chapter+"-"+meta.file_sha256.slice(0,16)+".json");
  }
});

test("browser refuses private details, unsupported numbers and mismatched metadata",async()=>{
  const r=info.example, c=await context(r);
  for(const detail of ["some"+"one@"+"example.invalid","/"+"home"+"/example/note","C:"+"\\Users" + "\\example\\note","A"+"123456(7)","sk-"+"x".repeat(29)]){
    const q={...B.question(c.q),issue:detail,example:"An invented case.",resolve:"Check the text again."};
    for(const candidate of [q,{...r,limit:detail}]){
      assert.throws(()=>V.verify(JSON.stringify(candidate),c,false),/private information/);
    }
  }
  assert.throws(()=>V.parse('{"n":1.0}',false),/integers/);
  assert.throws(()=>V.parse('{"n":1e1}',false),/integers/);
  assert.throws(()=>V.verify(JSON.stringify({...r,credit:"Removed"}),c,false),/credit/);
  assert.doesNotMatch(html,/href="(?:file:|https?:\/\/github\.com\/)/i);
});
