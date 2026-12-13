/* Offline companion to HKLaw/Charter.lean. null denotes a missing observation. */
(() => {
  "use strict";
  const own = (obj, key) => obj && Object.prototype.hasOwnProperty.call(obj, key) ? obj[key] : null;
  const quantities = new Set(["atLeast", "atMost", "equalTo"]);
  const fractions = new Set(["share", "atMostShare", "majority"]);

  function natural(x) {
    if (typeof x === "bigint") return x >= 0n ? x : null;
    if (typeof x === "number") return Number.isSafeInteger(x) && x >= 0 ? BigInt(x) : null;
    return typeof x === "string" && /^[0-9]+$/.test(x) ? BigInt(x) : null;
  }

  function observation(book, key, raw) {
    const x = natural(raw);
    if (x === null) return null;
    if (key === "minuteOfDay") return x < 1440n ? x : null;
    if (!key.endsWith("Date")) return x;
    if (x < 10000101n || x > 99991231n) return null;
    if (book === "AnnexIII" && key === "eventDate" && x > 20261212n) return null;
    const y = x / 10000n, m = Number(x / 100n % 100n), d = Number(x % 100n);
    const leap = y % 4n === 0n && (y % 100n !== 0n || y % 400n === 0n);
    const last = [0,31,leap ? 29 : 28,31,30,31,30,31,31,30,31,30,31][m];
    return 1 <= d && d <= last ? x : null;
  }

  function fraction(g, world) {
    const [op, count, total] = g;
    const x = natural(own(world.numbers, count)), y = natural(own(world.numbers, total));
    const p = natural(op === "majority" ? 1 : g[3]), q = natural(op === "majority" ? 2 : g[4]);
    if (x === null || y === null || p === null || q === null) return null;
    if (y === 0n || x > y || q === 0n || p > q) return null;
    if (op === "majority") return x * q > y * p;
    return op === "share" ? x * q >= y * p : x * q <= y * p;
  }

  function guard(g, world = {}) {
    const [op, a, b] = g;
    if (op === "yes" || op === "no") return op === "yes";
    if (op === "sumEq") {
      const total = natural(own(world.numbers, a));
      const terms = b.map(k => natural(own(world.numbers, k)));
      if (total === null || terms.includes(null)) return null;
      return total === terms.reduce((x, y) => x + y, 0n);
    }
    if (op === "fact") {
      const f = own(world.facts, a);
      return typeof f === "boolean" ? f : null;
    }
    if (op === "neg") {
      const f = guard(a, world);
      return f === null ? null : !f;
    }
    if (op === "both" || op === "either") {
      const decisive = op === "either", lhs = guard(a, world);
      if (lhs === decisive) return decisive;
      const rhs = guard(b, world);
      if (rhs === decisive) return decisive;
      return lhs === null || rhs === null ? null : !decisive;
    }
    if (quantities.has(op)) {
      const x = observation(world.book, a, own(world.numbers, a)), bound = natural(b);
      if (x === null || bound === null) return null;
      if (op === "atLeast") return x >= bound;
      return op === "atMost" ? x <= bound : x === bound;
    }
    if (fractions.has(op)) return fraction(g, world);
    throw new TypeError("Unrecognised rule condition");
  }

  function evaluate(rule, world = {}) {
    const checked = {facts: world.facts, numbers: world.numbers, book:rule.book};
    const test = guard(rule.trigger, checked);
    if (test === false) return "outside";
    if (test === null) return "unknown";
    const exception = guard(rule.exception, checked);
    return exception === null ? "unknown" : exception ? "excluded" : "engaged";
  }

  // Order observations by their first occurrence in the trigger, then exception.
  function inputs(rule) {
    const fields = new Map();
    function add(kind, key) {
      const id = kind + ":" + key;
      if (!fields.has(id)) fields.set(id, {kind, key});
    }
    function visit([op, a, b]) {
      if (op === "fact") add("facts", a);
      else if (op === "neg") visit(a);
      else if (op === "both" || op === "either") { visit(a); visit(b); }
      else if (quantities.has(op)) add("numbers", a);
      else if (op === "sumEq") for (const k of [a, ...b]) add("numbers", k);
      else if (fractions.has(op)) { add("numbers", a); add("numbers", b); }
    }
    visit(rule.trigger);
    visit(rule.exception);
    return [...fields.values()];
  }

  function provision(rule) {
    if (rule.book !== "Cap1") return String(rule.article);
    const label = rule.slug.split("-")[0];
    if (!/^\d+[a-z]*$/i.test(label)) throw new TypeError("Bad section label");
    return label.toUpperCase();
  }

  function source(rule, lang, articleIndex) {
    if (rule.book === "BL") {
      const chapter = articleIndex[rule.article - 1]?.chapter;
      if (!Number.isInteger(chapter) || chapter < 1 || chapter > 9) throw new TypeError("Missing chapter");
      return "https://www.basiclaw.gov.hk/" + (lang === "tc" ? "tc" : "en") + "/basiclaw/chapter" + chapter + ".html";
    }
    if (/^AnnexI{1,3}$/.test(rule.book)) {
      return "https://www.basiclaw.gov.hk/" + (lang === "tc" ? "tc" : "en") +
        "/basiclaw/annex" + rule.book.slice(5).length + ".html";
    }
    const cap = rule.book === "BOR" ? "383" : rule.book.slice(3);
    if (!/^\d+[A-Z]*$/.test(cap)) throw new TypeError("Unknown instrument");
    const section = rule.book === "BOR" ? "8" : provision(rule);
    return "https://www.elegislation.gov.hk/hk/cap" + cap + "/s" + encodeURIComponent(section);
  }

  function address(lang, rule) {
    return "#" + [lang, rule.book, provision(rule), rule.slug].map(encodeURIComponent).join("/");
  }

  function selection(rules, hash) {
    let parts = [];
    try { parts = hash.slice(1).split("/").map(decodeURIComponent); } catch { /* fallback */ }
    const [locale, book, section, slug] = parts;
    const lang = locale === "tc" ? "tc" : "en";
    const group = rules.filter(r => r.book === book);
    const local = group.filter(r => provision(r) === section?.toUpperCase());
    const rule = local.find(r => r.slug === slug) || local[0] || group[0] ||
      rules.find(r => r.book === "BL" && r.article === 75 && r.slug === "quorum") || rules[0];
    return {lang, rule};
  }

  const samples = [
    { article:75, slug:"quorum", en:"45 of 90 present", tc:"90 人中 45 人出席",
      numbers:{allMembers:"90", membersPresent:"45"} },
    { article:44, slug:"qualifications", en:"Age 40, 20 years in HK", tc:"40 歲，在港居住 20 年",
      facts:{chineseCitizen:true, permanentResident:true, foreignRightOfAbode:false},
      numbers:{ageYears:"40", ordinaryHKYears:"20"} },
    { article:79, slug:"absence", en:"Absence with consent", tc:"獲主席同意缺席",
      facts:{presidentConsentedToAbsence:true}, numbers:{consecutiveMonthsAbsentFromMeetings:"3"} },
    { article:79, slug:"censure", en:"30 votes for censure", tc:"30 票贊成譴責",
      facts:{misbehaviour:true}, numbers:{allMembers:"90", membersPresent:"45", censureYes:"30"} }
  ];

  if (typeof module !== "undefined" && module.exports) {
    module.exports = {evaluate, guard, natural, observation, inputs, provision, source, selection, address, samples};
    return;
  }

  const el = id => document.getElementById(id);
  const rules = typeof HK_RULES === "undefined" ? [] : HK_RULES;
  const articles = globalThis.HKLAW?.articles;
  if (!Array.isArray(rules) || !rules.length || !articles?.length) {
    el("unavailable").hidden = false;
    return;
  }
  const instruments = {
    BL:["Basic Law", "《基本法》"],
    AnnexI:["Basic Law Annex I · Chief Executive", "《基本法》附件一 · 行政長官"],
    AnnexII:["Basic Law Annex II · Legislative Council", "《基本法》附件二 · 立法會"],
    AnnexIII:["Basic Law Annex III · National laws", "《基本法》附件三 · 全國性法律"],
    Cap1:["Cap. 1 · Interpretation and General Clauses", "第 1 章《釋義及通則條例》"],
    Cap383:["Cap. 383 · Bill of Rights Ordinance", "第 383 章《香港人權法案條例》"],
    BOR:["Bill of Rights · Cap. 383 s. 8", "《香港人權法案》 · 第 383 章第 8 條"],
    Cap622:["Cap. 622 · Company names", "第 622 章《公司條例》 · 公司名稱"]
  };
  const modes = {
    status:"地位", duty:"義務", power:"權力", prohibition:"禁止", right:"權利",
    principle:"原則", procedure:"程序", definition:"定義", objective:"目標"
  };
  const labels = {
    allMembers:["Total membership", "全體議員人數"],
    membersPresent:["Members present", "出席議員人數"],
    ecPresent:["Election Committee group present", "選舉委員會組別出席人數"],
    otherPresent:["Other group present", "另一組別出席人數"],
    ecYes:["Election Committee group votes in favour", "選舉委員會組別贊成票"],
    otherYes:["Other group votes in favour", "另一組別贊成票"],
    ecNominators:["Total Election Committee nominators", "選舉委員會提名總人數"],
    supportVotes:["Votes in favour", "贊成票"],
    ageYears:["Age in completed years", "已屆年齡（歲）"],
    ordinaryHKYears:["Continuous ordinary residence in Hong Kong, in years", "在香港連續通常居住的年期"],
    chineseCitizen:["Chinese citizen", "中國公民"],
    permanentResident:["Hong Kong permanent resident", "香港永久性居民"],
    foreignRightOfAbode:["Right of abode in a foreign country", "在外國有居留權"],
    consecutiveMonthsAbsentFromMeetings:["Consecutive months absent from meetings", "連續缺席會議的月數"],
    presidentConsentedToAbsence:["President consented to the absence", "獲立法會主席同意缺席"],
    validReasonForAbsence:["Valid reason for the absence", "有合理解釋"],
    censureYes:["Votes in favour of censure", "贊成譴責的票數"],
    misbehaviour:["Misbehaviour", "行為不檢"],
    breachOfOath:["Breach of oath", "違反誓言"],
    contraryIntention:["Contrary intention appears", "出現相反用意"],
    targetArticle:["Bill of Rights article", "《人權法案》條號"],
    targetParagraph:["Target paragraph", "所指款號"],
    eventDate:["Event date (YYYYMMDD)", "事件日期（YYYYMMDD）"],
    minuteOfDay:["Minute of day (Hong Kong, midnight = 0)", "香港時間，以午夜起計的分鐘數（0–1439）"],
    formerDirectionDate:["Date of the earlier direction (YYYYMMDD)", "舊指示日期（YYYYMMDD）"],
    validNameChangeSpecialResolutionPassed:["A valid special resolution to change the name passed", "已通過有效的更名特別決議"],
    ecPresent:["EC members present", "選委會界別出席人數"],
    otherPresent:["Other group present", "另一組出席人數"],
    ecYes:["EC group voting in favour", "選委會界別贊成票數"],
    otherYes:["Other group voting in favour", "另一組贊成票數"],
    differentBasicLawVotingRule:["A different Basic Law voting rule applies", "《基本法》另訂適用的表決規則"],
    individualMemberMotion:["Motion by an individual member", "議員個人提出的議案"],
    individualMemberBill:["Bill by an individual member", "議員個人提出的法案"],
    individualMemberAmendmentToGovernmentBill:["Member’s amendment to a government bill", "議員個人對政府法案提出的修正案"],
    government:["Government", "政府"],
    publicAuthority:["Public authority", "公共主管當局"],
    actingForGovernment:["Acting for the government", "代表政府行事"],
    actingForPublicAuthority:["Acting for a public authority", "代表公共主管當局行事"]
  };
  const guides = {
    "BL/75/quorum":["Meeting quorum", "會議法定人數",
      "Try 45 present out of 90, then reduce attendance to 44. A quorum can turn on one person.",
      "試填全體議員 90 人、出席 45 人，再將出席人數改為 44 人，看看一人之差如何影響法定人數。"],
    "BL/44/qualifications":["Chief Executive qualifications", "行政長官資格",
      "With the three status conditions met, compare 19 and 20 years of residence at age 40.",
      "假設三項身分條件均符合，年齡為 40 歲，比較在港連續通常居住 19 年及 20 年的結果。"],
    "BL/79/absence":["Absence from meetings", "缺席會議",
      "After three months of absence, try changing only the President’s consent. A valid reason is a second exception.",
      "假設連續缺席三個月，試改變主席有否同意缺席。合理解釋是另一項例外。"],
    "BL/79/censure":["Censure of a member", "譴責議員",
      "With 45 of 90 present, compare 29 and 30 votes for censure. The vote uses the number present.",
      "假設 90 名議員中有 45 人出席，比較 29 票及 30 票贊成譴責。這項表決按出席人數計算。"],
    "Cap1/2/2-application":["When Cap. 1 applies", "第 1 章的適用範圍",
      "Choose an Ordinance in force. Compare a known contrary intention with missing evidence of one.",
      "選擇現行條例，試比較確定有相反用意與尚未確定有否相反用意的結果。"],
    "Cap383/7/bound":["Who is bound?", "對誰具約束力？",
      "These observations concern the respondent. A single established category can resolve the condition.",
      "這些事實關乎被申索的一方。只要其中一類身分獲確認，便可判斷這項條件是否成立。"]
  };
  let lang, active, controls, refresh;
  const t = (en, tc) => lang === "tc" ? tc : en;
  const local = pair => t(...pair);
  const truth = f => f === null ? t("Unknown", "未知") : f ? t("True", "是") : t("False", "否");
  function words(s) {
    const spaced = s.replace(/-/g, " ").replace(/([A-Z]+)([A-Z][a-z])/g, "$1 $2")
      .replace(/([a-z0-9])([A-Z])/g, "$1 $2");
    return spaced.charAt(0).toUpperCase() + spaced.slice(1);
  }
  const label = key => own(labels, key) ? local(labels[key]) : words(key);
  const guide = r => own(guides, [r.book, provision(r), r.slug].join("/"));
  function title(r) {
    const special = guide(r);
    if (special) return local(special);
    return words(r.book === "Cap1" ? r.slug.slice(r.slug.indexOf("-") + 1) : r.slug);
  }
  function citation(r) {
    const n = provision(r);
    if (r.book === "AnnexIII") return t("Project index " + n, "本研究索引 " + n);
    if (r.book.startsWith("Annex")) return t("Paragraph " + n, "第 " + n + " 段");
    return t((r.book === "BL" || r.book === "BOR" ? "Article " : "Section ") + n, "第 " + n + " 條");
  }
  function optionText(r) {
    const topic = r.book === "BL" ? articles[r.article - 1]?.[lang] : "";
    return citation(r) + (topic ? " · " + topic : "");
  }
  function node(tag, text, cls) {
    const n = document.createElement(tag);
    if (text !== undefined) n.textContent = text;
    if (cls) n.className = cls;
    return n;
  }
  function options(select, items, value) {
    select.replaceChildren(...items.map(([key, text]) => {
      const option = node("option", text);
      option.value = key;
      return option;
    }));
    select.value = value;
  }
  function localize() {
    document.documentElement.lang = t("en", "zh-Hant");
    for (const n of document.querySelectorAll("[data-tc]")) {
      if (n.dataset.en === undefined) n.dataset.en = n.textContent;
      n.textContent = t(n.dataset.en, n.dataset.tc);
    }
    const page = name => "index.html#" + lang + "/" + name;
    el("home").href = page("findings");
    el("navigation").setAttribute("aria-label", t("Research tools", "研究工具"));
    for (const id of ["reader", "catalogue", "articles"]) {
      el(id).href = page(id === "reader" ? "findings" : id);
    }
    el("language").textContent = t("繁體中文", "English");
    el("language").lang = t("zh-Hant", "en");
    el("language").href = address(t("tc", "en"), active);
    el("current").href = el("permalink").href = address(lang, active);
    el("count").textContent = rules.length.toLocaleString("en") + t(" readings", " 項規則");
    document.title = title(active) + " · " + citation(active) + t(" · Rule explorer", " · 規則試算");
  }
  function picker() {
    const books = Object.keys(instruments).filter(book => rules.some(r => r.book === book));
    const group = rules.filter(r => r.book === active.book);
    const sections = new Map(group.map(r => [provision(r), optionText(r)]));
    const choices = group.filter(r => provision(r) === provision(active));
    options(el("book"), books.map(b => [b, local(instruments[b])]), active.book);
    options(el("provision"), [...sections].sort(([a],[b]) => a.localeCompare(b, "en", {numeric:true})), provision(active));
    options(el("reading"), choices.map((r, i) => [r.slug, (i + 1) + " · " + title(r)]), active.slug);
    el("citation").textContent = local(instruments[active.book]) + " / " + citation(active);
    el("mode").textContent = t(words(active.mode), modes[active.mode]);
    el("title").textContent = title(active);
    el("actor").textContent = active.actor;
    el("action").textContent = active.action;
    el("official").href = source(active, lang, articles);
    el("official").textContent = active.book === "BL" ? t("Official chapter ↗", "官方章節 ↗")
      : active.book === "BOR" ? t("Official s. 8 ↗", "官方第 8 條 ↗") : t("Official section ↗", "官方條文 ↗");
    const related = el("related");
    if (active.book === "BL") {
      related.href = "index.html#" + lang + "/articles/" + active.article;
      related.textContent = t("Article references", "條文引用");
    } else if (active.book.startsWith("Annex")) {
      el("official").textContent = t("English translation ↗", "官方中文附件 ↗");
      related.href = source(active, t("tc", "en"), articles);
      related.textContent = t("Chinese text ↗", "英文參考譯本 ↗");
    } else {
      const cap = active.book === "BOR" ? "383" : active.book.slice(3);
      related.href = "https://www.elegislation.gov.hk/hk/cap" + cap + t("!en", "!zh-Hant-HK");
      related.textContent = t("Full ordinance ↗", "條例全文 ↗");
    }
    el("caution").textContent = active.mode === "prohibition" ?
      t("An engaged prohibition restricts the described conduct.", "若結果為成立，便表示該行為受禁止。") :
      t("This tests one reading. Other provisions and evidence can affect the legal position.",
        "試算只檢視一項規則，其他條文及證據均可能影響法律結論。");
  }

  function field(spec, index, initial) {
    const {key, kind} = spec, numeric = kind === "numbers";
    const row = node("div", undefined, "fact-row");
    const input = node(numeric ? "input" : "select");
    input.id = "fact-" + index;
    const text = node("label", label(key));
    text.htmlFor = input.id;
    const code = node("code", key);
    code.lang = "en";
    text.append(code);
    const value = own(initial[kind], key);
    row.append(text, input);
    const error = node("span", t("Use digits 0–9 only, or leave the field empty.", "請只輸入數字 0 至 9，或留空。"), "fact-error");
    if (key.endsWith("Date")) {
      error.textContent = active.book === "AnnexIII" && key === "eventDate" ?
        t("Use a valid date through 20261212 (YYYYMMDD).", "請填有效日期（YYYYMMDD），最遲為 20261212。") :
        t("Use a valid date (YYYYMMDD).", "請填有效日期（YYYYMMDD）。");
    } else if (key === "minuteOfDay") {
      error.textContent = t("Use a minute from 0 to 1439.", "請填 0 至 1439 之間的分鐘數。");
    }
    if (numeric) {
      input.type = "text";
      input.inputMode = "numeric";
      input.pattern = "[0-9]*";
      input.placeholder = truth(null);
      input.autocomplete = "off";
      input.value = value === null ? "" : String(value);
      error.id = input.id + "-error";
      error.hidden = true;
      input.setAttribute("aria-describedby", error.id);
      row.append(error);
    } else {
      options(input, [["", truth(null)], ["true", truth(true)], ["false", truth(false)]],
        typeof value === "boolean" ? String(value) : "");
    }
    input.addEventListener(numeric ? "input" : "change", update);
    controls.push({input, error, ...spec});
    return row;
  }
  function observations() {
    const w = {facts:Object.create(null), numbers:Object.create(null), book:active.book};
    for (const {key, kind, input} of controls) {
      if (input.value !== "") w[kind][key] = kind === "facts" ? input.value === "true" : input.value;
    }
    return w;
  }

  function flag(g) {
    const result = node("span", undefined, "flag");
    refresh.push(w => {
      const v = guard(g, w);
      result.textContent = truth(v);
      result.dataset.flag = String(v);
    });
    return result;
  }
  // Lean's all/any fold adds a trailing identity. Omit only that identity
  // from the presentation. Evaluation always uses the original tree.
  function children([op, a, b]) {
    if (op === "neg") return [a];
    if (op !== "both" && op !== "either") return [];
    const tail = b[0] === op ? children(b) :
      b[0] === (op === "both" ? "yes" : "no") ? [] : [b];
    return [a, ...tail];
  }
  function predicate([op, a, b, p, q]) {
    switch (op) {
      case "yes": return t("Always", "恆為真");
      case "no": return t("Never", "恆為假");
      case "fact": return label(a);
      case "neg": return t("Negation of", "以下條件不成立");
      case "both": return t("All of", "全部符合");
      case "either": return t("Any of", "其中一項符合");
      case "atLeast": return label(a) + " ≥ " + b;
      case "atMost": return label(a) + " ≤ " + b;
      case "equalTo": return label(a) + " = " + b;
      case "sumEq": return label(a) + " = " + b.map(label).join(" + ");
      default: return label(a) + " / " + label(b) +
        (op === "majority" ? " > 1/2" : (op === "share" ? " ≥ " : " ≤ ") + p + "/" + q);
    }
  }
  function check(g) {
    const li = node("li"), group = children(g);
    const line = node("div", undefined, group.length ? "check-line group" : "check-line");
    line.append(node("span", predicate(g)), flag(g));
    li.append(line);
    if (fractions.has(g[0])) {
      const math = node("p", undefined, "math-note");
      refresh.push(w => {
        const x = natural(own(w.numbers, g[1])), y = natural(own(w.numbers, g[2]));
        const invalid = y === 0n || (x !== null && y !== null && x > y);
        math.className = invalid ? "math-note error" : "math-note";
        math.textContent = invalid ?
          t("The total must exceed zero and include the count.", "總數必須大於零，且不可少於分子。") :
          x === null || y === null ? "" : String(x) + " / " + String(y);
        math.hidden = !math.textContent;
      });
      li.append(math);
    }
    if (group.length) {
      const list = node("ul", undefined, "checks");
      list.append(...group.map(check));
      li.append(list);
    }
    return li;
  }
  function condition(name, g) {
    const section = node("section", undefined, "condition");
    const header = node("div", undefined, "row");
    header.append(node("h3", name), flag(g));
    section.append(header);
    if (g[0] === "yes" || g[0] === "no") {
      section.append(node("p", g[0] === "yes" ?
        t("Always true in this reading.", "這項規則的此條件恆為真。") :
        t("Always false in this reading.", "這項規則的此條件恆為假。"), "hint"));
    } else {
      const list = node("ul", undefined, "checks");
      list.append(check(g));
      section.append(list);
    }
    return section;
  }

  function update() {
    const w = observations();
    let filled = 0;
    for (const {key, kind, input, error} of controls) {
      const invalid = kind === "numbers" && input.value !== "" && observation(active.book,key,input.value) === null;
      if (kind === "numbers") {
        error.hidden = !invalid;
        input.setAttribute("aria-invalid", String(invalid));
      } else input.dataset.flag = input.value;
      if (input.value !== "" && !invalid) filled++;
    }
    el("progress").textContent = controls.length ? filled + " / " + controls.length +
      t(" inputs supplied", " 項已填寫") : "";
    for (const render of refresh) render(w);
    const outcome = evaluate(active, w);
    const names = {
      engaged:["Reading applies", "規則成立"],
      outside:["Trigger not met", "未符合適用條件"],
      excluded:["Exception applies", "例外適用"],
      unknown:["More facts needed", "資料不足"]
    };
    const reasons = {
      engaged:["The trigger is true and the exception is false.", "適用條件成立，而例外條件不成立。"],
      outside:["The trigger is false. The exception cannot change the result.", "適用條件不成立，例外條件不會改變結果。"],
      excluded:["The trigger is true, but an exception prevents this reading from applying.", "適用條件成立，但符合例外，故此項規則不適用。"],
      unknown:guard(active.trigger, w) === null ?
        ["The trigger is unresolved. Check the conditions marked unknown.", "適用條件未明，請查核標為未知的項目。"] :
        ["The trigger is true. The exception is still unresolved.", "適用條件成立，尚須查核例外條件。"]
    };
    el("verdict").dataset.outcome = outcome;
    el("outcome").textContent = outcome;
    el("result-title").textContent = local(names[outcome]);
    el("explanation").textContent = local(reasons[outcome]);
  }

  function show(rule, language, initial = {}) {
    active = rule;
    lang = language;
    controls = [];
    refresh = [];
    localize();
    picker();
    const specs = inputs(rule);
    el("fields").replaceChildren(...specs.map((s, i) => field(s, i, initial)));
    el("reset").disabled = !controls.length;
    el("instructions").textContent = controls.length ?
      t("Leave missing facts unknown.", "未能確定的事實請保留「未知」。") +
        (specs.some(s=>s.kind==="numbers") ? t(" Use whole numbers from zero upwards.", "數值請輸入零或正整數。") : "") :
      t("No facts are required for this reading.", "這項規則無須輸入事實。");
    const tip = guide(rule);
    el("experiment").hidden = !tip;
    el("experiment").textContent = tip ? t(tip[2], tip[3]) : "";
    el("conditions").replaceChildren(condition(t("Trigger", "適用條件"), rule.trigger),
      condition(t("Exception", "例外條件"), rule.exception));
    for (const {button, example} of exampleButtons) {
      const ref = node("b", t("Art. ", "第 ") + example.article + t("", " 條"));
      button.replaceChildren(ref, node("span", example[lang]));
    }
    update();
  }
  function navigate(rule, initial) {
    show(rule, lang, initial);
    const next = address(lang, active);
    if (location.hash !== next) location.hash = next;
  }
  const exampleButtons = [];
  for (const example of samples) {
    const rule = rules.find(r => r.book === "BL" && r.article === example.article && r.slug === example.slug);
    if (!rule) continue;
    const button = node("button");
    button.type = "button";
    button.addEventListener("click", () => { navigate(rule, example); el("title").focus(); });
    el("examples").append(button);
    exampleButtons.push({button, example});
  }
  el("book").addEventListener("change", () => navigate(rules.find(r => r.book === el("book").value)));
  el("provision").addEventListener("change", () => navigate(rules.find(r =>
    r.book === active.book && provision(r) === el("provision").value)));
  el("reading").addEventListener("change", () => navigate(rules.find(r =>
    r.book === active.book && provision(r) === provision(active) && r.slug === el("reading").value)));
  el("reset").addEventListener("click", () => {
    for (const c of controls) c.input.value = "";
    update();
    controls[0]?.input.focus();
  });
  for (const [link, target] of [["skip", "content"], ["jump", "result-title"],
    ["jump-first", "result-title"], ["back", "title"]]) {
    el(link).addEventListener("click", event => { event.preventDefault(); el(target).focus(); });
  }
  function route() {
    const next = selection(rules, location.hash);
    if (next.rule === active && next.lang === lang) return;
    const saved = next.rule === active ? observations() : {};
    show(next.rule, next.lang, saved);
  }
  globalThis.addEventListener("hashchange", route);
  route();
  el("explorer").hidden = false;
})();
