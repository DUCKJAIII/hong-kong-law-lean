"use strict";
(async function launch(){
  const $=id=>document.getElementById(id);
  Board.bindSectionLinks(document);
  const options=(el,rows,selected)=>{
    const opts=rows.map(([value,label])=>new Option(label,value));
    el.replaceChildren(...opts);
    if(selected!==undefined&&rows.some(x=>x[0]===selected))el.value=selected;
  };
  const num=n=>n.toLocaleString("en-US");
  const data=JSON.parse($("deskData").textContent);
  const cat=await Board.unpack($("catalogue").textContent,data.hash);
  const chapters=cat.chapters;
  const codes=Object.keys(chapters);
  const has=c=>Boolean($("book-"+c));
  const total=codes.filter(has).length;
  const langFromHash=location.hash.slice(1).split("/");
  let tc=langFromHash[0]!=="en", tab="starter", route="chat", current=null, serial=0;
  let cachedCode="", cached=null, gaps=Board.candidates(chapters,has);
  const t=(en,zh)=>tc?zh:en;
  const label=k=>t(...data.labels[k]);
  const anchorName=(k,f)=>k==="doc"?t("doc · Whole instrument","doc · 整份文書"):
    k+" · "+t(...Board.flags[f]);
  const press=(ids,active)=>ids.forEach(id=>$(id).setAttribute("aria-pressed",String(active===id)));
  const warn=s=>{$("message").textContent=s;};
  const clear=()=>warn("");
  // Keep separate tasks in memory only. Never add a draft to a prompt or URL.
  const drafts=new Map();
  const draftId=q=>[q.chapter,q.anchor,q.task].join("/");
  const inputs=["pin","issue","example","resolve","reply"];
  function remember(){
    if(!current)return;
    const values=Object.fromEntries(inputs.map(id=>[id,$(id).value]));
    const {selection,q}=current;
    if(values.pin!==q.pinpoint||values.issue||values.example||values.resolve||values.reply||selection.en||selection.zh){
      drafts.set(draftId(q),{values,selection,open:$("returnbox").open});
    }else drafts.delete(draftId(q));
  }
  function bookmark(c,key,entry){
    const target=entry?entry.id:c+"/"+key;
    try{history.replaceState(null,"","#"+(tc?"tc":"en")+"/"+target);}catch{}
  }
  const notifyError=err=>{
    $("alert").hidden=false;
    $("alert").textContent=t("Could not verify the selection. Choose another passage. ","未能核對選取的資料，請改選其他段落。")+err.message;
    $("boot").textContent=$("alert").textContent;
  };
  const maybeBook=async c=>{
    if(!has(c))return null;
    if(cachedCode===c)return cached;
    const r=await Board.unpack($("book-"+c).textContent,chapters[c].digest);
    if(r.chapter!==c||r.release!==cat.release||r.sha.join()!==chapters[c].sha.join())throw Error("Source mismatch");
    cachedCode=c;cached=r;
    return r;
  };
  function translate(){
    document.documentElement.lang=tc?"zh-Hant":"en";
    document.title=t("Contribute · Hong Kong Law in Lean","一人一條 · 香港法例形式化研究");
    $("lang").textContent=t("繁體中文","English");
    document.querySelectorAll("[data-t]").forEach(el=>el.textContent=label(el.dataset.t));
    $("offline").textContent=t("Local only","本機運作");
    $("chapters").textContent=num(codes.length);
    $("gaps").textContent=num(data.gaps);
    $("counts").textContent=t(
      "The index includes all "+num(codes.length)+" IDs in the snapshot. "+num(data.gaps)+" of "+num(data.paired)+" paired main sections have no general reader. Specialist work may overlap. The counts do not measure legal completeness. This file contains reading copies for "+num(total)+" IDs.",
      "索引涵蓋本批資料的所有 "+num(codes.length)+" 個編號。"+num(data.paired)+" 條配對主體條文中有 "+num(data.gaps)+" 條尚無通用讀法，部分已有專題研究。這些數字不能衡量法律意義的完整度。本檔附有 "+num(total)+" 個編號的閱讀文本。");
    $("credit").textContent=cat.credit;
    const cards=[...data.desk].sort((a,b)=>Number(a.worked)-Number(b.worked));
    options($("card"),cards.map(x=>[x.id,(x.worked?t("Example · ","示例 · "):"")+x.pin+"  "+t(x.title,x.tc)]),$("card").value);
    const rows=[["no",t("No","否")],["yes",t("Yes","是")],["unknown",t("Unknown","未查明")]];
    options($("yesterday"),rows,$("yesterday").value||"no");
    options($("possible"),rows,$("possible").value||"yes");
    trial();
  }
  function listChapters(preferred){
    const codes=Board.search(chapters,$("query").value);
    options($("cap"),codes.map(c=>[c,c+" · "+t(chapters[c].en,chapters[c].zh)]),preferred);
    $("hits").textContent=num(codes.length)+t(" results"," 項");
    $("cap").disabled=!codes.length;
    return codes.length;
  }
  function listKeys(item,book,preferred){
    const keys=new Set(Object.keys(item.anchors));
    $("allkeys").disabled=!book;
    if(book&&($("allkeys").checked||preferred&&!keys.has(preferred))){
      $("allkeys").checked=true;
      for(const l of Board.languages)for(const k of Object.keys(book[l].keys))keys.add(k);
    }
    const sorted=[...keys].sort((a,b)=>Board.order(a,b));
    const first=sorted.find(k=>["P","N"].includes(item.anchors[k]))||sorted.find(k=>item.anchors[k]==="B")||"doc";
    const rows=sorted.map(k=>[k,anchorName(k,Board.mark(item,book,k))]);
    if(preferred&&!keys.has(preferred)){
      options($("key"),[["",t("Choose a passage","請選擇位置")],...rows],"");
      $("key").options[0].disabled=true;
      return false;
    }
    options($("key"),rows,preferred||first);
    return true;
  }
  function updatePrompt(){
    if(!current)return;
    const {q,card,flag,entry,c,key,alerts,body,selection,onlyQuestion}=current;
    const focus=card?t(card.focus,card.focusTC):t(
      "Choose one uncovered condition in this passage. Explain one boundary, exception or plausible alternative.",
      "請在本段選一個尚未處理的條件，說明一個邊界、例外或可能的另一解讀。");
    const taskFocus=focus+(card?.worked?t(" A worked reading exists. Test a distinct alternative."," 已有示例，請測試另一讀法。"):"");
    const quotes=[];
    const hints=[...alerts];
    for(const lang of Board.languages){
      const passage=selection[lang]||body[lang];
      if(!passage)continue;
      const part=passage!==body[lang]||passage.length>2000;
      const desc=part?t("partial passage","部分節錄"):t("selected anchor","所選位置");
      quotes.push(c+" "+key+" · "+lang+" · "+desc+"\n"+passage.slice(0,2000));
      if(part) hints.push(t("Only part of the target appears for ","只節錄了部分原文，語文為 ")+lang+".");
    }
    for(const id of card?.refs||[]){
      const ref=data.passages[id];
      quotes.push(t("Related material","相關資料")+" · "+ref.chapter+" "+id+" · "+chapters[ref.chapter].version+"\n"+ref.en+"\n"+ref.zh);
    }
    const chat=route==="chat";
    const prompt=chat?Board.chatPrompt({q,tc,focus:taskFocus,link:$("law").href,
      titles:[entry.en,entry.zh,entry.version,entry.status,t(...Board.flags[flag])].join(" · "),
      quotes,credit:cat.credit,alerts:hints,onlyQuestion}):Board.localPrompt(q,taskFocus,tc,onlyQuestion);
    $("full").value=prompt;
    $("preview").textContent=chat?taskFocus:prompt;
    $("size").textContent=num(prompt.length)+t(" characters"," 字元");
    $("how").textContent=chat?t("Paste this into a new chat. It includes the selected source material and the return format.",
      "貼到新對話，提示詞會附上所選資料和交回格式。"):t("Give your coding agent the extracted kit or project folder. This shorter prompt loads just one task from disk.",
      "把解壓後的研究包或專案資料夾交給能讀檔案的代理。這個短指令只讀取一項工作。");
    if(!body.en&&!body.zh&&chat)$("how").textContent=t("This compact copy has no text here. The prompt asks for a source question and includes the official link.",
      "精簡版未附本條原文。提示詞會提供官方連結並只請 AI 整理法源問題。");
    $("expand").textContent=label($("full").hidden?"expand":"collapse");
  }
  function setRoute(to){
    route=to;
    press(["chat","agent","question"],route);
    $("copies").hidden=route==="question";
    $("ask").hidden=route!=="question";
    $("full").hidden=true;
    clear();
    updatePrompt();
  }
  function showContext(card){
    const panel=$("context");
    panel.replaceChildren();
    for(const k of card?.refs||[]){
      const ref=data.passages[k];
      const details=document.createElement("details"), title=document.createElement("summary"), body=document.createElement("p");
      title.textContent=t("Context · ","相關資料 · ")+ref.chapter+" "+k+" · "+chapters[ref.chapter].version;
      body.textContent=ref.en+"\n\n"+ref.zh;
      details.append(title,body);panel.append(details);
    }
  }
  function excerptHelp(){
    if(!current)return;
    const notes=[];
    for(const l of Board.languages){
      const {body,selection}=current;
      const chosen=selection[l]||body[l];
      if(!chosen)continue;
      if(chosen.length>2000)notes.push(l+t(" · Prompt includes the first 2,000 of "," · 提示詞只包括首 2,000 字元，全文共 ")+num(chosen.length)+t(" characters."," 字元。"));
      else if(selection[l])notes.push(l+t(" · Selected excerpt "," · 已選取 ")+num(chosen.length)+t(" characters."," 字元。"));
    }
    $("excerpthelp").textContent=notes.join(" ")+t(" Select up to 2,000 characters per language to focus a long passage. Check parent clauses, definitions and provisos separately.",
      " 如條文很長，可在每種語文選取最多 2,000 字元。請另核對上層條文、定義和但書。");
    $("resetEn").disabled=!current.selection.en;$("resetZh").disabled=!current.selection.zh;
  }
  function lock(state) {
    for(const id of ["copy","save","draft","expand","narrow","jump","allkeys","key","go","goto","validate"])$(id).disabled=state;
    $("ask").querySelector("button").disabled=state;
    if(state){
      remember();
      current=null;
      $("selected").hidden=true;
      $("preview").textContent="";
      $("full").value="";
      $("full").hidden=true;
      $("sourcekey").textContent="";
      $("context").replaceChildren();
      $("hashes").textContent="";
      $("size").textContent="";
      $("downloadResult").hidden=true;
      $("matchTask").hidden=true;
      $("reply").value="";
      $("ask").reset();
      $("review").textContent="";
      $("goNote").textContent="";
      $("en").value=$("zh").value="";
      $("excerpthelp").textContent="";
      clear();
    }
  }
  async function choose(c,preferred,card,provided){
    const n=++serial;
    lock(true);
    if(!c)return;
    const entry=chapters[c];
    let book;
    try{book=provided||await maybeBook(c);}
    catch(err){
      if(n!==serial)return;
      $("selected").hidden=false;
      $("name").textContent=$("assignment").textContent=$("othername").textContent="";
      $("meta").textContent=$("coordinate").textContent="";
      $("law").removeAttribute("href");
      throw err;
    }
    if(n!==serial)return;
    if(!card&&!listKeys(entry,book,preferred)){
      $("key").disabled=false;
      $("allkeys").disabled=true;
      $("goNote").textContent=t("This passage is unavailable in this copy. Select the correct parent or use the full kit.",
        "這個版本沒有該位置，請選擇正確上層條文或使用完整研究包。");
      return;
    }
    const key=card?card.anchor:$("key").value;
    const flag=Board.mark(entry,book,key);
    const body={en:Board.source(book,key,"en"),zh:Board.source(book,key,"zh")};
    const alerts=[];
    const onlyQuestion="ET".includes(flag)||entry.enOnly||!body.en||!body.zh;
    if("CETH".includes(flag))alerts.push(t(...Board.flags[flag]));
    if(entry.marked)alerts.push(t("Pencil mark. Verify the edition.","有鉛筆標記，核對文本版本。"));
    if(entry.status!=="InEffect")alerts.push(t("Check the relevant period. Do not assume it is in force.","核對適用期間，不要假設現時有效。"));
    if(entry.enOnly)alerts.push(t("This title flags English-only material. Never invent a translation.","標題提示可能只有英文文本，切勿自行補譯。"));
    if(c==="A101"){
      alerts.push(t("Check both approved texts and later instruments. Chinese prevails if meanings differ.",
        "請核對兩份核准文本及其後文書，含義有出入時以中文本為準。"));
      if(key.startsWith("BL")&&Object.values(cat.article_fingerprints_to_compare).some(a=>a.includes(Number(key.slice(2)))))
        alerts.push(t("Different text fingerprint. Compare numbering, notes and wording with the official Basic Law site.",
          "文本指紋不同，請對照《基本法》官方網站的編號、註釋及字句。"));
    }
    if(!book)alerts.push(t("Index only in this copy. Consult the official edition or open the full kit.",
      "這份檔案只有索引，請查官方版本或開啟完整研究包。"));
    if(onlyQuestion)alerts.push(t("Prepare a source question first.","請先提交法源問題。"));
    if(!globalThis.crypto?.subtle)alerts.push(t("This browser did not verify the digest. Check offline before use.",
      "瀏覽器未核對雜湊值，使用前請另行核對。"));
    const q={chapter:c,anchor:key,task:card?.id||"open",release:cat.release,credit:cat.credit,version:entry.version,
      source:entry.digest,pinpoint:card?"s. "+card.pin:"",quote:{en:"",zh:""}};
    lock(false);
    $("allkeys").disabled=!book;
    const saved=drafts.get(draftId(q));
    current={q,c,key,card,flag,entry,onlyQuestion,alerts,body,book,selection:saved?.selection||{en:"",zh:""}};
    $("coordinate").textContent=[c,card?.pin||key,entry.version].join("  /  ");
    $("selected").hidden=false;
    $("name").textContent=card?t(card.title,card.tc):t(entry.en,entry.zh);
    $("othername").textContent=card?t(entry.en,entry.zh):t(entry.zh,entry.en);
    $("assignment").textContent=card?t(card.focus,card.focusTC):t(...Board.flags[flag]);
    const status={InEffect:t("In effect","已生效"),NoLongerInEffect:t("No longer in effect","已失效"),NotYetInEffect:t("Not yet in effect","尚未生效")};
    $("meta").textContent=t("Catalogue · ","目錄狀態 · ")+status[entry.status]+" · "+(card?(card.worked?t("Worked example","已有示例"):t("Starter","入門題")):
      t("Check the printed pinpoint.","請核對印本位置。"));
    $("alert").hidden=!alerts.length;
    $("alert").textContent=alerts.join("\n");
    $("law").href="https://www.elegislation.gov.hk/hk/"+(/^\d/.test(c)?"cap":"")+c+(tc?"!zh-Hant-HK":"!en");
    $("sourcekey").textContent=[c,key,entry.version,t(entry.en,entry.zh)].join(" · ");
    $("hashes").textContent=["HKeL · "+cat.release,"EN XML · "+entry.sha[0],"ZH XML · "+entry.sha[1],
      "Reading copy · "+entry.digest,t("White space and layout normalised. Check the original tables, parent provisions and notes.",
        "已整理空白及排版，請核對原有表格、上層條文及註釋。")].join("\n");
    for(const l of Board.languages){
      $(l).value=body[l]||t("No text here. Check the printed source.","這個位置沒有文本，請查印本。");
      $(l).scrollTop=0;
    }
    $("narrow").disabled=!book;
    $("pin").value=q.pinpoint;
    $("goto").value="";
    $("returnbox").open=Boolean(saved?.open);
    if(saved)for(const id of inputs)$(id).value=saved.values[id];
    bookmark(c,key,card);
    showContext(card);
    excerptHelp();
    updatePrompt();
  }
  function trial(){
    const r=data.example, facts={...r.tests[0].facts};
    for(const [id,k] of [["yesterday","yesterday"],["possible","unable"]]){
      if($(id).value==="unknown")delete facts[k];
      else facts[k]=$(id).value==="yes";
    }
    const answer=ResponseCheck.outcome(r,{facts,numbers:{}});
    const outcomes={
      engaged:[["Engaged","已觸發"],["The inability and previous-day conditions activate the statement branch under this reading.","在本讀法下，未能遵從要求及前一天的條件均符合，觸發聲明責任。"]],
      excluded:[["Excluded","例外成立"],["A like statement yesterday in this register excludes this statement branch.","前一天已在同一紀錄冊作過同樣聲明，本次聲明分支不適用。"]],
      outside:[["Outside this branch","不屬此情況"],["The person can comply with the demand. Consider paragraph (b)(i) directly.","能遵從要求，請另看第 (b)(i) 段。"]],
      unknown:[["Unresolved","資料不足"],["A necessary observation is missing. Do not assume the register is clear.","欠缺關鍵事實，不能假設紀錄冊沒有相關聲明。"]]
    };
    $("verdict").textContent=t(...outcomes[answer][0]);
    $("explain").textContent=t(...outcomes[answer][1]);
  }
  function showTab(to){
    tab=to;
    press(["starter","browse","random"],tab);
    $("desk").hidden=tab!=="starter";
    $("catalog").hidden=tab==="starter";
  }
  function card(id){
    const c=data.desk.find(x=>x.id===id);
    if(!c)throw Error("Card unavailable");
    showTab("starter");$("card").value=id;
    return choose(c.chapter,c.anchor,c);
  }
  function browse(c,key,mode="browse",book=null){
    showTab(mode);
    $("query").value="";
    listChapters(c);
    return choose($("cap").value,key,null,book);
  }
  async function suggest(){
    const n=++serial;
    if(!gaps.length)gaps=Board.candidates(chapters,has);
    while(gaps.length){
      const i=Math.floor(Math.random()*gaps.length);
      const [[c,k]]=gaps.splice(i,1);
      const book=await maybeBook(c);
      if(n!==serial)return;
      if(Board.languages.every(l=>{const len=Board.source(book,k,l).length;return len>=16&&len<=1800;}))
        return browse(c,k,"random",book);
    }
    return card("replace");
  }
  function download(name,data,type){
    const blob=new Blob([data],{type}), a=document.createElement("a");
    a.href=URL.createObjectURL(blob);
    a.download=name;
    document.body.append(a);a.click();a.remove();
    setTimeout(()=>URL.revokeObjectURL(a.href),5000);
    warn(t("Prepared locally. Nothing was sent.","已準備本機檔案，沒有傳送資料。"));
  }
  function saveJSON(name,r){
    download(name+".json",JSON.stringify(r,null,2)+"\n","application/json");
  }
  async function saveProposal(r){
    const text=ResponseCheck.serialize(r);
    download(await ResponseCheck.filename(r,text),text,"application/json");
  }
  async function copy(){
    const text=$("full").value;
    try{
      await navigator.clipboard.writeText(text);
      warn(t("Copied. Paste it into your agent.","已複製，請貼到你的 AI 工具。"));
    }catch{
      $("full").hidden=false;
      $("full").focus();$("full").select();
      $("expand").textContent=label("collapse");
      warn(t("Your browser blocked the clipboard. Copy the selected text or save it.","瀏覽器未准許讀寫剪貼簿，請複製已選的文字或下載提示詞。"));
    }
  }
  function bind(id,fn,event="click"){
    $(id).addEventListener(event,async e=>{
      try{await fn(e);}catch(err){notifyError(err);}
    });
  }
  bind("lang",async ()=>{
    tc=!tc;
    translate();
    if(current?.card)return card(current.card.id);
    if(!listChapters(current?.c)){lock(true);return;}
    await choose($("cap").value,current?.key);
  });
  bind("starter",()=>card($("card").value));
  bind("card",()=>card($("card").value),"change");
  bind("browse",()=>browse(current?.c||"59",current?.key));
  bind("random",suggest);
  bind("query",()=>{
    showTab("browse");$("allkeys").checked=false;
    if(!listChapters()){++serial;lock(true);$("key").replaceChildren();return;}
    return choose($("cap").value);
  },"input");
  bind("cap",()=>{showTab("browse");$("allkeys").checked=false;return choose($("cap").value);},"change");
  async function jump(){
    if(!current)return;
    const {c,entry,book}=current;
    const typed=$("goto").value.replace(/\s/g,"").replace(/[（(]([a-z0-9]+)[)）]/gi,"_$1");
    const possible=new Set(Object.keys(entry.anchors));
    if(book)for(const lang of Board.languages)for(const k of Object.keys(book[lang].keys))possible.add(k);
    const target=/^\d/.test(typed)?(c==="A101"?"BL":"s")+typed:typed;
    const matches=[...possible].filter(x=>x.toLowerCase()===target.toLowerCase());
    const key=possible.has(target)?target:matches.length===1?matches[0]:null;
    if(!key){
      $("goNote").textContent=t("Check this ID or select a parent passage. The current selection is unchanged.","請核對編號或選用上層條文。現有選擇維持不變。");
      return;
    }
    showTab("browse");
    return choose(c,key,null,book);
  }
  bind("go",jump);
  bind("goto",e=>{if(e.key==="Enter"){e.preventDefault();return jump();}},"keydown");
  bind("key",()=>{showTab("browse");return choose($("cap").value,$("key").value);},"change");
  bind("allkeys",()=>{
    if(!current)return;
    const {entry,book,key}=current;
    const parent=Object.keys(entry.anchors).filter(k=>key===k||key.startsWith(k+"_")).sort((a,b)=>b.length-a.length)[0];
    listKeys(entry,book,$("allkeys").checked?key:(parent||"doc"));
    return choose($("cap").value,$("key").value,null,book);
  },"change");
  for(const id of ["chat","agent","question"])bind(id,()=>setRoute(id));
  bind("expand",()=>{$("full").hidden=!$("full").hidden;updatePrompt();});
  bind("copy",copy);
  bind("save",()=>download("HKLaw-"+current.c+"-"+current.key+".txt",$("full").value+"\n","text/plain;charset=utf-8"));
  bind("draft",()=>saveJSON("draft-"+current.c+"-"+current.key,current.onlyQuestion?Board.question(current.q):Board.blank(current.q)));
  bind("reply",()=>{
    $("downloadResult").hidden=true;
    $("matchTask").hidden=true;
    $("review").textContent="";
  },"input");
  function matchingTask(){
    const r=ResponseCheck.parse($("reply").value,tc);
    if(!current||typeof r.chapter!=="string"||!Object.hasOwn(chapters,r.chapter))return;
    const item=chapters[r.chapter];
    if(r.release!==cat.release||r.source!==item.digest||r.version!==item.version||
       typeof r.anchor!=="string"||!/^[A-Za-z0-9_][A-Za-z0-9_.-]{0,139}(?:~[1-9][0-9]{0,6})?$/.test(r.anchor))return;
    if(r.task!=="open"&&!data.desk.some(x=>x.id===r.task&&x.chapter===r.chapter&&x.anchor===r.anchor))return;
    if(draftId(r)===draftId(current.q))return;
    return r;
  }
  function verifyReply(){
    $("downloadResult").hidden=true;
    $("matchTask").hidden=true;
    if(!current)return;
    try {
      const other=matchingTask();
      if(other){
        $("review").textContent=t("This reply belongs to another task · ","此回覆屬於另一項工作 · ")+draftId(other);
        $("matchTask").hidden=false;
        return;
      }
      const r=ResponseCheck.verify($("reply").value,current,tc);
      $("review").textContent=r.type==="rule"?
        t("Both quotes match. "+r.tests.length+" browser cases passed. Lean and legal review pending.",
          "兩段引文相符。瀏覽器通過 "+r.tests.length+" 個情境，仍待 Lean 及法律覆核。"):
        t("Question format checked. It still needs source review.","問題格式已核對，仍須查證法源。");
      $("downloadResult").hidden=false;
      return r;
    }catch(e){$("review").textContent=e.message;}
  }
  bind("validate",verifyReply);
  bind("matchTask",async()=>{
    const r=matchingTask();
    if(!r)return;
    const reply=$("reply").value;
    if(r.task==="open")await browse(r.chapter,r.anchor);
    else await card(r.task);
    if(!current||draftId(current.q)!==draftId(r))return;
    $("returnbox").open=true;
    if($("reply").value&&$("reply").value!==reply){
      warn(t("An existing response for this task was kept. Save it before replacing it.",
        "已保留這題的原有回覆，請先保存才替換。"));
      return;
    }
    $("reply").value=reply;
    verifyReply();
  });
  bind("downloadResult",async()=>{
    const r=verifyReply();
    if(r)await saveProposal(r);
  });
  bind("narrow",()=>{
    if(!current)return;
    const selected={};
    for(const l of Board.languages){
      const el=$(l);
      if(!current.body[l]||el.selectionEnd<=el.selectionStart)continue;
      const s=el.value.slice(el.selectionStart,el.selectionEnd).trim();
      if(s.length>2000){$("excerpthelp").textContent=t("Choose 2,000 characters or fewer in each language.","每種語文請選取不超過 2,000 字元。");return;}
      if(s)selected[l]=s;
    }
    if(!Object.keys(selected).length){$("excerpthelp").textContent=t("Select some text in either box first.","請先在其中一欄選取文字。");return;}
    Object.assign(current.selection,selected);
    excerptHelp();updatePrompt();
    $("excerpthelp").textContent=t("Prompt updated. ","已更新提示詞。")+$("excerpthelp").textContent;
  });
  for(const [id,l] of [["resetEn","en"],["resetZh","zh"]])bind(id,()=>{
    if(!current)return;
    current.selection[l]="";$(l).setSelectionRange(0,0);excerptHelp();updatePrompt();
  });
  bind("ask",async e=>{
    e.preventDefault();
    if(!current)return;
    const r=Board.question(current.q);
    for(const [id,k] of [["pin","pinpoint"],["issue","issue"],["example","example"],["resolve","resolve"]]){
      const s=$(id).value.trim().replace(/\s+/gu," ");
      if(Array.from(s).length<(id==="pin"?1:6)||/\p{C}/u.test(s)){
        $(id).focus();warn(t("Check the length and characters.","請核對字數及字元。"));return;
      }
      r[k]=s;
    }
    try{
      const checked=ResponseCheck.verify(JSON.stringify(r),current,tc);
      await saveProposal(checked);
    }catch(err){warn(err.message);}
  },"submit");
  for(const id of ["yesterday","possible"])bind(id,trial,"change");
  bind("inspect",async()=>{await card("statement");$("passage").scrollIntoView();});
  bind("examplefile",()=>saveJSON("statement",data.example));
  translate();
  setRoute("chat");
  const target=langFromHash[1], key=langFromHash[2];
  if(target&&Object.hasOwn(chapters,target))await browse(target,key);
  else if(target&&!key&&data.desk.some(t=>t.id===target))await card(target);
  else if(target){
    showTab("browse");lock(true);listChapters();
    $("cap").selectedIndex=-1;
    $("goNote").textContent=t("Unknown task. Choose a chapter to continue.","找不到該工作，請選擇章號。");
  }
  else {
    const open=data.desk.filter(t=>!t.worked);
    await card(open[Math.floor(Math.random()*open.length)].id);
  }
  $("boot").hidden=true;
  $("page").hidden=false;
})().catch(err=>{
  document.getElementById("boot").textContent="載入失敗，請檢查檔案或參閱 JOIN.md。 Check the file and gzip browser support. "+err.message;
});
