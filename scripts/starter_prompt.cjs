#!/usr/bin/env node
"use strict";
// Print one small standalone prompt for someone who cannot open a local project.
const fs=require("node:fs"), path=require("node:path"), zlib=require("node:zlib");
const Board=require("../contribute/web/board.js");
const dir=path.resolve(__dirname,"../contribute");
const read=name=>JSON.parse(fs.readFileSync(path.join(dir,name),"utf8"));
function starter(id,lang){
  const card=read("desk.json").find(x=>x.id===id&&!x.worked);
  if(!card||!["en","tc"].includes(lang))throw Error("Use an open starter ID and en or tc. See python3 contribute/work.py list.");
  const cat=JSON.parse(zlib.gunzipSync(fs.readFileSync(path.join(dir,"catalogue.json.gz"))));
  const tc=lang==="tc", c=card.chapter, k=card.anchor, item=cat.chapters[c];
  const passages=read("sources.json").passages;
  const q={chapter:c,anchor:k,task:card.id,release:cat.release,credit:cat.credit,version:item.version,
    source:item.digest,pinpoint:"s. "+card.pin,quote:{en:"",zh:""}};
  const quotes=Board.languages.map(l=>c+" "+k+" · "+l+" · "+(tc?"所選位置":"selected anchor")+"\n"+passages[k][l]);
  for(const ref of card.refs){
    const p=passages[ref];
    quotes.push((tc?"相關資料":"Related material")+" · "+p.chapter+" "+ref+" · "+cat.chapters[p.chapter].version+"\n"+p.en+"\n"+p.zh);
  }
  return Board.chatPrompt({q,tc,focus:tc?card.focusTC:card.focus,
    link:"https://www.elegislation.gov.hk/hk/cap"+c+(tc?"!zh-Hant-HK":"!en"),
    titles:[item.en,item.zh,item.version,item.status,Board.flags.A[Number(tc)]].join(" · "),
    quotes,credit:cat.credit,alerts:[],onlyQuestion:false});
}
if(require.main===module){
  try {console.log(starter(process.argv[2]||"replace",process.argv[3]||"tc"));}
  catch(e){console.error(e.message);process.exitCode=1;}
}
module.exports=starter;
