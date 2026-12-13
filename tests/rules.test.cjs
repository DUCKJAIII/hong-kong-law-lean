"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const M = require("../site/rules.js");
const read = file => fs.readFileSync(path.resolve(__dirname, "../site", file), "utf8");
const page = read("rules.html");
const scripts = [...page.matchAll(/<script defer src="([^"]+)"><\/script>/g)].map(m => m[1]);
const context = vm.createContext({});
context.window = context;
for (const name of ["data.js","rule-data.js"]) vm.runInContext(read(name), context, {filename:name});
const rules = context.HK_RULES;
const topics = context.HKLAW.articles;
const yes = ["yes"], no = ["no"], a = ["fact","a"], b = ["fact","b"];

test("The three-valued truth tables and four outcomes agree with the decision cases", () => {
  const values = [false, null, true];
  const results = [["outside","outside","outside"],["unknown","unknown","unknown"],
    ["engaged","unknown","excluded"]];
  for (const [i,x] of values.entries()) {
    for (const [j,y] of values.entries()) {
      const w = {facts:{a:x, b:y}};
      assert.equal(M.guard(["neg",a], w), values[2-i]);
      assert.equal(M.guard(["both",a,b], w), values[Math.min(i,j)]);
      assert.equal(M.guard(["either",a,b], w), values[Math.max(i,j)]);
      assert.equal(M.evaluate({trigger:a,exception:b}, w), results[i][j]);
    }
  }
  assert.equal(M.evaluate({trigger:yes,exception:no}), "engaged");
  assert.equal(M.guard(a, {facts:{a:"true"}}), null);
  assert.equal(M.guard(a, {facts:Object.create({a:true})}), null);
  assert.equal(M.guard(["fact","constructor"], {facts:{}}), null);
  assert.throws(() => M.guard(["typo"]), TypeError);
});

test("Decimal naturals are exact, including counts beyond the safe integer range", () => {
  for (const x of [false, true, -1, -1n, NaN, Infinity, 0.1, 2**54, {}, null, "", " ", " 1", "1 ",
    "+1","-1","1.0","1e5","0x10","1,000","1\n","３"]) {
    assert.equal(M.natural(x), null, String(x));
    assert.equal(M.guard(["atLeast","n",0], {numbers:{n:x}}), null);
  }
  for (const x of [0, 0n, "0", "00"]) assert.equal(M.natural(x), 0n);
  const huge = 2n**250n;
  for (const n of [huge, huge+1n, huge+2n]) {
    const w = {numbers:{n:String(n), total:huge*2n+2n}};
    assert.equal(M.guard(["majority","n","total"], w), n > huge+1n);
    assert.equal(M.guard(["share","n","total",1,2], w), n >= huge+1n);
    assert.equal(M.guard(["atMostShare","n","total",1,2], w), n <= huge+1n);
  }
  for (const n of [0,1,2,3]) {
    const w={numbers:{n}};
    assert.equal(M.guard(["equalTo","n",2],w), n===2);
    assert.equal(M.guard(["atMost","n",2],w), n<=2);
    assert.equal(M.guard(["atLeast","n",2],w), n>=2);
  }
});

test("Shares have a positive denominator and a bounded numerator", () => {
  for (const [p,q] of [[0,1],[1,1],[1,5],[2,3],[1,2]]) {
    for (let d=0; d<=90; ++d) for (let n=0; n<=d+1; ++n) {
      const w={numbers:{n,d}}, valid = d > 0 && n <= d;
      assert.equal(M.guard(["share","n","d",p,q], w), valid ? n >= Math.ceil(d*p/q) : null);
      assert.equal(M.guard(["atMostShare","n","d",p,q], w), valid ? n <= Math.floor(d*p/q) : null);
      assert.equal(M.guard(["majority","n","d"], w), valid ? n > Math.floor(d/2) : null);
    }
  }
  for (const [p,q] of [[0,0],[3,2],[1,-1]]) {
    assert.equal(M.guard(["share","n","d",p,q], {numbers:{n:1,d:2}}), null);
  }
});

test("The reader uses local scripts, plain text nodes, distinct route keys and both official languages", () => {
  assert.deepEqual(scripts, ["data.js","rule-data.js","rules.js"]);
  assert.doesNotMatch(read("rules.js"), /innerHTML|outerHTML|insertAdjacentHTML|fetch\(|localStorage|XMLHttpRequest/);
  assert.doesNotMatch(page, /<(?:script|link)[^>]+(?:src|href)="https?:/);
  const basic = new Set(rules.filter(r=>r.book==="BL").map(r=>r.article));
  assert.deepEqual([...basic].sort((a,b)=>a-b), Array.from({length:160},(_,i)=>i+1));
  const keys = new Set();
  for (const r of rules) {
    const fields = M.inputs(r);
    assert.equal(new Set(fields.map(f=>f.kind+":"+f.key)).size,fields.length);
    assert.ok(["outside","engaged","excluded","unknown"].includes(M.evaluate(r)));
    for (const lang of ["en","tc"]) {
      const key = M.address(lang,r);
      assert.ok(!keys.has(key),key);
      keys.add(key);
      const actual = M.selection(rules,key);
      assert.equal(actual.rule,r);
      assert.equal(actual.lang,lang);
      const href = M.source(r,lang,topics);
      assert.match(href,/^https:\/\/www\.(basiclaw|elegislation)\.gov\.hk\//);
      if (r.book==="BL") assert.ok(href.endsWith("/"+lang+"/basiclaw/chapter"+topics[r.article-1].chapter+".html"));
      if (r.book==="BOR") assert.ok(href.endsWith("/cap383/s8"));
      if (r.book==="AnnexI") assert.ok(href.endsWith("/"+lang+"/basiclaw/annex1.html"));
      if (r.book==="AnnexII") assert.ok(href.endsWith("/"+lang+"/basiclaw/annex2.html"));
      if (r.book==="AnnexIII") assert.ok(href.endsWith("/"+lang+"/basiclaw/annex3.html"));
      if (r.book==="Cap622") assert.ok(href.endsWith("/cap622/s"+r.article));
    }
  }
  for (const bad of ["#tc/BL/999","#en/constructor/75","#%",""]) {
    assert.ok(rules.includes(M.selection(rules,bad).rule));
  }
});

const synthetic = [
  {book:"Cap1",article:10,slug:"10-language"},
  {book:"Cap1",article:10,slug:"10b-text"},
  {book:"Cap383",article:7,slug:"bound"},
  {book:"BOR",article:7,slug:"test"}
].map(x => ({mode:"status", actor:"Test actor", action:"Test reading", trigger:a, exception:b, ...x}));

test("Lettered sections, ordinance sections and articles inside section 8 stay distinct", () => {
  assert.deepEqual(synthetic.map(M.provision),["10","10B","7","7"]);
  assert.deepEqual(synthetic.map(r=>new URL(M.source(r,"en",topics)).pathname),
    ["/hk/cap1/s10","/hk/cap1/s10B","/hk/cap383/s7","/hk/cap383/s8"]);
  assert.equal(M.selection(synthetic,"#tc/Cap1/10b/10b-text").rule,synthetic[1]);
  assert.deepEqual(M.inputs({trigger:["both",a,["atMost","n",1]], exception:["either",a,["share","n","d",1,2]]}),
    [{kind:"facts",key:"a"},{kind:"numbers",key:"n"},{kind:"numbers",key:"d"}]);
});

// Minimal DOM interface for script and interaction checks. No browser or network.
function reader(hash="", data=rules) {
  const ids = new Map(), listeners = {}, localized = [];
  let focused;
  class Element {
    constructor(tag) {
      this.tag=tag;
      this.value="";
      this.dataset={};
      this.children=[];
      this.events={};
      this.text="";
    }
    set id(name) { this.key=name; ids.set(name,this); }
    get id() { return this.key; }
    set textContent(value) { this.text=String(value); this.children=[]; }
    get textContent() { return this.text + this.children.map(c=>c.textContent).join(""); }
    setAttribute(key,value) { this[key]=value; }
    addEventListener(key,fn) { this.events[key]=fn; }
    fire(key) { this.events[key]({target:this, preventDefault(){}}); }
    append(...items) { this.children.push(...items); }
    replaceChildren(...items) { this.children=items; this.text=""; }
    focus() { focused=this.id; }
  }
  for (const [tag,name] of page.matchAll(/<([a-z0-9]+)\s+[^>]*>/gi)) {
    const el = new Element(name);
    const id = tag.match(/\bid="([^"]+)"/)?.[1];
    if (id) {
      assert.ok(!ids.has(id),id);
      el.id=id;
    }
    const tc = tag.match(/data-tc="([^"]+)"/)?.[1];
    if (tc) { el.dataset.tc=tc; localized.push(el); }
    el.hidden=/\bhidden\b/.test(tag);
  }
  const get = id => { assert.ok(ids.has(id), "Missing "+id); return ids.get(id); };
  const doc = {documentElement:{},getElementById:get,createElement:tag=>new Element(tag),
    querySelectorAll:sel=>sel==="[data-tc]" ? localized : []};
  const location={hash};
  const ctx = vm.createContext({document:doc,location,HK_RULES:data,HKLAW:{articles:topics},
    addEventListener(name,fn) { listeners[name]=fn; }});
  vm.runInContext(read("rules.js"),ctx);
  return {get, doc, location, focus:()=>focused,
    visit(next){ location.hash=next; listeners.hashchange(); },
    set(id,value){ const f=get(id); f.value=value; f.fire(f.tag==="select"?"change":"input"); },
    result(){ return get("outcome").textContent; }};
}

test("Changing facts, language and examples keeps the rule and result in sync", () => {
  const ui=reader();
  assert.equal(ui.get("explorer").hidden,false);
  assert.equal(ui.get("reading").value,"quorum");
  assert.equal(ui.result(),"unknown");
  ui.set("fact-0","45");
  ui.set("fact-1","90");
  assert.equal(ui.result(),"engaged");
  ui.set("fact-0","44");
  assert.equal(ui.result(),"outside");
  ui.set("fact-0","5.4");
  assert.equal(ui.get("fact-0")["aria-invalid"],"true");
  assert.equal(ui.result(),"unknown");
  ui.set("fact-0","91");
  assert.match(ui.get("conditions").textContent,/total must/);
  assert.equal(ui.result(),"unknown");
  ui.set("fact-0","45");
  ui.visit(ui.get("language").href);
  assert.equal(ui.doc.documentElement.lang,"zh-Hant");
  assert.equal(ui.result(),"engaged");
  assert.match(ui.get("conditions").textContent,/出席議員人數/);
  assert.equal(ui.get("fact-0").value,"45");
  for (const [i,expected] of ["engaged","engaged","excluded","engaged"].entries()) {
    ui.get("examples").children[i].fire("click");
    assert.equal(ui.result(),expected);
    assert.equal(ui.focus(),"title");
    assert.equal(ui.location.hash,ui.get("permalink").href);
    assert.doesNotMatch(ui.location.hash,/allMembers|ageYears|censureYes/);
    ui.get("reset").fire("click");
    assert.equal(ui.result(),"unknown");
    assert.equal(ui.focus(),"fact-0");
  }
  ui.get("jump").fire("click");
  assert.equal(ui.focus(),"result-title");
  ui.get("back").fire("click");
  assert.equal(ui.focus(),"title");
  ui.get("jump-first").fire("click");
  assert.equal(ui.focus(),"result-title");
  ui.get("skip").fire("click");
  assert.equal(ui.focus(),"content");
});

test("Abbreviated links and every published reading render without defaulting missing facts", () => {
  const ui=reader("#tc/BL/75");
  assert.equal(ui.doc.documentElement.lang,"zh-Hant");
  assert.equal(ui.get("reading").value,"quorum");
  assert.equal(ui.result(),"unknown");
  assert.deepEqual(new Set(rules.map(r=>r.book)),
    new Set(["BL","AnnexI","AnnexII","AnnexIII","Cap1","Cap383","BOR","Cap622"]));
  for (const [index,r] of rules.entries()) {
    const lang=index%2 ? "en" : "tc";
    ui.visit(M.address(lang,r));
    assert.equal(ui.get("provision").value,M.provision(r));
    assert.equal(ui.get("reading").value,r.slug);
    assert.equal(ui.get("actor").textContent,r.actor);
    assert.equal(ui.get("action").textContent,r.action);
    assert.equal(ui.get("fields").children.length,M.inputs(r).length);
    assert.equal(ui.get("official").href,M.source(r,lang,topics));
    assert.equal(ui.result(),M.evaluate(r,{}));
    assert.ok(ui.get("title").textContent.length);
    assert.doesNotMatch(ui.get("conditions").textContent,/\b(?:undefined|NaN)\b/);
  }
});

test("Selecting a reading clears assumptions and supports bilingual navigation across books", () => {
  const ui = reader("#tc/BL/44/qualifications",
    [...rules.filter(r=>r.book==="BL"),...synthetic]);
  assert.equal(ui.get("provision").value,"44");
  ui.set("fact-0","false");
  assert.equal(ui.result(),"outside");
  ui.set("provision","79");
  ui.set("reading","absence");
  assert.equal(ui.get("fact-0").value,"");
  ui.set("fact-0","3");
  ui.set("fact-1","false");
  assert.equal(ui.result(),"unknown");
  ui.set("fact-2","true");
  assert.equal(ui.result(),"excluded");
  ui.set("fact-2","false");
  assert.equal(ui.result(),"engaged");
  ui.set("book","Cap1");
  ui.set("provision","10B");
  assert.equal(ui.get("reading").value,"10b-text");
  assert.match(ui.get("official").href,/cap1\/s10B$/);
  ui.set("book","Cap383");
  assert.match(ui.get("official").href,/cap383\/s7$/);
  ui.set("book","BOR");
  assert.match(ui.get("official").href,/cap383\/s8$/);
  ui.visit("#en/BL/1/constitutional-status");
  assert.equal(ui.get("reset").disabled,true);
  assert.equal(ui.result(),"engaged");
});

test("Missing data has a visible fallback and arbitrary text remains text", () => {
  assert.equal(reader("",[]).get("unavailable").hidden,false);
  const attack='<img src=x onerror="alert()">';
  const ui=reader("#tc/BL/75",[{...synthetic[0],book:"BL",article:75,actor:attack,
    action:attack,slug:attack,trigger:["fact",attack]}]);
  assert.equal(ui.get("actor").textContent,attack);
  assert.equal(ui.get("actor").children.length,0);
  assert.ok(ui.get("fields").textContent.includes(attack));
  assert.ok(!ui.get("permalink").href.includes("<"));
});

test("Annex II group totals require consistent, known counts", () => {
  const split = ["sumEq","membersPresent",["ecPresent","otherPresent"]];
  const numbers = {membersPresent:90,ecPresent:40,otherPresent:50,ecYes:21,otherYes:50};
  const facts = {individualMemberMotion:true,differentBasicLawVotingRule:false};
  const compare = patch => M.guard(split,{numbers:{...numbers,...patch}});
  assert.equal(compare({}),true);
  assert.equal(compare({ecPresent:39}),false);
  assert.equal(compare({ecPresent:null}),null);
  assert.equal(compare({ecPresent:2n**80n,membersPresent:2n**80n+50n}),true);
  const r = rules.find(x=>x.book==="AnnexII" && x.article===7 && x.slug==="member-majorities");
  const vote = patch => M.evaluate(r,{facts,numbers:{...numbers,...patch}});
  assert.equal(vote({}),"engaged");
  assert.equal(vote({ecYes:20}),"outside");
  assert.equal(vote({membersPresent:89}),"outside");
  assert.equal(vote({membersPresent:null}),"unknown");
  assert.equal(vote({ecYes:41}),"unknown");
  assert.equal(vote({ecPresent:41,otherPresent:49}),"outside");
  assert.equal(M.evaluate(r,{facts:{...facts,differentBasicLawVotingRule:true},numbers}),"excluded");
});

test("Civil dates and Annex III times reject non-existent dates and unreviewed years", () => {
  const when = (book,n) => M.observation(book,"eventDate",n);
  for (const x of [null, 0, "20250400", 20250001, 20251301, 20250431, 19000229, 20260229, 100000101]) {
    assert.equal(when("BL",x), null);
  }
  for (const x of [19970701,20000229,20240229,20261212]) assert.equal(when("AnnexIII",x),BigInt(x));
  assert.equal(when("AnnexIII",20261213),null);
  assert.equal(when("AnnexI",20261213),20261213n);
  assert.equal(M.observation("BL","leaseExpiryDate",20470630),20470630n);
  assert.equal(M.observation("AnnexIII","minuteOfDay",1439),1439n);
  assert.equal(M.observation("AnnexIII","minuteOfDay",1440),null);
  const r={book:"AnnexIII",trigger:["atLeast","eventDate",20050101],exception:no};
  assert.equal(M.evaluate(r,{numbers:{eventDate:20261213}}),"unknown");
  assert.equal(M.evaluate(r,{numbers:{eventDate:20261212}}),"engaged");
  assert.equal(M.evaluate(r,{numbers:{eventDate:20001231}}),"outside");
  const ui = reader("#en/AnnexI/12/commencement");
  ui.set("fact-0","20210931");
  assert.equal(ui.result(),"unknown");
  assert.equal(ui.get("fact-0")["aria-invalid"],"true");
  ui.set("fact-0","20210331");
  assert.equal(ui.result(),"engaged");
});
