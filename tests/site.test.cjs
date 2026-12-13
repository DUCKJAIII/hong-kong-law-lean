"use strict";
// Headless string/DOM-interface smoke checks only. No browser or remote calls.
const { test } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

const base = path.resolve(__dirname, "../site");
const read = name => fs.readFileSync(path.join(base, name), "utf8");
const scripts = ["data.js", "catalogue-data.js", "coverage-data.js", "titles.js", "model.js", "app.js"].map(name => new vm.Script(read(name), {filename:name}));

function reader(hash, beforeMount = () => {}) {
  const elements = new Map(), listeners = {};
  function load(html) {
    const ids = new Set();
    for (const match of html.matchAll(/<([a-z0-9]+)\s+[^>]*\bid="([^"]+)"[^>]*>/gi)) {
      const [tag,,id] = match;
      assert.ok(!ids.has(id), "Duplicate element id " + id);
      ids.add(id);
      const target = {
        id, dataset:{}, focus(){}, setAttribute(k,v){ this[k]=v; },
        get innerHTML(){ return this.html || ""; },
        set innerHTML(v){ this.html=String(v); if (this.html.includes('id="')) load(this.html); }
      };
      for (const key of ["value","type","min","max"]) {
        const attr=tag.match(new RegExp(" " + key + '="([^"]*)"'));
        if (attr) target[key]=attr[1];
      }
      target.checked = tag.includes(" checked");
      if (tag.includes("data-field")) target.dataset.field = "1";
      elements.set(id,target);
    }
  }
  load(read("index.html"));
  const document = {
    getElementById(id) { assert.ok(elements.has(id), "Missing #" + id); return elements.get(id); },
    documentElement:{}, addEventListener(type, cb){listeners[type]=cb;}, querySelector(){return null;}
  };
  const context = vm.createContext({document,location:{hash}, addEventListener:document.addEventListener, scrollTo(){}});
  context.window=context;
  for (const script of scripts.slice(0,-1)) script.runInContext(context);
  beforeMount(context);
  scripts.at(-1).runInContext(context);
  const get = document.getElementById;
  return {
    get, document, html:id=>get(id).innerHTML,
    set(id,value) {
      const target = get(id);
      assert.ok(target.dataset.field, "Not a field " + id);
      if (target.type==="checkbox") target.checked=value; else target.value=String(value);
      listeners.input({target});
    },
    action(name) { listeners.click({target:{dataset:{action:name}}}); },
    visit(next){context.location.hash=next;listeners.hashchange();}
  };
}

function checkPage(reader, language) {
  const html = reader.html("content");
  assert.equal(reader.document.documentElement.lang, language === "tc" ? "zh-Hant" : "en");
  assert.match(html,/<h1>[^<>]+<\/h1>/);
  assert.doesNotMatch(html,/\b(?:undefined|NaN)\b|<script|javascript:|⫷/i);
  assert.match(reader.get("language").href,language === "tc" ? /^#en\// : /^#tc\//);
  for (const [_,url] of (html+reader.html("foot")).matchAll(/href="([^"]+)"/g)) {
    if (url.startsWith("https://") || url.startsWith("#")) continue;
    assert.ok(fs.existsSync(path.resolve(base,url.split("#")[0])),url);
  }
}

test("Every bilingual route has a heading, language switch and usable references", () => {
  const data = require("../scripts/compare.cjs").data();
  const r = reader("");
  const routes = [
    ...data.continuity.map(row=>"history/"+row.id), ...data.articles.map(row=>"articles/"+row.article),
    ...data.definitions.terms.map(row=>"terms/"+row.id),
    ...["vacancy","bill","alternative","amount"].map(id=>"roles/"+id),
    "work","votes","catalogue","archive","dates","constructor","history/__proto__","articles/999",
    "findings", "findings/__proto__", ...["290","622","375","511","622-625","514","522","50A","282","112","117","594B","171B","1117","372","347"].map(id=>"findings/"+id)
  ];
  for (const lang of ["en","tc"]) for (const route of routes) {
    r.visit("#"+lang+"/"+route);
    checkPage(r,lang);
  }
});

test("History shows same number, different legal context, and unknown facts", () => {
  const r=reader("#en/history/deregistration");
  assert.match(r.html("decision"),/Earlier text preserved/);
  r.set("deregistration-event","2014-03-03");
  assert.match(r.html("decision"),/Insufficient basis/);
  r.visit("#en/history/tax");
  assert.match(r.html("decision"),/622 s\.750/);
  r.visit("#tc/history/notice");
  assert.match(r.html("decision"),/保留原條文/);
  r.set("notice-event","2014-03-03");
  for (const key of ["context","reenacted"]) r.set("notice-"+key,"yes");
  assert.match(r.html("decision"),/未有足夠/);
  r.set("notice-temporal_fit","yes");
  assert.match(r.html("decision"),/622 s\.571/);
  r.set("notice-event","");
  assert.match(r.html("decision"),/未有足夠/);
  r.visit("#tc/history/agm");
  r.set("agm-meeting","subsequent");
  assert.match(r.html("decision"),/622 s\.610/);
  r.visit("#en/history/certificateFee");
  r.set("certificateFee-pending","yes");
  assert.match(r.html("decision"),/777\(4\)\(a\)/);
});

test("Labels remain searchable, display untrusted strings safely and separate instruments", () => {
  const r=reader("#en/articles/11");
  assert.match(r.html("content"),/PRC Constitution/);
  r.set("query","53");
  assert.match(r.html("articleList"),/Acting order/);
  r.set("query",'<img src=x onerror="alert()">');
  r.visit("#tc/articles/53");
  assert.doesNotMatch(r.html("content"),/<img/);
  assert.match(r.html("content"),/法律後果引用/);
  r.action("allArticles");
  assert.match(r.html("matchCount"),/160 \/ 160/);
  r.visit("#tc/archive");
  assert.match(r.html("archiveRows"),/291、291A/);
  r.action("oldAll");
  assert.match(r.html("archiveRows"),/47 條/);
});

test("Changing one fact updates the hypothetical reading and the lexical graph", () => {
  const r=reader("#en/roles/alternative");
  assert.match(r.html("readings"),/differ here/);
  r.set("hours",48);
  assert.match(r.html("readings"),/same result/);
  r.set("hours",-1);
  assert.match(r.html("readings"),/Check the inputs/);
  r.visit("#en/roles/bill");
  r.set("billTarget",true);
  assert.match(r.html("readings"),/same result/);
  r.visit("#en/terms/tips");
  r.set("termsScope",true);
  assert.match(r.html("graph"),/2 cyclic/);
  const old=r.html("equations");
  r.set("evidence",false);
  assert.notEqual(r.html("equations"),old);
});

test("Voting, wage split and date controls are live", () => {
  const r=reader("#en/votes");
  assert.match(r.html("voteResult"),/Fail/);
  r.action("win");
  assert.doesNotMatch(r.html("voteResult"),/Fail/);
  r.set("ecPresent",0);
  assert.equal(Number(r.get("ecYes").value),0);
  r.action("minimum");
  assert.match(r.html("voteResult"),/24 \/ 45/);
  r.action("june1");
  assert.match(r.html("voteResult"),/Fail/);
  r.action("june2");
  assert.doesNotMatch(r.html("voteResult"),/Fail/);
  r.visit("#en/work");
  r.action("reverse");
  assert.match(r.html("weeksAnswer"),/not met/);
  r.action("oneMinute");
  assert.match(r.html("payAnswer"),/HK\$0\.01/);
  r.action("guide");
  assert.match(r.html("payAnswer"),/HK\$185\.40/);
  r.visit("#tc/dates");
  assert.match(r.html("dateResult"),/附件三 · 13/);
  r.action("latest");
  assert.match(r.html("dateResult"),/附件三 · 14/);
  r.set("when","2027-01-01");
  assert.match(r.html("dateResult"),/核對日期/);
});

test("The historical local-link viewer distinguishes omitted, unnumbered and reciprocal cases", () => {
  const r=reader("#en/archive");
  assert.match(r.html("localRows"),/Different labels/);
  r.action("within73");
  assert.match(r.html("localRows"),/Excluded/);
  r.set("within",7);
  assert.match(r.html("localRows"),/Unnumbered/);
  r.action("within5");
  assert.match(r.html("localRows"),/Withheld sources/);
  assert.match(r.html("localRows"),/5\(1\)/);
  assert.match(r.html("localRows"),/5\(2\)/);
  r.action("within303");
  assert.match(r.html("localRows"),/part6-e\.pdf/);
  r.set("within",922);
  assert.match(r.html("localRows"),/Check the inputs/);
  for (let i=1; i<=921; i++) {
    r.set("within",i);
    assert.doesNotMatch(r.html("localRows"),/undefined|NaN/);
  }
});


test("The catalogue distinguishes broad status, detail, timestamps and suffixes", () => {
  const r=reader("#en/catalogue");
  assert.match(r.html("content"),/3,174/);
  assert.match(r.html("catalogueResult"),/3,174 records/);
  r.action("catNext");
  assert.match(r.html("catalogueResult"),/2 \/ 159/);
  r.action("catPrev");
  r.action("cat5");
  assert.match(r.html("catalogueResult"),/4 records/);
  for (const cap of ["372A","372B","372D","372E"]) {
    assert.ok(r.html("catalogueResult").includes("cap"+cap+"!en"));
  }
  assert.match(r.html("catalogueResult"),/>In effect<\/td>/);
  assert.match(r.html("catalogueResult"),/5 · Suspended/);
  r.action("cat29");
  assert.match(r.html("catalogueResult"),/13 records/);
  assert.match(r.html("catalogueResult"),/341B/);
  r.action("cat19");
  assert.match(r.html("catalogueResult"),/6 records/);
  r.action("cat6");
  assert.match(r.html("catalogueResult"),/24 records/);
  r.action("catReset");
  r.set("catalogueKind","I");
  assert.match(r.html("catalogueResult"),/62 records/);
  r.set("catalogueQuery","a118a");
  assert.match(r.html("catalogueResult"),/hk\/A118A!en/);
  r.action("catReset");
  r.set("catalogueQuery","Cap. 424B");
  assert.match(r.html("catalogueResult"),/23:59:59/);
  r.set("catalogueQuery","<img onerror=foo>");
  assert.doesNotMatch(r.html("catalogueResult"),/<img/);
  r.visit("#tc/catalogue");
  assert.match(r.html("catalogueResult"),/沒有符合條件/);
  r.set("catalogueQuery","第 372B 章");
  assert.match(r.html("catalogueResult"),/暫停實施/);
  r.action("catReset");
  r.set("catalogueStatus","pencil");
  assert.match(r.html("catalogueResult"),/7 項紀錄/);
  r.set("catalogueStatus","stamp");
  assert.match(r.html("catalogueResult"),/67 項紀錄/);
});

test("Findings open by default with stable bilingual deep links and an evidence table for every case", () => {
  const r = reader("");
  assert.equal(r.get("home").href, "#en/findings");
  assert.match(r.html("navigation"), /href="#en\/findings" aria-current="page"/);
  assert.match(r.html("content"), /Adoption Ordinance/);
  for (const metric of ["3,174", "6,348", "659,426", "225"]) {
    assert.ok(r.html("content").includes(metric), metric);
  }
  const cases = {
    "290":["s. 27A(3)", "第 27(3) 條", "paired-review"],
    "622":["s. 481(1)", "第 483(1) 條", "paired-review"],
    "375":["s. 3(3) or (4)", "第 3(3) 或 4 條", "paired-review"],
    "511":["this section", "本條例", "local-scope"],
    "622-625":["this Division", "本部", "local-scope"],
    "514":["this Part","本附表","local-scope"],
    "522":["this section","本條例","local-scope"],
    "50A":["1 January 2002","2001年1月1日","data/date_pairs_20261207"],
    "282":["1 January 1997","1997年7月1日","data/date_pairs_20261207"],
    "171B":["4A", "/hk/cap171/s4A", "data/authority_20261207", "/hk/cap171A/s4A"],
    "1117":["5(1)", "18", "data/renumbering_20261207"],
    "112":["Cap. 622", "/hk/cap32", "findings", "/hk/cap622"],
    "117":["第177章", "/hk/cap77", "findings", "/hk/cap177"],
    "594B":["第4D條", "/hk/cap594D/s4D", "findings", "/hk/cap594B/s4D"],
    "372":["10(1)(c)", "1998", "missing-review"],
    "347":["1976", "1991", "inactive-review"]
  };
  const versions = new Map(fs.readFileSync(path.join(base,"../data/editions_20261207.tsv"),"utf8")
    .split("\n").map(r=>r.split("\t")).filter(row=>row[1]==="en").map(row=>[row[0],row[4].slice(0,10)]));
  for (const [id,[left,right,table,target]] of Object.entries(cases)) {
    for (const lang of ["en","tc"]) {
      r.visit("#"+lang+"/findings/"+id);
      const html=r.html("content");
      const active=html.match(/<a class="caseLink" href="[^"]+" aria-current="page">/g);
      assert.equal(active.length,1);
      assert.ok(active[0].includes("#"+lang+"/findings/"+id));
      assert.equal((html.match(/class="caseLink"/g)||[]).length,Object.keys(cases).length);
      assert.ok(html.includes(left) && html.includes(right), id+" "+lang);
      const chapter=id.split("-")[0];
      assert.ok(html.includes('datetime="'+versions.get(chapter)+'"'), id);
      assert.ok(html.includes("2026-12-07"));
      assert.ok(html.includes("cap"+chapter+"!en") && html.includes("cap"+chapter+"!zh-Hant-HK"));
      const filename = (table.includes("/") ? table : "results/"+table) + ".tsv";
      assert.ok(html.includes("../"+filename));
      assert.ok(fs.existsSync(path.join(base,"..",filename)),filename);
      assert.match(html,lang==="en" ? /What to check/ : /覆核建議/);
      assert.match(html,lang==="en" ? /Live links can change/ : /網上連結可能更新/);
      if (target) {
        assert.ok(html.includes("<code>"+target+"</code>"));
        assert.ok(!html.includes('href="'+right+'"'));
      }
      assert.equal(r.get("language").href, "#"+(lang==="en" ? "tc" : "en")+"/findings/"+id);
    }
  }
  r.visit("#tc/findings/constructor");
  assert.match(r.html("content"),/《領養條例》/);
  assert.match(r.html("content"),/下一例/);
  r.visit("#en/findings/347");
  assert.match(r.html("content"),/href="#en\/findings\/290">Next case/);
});

test("Search matches both language titles, orders exact matches first and retains filters", () => {
  const r = reader("#en/catalogue");
  const html = ()=>r.html("catalogueResult");
  const first = ()=>html().split("<tbody>")[1].split("</tr>")[0];
  for (const [q,id] of [["EMPLOYMENT ordinance","57"],["僱傭條例","57"],["公司條例","622"],
    ["第 ６２２ 章","622"],["《稅務條例》","112"],["Chapter 57","57"],
    ["Basic Law","A101"],["Corporation railway Kowloon","372"]]) {
    r.set("catalogueQuery",q);
    assert.ok(first().includes("/hk/"+(id.startsWith("A")?"":"cap")+id+"!en"), q);
  }
  r.set("catalogueQuery","雇傭條例");
  assert.match(first(),/Employment Ordinance/);
  assert.match(first(),/《僱傭條例》/);
  assert.ok(first().indexOf("/hk/cap57!en") < first().indexOf("/hk/cap57!zh-Hant-HK"));
  r.visit("#tc/catalogue");
  assert.ok(first().indexOf("/hk/cap57!zh-Hant-HK") < first().indexOf("/hk/cap57!en"));
  assert.match(r.html("content"), /hkel_list_c_all_zh-Hant\.json/);
  r.set("catalogueKind","I");
  assert.match(html(),/沒有符合條件/);
  r.set("catalogueQuery","基本法");
  assert.match(first(),/\/hk\/A101!zh-Hant-HK/);
  r.action("catReset");
  r.set("catalogueQuery","10B");
  assert.match(first(),/只有英文文本/);
  r.set("catalogueQuery","《》");
  assert.match(html(),/沒有符合條件/);
});

test("The title dataset loads offline, covers all entries and remains escaped", () => {
  const source=read("index.html");
  assert.ok(source.includes('src="titles.js"'));
  assert.ok(source.indexOf("titles.js")<source.indexOf("app.js"));
  const invalid='<img src=x onerror="bad()">';
  const r=reader("#en/findings/290",context=>{
    assert.equal(Object.keys(context.HK_TITLES).length,3174);
    for (const [id] of context.HK_CATALOGUE.rows) {
      assert.equal(context.HK_TITLES[id].length,2,id);
      assert.ok(context.HK_TITLES[id].every(label=>typeof label==="string" && label.length),id);
    }
    context.HK_TITLES["290"]=[invalid,invalid];
  });
  assert.doesNotMatch(r.html("content"),/<img/);
  assert.match(r.html("content"),/&lt;img/);
  r.visit("#tc/catalogue");
  r.set("catalogueQuery","290");
  assert.doesNotMatch(r.html("catalogueResult"),/<img/);
  assert.match(r.html("catalogueResult"),/&lt;img/);
});

test("Coverage filters separate text observations, interactive models and caveats", () => {
  const page = reader("#en/catalogue");
  const html = () => page.html("catalogueResult");
  page.set("catalogueEvidence","reader");
  assert.match(html(),/11 records/);
  assert.match(html(),/rules\.html#en\/Cap622\/107/);
  assert.match(html(),/rules\.html#en\/AnnexIII\/13/);
  page.set("catalogueEvidence","patterns");
  assert.match(html(),/1,866 records/);
  page.set("catalogueEvidence","appointments");
  assert.match(html(),/88 records/);
  page.set("catalogueEvidence","paired_without_reader");
  assert.match(html(),/2,201 records/);
  page.set("catalogueEvidence","caution_sections");
  assert.match(html(),/68 records/);
  page.set("catalogueQuery","151");
  assert.match(html(),/3 sections flagged by notes/);
  page.visit("#tc/catalogue");
  assert.match(html(),/3 條有附註待核/);
  page.action("catReset");
  assert.match(html(),/3,174 項紀錄/);
});
