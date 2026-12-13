"use strict";
// A local preflight. The reference checker is contribute/engine.py and Lean runs separately.
const ResponseCheck=(()=>{
  const privateText=/(?:file:\/\/|\/(?:users|home)\/[^/\s]+\/|\/(?:private\/)?var\/folders\/[^/\s]+\/|[a-z]:[\\/]+users[\\/]+[^\\/\s]+[\\/]|~[\\/]|[\w.+-]+@[a-z0-9-]+(?:\.[a-z0-9-]+)+|(?:^|[^a-z0-9])[a-z]{1,2}\d{6}\([\da]\)(?![a-z0-9])|(?:gh[pousr]_|github_pat_|sk-(?:proj-)?|xox[bpar]-)[a-z0-9_-]{20,}|-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----)/iu;
  function serialize(obj){
    return JSON.stringify(obj,(_,value)=>{
      if(!isObj(value))return value;
      return Object.fromEntries(Object.keys(value).sort().map(k=>[k,value[k]]));
    },2)+"\n";
  }
  async function filename(r,text){
    const bytes=new TextEncoder().encode(text);
    const id=globalThis.crypto?.subtle
      ?new Uint8Array(await crypto.subtle.digest("SHA-256",bytes)).subarray(0,8)
      :crypto.getRandomValues(new Uint8Array(8));
    return r.type+"-"+r.chapter+"-"+Array.from(id,x=>x.toString(16).padStart(2,"0")).join("")+".json";
  }
  function parse(raw,tc){
    const fail=()=>{throw Error(tc?"需要一個有效的 JSON 物件。":"Expected one valid JSON object.");};
    const src=raw.trim().replace(/^```(?:json)?\s*([\s\S]*?)\s*```$/i,"$1");
    if(new TextEncoder().encode(src).length>48000)throw Error(tc?"檔案超過 48,000 位元組。":"Limit 48,000 bytes.");
    let r;
    try{r=JSON.parse(src);}catch{fail();}
    // JSON.parse alone would silently keep the last occurrence of a duplicate key.
    const stack=[];
    for(const m of src.matchAll(/"(?:[^"\\]|\\.)*"|[{}\[\]]|-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?/g)){
      const v=m[0];
      if(v==="{"||v==="[")stack.push(v==="{"?new Set():null);
      else if(v==="}"||v==="]")stack.pop();
      else if(v[0]!=='"'){
        if(!/^-?\d+$/.test(v))throw Error(tc?"數值須以整數表示。":"Write numbers as integers.");
      }
      else if(stack.at(-1)&&/^\s*:/.test(src.slice(m.index+v.length))){
        const key=JSON.parse(v);
        if(stack.at(-1).has(key))throw Error((tc?"欄位重複 · ":"Duplicate key · ")+key.slice(0,50));
        stack.at(-1).add(key);
      }
    }
    if(!r||typeof r!=="object"||Array.isArray(r))fail();
    return r;
  }
  const isObj=x=>x!==null&&typeof x==="object"&&!Array.isArray(x);
  const natural=x=>Number.isSafeInteger(x)&&x>=0&&x<=1e12;
  function evaluate(g,f,n){
    if(typeof g==="boolean")return g;
    if(typeof g==="string")return Object.hasOwn(f,g)?f[g]:undefined;
    const [op,a,b,p,q]=g;
    if(op==="all"||op==="any"){
      const values=g.slice(1).map(y=>evaluate(y,f,n)), stopper=op==="any";
      if(values.includes(stopper))return stopper;
      return values.includes(undefined)?undefined:!stopper;
    }
    if(op==="not"){
      const v=evaluate(a,f,n);
      return v===undefined?undefined:!v;
    }
    if(!Object.hasOwn(n,a))return undefined;
    if(op==="atLeast")return n[a]>=b;
    if(op==="atMost")return n[a]<=b;
    if(op==="equalTo")return n[a]===b;
    if(!Object.hasOwn(n,b)||!n[b]||n[a]>n[b])return undefined;
    if(op==="majority")return n[a]*2>n[b];
    const x=BigInt(n[a])*BigInt(q), y=BigInt(n[b])*BigInt(p);
    return op==="share"?x>=y:x<=y;
  }
  function outcome(r,t){
    const yes=evaluate(["all","scope",r.when],t.facts,t.numbers);
    const ex=evaluate(r.unless,t.facts,t.numbers);
    if(yes===false)return "outside";
    if(yes===undefined||ex===undefined)return "unknown";
    return ex?"excluded":"engaged";
  }
  function verify(raw,current,tc){
    const r=parse(raw,tc);
    function need(cond,en,zh){if(!cond)throw Error(tc?zh:en);}
    function shape(obj,keys,label){
      need(isObj(obj),label+" needs an object.",label+" 須為物件。");
      const diff=keys.filter(k=>!Object.hasOwn(obj,k)).concat(Object.keys(obj).filter(k=>!keys.includes(k)));
      const names=diff.slice(0,5).join(", ").slice(0,95);
      need(!diff.length,label+" · missing or extra fields "+names,label+" · 缺少或多出欄位 "+names);
    }
    function line(text,label,min=1,max=750){
      need(typeof text==="string"&&Array.from(text.trim()).length>=min&&Array.from(text).length<=max&&
        !/[\p{C}\u2028\u2029]/u.test(text),label+" · check length or line breaks.",label+" · 請檢查字數或換行。");
      need(!privateText.test(text),label+" · remove possible private information.",label+" · 請移除疑似私人資料。");
    }
    const rule=r.type==="rule";
    need(rule||r.type==="question","Use rule or question.","type 須為 rule 或 question。");
    need(!rule||!current.onlyQuestion,"Submit a source question for this selection.","此位置請交法源問題。");
    const fields=rule?"actor mode action facts numbers when unless tests reason limit":"issue example resolve";
    shape(r,["type",...Object.keys(current.q),...fields.split(" ")],"JSON");
    for(const k of ["release","credit","chapter","anchor","version","source","task"])
      need(r[k]===current.q[k],k+" differs from this selection.",k+" 與選題不符。");
    need(new TextEncoder().encode(serialize(r)).length<=48000,"Shorten the formatted JSON to 48,000 bytes.","請將排版後的 JSON 縮短至 48,000 位元組以內。");
    line(r.pinpoint,"pinpoint",1,180);
    shape(r.quote,["en","zh"],"quote");
    for(const l of ["en","zh"]){
      if(!rule&&r.quote[l]==="")continue;
      line(r.quote[l],"quote."+l,l==="en"?10:4,500);
      need(current.body[l].includes(r.quote[l]),"Check exact quotation · "+l,"請逐字核對引文 · "+l);
    }
    if(!rule){
      for(const k of ["issue","example","resolve"])line(r[k],k,6);
      return r;
    }
    for(const k of ["actor","mode","action","reason","limit"])line(r[k],k,["reason","limit"].includes(k)?6:1);
    need("status duty power prohibition right principle procedure definition objective".split(" ").includes(r.mode),
      "Unknown mode.","請核對 mode。");
    const names=new Set(),seen=new Set();
    for(const inputs of [r.facts,r.numbers]){
      need(isObj(inputs),"Use objects for facts and numbers.","facts 及 numbers 須為物件。");
      for(const [name,desc] of Object.entries(inputs)){
        need(/^[a-z][A-Za-z0-9]{0,38}$/.test(name)&&!names.has(name)&&name!=="scope","Invalid variable name.","變數名稱不符或重複。");
        line(desc,name,4,280);names.add(name);
      }
    }
    need(names.size>=1&&names.size<=18,"Use 1–18 inputs.","請設定 1 至 18 個輸入。");
    function valid(g,d=0){
      if(d>8)return false;
      if(typeof g==="boolean")return true;
      if(typeof g==="string"){seen.add(g);return Object.hasOwn(r.facts,g);}
      if(!Array.isArray(g)||g.length<2||g.length>15)return false;
      const [op,a,b,p,q]=g;
      if(op==="all"||op==="any")return g.length>=3&&g.slice(1).every(x=>valid(x,d+1));
      if(op==="not")return g.length===2&&valid(a,d+1);
      if(typeof a!=="string"||!Object.hasOwn(r.numbers,a))return false;
      seen.add(a);
      if(["atLeast","atMost","equalTo"].includes(op))return g.length===3&&natural(b);
      if(typeof b!=="string"||!Object.hasOwn(r.numbers,b)||a===b)return false;
      seen.add(b);
      if(op==="majority")return g.length===3;
      return (op==="share"||op==="atMostShare")&&g.length===5&&natural(p)&&natural(q)&&q>0&&p<=q;
    }
    need(valid(r.when)&&valid(r.unless)&&names.size===seen.size&&
      [r.when,r.unless].every(g=>JSON.stringify(g).length<=1600),
      "Check when, unless and variable names.","請核對 when、unless 和變數名稱。");
    need(Array.isArray(r.tests)&&r.tests.length>=3&&r.tests.length<=18,"Use 3–18 tests.","請提供 3 至 18 個測試。");
    const cases=new Set(),outcomes=new Set();
    r.tests.forEach((item,i)=>{
      const id="tests["+(i+1)+"]";
      shape(item,["facts","numbers","expect","note"],id);
      line(item.note,id+" note",3,320);
      need(isObj(item.facts)&&isObj(item.numbers)&&
        Object.entries(item.facts).every(([k,v])=>(k==="scope"||Object.hasOwn(r.facts,k))&&typeof v==="boolean")&&
        Object.entries(item.numbers).every(([k,v])=>Object.hasOwn(r.numbers,k)&&natural(v)),id+" invalid input.",id+" 輸入不符。");
      const key=JSON.stringify([Object.entries(item.facts).sort(),Object.entries(item.numbers).sort()]);
      need(!cases.has(key),id+" duplicates earlier inputs.",id+" 的輸入與之前重複。");cases.add(key);
      const answer=outcome(r,item);
      need(answer===item.expect,id+" gives "+answer+". Review the reading.",id+" 試算為 "+answer+"，請再核對。");
      if(item.facts.scope===true)outcomes.add(answer);
    });
    for(const k of ["engaged","outside","unknown",...(r.unless===false?[]:["excluded"])])
      need(outcomes.has(k),"Missing a test with scope true · "+k,"欠缺 scope 為 true 的測試 · "+k);
    return r;
  }
  return {parse,evaluate,outcome,verify,serialize,filename};
})();
if(typeof module!=="undefined")module.exports=ResponseCheck;
