/* A static reader. No network calls, local storage, third-party scripts or telemetry. */
(() => {
  "use strict";
  const D = window.HKLAW, M = window.HKModel;
  const el = id => document.getElementById(id);
  const esc = v => String(v).replace(/[&<>"']/g, ch =>
    ({"&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;", "'":"&#39;"})[ch]);
  const pages = {
    findings: ["Findings", "核查結果", "Where does this citation lead?", "這個條號指向哪裏？",
      "Compare the two texts, follow a link or trace a section that moved. Each case includes a proposed check and the underlying evidence.",
      "對讀中英文、追查連結，或找出條文重編後的位置。每個例子都附有覆核建議及證據。", "REVIEW"],
    history: ["Old citations", "舊條號", "Does the old section still apply?", "舊條文仍然適用嗎？",
      "Follow a Hong Kong citation through a change of law. Choose a case and vary the date or facts. A single old section may lead to different answers.",
      "沿着香港法例的修訂追查舊條號。選擇個案，再改動日期或事實。同一舊條號可以有不同結果。", "CONTINUITY"],
    catalogue: ["Catalogue","法例一覽表","Find a Hong Kong law","查找香港法例",
      "Search by chapter, instrument number or words in either title. Compare the version date and detailed status before following a citation.",
      "按章號、文件編號、中英文名稱或關鍵字搜尋。追查條文提述前，請先比較版本日期和詳細狀況。","CATALOGUE"],
    archive: ["Cap. 622", "第 622 章", "Where do the old numbers appear?", "哪些條文仍提述舊條號？",
      "Search the two language versions of the 2014 Companies Ordinance archive. Counts cover explicit predecessor section numbers in the main text.",
      "搜尋二〇一四年《公司條例》存檔的中英文文本。統計限於正文中明確提述《前身條例》的條號。", "COMPANIES"],
    articles: ["Basic Law", "基本法", "Follow a reference", "追查《基本法》引用",
      "Search 160 bilingual topic labels. Select an article to inspect the reviewed references, their proposed roles and the source chapter.",
      "搜尋 160 條中英文主題標籤，選取條文，查看已覆核的引用、建議分類及原文章節。", "SOURCES"],
    roles: ["Two readings", "引用性質", "Which conditions travel?", "引用時，哪些條件一併適用？",
      "Compare two interpretations on the same facts. Change a premise to see exactly when the result changes.",
      "就同一組事實比較兩種讀法。更改前提，看看何時會得出不同結果。", "REFERENCES"],
    terms: ["Definitions", "釋義", "What does a cycle tell us?", "互相引用有何含義？",
      "Inspect six selected definitions in the Employment Ordinance and try three small logical models with the same pattern of links.",
      "細讀《僱傭條例》六項選定釋義，並試算三個引用結構相同的邏輯模型。", "DEFINITIONS"],
    votes: ["Voting", "表決", "Can 70 votes fall short?", "70 票贊成也未能通過？",
      "Compare the ordinary Legislative Council tests in Annex II, section 7. Adjust attendance and support in each voting group.",
      "比較《基本法》附件二第七條的一般表決要求。調整兩組的出席人數及贊成票。", "ANNEX"],
    work: ["Employment", "僱傭", "Same hours, different result", "同樣的總工時，結果可以不同",
      "Try the first four weeks of a new job and the minimum wage calculation for a single wage period. These examples are independent.",
      "試算入職首四星期的工時，以及一個工資期的最低工資。兩項示例各自獨立。", "EMPLOYMENT"],
    dates: ["Timeline", "時間線", "Which date matters?", "哪一天才算數？",
      "Compare listing in Annex III, local legislation and constitutional milestones at the end of a selected Hong Kong calendar day.",
      "選擇一個香港曆日，對照當日結束時附件三的清單、本地立法及憲制事件。", "SOURCES"]
  };
  const defaults = {findings:"290", history:"deregistration", articles:"53", roles:"vacancy", terms:"wages"};
  let lang = "en", page, sub, sync = () => {};
  const values = Object.create(null);
  const t = (en, tc) => lang === "tc" ? tc : en;
  const href = (p, s = "", l = lang) => "#" + l + "/" + p + (s ? "/" + encodeURIComponent(s) : "");
  const link = (p, s, caption) => `<a href="${href(p,s)}">${caption}</a>`;
  const selected = (v, key = sub) => v === key ? ' aria-current="page"' : "";
  const external = (url, label) => `<a href="${esc(url)}" target="_blank" rel="noopener noreferrer">${esc(label)} ↗</a>`;
  const chapter = (n, l = lang) => D.chapterURL.replace("{lang}", l).replace("{chapter}", n);
  const item = (key, title, subtitle) => `<a class="item" href="${href(page,key)}"${selected(key)}>${title}<small>${subtitle}</small></a>`;
  const stat = (value, label) => `<div class="stat"><b>${value}</b><small>${label}</small></div>`;
  const answer = (label, title, body = "", warn = false) =>
    `<div class="answer${warn ? " warn" : ""}"><div class="tiny">${label}</div><h3>${title}</h3>${body ? `<p>${body}</p>` : ""}</div>`;
  const panel = (side, body) => `<div class="layout"><aside class="side">${side}</aside><div>${body}</div></div>`;
  const tools = (doc, code) => `<div class="source"><a href="../docs/${doc}.md">${t("Method and sources","方法與資料來源")}</a>
    <a href="../HKLaw/${code}.lean">${code}.lean</a></div>`;

  function initial(id, fallback) {
    if (!Object.hasOwn(values, id)) values[id] = fallback;
    return values[id];
  }
  function field(id, caption, value, type = "number", min = 0, max = 2000000000) {
    const val = initial(id, value);
    const attrs = type === "search" ? "" : ` min="${min}" max="${max}" step="1"`;
    return `<label class="field" for="${id}">${caption}
      ${type === "range" ? `<strong id="${id}-value">${esc(val)}</strong>` : ""}
      <input data-field="1" type="${type}" id="${id}" value="${esc(val)}"${attrs}></label>`;
  }
  const dateField = (id, label, d) => field(id, label, d, "date", "0001-01-01", D.timeline.until);
  function check(id, label, value) {
    return `<label class="check"><input data-field="1" type="checkbox" id="${id}"${initial(id,value) ? " checked" : ""}>${label}</label>`;
  }
  function select(id, label, options, value = "") {
    const val = initial(id, value);
    return `<label class="field" for="${id}">${label}<select data-field="1" id="${id}">${options.map(
      ([key, caption]) => `<option value="${key}"${key === val ? " selected" : ""}>${caption}</option>`).join("")}</select></label>`;
  }
  function readNumber(id) {
    const input = el(id);
    const n = Number(input.value);
    const ok = input.value.trim().length > 0 && Number.isSafeInteger(n) &&
      n >= Number(input.min) && n <= Number(input.max);
    input.setAttribute("aria-invalid", String(!ok));
    return ok ? n : null;
  }
  function put(id, html) { el(id).innerHTML = html; }
  function fill(id, value) { values[id] = value; el(id).value = String(value); }
  const pendingNumber = () => answer(t("Check the inputs","核對輸入"), t("Use whole numbers in range","請輸入範圍內的整數"), "", true);
  const actions = pairs => `<div class="flex separate">${pairs.map(([action,title]) =>
    `<button type="button" data-action="${action}">${title}</button>`).join("")}</div>`;

  const cases = {
    architects: ["Disciplinary costs","紀律研訊訟費"], tax:["Tax clearance","稅務提述"],
    deregistration:["Deregistration","撤銷公司註冊"], notice:["Meeting notice","會議通知"],
    agm:["Annual general meetings","周年成員大會"], registration:["Pending registration","待決註冊申請"],
    certificateFee:["Certificate fee","證明書費用"], registrationFee:["Registration fee","註冊費用"]
  };
  const statuses = {
    specific_saving:["Earlier text preserved","保留原條文"],
    amendment_recorded:["Express amendment recorded","有明文修訂"],
    express_redirect:["Express redirection","明文轉指新條文"],
    corresponding_provision:["Candidate under the stated assumptions","按所設前提考慮相應條文"],
    multiple_candidates:["Several destinations need review","有多處對應條文，須再核對"],
    specified_successor:["Later meeting in the specified sequence","指定次序中其後的會議"],
    specific_saving_with_modification:["Selected parts preserved with changes","部分條文經修改後保留"],
    review_required:["Insufficient basis to redirect","未有足夠依據轉指新例"],
    consult_historical_text:["Before the recorded change","早於所記錄的修訂"],
    invalid_date:["Check the dates","請核對日期"],
    outside_snapshot:["Outside this snapshot","超出資料日期範圍"]
  };

  function historyPage() {
    const row = D.continuity.find(r => r.id === sub);
    const prefix = row.id + "-";
    const choices = [["",t("Unknown","未確定")], ["yes",t("Yes","是")], ["no",t("No","否")]];
    const options = [
      dateField(prefix+"asOf",t("Assess on","查考日期"), row.date)
    ];
    if (["noticeSaving","saving"].includes(row.kind))
      options.push(dateField(prefix+"event", row.kind === "saving" ? t("Application filed","提出申請的日期") :
        t("Notice given","發出通知的日期"), "2014-03-02"));
    if (row.kind === "noticeSaving") {
      for (const [key, title] of [
        ["reenacted",t("Repealed and re-enacted?","已廢除並重訂？")],
        ["context",t("Context permits the reading?","文意許可？")],
        ["temporal_fit",t("Time, circumstances and purpose fit?","時間、情況及目的均吻合？")]])
        options.push(select(prefix+key, title, choices));
    }
    if (row.kind === "pending")
      options.push(select(prefix+"pending",t("Pending immediately before commencement?","緊接生效前尚待決？"),choices));
    if (row.kind === "multiple") options.push(select(prefix+"meeting",t("Meeting class","會議類別"),[
      ["",t("Not established","未能確定")],["accounts78",t("Specified earlier accounts under s.78(1)","第 78(1) 條所指舊帳目")],
      ["subsequent",t("Subsequent AGM in that sequence","上述情況其後的周年成員大會")]]));
    const side = `<h3>${t("Eight historical cases","八個歷史例子")}</h3><div class="items">${
      ["deregistration","tax","notice","agm","registration","certificateFee","registrationFee","architects"].map(id =>
        item(id, t(...cases[id]), esc(D.continuity.find(r => r.id === id).old))).join("")}</div>`;
    const source = lang === "tc" && row.url.includes("cr.gov.hk") ?
      row.url.replace("/en/", "/tc/").replace("-e.pdf","-c.pdf") : row.url;
    sync = () => {
      const get = key => values[prefix+key];
      const fact = key => get(key) ? get(key) === "yes" : null;
      const [status, target] = M.review(row, {asOf:get("asOf"), event:get("event"), pending:fact("pending"),
        meeting:get("meeting"), reenacted:fact("reenacted"), context:fact("context"), temporal_fit:fact("temporal_fit")}, D.timeline.until);
      let detail = t("Other routes remain open. Check the facts, operative version and any special provisions.",
        "仍須考慮其他途徑，核對事實、適用版本及特別條文。");
      if (status === "invalid_date") detail = t("Include an assessment date. An event may not follow that date.",
        "請輸入查考日期。事件日期不可遲於查考日期。");
      if (status === "outside_snapshot") detail = t("The last observation is ","最後觀察日期為 ") + D.timeline.until;
      if (status === "consult_historical_text") detail = t("Consult the text that applied on that day.","請查閱該日適用的版本。");
      if (target) detail = t("This result applies only to the selected context and supplied facts.","此結果只適用於所選情況及輸入的事實。");
      const name = target && status === "specific_saving_with_modification" ?
        t(target,"第 32 章第 111(1)、(5)、(6) 條，經修改後適用") : target;
      put("decision", answer(t(...statuses[status]), esc(name || row.old), detail, !target));
    };
    const cross = ["deregistration","tax"].includes(row.id) ?
      `<div class="callout"><strong>${t("Same old number · another context","同一舊條號，另一種情況")}</strong>
      <p>${row.id === "tax" ? link("history","deregistration",t("Compare an earlier deregistration application →","比較生效日前的撤銷註冊申請 →")) :
        link("history","tax",t("See the change to the Inland Revenue Ordinance →","查看《稅務條例》相關修訂 →"))}</p></div>` : "";
    return panel(side, `<section class="card">
      <div class="row"><span class="eyebrow">${esc(row.old)}</span><span class="tiny">${t("Change","修訂")} · ${row.date}</span></div>
      <h2 class="separate">${t(...cases[sub])}</h2>
      <p>${esc(row[lang])}</p><div class="fine">${t("Context","所涉情況")} · ${esc(row.source)}</div>
      <div class="fields">${options.join("")}</div>
      <div id="decision" aria-live="polite"></div>
      <p class="hint">${t("Recorded lead","文獻所示對應條文")} · ${esc(row.candidates.join(" / "))}</p>
      <div class="source">${external(source,row.authority)}</div>
      ${tools("CONTINUITY","Continuity")}${cross}</section>`);
  }

  function withinSection(n) {
    const {layout, groups, report} = D.subsections;
    if (n === null) return pendingNumber();
    const length = layout[n-1];
    if (length === null) return answer(t("Excluded from both texts","兩個文本均剔除"),
      t("Uncertain subsection numbering","款號未能可靠辨識"),
      t("A damaged marker requires checking against another source.","存檔中有款號標記受損，須對照另一來源。"),true);
    if (!length) return answer(t("Unnumbered","未分款"),
      t("No numbered subsections extracted","未擷取到款號"),"",true);
    const rows = groups.filter(g => g[0]===n);
    const withheld = report.withheld_sources.filter(r => r.section===n).map(r => r.source);
    const label = list => list.map(i => "("+i+")").join(" ") || "—";
    const hints = {
      5:[t("Subsections (1) and (2) point to each other. One uses a special resolution, the other specifies its content. Subsection (3) refers to an earlier statute.",
        "第 (1) 與 (2) 款互相提述，前者引用一項特別決議，後者界定決議內容。第 (3) 款則提及舊例。"),"part1-e.pdf#page=12"],
      219:[t("Chinese names a subsection where English refers back to a period.","中文指明款號，英文則回指上文的期間。")],
      262:[t("The English wording refers back to a period without repeating the number.","英文回指有關期間，沒有重複款號。")],
      303:[t("The English archive drops a number visible in the enacted text. Keep the raw result and check the source.","英文存檔漏去制定文本中的一個款號。保留原始結果並查閱來源。"),"part6-e.pdf#page=11"],
      369:[t("The 2012 Chinese text of subsection (3) prints 條 at this reference. A 款-only pattern misses it.","制定時的中文第 (3) 款在此處用「條」，只找「款」便會漏讀。"),"part9-c.pdf#page=21"],
      388:[t("The Chinese reference in subsection (4) lacks the prefix 第 expected by this pattern.","中文第 (4) 款的提述並無這個模式預期的「第」字。"),"part9-c.pdf#page=42"]
    };
    const [hint,file] = hints[n] || [];
    const pdf = file && "https://www.cr.gov.hk/" + (file.includes("-c.")?"tc":"en") + "/companies_ordinance/docs/" + file;
    return `<p class="hint">${t("Consecutive labels","連續款號")} · (1)–(${length})${withheld.length ? "　" +
        t("Withheld sources","暫不判讀的來源款號") + " · " + label(withheld) : ""}</p>
      ${rows.length ? `<div class="tableWrap"><table><thead><tr><th>${t("Source","來源款號")}</th><th>EN →</th><th>中 →</th>
      <th>${t("Comparison","比對")}</th></tr></thead><tbody>${rows.map(([, , from, en, tc]) => {
        const delta = report.differences.find(r => r.section===n && r.source===from);
        return `<tr><td>${n}(${from})</td><td>${label(en)}</td><td>${label(tc)}</td>
          <td>${delta ? (delta.kind === "targets" ? t("Different labels","款號不同") :
            t("Repetition differs","次數不同")) : t("Same labels","款號相同")}</td></tr>`;
      }).join("")}</tbody></table></div>` : `<p>${t("No retained local links.","沒有納入比較的同條引用。")}</p>`}
      ${hint?`<div class="callout">${hint} ${pdf ? external(pdf,t("2012 text","制定文本")) : ""}</div>`:""}`;
  }

  function archivePage() {
    const {report,rows} = D.companies;
    const r = report.en;
    sync = () => {
      put('localRows', withinSection(readNumber('within')));
      const search = values.archiveQuery.trim().toUpperCase();
      const matching = rows.filter(row => !search || row.en.includes(search) || String(row.number) === search);
      put("archiveRows", `<p class="hint">${matching.length} ${t("matching main sections","條正文符合條件")}</p>
        <div class="tableWrap"><table><thead><tr><th>${t("Cap. 622 section","第 622 章條號")}</th>
        <th>${t("Old labels · EN","舊條號・英")}</th><th>${t("Old labels · ZH","舊條號・中")}</th></tr></thead>
        <tbody>${matching.map(row => `<tr><td>${row.number}</td><td>${esc(row.en.join(", "))}</td><td>${esc(row.tc.join("、"))}</td></tr>`).join("")}</tbody></table></div>`);
    };
    return `<section class="grid">
      <div class="card highlight"><h2>${t("The 2014 archive","二〇一四年存檔")}</h2><div class="stats">
      ${stat(report.sections,t("main sections","正文條數"))}${stat(r.source_sections,t("with matches","有匹配的條文"))}
      ${stat(r.number_occurrences,t("numbers per language","每種文本的條號次數"))}${stat(r.distinct_pairs,t("distinct pairs","不同引用組合"))}
      ${stat(r.distinct_numbers,t("old sections","舊條號"))}</div>
      <p class="fine">${t("Schedules excluded. Repeated numbers are retained. Includes provisions marked as wholly or partly awaiting commencement in that edition.",
        "不包括附表。保留重複條號。包括在當年版本註明全部或部分尚未實施的條文。")}</p>
      ${external(report.source,"WIPO Lex · 15683")}</div>
      <div class="card"><h2>${t("A parser’s blind spot","文字擷取的盲點")}</h2>
      <p>${t("In section 766(1)(a), a single English qualifier covers two clauses. The Chinese text repeats it. A nearest-match search lost section 291(6) and kept only 291A(1).",
        "第 766(1)(a) 條的英文只在末尾指明《前身條例》，中文則在兩處指明。只找最接近的條號，英文便會漏掉第 291(6) 條，只留下第 291A(1) 條。")}</p>
      <p>${t("Sections 453 and 454 refer to pre-amendment versions. Section 921 describes continuity even though this particular search finds no numbered target there.",
        "第 453 及 454 條指向修訂前版本。第 921 條規管延續安排，這種條號搜尋卻沒有在該條找到匹配。")}</p>
      ${tools("COMPANIES","Companies")}</div></section>
      <section class="card">${field("archiveQuery",t("Exact section or predecessor label · clear to see all matches","輸入完整新舊條號・清除即可顯示全部匹配"),"766","search")}
      ${actions([["old766","766"],["old111","111"],["old291","291AA"],["oldAll",t("Show all","顯示全部")]])}
      <div id="archiveRows" aria-live="polite"></div></section>
      <section class="card"><h2>${t("Within the same section","同一條內的引用")}</h2>
      <p>${t("Inspect a separate scan of numbered subsections. A dash means that the pattern found no matching number in that language. Different labels require a closer reading.",
        "這項獨立檢查只看同一條內的款號。破折號表示該語文未有匹配。兩種文本的號碼不同時須進一步核對。")}</p>
      <div class="stats">${stat(D.subsections.report.paired_labels,t("paired labels","已配對款號"))}
      ${stat(D.subsections.report.shared_links,t("shared links","共同引用關係"))}
      ${stat(D.subsections.report.shared_reciprocal_pairs,t("two-way pairs","互引組合"))}
      ${stat(D.subsections.report.difference_counts.targets,t("different target sets","目標集合不同"))}</div>
      <div class="two">${field("within",t("Section 1–921","第 1 至 921 條"),369,"number",1,921)}
      ${actions([5,73,219,262,303,369,388].map(i => ["within"+i,String(i)]))}</div>
      <div id="localRows" aria-live="polite"></div>${tools("SUBSECTIONS","Subsections")}</section>`;
  }

  const roleLabel = {
    ground:["Conditions and result","法律原因引用"], consequence:["Result only","法律後果引用"],
    procedure:["Procedure","程序"], authority:["Authority","法源"], scope:["Scope","範圍"],
    exceptionRule:["Exception","例外"], constraint:["Constraint","限制"], mixed:["Mixed","混合"],
    definition:["Definition","釋義"], review:["Open","待覆核"]
  };
  const articleLabel = n => t("Article " + n, "第 " + n + " 條");
  function targetLabel(target) {
    const [kind,n,p,q] = target.split(":");
    if (kind === "constitution") return t("PRC Constitution · Art. ","《中華人民共和國憲法》第 ") + n + t(""," 條");
    if (kind === "annex") return external("https://www.basiclaw.gov.hk/" + lang + "/basiclaw/annex" + n + ".html",t("Annex " + ["","I","II","III"][n],"附件" + ["","一","二","三"][n]));
    if (kind === "chapter") return external(chapter(n), t("Chapter " + n,"第 " + n + " 章"));
    const label = articleLabel(n) + (p ? " (" + p + ")" : "") + (q ? "(" + q + ")" : "");
    return n === sub ? label : link("articles", n, label);
  }
  function articlesPage() {
    const n = Number(sub), row = D.articles[n-1];
    const outgoing = D.citations.filter(c => c.article === n);
    const incoming = D.citations.filter(c => c.article !== n && c.target === "article:" + n);
    sync = () => {
      const filtered = M.articles(D.articles, values.query);
      put("articleList", filtered.length ? filtered.map(a => item(String(a.article),
        `<span class="labelnum">${String(a.article).padStart(3,"0")}</span>${esc(a[lang])}`,
        t("Ch. " + a.chapter, "第 " + a.chapter + " 章"))).join("") :
        `<p class="box">${t("No matching topic. Try a number from 1 to 160.","找不到相關主題。試試 1 至 160 的條號。")}</p>`);
      put("matchCount",esc(filtered.length + " / 160"));
    };
    const side = `<div class="filter">${field("query",t("Article number or topic","條號或主題"),"","search")}
      <div class="row hint"><span id="matchCount" aria-live="polite"></span><button data-action="allArticles">${t("Clear","清除")}</button></div></div>
      <div id="articleList" class="scroller"></div>`;
    function edge(c, incoming = false) {
      return `<div class="edge"><div class="row"><strong>${incoming ? link("articles", c.article, articleLabel(c.article)) : targetLabel(c.target)}</strong>
        <span class="badge">${t(...roleLabel[c.role])}</span></div>
        <p>${esc(c[lang])}</p><span class="tiny">${t("Mentions","提述次數")} · EN ${c.mentions[0]} / 中 ${c.mentions[1]}</span></div>`;
    }
    return panel(side, `<section class="card">
      <div class="eyebrow">${t("Basic Law · Chapter ","《基本法》第 ")}${row.chapter}${t(""," 章")}　/　${articleLabel(n)}</div>
      <h2 class="separate">${esc(row[lang])}</h2><p class="fine">${esc(row[t("tc","en")])} · ${t("Editorial topic","編者主題")}</p>
      <div class="links">${external(chapter(row.chapter,"en"),"English text")}${external(chapter(row.chapter,"tc"),"中文原文")}
        <a href="rules.html#${lang}/BL/${n}">${t("Try this article’s rules →","試算本條規則 →")}</a></div>
      <h3 class="separate">${t("References from this article","本條引用")} · ${outgoing.length}</h3>
      ${outgoing.map(c=>edge(c)).join("") || `<p class="fine">${t("No target in the selected citation patterns. Other connections may exist.","按所選引用格式未找到目標，仍可能有其他關連。")}</p>`}
      <h3 class="separate">${t("Direct citations from other articles","其他條文直接引用本條")} · ${incoming.length}</h3>
      ${incoming.map(c=>edge(c,true)).join("")}
      ${n === 49 || n === 53 ? `<div class="callout">${link("roles",n === 49 ? "bill" : "vacancy",t("Compare the two readings →","比較兩種讀法 →"))}</div>` : ""}
      ${tools("SOURCES","Catalogue")}
      </section>
      <section class="box"><h3>${t("Explore the index","試閱條文")}</h3>
      <div class="links">${[11,18,24,39,41,49,53,90,133].map(i => link("articles",i,articleLabel(i))).join("")}</div>
      <p class="hint">${t("24 reviewed source–target pairs. The article text, editorial labels and interpretation are separate. A matched number alone cannot determine the legal function.",
        "共 24 組已覆核的引用關係。原文、編者標籤及法律解釋各有不同作用，單看條號不能決定引用性質。")}</p></section>`);
  }

  const readings = {
    vacancy: {label:["Acting order","代理次序"], law:"Art. 53(2) → 53(1)", role:"consequence",
      premise:["The Chief Executive’s office is vacant","行政長官缺位"],
      target:["An incumbent is temporarily unable to act","在任行政長官短期不能履職"],
      effect:["Use the listed acting order","沿用代理次序"],
      reasoning:["Vacancy supplies the trigger. The borrowed part is the order of the three officials. A vacant office and a temporarily incapacitated incumbent are mutually exclusive in this example.",
        "缺位本身觸發代理安排。引用的是三名官員的代理次序。此例將缺位與在任者短期不能履職視為互斥狀態。"],
      url:chapter(4,"en")},
    bill: {label:["Returned bill","發回重議的法案"], law:"Art. 49 → 50", role:"ground",
      premise:["Returned original bill passes again by two thirds of all members and signature is refused","原案發回重議，獲全體議員三分之二再次通過，行政長官拒絕簽署"],
      target:["Consultations failed to reach consensus, the Executive Council was consulted and there was no earlier dissolution this term","協商未能取得一致意見，已徵詢行政會議，且本任期未曾解散立法會"],
      effect:["Dissolution may be available","可以考慮解散立法會"],
      reasoning:["The bill-refusal branch retains Article 50’s consultation and frequency limits. Meeting the modelled conditions gives a permission, leaving discretion and other requirements open.",
        "拒絕簽署這一路徑保留第五十條的協商、徵詢及次數限制。符合模型條件只表示有此權力，仍須考慮酌情權及其他規定。"],
      url:chapter(4,"en")},
    alternative: {label:["Alternative holiday","另定假日"], law:"Cap. 57 s.39(2A) → (2)", role:"ground",
      premise:["The holiday is one required by s.39(4)","屬第 39(4) 條所規定的假日"],
      effect:["Use the alternative holiday route","可循此途徑另定假日"],
      reasoning:["This reading carries over the conditions for choosing an alternative day. Assume a proper notice method and a day that is neither a statutory nor a substituted holiday. Compare 47 and 48 hours.",
        "此讀法一併引入另定假日的條件。假設通知方式妥當，另定的一天並非法定或代替假日。試比較 47 與 48 小時。"],
      url:"https://www.elegislation.gov.hk/hk/cap57"},
    amount: {label:["Hypothetical amount","假設款額"], law:"Cap. 57 s.8A(1) → 7", role:"consequence",
      premise:["Completed termination without compliance with ss.6 or 7, otherwise within s.8A(1)","終止合約時並無遵從第 6 或 7 條，其他第 8A(1) 條條件已滿足"],
      target:["Actual compliance with s.7","實際遵從第 7 條"],
      effect:["Use the assumed s.7 amount of HK$123.45","採用假設的第 7 條款額港幣 123.45 元"],
      reasoning:["The model borrows a hypothetical amount. Requiring actual compliance with section 7 as well would rule out every qualifying case. The supplied amount is illustrative.",
        "模型借用假設款額。若另要求實際遵從第 7 條，所有符合本款條件的情況都會被排除。款額只作示例。"],
      url:"https://www.elegislation.gov.hk/hk/cap57"}
  };
  function rolesPage() {
    const r = readings[sub], s = sub + "Source", target = sub + "Target";
    const side = `<h3>${t("Four comparisons","四個例子")}</h3>${Object.entries(readings).map(([k,v]) => item(k,t(...v.label),v.law)).join("")}`;
    let controls = check(s, t(...r.premise), true);
    if (sub === "alternative") controls += `<div class="fields">${field("distance",t("Separation in days","相距日數"),60)}
      ${field("hours",t("Hours before the earlier day","較早一日前的通知時數"),47)}</div>`;
    else if (sub === "bill") controls += check(target,t(...r.target),false);
    else controls += `<p class="fine">${t("Other condition held false","另一條件固定為不成立")} · ${t(...r.target)}</p>`;
    sync = () => {
      const sourceOK = values[s];
      let targetOK = !!values[target];
      if (sub === "alternative") {
        const d = readNumber("distance"), h = readNumber("hours");
        if (d === null || h === null) return put("readings",pendingNumber());
        targetOK = M.alternativeHoliday("ground",true,d,false,true,h);
      }
      const column = (role, name) => {
        const ok = M.read(role, sourceOK, targetOK);
        return answer(name, t(...roleLabel[role]), ok ? t(...r.effect) : t("This route supplies no result.","此途徑不產生結果。"),!ok);
      };
      put("readings", `<div class="two">${column("ground","Rechtsgrundverweisung")}${column("consequence","Rechtsfolgenverweisung")}</div>
        <p class="hint">${sourceOK && !targetOK ? t("The two readings differ here.","兩種讀法在這組事實下產生不同結果。") :
          t("Both give the same result here. The output alone cannot identify the reading.","兩種讀法的結果相同。單憑結果不能判斷採用了哪種讀法。")}</p>`);
    };
    return panel(side, `<section class="card"><div class="eyebrow">${r.law}</div><h2 class="separate">${t(...r.label)}</h2>
      <p>${t(...r.reasoning)}</p>${controls}<div id="readings" aria-live="polite"></div>
      <div class="callout"><strong>${t("Proposed reading","建議讀法")} · ${t(...roleLabel[r.role])}</strong>
        <p>${t("These are analytical labels. Hong Kong interpretation still requires the text, context, purpose and relevant authority. Procedure, scope and mixed uses can remain outside the comparison.",
          "這是分析工具。香港法下的解釋仍須考慮文本、文意、目的及相關權威。程序、範圍和混合用途可留在二分法之外。")}</p></div>
      <div class="source">${external(r.url,t("Read the legislation","查閱法例"))}</div>
      ${tools("REFERENCES",["amount","alternative"].includes(sub)?"Incorporation":"Constitution")}</section>`);
  }

  function termsPage() {
    const data = D.definitions;
    const term = key => data.terms.find(a => a.id === key);
    const r = term(sub);
    const side = `<h3>${t("Selected terms","選定詞語")}</h3>${data.terms.map(a => item(a.id,esc(a[lang]),esc(a[t("tc","en")]))).join("")}`;
    const groups = a => a.map(g => g.map(key => link("terms", key, esc(term(key)[lang]))).join(" ↔ ") + (g.length === 1 ? " ↺" : "")).join("　·　");
    sync = () => {
      const noScope = values.termsScope;
      const g = noScope ? data.withoutScope : data.review.map(c => c.members);
      put("graph", `<div class="callout"><strong>${g.length} ${t("cyclic components","組循環關係")}</strong><p>${groups(g)}</p></div>`);
      const e = values.evidence;
      const names = { mutual:"A = B　 B = A", grounded:"A = E ∨ B　 B = E ∧ A", negative:"A = ¬B　 B = A" };
      put("equations", Object.keys(names).map(mode => {
        const solutions = M.solutions(mode,e);
        return `<div class="edge row"><code>${names[mode]}</code><strong>${solutions.map(pair => "(" + pair.map(Number).join(", ") + ")").join(" / ") || t("No solutions","無解")}</strong></div>`;
      }).join(""));
    };
    return panel(side, `<section class="card"><span class="eyebrow">Cap. 57 · s.2(1) · ${data.date}</span>
      <h2 class="separate">${esc(r[lang])}</h2>
      ${r.clauses.map(c => `<div class="edge"><p>${esc(c[lang])}</p>
        <div class="links">${c.mentions.map(key => link("terms",key,esc(term(key)[lang]))).join(" ")}
        ${esc((c.references || []).join(", "))}</div></div>`).join("")}
      <hr><strong>${t("Evidence to investigate","須查證的事實")}</strong><p>${esc(r.review[lang])}</p>
      ${check("termsScope",t("Exclude scope-only mentions","剔除只涉及適用範圍的提述"),false)}
      <div id="graph" aria-live="polite"></div>
      <p class="hint">${t("Each pair connects terms in both directions. These clause annotations are manual and selective.",
        "每一對詞語均互相提述。這些是人手選取及標註的條文。")}</p>
      <div class="source">${external(data.sources[lang], t("LegCo extract · Annex B","立法會節錄・附件 B"))}</div>${tools("DEFINITIONS","Definitions")}</section>
      <section class="card"><h2>${t("One graph, three systems","相同結構，三組方程")}</h2>
      <p>${t("A and B are abstract statements. E is an observed fact. The right side shows every possible (A, B), with 1 for true and 0 for false. These equations are independent of the ordinance.",
        "A、B 是抽象命題，E 是外在事實。右方列出所有可能的 (A, B)，1 代表真，0 代表假。方程與條文內容分開處理。")}</p>
      ${check("evidence",t("Set the outside fact E to true","設定外在事實 E 為真"),true)}
      <div id="equations" aria-live="polite"></div></section>`);
  }

  function votesPage() {
    const group = (k, caption, capacity, support) => `<div class="box"><h3>${caption}</h3>
      <div class="seats" id="${k}Seats" aria-hidden="true"></div>
      ${field(k+"Present", t("Present","出席"), capacity,"range",0,capacity)}
      ${field(k+"Yes", t("In favour","贊成"), support,"range",0,capacity)}
      <div class="hint" id="${k}Needed"></div></div>`;
    sync = () => {
      const counts = ["ec","other"].map((k,index) => {
        const capacity = [40,50][index], a = k + "Present", b = k + "Yes";
        const present = Number(values[a]), yes = Math.min(Number(values[b]), present);
        el(b).max = present; fill(b,yes);
        put(a+"-value", present); put(b+"-value",yes);
        put(k+"Seats", Array.from({length:capacity},(_,i) =>
          `<i class="seat ${i < yes ? "" : i < present ? "no" : "absent"}"></i>`).join(""));
        put(k+"Needed", t("Group majority requires ","組內過半數需要 ") + (Math.floor(present/2)+1) + t(" votes."," 票。"));
        return [present,yes];
      });
      const v = M.vote(counts[0][0],counts[1][0],counts[0][1],counts[1][1]);
      function box(label, ok, text) {
        return answer(label, v.quorum ? (ok ? t("Pass","通過") : t("Fail","未通過")) : t("No quorum","不足法定人數"), text,!ok);
      }
      const a = box(t("Government bill","政府法案"),v.government,
        `${v.yes} / ${v.present} · ${t("Overall minimum","整體最低票數")} ${v.overall}`);
      const b = box(t("Member’s motion, bill or amendment","議員議案、法案或修正案"),v.member,
        t("Group minima","兩組最低票數") + " · " + v.ecNeeded + " + " + v.otherNeeded);
      put("voteResult", `<div class="two">${a+b}</div>`);
    };
    return `<section class="card"><div class="row"><strong>${t("90 seats filled · quorum of 45","90 席全數有人出任・法定人數 45")}</strong>
      <div class="flex legend fine"><span><i class="seat"></i> ${t("In favour","贊成")}</span><span><i class="seat no"></i> ${t("Other present","出席而無投贊成票")}</span>
      <span><i class="seat absent"></i> ${t("Absent","缺席")}</span></div></div>
      <div class="grid separate">${group("ec",t("Election Committee","選舉委員會界別"),40,20)}
      ${group("other",t("Functional and geographical","功能界別及地方選區"),50,50)}</div>
      <div id="voteResult" aria-live="polite"></div>
      ${actions([["tie",t("70 · tied group","70 票・一組平手")],["win",t("71 · both pass","71 票・兩組通過")],
        ["minimum",t("24 · minimal split","24 票・最低分組票數")],["june1",t("19 Jun 2024 · amendment","2024 年 6 月 19 日・修正案")],
        ["june2",t("19 Jun 2024 · amended motion","同日・經修正的議案")]])}
      <p class="hint">${t("Present includes the President and abstainers. In the 20 + 50 example an abstaining President must belong to the first group. If at least one member present in the second group does not vote yes, 70 suffice. The model does not assign a President or simulate vacancies.",
        "出席者包括主席及棄權者。在 20 + 50 例子中，不投票的主席須屬第一組。若第二組至少一名出席者沒有投贊成票，70 票便足夠。模型不指定主席身分，亦不模擬議席空缺。")}</p>
      <div class="source">${external(chapter(4),t("Article 75","第七十五條"))}
      ${external("https://www.basiclaw.gov.hk/"+lang+"/basiclaw/annex2.html",t("Annex II","附件二"))}
      ${external("https://www.legco.gov.hk/yr2024/english/counmtg/hansard/cm20240619-translate-e.pdf#page=214",t("Hansard · pp. 214, 224","會議紀錄・第 214、224 頁"))}</div>
      ${tools("ANNEX","Annex")}</section>`;
  }

  function workPage() {
    const money = n => "HK$" + Math.floor(n/100).toLocaleString("en-US") + "." + String(n%100).padStart(2,"0");
    sync = () => {
      const weeks = [1,2,3,4].map(i => readNumber("week"+i));
      if (weeks.includes(null)) put("weeksAnswer", pendingNumber());
      else {
        const ok = M.firstFour(...weeks);
        const total = weeks.reduce((a,b)=>a+b,0), missed = weeks.slice(0,3).findIndex(n => n < 1020);
        const detail = missed >= 0 ? t("Week " + (missed+1) + " is below the initial 17-hour floor.",
          "第 " + (missed+1) + " 星期低於首三星期的每星期 17 小時下限。") :
          t("After the first three weeks, week 4 needs at least ","首三星期符合要求後，第四星期至少需要 ") +
          Math.max(0,4080-weeks[0]-weeks[1]-weeks[2]) + t(" credited minutes."," 分鐘認可工時。");
        put("weeksAnswer",answer(`${Math.floor(total/60)} h ${total%60} min`,
          ok?t("Hours test met","符合工時要求"):t("Hours test not met","未符合工時要求"),detail,!ok));
      }
      const pay = ["oldMinutes","newMinutes","pay"].map(readNumber);
      if (pay.includes(null)) put("payAnswer",pendingNumber());
      else {
        const w = M.wage(...pay);
        const exact = Math.floor(w.minimum60 / 60) + (w.minimum60 % 60 ? " + " + (w.minimum60 % 60) + "/60" : "");
        put("payAnswer",answer(t("Smallest whole-cent supplement","足以補足差額的最小整仙款額"),money(w.topUp),
          t("Exact floor in HK cents","準確下限（港仙）") + " · " + exact,w.topUp>0));
      }
    };
    return `<section class="grid"><div class="card"><div class="eyebrow">Cap. 57 · Sch. 1</div>
      <h2 class="separate">${t("Four complete weeks","連續四個完整星期")}</h2>
      <p>${t("New employment, one employer, all four Sunday–Saturday weeks under the rule applicable from 18 January 2026. Enter credited minutes. Other legal conditions are separate.",
        "新入職，同一僱主，四個星期由星期日至星期六，全部按 2026 年 1 月 18 日起適用的規定處理。輸入認可工時的分鐘數。其他法律條件另計。")}</p>
      <div class="fields">${[1080,1020,1020,960].map((n,i) => field("week"+(i+1), t("Week ","第 ")+(i+1)+t(" · min"," 星期・分鐘"),n,"number",0,10080)).join("")}</div>
      <div id="weeksAnswer" aria-live="polite"></div>${actions([["forward","18 / 17 / 17 / 16 h"],["reverse","16 / 17 / 17 / 18 h"]])}
      <div class="source">${external("https://www.labour.gov.hk/eng/labour/Continuous_Contract_EduTool.htm",t("Labour Department guide","勞工處指引"))}</div>
      ${tools("EMPLOYMENT","Employment")}</div>
      <div class="card"><div class="eyebrow">Cap. 608 · ss.8–10, 18</div><h2 class="separate">${t("One wage period","同一工資期")}</h2>
      <p>${t("Use countable wages and ordinary-rate minutes only. For a period crossing 1 May 2026, assign each minute to its own rate. Whole cents are a modelling choice.",
        "只計可計算的工資及適用一般工資率的分鐘。若同一工資期橫跨 2026 年 5 月 1 日，按每段工時適用的工資率計算。模型採用整仙。")}</p>
      <div class="fields">${field("oldMinutes",t("Minutes · HK$42.10/h","分鐘・每小時 $42.10"),60)}
      ${field("newMinutes",t("Minutes · HK$43.10/h","分鐘・每小時 $43.10"),60)}
      ${field("pay",t("Countable pay · HK cents","可計算工資・港仙"),8400)}</div>
      <div id="payAnswer" aria-live="polite"></div>${actions([["oneMinute",t("One minute","一分鐘")],["cross",t("Rate change","跨越調整日")],["guide",t("Guide, example 3(2)","指南例 3(2)")]])}
      <div class="source">${external("https://www.labour.gov.hk/common/public/pdf/smw/Concise_Guide_2026_Eng.pdf",t("2026 wage guide","2026 年最低工資指南"))}</div>
      ${tools("WAGES","Wages")}</div></section>`;
  }

  function datesPage() {
    sync = () => {
      const result = M.timeline(D.timeline,values.when);
      if (!result) return put("dateResult",answer(t("Date check","核對日期"),
        t("Choose a valid date through ","請選擇有效日期，最遲至 ") + D.timeline.until, "",true));
      const mark = b => b ? t("Started","已開始") : t("Not yet","尚未開始");
      put("dateResult",`<div class="grid">
        <section class="card"><div class="row"><h2>${t("Annex III","附件三")} · ${result.entries.length}</h2><span class="tiny">${esc(values.when)}</span></div>
        <p class="fine">${t("Listing is one event. Local application by promulgation or legislation requires separate evidence. These short labels identify entries, including a resolution covering several matters.",
          "列入附件三是一項事件。公布或本地立法實施須另行查證。簡稱按清單項目計算，包括涉及多個事項的決議。")}</p>
        <ul>${result.entries.map(r => `<li>${external(D.timeline.sources[r.source], r[lang])}</li>`).join("")}</ul>
        <div class="callout">${[
          [t("Basic Law","《基本法》"),result.commenced],[t("Local National Anthem Ordinance","本地《國歌條例》"),result.anthem],
          [t("2021 annexes","2021 年附件"),result.newAnnexes],[t("Seventh Council term","第七屆立法會任期"),result.seventh]
        ].map(([label,b]) => `<div class="row"><span>${label}</span><strong>${mark(b)}</strong></div>`).join("")}</div>
        ${tools("SOURCES","Timeline")}</section>
        <div class="card"><h2>${t("Selected events","選定事件")} · ${result.events.length}</h2>
        ${result.events.slice().reverse().map(([date,key,en,tc])=>`<div class="dateRow"><time datetime="${date}">${date}</time>
          <div>${esc(t(en,tc))} <span class="fine">${external(D.timeline.sources[key], t("Source","來源"))}</span></div></div>`).join("")}</div></div>`);
    };
    return `<section class="box"><div class="two">${dateField("when",t("At the end of","截至當日結束"),"2017-11-04")}
      ${actions([["list","2017-11-04"],["local","2020-06-12"],["revised","2021-03-31"],["latest",D.timeline.until]])}</div></section>
      <section id="dateResult" aria-live="polite"></section>`;
  }


  const catalogue = window.HK_CATALOGUE;
  const layers = window.HK_COVERAGE;
  const evidence = (id, field) => layers.rows[id][layers.columns.indexOf(field)];
  function studyLinks(id) {
    const values = [];
    const readers = {
      A101:["BL/1","AnnexIII/1"], A102:["AnnexIII/3"], A103:["AnnexIII/12"], A109:["AnnexIII/13"],
      A116:["AnnexIII/14"], A117:["AnnexIII/15"], A118A:["AnnexI/1"], A118B:["AnnexII/1"],
      "1":["Cap1/1"], "383":["Cap383/1","BOR/1"], "622":["Cap622/107"]
    };
    if (evidence(id,"reader") && Object.hasOwn(readers,id)) {
      const links = readers[id].map((key, i)=>`<a href="rules.html#${lang}/${key}">${i === 0 ?
        t("Explore readings", "試算規則") : id === "383" ? t("Bill of Rights", "人權法案") : t("Annex III", "附件三")}</a>`);
      values.push(links.join(" · "));
    }
    const add = (field, title, url) => {
      const n = evidence(id,field);
      if (!n) return;
      const label = n.toLocaleString("en-US") + " " + title;
      values.push(url ? `<a href="${url}">${label}</a>` : label);
    };
    add("paired_main",t("paired sections","條正文配對"));
    add("patterns",t("pattern locations","處文字線索"));
    add("caution_sections",t("sections flagged by notes","條有附註待核"),"../results/section-cautions.tsv");
    add("fine_mentions",t("fine levels cited","次罰款級數提述"),"../docs/FINES.md");
    add("appointments",t("appointment provisions","處委任條文"),"../docs/APPOINTMENTS.md");
    add("company_clauses",t("company clauses","處公司條款"),"../docs/CORPORATE.md");
    values.push(`<a href="contribute.html#${lang}/${encodeURIComponent(id)}">${t("Contribute a reading","補充一項讀法")}</a>`);
    return values.length ? `<small class="layers">${values.join(" · ")}</small>` : "";
  }
  const titles = window.HK_TITLES;
  const displayTitle = id => t(...titles[id]);
  const chapterName = id => t("Cap. " + id, "第 " + id + " 章");
  const hkel = (id, l = lang) => "https://www.elegislation.gov.hk/hk/" +
    (/^A[0-9]/.test(id) ? "" : "cap") + encodeURIComponent(id) + (l === "tc" ? "!zh-Hant-HK" : "!en");
  const groups = {
    wording: ["Statutory wording", "條文用語", "PAIRED", "paired-review"],
    xml: ["XML links", "XML 連結", "HKEL", "findings"],
    history: ["Legislative history", "立法沿革", "STALE", "missing-review"]
  };
  // Keep the observed strings separate from the next step. The two columns
  // compare language texts, label and URI, or dated events, respectively.
  const findings = [
    {
      id:"290", group:"wording", location:["s. 28(1)(b)", "第 28(1)(b) 條"],
      label:["Adoption", "領養"], left:"s. 27A(3)", right:"第 27(3) 條",
      note:["Only the English citation contains the letter A. Both versions of section 27 end at subsection (2). Section 27A(3) concerns the designation of an accredited body.",
        "只有英文提述帶有字母 A。兩種文本的第 27 條均止於第 (2) 款，而第 27A(3) 條涉及指定獲認可機構。"],
      action:["Check whether the A was omitted. Compare the designation in section 28(4) and the 2004 enactment before proposing a change.",
        "核對中文提述是否漏了 A。建議修訂前，須對照第 28(4) 條及 2004 年的制定文本。"]
    },
    {
      id:"622", group:"wording", location:["s. 619(6) · specified record (b)", "第 619(6) 條 · 指明紀錄 (b) 段"],
      label:["Directors’ records", "董事決議紀錄"], left:"s. 481(1)", right:"第 483(1) 條",
      note:["Both targets exist. Section 481(1)(b) addresses directors’ resolutions passed without a meeting. Section 483 concerns a sole director.",
        "兩個條號均存在。第 481(1)(b) 條涉及董事在沒有舉行會議下通過的決議，第 483 條則關乎唯一董事。"],
      action:["Compare paragraph (b) with the 2018 amendments. Keep paragraph (c) separate. It refers to section 483(1) in both languages.",
        "對照 2018 年修訂，覆核 (b) 段。另行處理 (c) 段，該段中英文均提述第 483(1) 條。"]
    },
    {
      id:"375", group:"wording", location:["s. 2(2)(a)(i)", "第 2(2)(a)(i) 條"],
      label:["Driving-offence points", "違例駕駛記分"], left:"s. 3(3) or (4)", right:"第 3(3) 或 4 條",
      note:["The second number has parentheses only in English. In Cap. 240, section 3(4) concerns service of a notice. Section 4 deals with withdrawal.",
        "第二個數字只在英文本有括號。第 240 章第 3(4) 條涉及送達通知書，第 4 條則涉及撤回通知書。"],
      action:["Check whether the second number denotes subsection (4). The 2024 Chinese Gazette also prints a bare 4.",
        "核對第二個數字是否指第 (4) 款。2024 年中文憲報所列的 4 亦沒有括號。"],
      related:"240"
    },
    {
      id:"511", group:"wording", location:["s. 48(3) · executed agreement", "第 48(3) 條 · 已簽立的協議"],
      label:["Estate agency agreements", "地產代理協議"], left:"this section", right:"本條例",
      note:["The two texts point to different sets of requirements for proper execution under section 45. The adjacent section 47(3) uses “this section” and “本條”.",
        "第 45 條所指的妥善簽立，要符合哪些規定？兩種文本所指的範圍有別。相鄰的第 47(3) 條則寫作「this section」和「本條」。"],
      action:["Consider a case where the agent complied with section 48 but breached another requirement. Check partial commencement for the property, the context and both authentic texts.",
        "試想代理遵守第 48 條，卻違反另一條規定。須查明條文的部分生效範圍是否涵蓋該物業，並對照兩種真確文本及上下文。"],
      method:"LOCAL-SCOPE", evidence:"local-scope"
    },
    {
      id:"622-625", chapter:"622", group:"wording", location:["s. 625 · prescribed","第 625 條 · 訂明"],
      label:["Reach of a definition","定義的範圍"], left:"this Division", right:"本部",
      note:["Section 625 is in Part 12, Division 2. Both readings reach section 628. Only the Part reading also reaches Division 4. The 2012 Gazette texts already differ.",
        "第 625 條位於第 12 部第 2 分部。兩種讀法均涵蓋第 628 條，只有「本部」的讀法會伸延至第 4 分部。2012 年刊憲文本已見這個差異。"],
      action:["Check the regulation-making powers in sections 657 and 659. Section 619(6) has its own definition. A change in scope may leave the answer there unchanged.",
        "對照第 657 及 659 條訂立規例的權力。第 619(6) 條另訂相同定義，範圍不同也未必改變該處的結果。"],
      method:"LOCAL-SCOPE", evidence:"local-scope"
    },
    {
      id:"514", group:"wording", location:["s. 159(1) · Part 19","第 159(1) 條 · 第 19 部"],
      label:["Part or Schedule","部還是附表"], left:"this Part", right:"本附表",
      note:["Neither version sits inside a Schedule. Both headings place the section in Part 19. Both versions of subsection (2) use the Part.",
        "兩種文本都沒有置於附表內，標題均指第 19 部，第 (2) 款也同樣提到本部。"],
      action:["Compare the opening words with subsection (2) and the amendment history. Check whether 本部 was intended.",
        "對照第 (2) 款和修訂紀錄，覆核開首的「本附表」是否原意指「本部」。"],
      method:"LOCAL-SCOPE", evidence:"local-scope"
    },
    {
      id:"522", group:"wording", location:["s. 86(3) · due diligence","第 86(3) 條 · 應盡的努力"],
      label:["Scope of a defence","免責辯護範圍"], left:"this section", right:"本條例",
      note:["Assume due diligence has been proved. A charge under section 86(1) is within both readings. For a hypothetical charge under section 87 the literal answers differ.",
        "假設已證明盡了應盡的努力，兩種讀法都涵蓋第 86(1) 條。若改以第 87 條作假設控罪，兩種字面讀法才有差別。"],
      action:["Review both authentic texts, the statutory purpose and the neighbouring offences. This comparison cannot decide a prosecution.",
        "對照兩種真確文本、立法目的及相鄰條文所訂罪行。這項比較不能判斷實際檢控結果。"],
      method:"LOCAL-SCOPE", evidence:"local-scope"
    },
    {
      id:"50A", group:"wording", location:["By-law 38(4) · examinations","附例第 38(4) 條 · 考試"],
      label:["A one-year difference","相差一年的界線"], left:"1 January 2002", right:"2001年1月1日",
      note:["Take an examination in May 2001. The two dates put it on opposite sides of the threshold in paragraph (4). Paragraph (3) can independently restrict the same examination.",
        "假設考試在 2001 年 5 月舉行，按第 (4) 款的兩個日期計算會得出不同結果。但第 (3) 款亦可能獨立限制參加同一考試。"],
      action:["Check whether the examination is the one named in paragraph (3). Read the applicable version and registration conditions before drawing conclusions.",
        "先查該項考試是否屬第 (3) 款指明的考試，再核對適用版本及註冊條件。"],
      method:"DATE-PAIRS", table:"data/date_pairs_20261207"
    },
    {
      id:"282", group:"wording", location:["Editorial note to s. 55(7)","第 55(7) 條的編輯附註"],
      label:["Transition date","過渡日期"], left:"1 January 1997", right:"1997年7月1日",
      captions:[["English note","英文附註"],["Chinese note","中文附註"]],
      note:["The difference is in the commencement notes. A hypothetical accident between January and July makes the choice of date material to the saving analysis.",
        "日期差異出現在生效附註。假設意外發生在一月與七月之間，選取哪一天可影響保留條文的分析。"],
      action:["Check the relevant provisions of Ordinance 67 of 1996 and L.N. 548 of 1996. Leave the date open until the commencement evidence is resolved.",
        "查閱 1996 年第 67 號條例的相關條文及 1996 年第 548 號法律公告。未核實生效資料前暫不選定日期。"],
      method:"DATE-PAIRS", table:"data/date_pairs_20261207"
    },
    {
      id:"112", group:"xml", location:["s. 14A(4) · wholly owned subsidiary", "第 14A(4) 條 · 全資附屬公司"],
      label:["Inland revenue", "稅務"], left:"Cap. 622", right:"/hk/cap32", target:"/hk/cap622",
      note:["The English chapter label and the Chinese link both indicate Cap. 622. The English XML destination still names Cap. 32.",
        "英文顯示的章號和中文連結均指向第 622 章，英文 XML 的目的地仍是第 32 章。"],
      action:["Check the Companies Ordinance, Schedule 10 section 93. Review this one link and preserve the displayed text. Other Cap. 32 citations may need their original destination.",
        "對照《公司條例》附表 10 第 93 條。只核對此處的連結，保留顯示文字。其他第 32 章提述可能仍須指向原章號。"],
      related:"622"
    },
    {
      id:"117", group:"xml", location:["s. 29B(11)(a)", "第 29B(11)(a) 條"],
      label:["Stamp duty", "印花稅"], left:"第177章", right:"/hk/cap77", target:"/hk/cap177",
      note:["The Chinese label shows 177. Its link drops the leading 1. The English link points to the Registration of Persons Ordinance, Cap. 177.",
        "中文標示第 177 章，連結卻漏去開首的 1。英文連結指向第 177 章《人事登記條例》。"],
      action:["Verify the chapter destination in the Chinese XML. Keep the printed chapter number unchanged.",
        "核對中文 XML 連結的章號，保留原來印出的章號。"],
      related:"177"
    },
    {
      id:"594B", group:"xml", location:["Schedule 2A · note", "附表 2A · 註記"],
      label:["Tsing Sha Control Area", "青沙管制區"], left:"第4D條", right:"/hk/cap594D/s4D", target:"/hk/cap594B/s4D",
      note:["Neither list contains 594D. The English note points to Cap. 594B, where section 4D appears in both texts.",
        "兩份一覽表均沒有第 594D 章。英文註記指向第 594B 章，兩種文本均有第 4D 條。"],
      action:["Compare section 76 of Ordinance 20 of 2021. Check the chapter suffix in the Chinese link and preserve the section number.",
        "對照 2021 年第 20 號條例第 76 條，核對中文連結的章號字母，保留第 4D 條的條號。"]
    },
    {
      id:"171B", group:"xml", location:["Enabling provision above the notice", "公告的授權條文"],
      label:["Fisheries notice", "漁業保護公告"], left:["Cap. 171 sub. leg. A, regulation 4A", "第171章，附屬法例A，第4A條"],
      right:"/hk/cap171/s4A", target:"/hk/cap171A/s4A", related:"171A",
      captions:[["Printed authority", "列出的授權依據"], ["Both XML links", "中英文 XML 連結"]],
      note:["Both links lead to an existing section. Both captions name a different instrument. Regulation 4A(2) concerns the Director’s power to specify apparatus by notice.",
        "兩個連結均指向確實存在的條文，但中英文所列的授權依據都是另一份法例。第 171A 章第 4A(2) 條涉及署長藉公告指明器具的權力。"],
      action:["Check the chapter suffix in both links. The proposed changes leave all displayed words intact.",
        "核對中英文連結的章號末尾是否漏了 A。試改兩個連結後，所有顯示文字保持原樣。"],
      method:"AUTHORITY", table:"data/authority_20261207"
    },
    {
      id:"1117", group:"history", location:["s. 2 · definition of Board", "第 2 條 · 管理局的定義"],
      label:["Section number reused", "同一條號再次使用"], left:["Former s. 5 → s. 18","舊第 5 條 → 第 18 條"],
      right:["New s. 5(1)","新第 5(1) 條"],
      captions:[["Renumbered in 2008","2008 年重編"], ["Current reference","現行提述"]],
      note:["Section 2 points to the new Board provision. The old section 5 now appears at section 18. That provision has no subsection (1).",
        "第 2 條提述設立管理局的新條文。原來的第 5 條移至第 18 條，該條並無第 (1) 款。"],
      action:["Keep this reference to section 5(1). Check both the renumbering and the fresh insertion before following any older reference.",
        "保留此處對第 5(1) 條的提述。追查舊提述時，須同時查閱重編及增補新條文的修訂。"],
      method:"RENUMBERING", table:"data/renumbering_20261207"
    },
    {
      id:"372", group:"history", location:["s. 24", "第 24 條"],
      label:["Railway scheme", "鐵路計劃"], left:["s. 10(1)(c)", "第 10(1)(c) 條"], right:["s. 10", "第 10 條"],
      captions:[["1986 edition", "1986 年版本"], ["After replacement in 1998", "1998 年取代後"]],
      note:["Section 24 still names the railway scheme in the old section 10(1)(c). The 1986 edition records that scheme. Section 10 now concerns financial transactions.",
        "第 24 條仍提述舊第 10(1)(c) 條的鐵路計劃。1986 年版本有該計劃的紀錄，現行第 10 條則涉及財務交易。"],
      action:["Preserve the historical reference. Consider a dated link or a note like the one in Schedule 2 Part I section 4(a).",
        "保留歷史提述。可考慮連往當年版本，或參照附表 2 第 I 部第 4(a) 條加入註記。"],
      authority:["https://oelawhk.lib.hku.hk/items/show/3389", "1986 edition", "1986 年版本"]
    },
    {
      id:"347", group:"history", location:["s. 31(7)", "第 31(7) 條"],
      label:["Limitation periods", "時效"], left:["s. 33 repealed", "第 33 條廢除"], right:["s. 31 added", "第 31 條增補"],
      captions:[["1976", "1976 年"], ["1991", "1991 年"]], method:"INACTIVE", evidence:"inactive-review",
      note:["Each text of section 31(7) mentions section 33 twice. The repeal marker for section 33 predates the insertion of section 31.",
        "第 31(7) 條的中文和英文各有兩處提述第 33 條。第 33 條的廢除紀錄早於第 31 條的增補。"],
      action:["Trace the enactments and section 38A transition rules before identifying a possible replacement. This check cannot establish a limitation period.",
        "先查制定文本和第 38A 條的過渡安排，再考慮有否替代條文。這項核查無法確定個案的時效期限。"]
    }
  ];

  function findingsPage() {
    const record = findings.find(r => r.id === sub);
    const id = record.chapter || record.id, {group} = record, [kind,kindTC,method,evidence] = groups[group];
    const current = findings.indexOf(record), number = i => String(i+1).padStart(2,"0");
    const metadata = catalogue.rows.find(r => r[0] === id);
    const published = catalogue.date.slice(0,10), edition = metadata[3].slice(0,10);
    const rail = Object.entries(groups).map(([key,[en,tc]]) =>
      '<div class="caseGroup"><h3>' + t(en,tc) + '</h3>' +
      findings.filter(r=>r.group===key).map(r =>
        '<a class="caseLink" href="' + href("findings",r.id) + '"' + selected(r.id) + '>' +
        '<span>' + chapterName(r.chapter || r.id) + '</span><strong>' + esc(t(...r.label)) + '</strong></a>').join("") +
      '</div>').join("");
    const captions = record.captions || (group === "xml" ?
      [id === "112" ? ["English label","英文標示"] : ["Chinese label","中文標示"], ["XML destination","XML 目的地"]] :
      [["English text","英文本"],["Chinese text","中文本"]]);
    const observations = [record.left,record.right].map((val,i) =>
      '<div><dt>' + t(...captions[i]) + '</dt><dd' + (group === "wording" ? ' lang="' + (i ? 'zh-Hant' : 'en') + '"' : '') + '>' +
      esc(typeof val === "string" ? val : t(...val)) + '</dd></div>').join("");
    const adjacent = (delta,caption) => link("findings", findings[(current+delta+findings.length)%findings.length].id, caption);
    const authority = record.authority;
    return `<div class="overview">
      <a href="${href("catalogue")}"><b>3,174</b><span>${t("Catalogue entries","法例一覽表章目")}</span></a>
      <a href="../results/release.json"><b>6,348</b><span>${t("XML editions","XML 版本")}</span></a>
      <a href="../docs/ROLE-SCAN.md"><b>659,426</b><span>${t("Tagged references","已標記提述")}</span></a>
      <a href="../docs/DEFINITION-SCAN.md"><b>225</b><span>${t("Cyclic term groups","多詞語循環組別")}</span></a>
    </div>
    <div class="findingsLayout" id="comparisonArea">
      <aside class="caseRail" aria-label="${t("Select a finding","選擇核查項目")}">${rail}</aside>
      <article class="card exhibit" aria-labelledby="caseTitle">
        <div class="row"><span class="eyebrow">${t(kind,kindTC)}　/　${number(current)} · ${number(findings.length-1)}</span>
          <span class="tiny">${t("Version","版本")}　<time datetime="${edition}">${edition}</time></span></div>
        <h2 id="caseTitle" tabindex="-1">${esc(displayTitle(id))}</h2>
        <p class="caseAddress">${chapterName(id)} · ${esc(t(...record.location))}</p>
        <dl class="comparison ${group}">${observations}</dl>
        <p>${esc(t(...record.note))}</p>
        <div class="callout">
          <h3>${t("What to check","覆核建議")}${record.target ? " · <code>"+esc(record.target)+"</code>" : ""}</h3>
          <p>${esc(t(...record.action))}</p>
        </div>
        <div class="source">
          ${external(hkel(id,"en"),"HKeL · English")}${external(hkel(id,"tc"),"電子版香港法例 · 中文")}
          ${record.related ? external(hkel(record.related),chapterName(record.related)) : ""}
          ${authority ? external(authority[0],t(authority[1],authority[2])) : ""}
        </div>
        <div class="source">
          <a href="../docs/${record.method || method}.md">${t("Review notes","覆核筆記")}</a>
          <a href="../${record.table || 'results/' + (record.evidence || evidence)}.tsv">${t("Evidence","核查資料")} · TSV</a>
          <a href="../REPORT.md">${t("Full report","完整報告")}</a>
        </div>
        <p class="hint">${t("Evidence from the HKeL lists dated ","資料來自電子版香港法例一覽表，日期為 ")}${published}${t(". Live links can change. Check the verified texts for the relevant date before relying on a provision.",
          "。網上連結可能更新，引用前須核對適用日期的經核證文本。")}
          ${metadata[6] ? t("This edition carries pencil marks.", "此版本有鉛筆標記。") : ""}</p>
        <div class="row caseSteps">${adjacent(-1,t("← Previous case","← 上一例"))}
          ${adjacent(1,t("Next case →","下一例 →"))}</div>
      </article>
    </div>`;
  }

  // Search both title fields irrespective of the interface language. Keep the
  // spelling of the published titles when rendering results.
  const normalizeTitle = text => text.normalize("NFKC").toUpperCase().replace(/税/g,"稅")
    .replace(/雇/g,"僱").replace(/[’']/g,"").replace(/[^\p{L}\p{N}]+/gu," ").trim();
  let searchIndex;
  function cataloguePage() {
    const C = catalogue, rows = C.rows;
    searchIndex ??= new Map(rows.map(([id])=>[id,titles[id].map(normalizeTitle)]));
    const tc = {1:"生效",5:"暫停實施",6:"尚未實施",7:"取消",12:"未採用為香港特區法律",14:"因期滿而略去",
      15:"因失去時效而略去",17:"廢除",19:"取代",21:"撤銷",29:"重新編排",30:"不再適用",100:"撤回"};
    const detail = code => t(C.codes[code],tc[code] || C.codes[code]);
    const kind = {O:t("Ordinance","條例"), S:t("Subsidiary legislation","附屬法例"), I:t("Instrument","文件")};
    const category = {InEffect:t("In effect","生效"), NotYetInEffect:t("Not yet in effect","尚未生效"),
      NoLongerInEffect:t("No longer in effect","不再生效")};
    const totals = Object.fromEntries(Object.keys(category).map(k=>[k,rows.filter(r=>r[4]===k).length]));
    const count = n => n.toLocaleString("en-US");
    const cases = {
      "5":t("Check the suspension and which instrument operates in its place. All four records sit in the broad InEffect group.",
            "須查閱暫停實施的規定及取而代之的文件。四項紀錄均列入 InEffect 這個大類。"),
      "6":t("Check commencement notices. A date on an edition alone cannot establish that its provisions have commenced.",
            "請查核生效公告。單憑版本日期不足以斷定條文已開始實施。"),
      "29":t("Find the legal authority for the rearrangement. A new chapter number may come with conditions or savings.",
             "須查找重新編排的法律依據。新章號可能附帶條件或保留安排。"),
      "19":t("Read the replacing instrument. Check what it replaces and from which date.",
             "請查閱取代原文的文件，確認取代範圍及生效日期。")
    };
    const size = 20;
    sync = () => {
      const raw = values.catalogueQuery.normalize("NFKC").trim().toUpperCase()
        .replace(/^(?:CAP\.?|CHAPTER|第)\s*(?=A?\d)/,"").replace(/^(A?\d+[A-Z]{0,2})\s*章/,"$1 ");
      const q = normalizeTitle(raw), tokens = q.split(" ");
      const byId = /^(?:A|A?\d+[A-Z]{0,2})$/.test(q);
      const matches = id => !raw || (byId ? id.startsWith(q) :
        !!q && tokens.every(token=>token===id || searchIndex.get(id).some(name=>name.includes(token))));
      const s = values.catalogueStatus, k = values.catalogueKind, level = values.catalogueEvidence;
      const selected = rows.filter(r=>matches(r[0]) && (!k || r[1]===k) &&
        (!level || evidence(r[0],level)>0) &&
        (!s || r[5]===s || (s==="pencil" && r[6]) || (s==="stamp" && r[7]) || r[4]===s));
      if (q) {
        const rank = ([id]) => {
          const names = searchIndex.get(id);
          if (id===q || names.includes(q)) return 0;
          return names.some(name=>name.startsWith(q)) ? 1 : 2;
        };
        selected.sort((a,b)=>rank(a)-rank(b));
      }
      const pages = Math.max(1,Math.ceil(selected.length / size));
      const p = Math.max(0,Math.min(pages-1, values.catPage || 0));
      values.catPage = p;
      const visible = selected.slice(p * size,(p+1)*size);
      const entries = visible.map(([id,type,parent,version,broad,code,pencil,stamp]) => {
        const time = version.endsWith("T00:00:00") ? version.slice(0,10) : version.replace("T"," ");
        const fields = [pencil && t("Pencil mark","鉛筆標記"), stamp && t("No filename timestamp","檔名無時間標記")].filter(Boolean);
        const other = t("tc","en"), alt = titles[id][t(1,0)];
        return `<tr><td class="titleCell"><strong>${external(hkel(id),type==="I" ? id : chapterName(id))}</strong>
          <span>${esc(displayTitle(id))}</span>
          <small lang="${t("zh-Hant","en")}">${external(hkel(id,other),alt)}</small>${studyLinks(id)}</td>
          <td data-label="${t("Type","類別")}">${kind[type]}${parent===id?"":' · '+esc(parent)}</td>
          <td data-label="${t("Version","版本")}">${esc(time)}</td>
          <td data-label="${t("Category","大類")}">${category[broad]}</td>
          <td data-label="${t("Status","狀況")}"><span class="badge${code==="1"?"":" caution"}">${esc(code)} · ${esc(detail(code))}</span></td>
          <td data-label="${t("Flags","標記")}" class="fine">${fields.join(" · ") || "—"}</td></tr>`;
      }).join("");
      const labels = [t("Open HKeL","開啟電子版法例"),t("Type · parent","類別 · 主體編號"),t("Version","版本"),
                      t("Broad status","大類"),t("Detailed status","詳細狀況"),t("Other fields","其他欄目")];
      put("catalogueResult",`<div class="row"><h2>${count(selected.length)} ${t("records","項紀錄")}</h2>
        <div class="flex"><button type="button" data-action="catPrev" ${p===0?"disabled":""}>${t("Previous","上一頁")}</button>
        <span class="tiny">${p+1} / ${pages}</span>
        <button type="button" data-action="catNext" ${p+1===pages?"disabled":""}>${t("Next","下一頁")}</button></div></div>
        ${Object.hasOwn(cases,s)?'<p class="catalogueTip">'+cases[s]+'</p>':""}
        ${visible.length ? `<div class="tableWrap" tabindex="0"><table><thead><tr>${labels.map(x=>`<th scope="col">${x}</th>`).join("")}</tr></thead>
         <tbody>${entries}</tbody></table></div>` : `<p>${t("No matches. Try fewer words or reset the filters.","沒有符合條件的紀錄。請縮短搜尋字串或重設篩選。")}</p>`}`);
    };
    return `<section class="card highlight"><div class="eyebrow">HKeL · ${C.date.slice(0,10)} · EN / 繁中</div>
      <div class="stats">${stat(count(rows.length),t("Catalogue records","一覽表紀錄"))}
      ${Object.keys(category).map(k=>stat(count(totals[k]),category[k])).join("")}</div>
      <div class="registryBar" aria-hidden="true">${Object.keys(category).map(k=>`<span class="${k}" style="flex:${totals[k]}"></span>`).join("")}</div>
      <p class="fine">${t("Every entry is marked current. The detailed code distinguishes four suspensions inside the broad InEffect group. Select Suspended below to inspect them.",
        "全部紀錄均標示為現行版本。詳細代碼顯示，InEffect 大類中有四項已暫停實施。按下方「暫停實施」即可查看。")}</p></section>
      <section class="box"><div class="fields catalogueFields">
      ${field("catalogueQuery",t("Chapter or title · 372B, employment, 僱傭","編號或名稱 · 372B、僱傭、employment"),"","search")}
      ${select("catalogueKind",t("Type","類別"),[["",t("All types","全部類別")],...Object.entries(kind)])}
      ${select("catalogueStatus",t("Status or flag","狀況或標記"),[["",t("All statuses","全部狀況")],
        ...Object.entries(category).map(([id,label])=>[id,t("Category · ","大類 · ")+label]),
        ...Object.keys(C.codes).map(code=>[code,code+" · "+detail(code)]),
        ["pencil",t("Pencil marks","鉛筆標記")],["stamp",t("Filename without timestamp","檔名無時間標記")]])}
      ${select("catalogueEvidence",t("Research coverage","研究範圍"),[["",t("All records","全部紀錄")],
        ["reader",t("Interactive readings","互動規則")],["patterns",t("Text patterns","文字線索")],
        ["caution_sections",t("Review editorial notes","核對編輯附註")],["appointments",t("Appointments","委任")],
        ["fine_mentions",t("Fine levels","罰款級數")],["company_clauses",t("Company clauses","公司條款")],
        ["paired_without_reader",t("Has section outside reader","有條文未加入試算")]])}</div>
      <p class="hint">${t("Counts refer to different, overlapping studies. Pairing a section or matching wording does not confirm its legal meaning.",
        "各項數字來自不同研究，範圍可重疊。配對條號或找到相同字眼仍須核實法律含義。")}</p>
      ${actions([["cat5",detail("5")],["cat29",detail("29")],["cat19",detail("19")],["cat6",detail("6")],["catReset",t("Reset","重設")]])}
      </section><section class="card"><div id="catalogueResult" aria-live="polite"></div>
      <p class="hint">${t("Open a chapter in English or follow the second title to Chinese. Some entries only have English text. These titles and status records reflect the saved lists. Live HKeL links can change.",
      "按章號開啟中文頁面，按第二行的英文名稱開啟英文本。部分法例只有英文本。這裏顯示已儲存的名稱及狀況，電子版香港法例連結的內容可能會更新。")}</p>
      <div class="source">${external(t(C.source,C.source.replace("_en.json","_zh-Hant.json")),t("Publisher’s list","官方一覽表"))}
      <a href="../results/catalogue-review.tsv">${t("Review table","覆核表")} · TSV</a>
      <a href="../results/coverage.tsv">${t("Research coverage","逐章研究範圍")} · TSV</a>
      <a href="../docs/DOWNLOADS.md">${t("Download instructions","下載說明")}</a></div>
      ${tools("CATALOGUE","RegistryData")}
      <p class="hint">${esc(C.credit)}</p></section>`;
  }

  const builders = { findings:findingsPage, history:historyPage, catalogue:cataloguePage, archive:archivePage, articles:articlesPage, roles:rolesPage,
    terms:termsPage, votes:votesPage, work:workPage, dates:datesPage };
  function render() {
    if (page && location.hash === "#content") { el("content").focus(); return; }
    const [language, route, key] = location.hash.slice(1).split("/");
    lang = language === "tc" ? "tc" : "en";
    page = Object.hasOwn(pages, route) ? route : "findings";
    const valid = {findings:findings.map(r=>r.id), history: Object.keys(cases), articles: D.articles.map(r => String(r.article)),
      roles:Object.keys(readings), terms:D.definitions.terms.map(r=>r.id)};
    sub = valid[page]?.includes(key) ? key : defaults[page] || "";
    const config = pages[page], name = t(config[0],config[1]), other = t("tc","en");
    document.documentElement.lang = t("en","zh-Hant");
    document.title = name + " · " + t("Hong Kong Law in Lean","香港法律研究");
    el("skip").textContent = t("Skip to work area","跳至主要內容");
    el("report").textContent = t("Report","研究報告");
    el("participate").href = "contribute.html#" + lang;
    el("participate").textContent = t("Contribute","一起參與");
    el("rulebook").href = "rules.html#" + lang;
    el("rulebook").textContent = t("Try a rule","試算規則");
    el("home").href = href("findings");
    el("language").href = href(page, sub, other);
    el("language").textContent = t("繁體中文","English");
    el("language").lang = t("zh-Hant","en");
    el("navigation").setAttribute("aria-label",t("Research tools","研究工具"));
    put("navigation",Object.entries(pages).map(([p,c]) =>
      `<a href="${href(p)}"${selected(p,page)}>${t(c[0],c[1])}</a>`).join(""));
    const releasePage = page === "findings" || page === "catalogue";
    const intro = `<div class="intro"><div><div class="eyebrow">${String(Object.keys(pages).indexOf(page)+1).padStart(2,"0")}　/　${name}</div>
      <h1>${t(config[2],config[3])}</h1><p>${t(config[4],config[5])}</p></div>
      <div class="stamp">${releasePage ? t("HKeL lists","法例一覽表") : t("Research snapshot","研究快照")}<br>${releasePage ? catalogue.date.slice(0,10) : D.timeline.until}</div></div>`;
    put("content",intro + builders[page]());
    put("foot",`<p>${t("Independent research. Interactive results are JavaScript calculations under stated assumptions. Consult the applicable texts and authorities for a legal question.",
      "獨立研究。互動結果由 JavaScript 按指定假設計算。處理法律問題時須查閱適用文本及權威。")}</p>
      <div class="links"><a href="../${t("README.md","README.zh-Hant.md")}">${t("Project","專案")}</a>
      <a href="../REPORT.md">${t("Report","研究報告")}</a><a href="../docs/${config[6]}.md">${t("Notes","說明")}</a></div>`);
    sync();
    // Bring the current topic into its own list's viewport without moving the whole document.
    const active = document.querySelector(".side .item[aria-current]");
    if (active && active.parentElement.scrollHeight > active.parentElement.clientHeight) {
      active.parentElement.scrollTop = active.offsetTop - active.parentElement.offsetTop;
    }
    const chosen = document.querySelector(".caseRail .caseLink[aria-current]");
    if (chosen) {
      const rail = chosen.closest(".caseRail");
      if (rail.scrollWidth > rail.clientWidth) {
        rail.scrollLeft = chosen.offsetLeft - (rail.clientWidth - chosen.offsetWidth) / 2;
      }
    }
  }

  document.addEventListener("input", event => {
    const input = event.target;
    if (!input.dataset.field) return;
    if (page === "catalogue") values.catPage = 0;
    values[input.id] = input.type === "checkbox" ? input.checked : input.value;
    sync();
  });
  document.addEventListener("click", event => {
    if (event.target.id === "skip") { event.preventDefault(); el("content").focus(); return; }
    const act = event.target.dataset.action;
    if (!act) return;
    const votes = { tie:[40,50,20,50], win:[40,50,21,50], minimum:[20,25,11,13],
      june1:[36,49,14,26], june2:[37,49,29,35] };
    const dates = {list:"2017-11-04", local:"2020-06-12", revised:"2021-03-31", latest:D.timeline.until};
    const pay = {oneMinute:[0,1,71], cross:[60,60,8400], guide:[0,14040,990000]};
    const arch = {old766:"766", old111:"111", old291:"291AA", oldAll:""};
    if (Object.hasOwn(votes,act)) ["ecPresent","otherPresent","ecYes","otherYes"].forEach((id,i) => fill(id,votes[act][i]));
    if (Object.hasOwn(dates,act)) fill("when",dates[act]);
    if (Object.hasOwn(pay,act)) ["oldMinutes","newMinutes","pay"].forEach((id,i) => fill(id,pay[act][i]));
    if (Object.hasOwn(arch,act)) fill("archiveQuery", arch[act]);
    if (act === "forward" || act === "reverse") (act === "forward" ? [1080,1020,1020,960] : [960,1020,1020,1080])
      .forEach((n,i) => fill("week"+(i+1),n));
    if (/^within[0-9]+$/.test(act)) fill("within",act.slice(6));
    if (act === "catPrev" || act === "catNext") values.catPage += act === "catPrev" ? -1 : 1;
    if (/^cat(?:5|6|19|29|Reset)$/.test(act)) {
      fill("catalogueQuery",""); fill("catalogueKind",""); fill("catalogueEvidence","");
      fill("catalogueStatus",act === "catReset" ? "" : act.slice(3));
      values.catPage = 0;
    }
    if (act === "allArticles") fill("query","");
    sync();
  });
  window.addEventListener("hashchange", () => {
    const withinFindings = page === "findings" && /^#(?:en|tc)\/findings\//.test(location.hash);
    render();
    if (withinFindings) {
      el("caseTitle").focus({preventScroll:true});
      el("comparisonArea").scrollIntoView?.({block:"start"});
      return;
    }
    if (location.hash !== "#content") { window.scrollTo(0,0); el("content").focus({preventScroll:true}); }
  });
  render();
})();
