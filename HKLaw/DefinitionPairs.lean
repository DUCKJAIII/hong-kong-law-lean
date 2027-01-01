import HKLaw.DefinitionChecks

/-!
# Reciprocal bilingual definition pairs · 釋義互相提述詞語表

Embeds all 296 direct reciprocal definition-pair rows from
`results/definition-pairs.tsv` produced by the offline screening scan described
in `docs/DEFINITION-SCAN.md` (HKeL release generated 7 December 2026).

These rows record reciprocal word occurrences inside aligned bilingual
definition lists. They do **not** determine drafting defects, contradictions,
translation quality, exclusions, or legal effect. For example, Cap. 1112A
r. 3(1) defines "ashes" via "human remains" while "human remains" expressly
excludes "ashes"; both directions appear after the definition marker in both
languages (`bothAfterMarker = true`).
-/

namespace HKLaw.DefinitionPairs

/-- Scope cue matched identically across English and Traditional Chinese
definition list lead-ins (e.g. *In this Ordinance* / 「在本條例中」).

Enumerates the 7 scope cues observed in `results/definition-pairs.tsv` out of
the 11 distinct Traditional Chinese scope cues scanned by
`scripts/definition_scan.py` (which also scans `order`/`命令`, `notice`/`公告`,
`subdivision`/`次分部`, and `subsection`/`款`). -/
inductive ScopeKind where
  | ordinance
  | regulation
  | rules
  | part
  | section
  | division
  | bylaws
  deriving Repr, DecidableEq, BEq

/-- Traditional Chinese scope word matching `results/definition-pairs.tsv`. -/
def ScopeKind.toChinese : ScopeKind → String
  | .ordinance  => "條例"
  | .regulation => "規例"
  | .rules      => "規則"
  | .part       => "部"
  | .section    => "條"
  | .division   => "分部"
  | .bylaws     => "附例"

/-- Inverse parser for Traditional Chinese scope labels in the TSV. -/
def ScopeKind.ofChinese? : String → Option ScopeKind
  | "條例" => some .ordinance
  | "規例" => some .regulation
  | "規則" => some .rules
  | "部"       => some .part
  | "條"       => some .section
  | "分部" => some .division
  | "附例" => some .bylaws
  | _              => none

/-- All seven scope kinds present in `results/definition-pairs.tsv`. -/
def allScopes : List ScopeKind :=
  [.ordinance, .regulation, .rules, .part, .section, .division, .bylaws]

/-- One direct reciprocal bilingual definition pair from `results/definition-pairs.tsv`. -/
structure DefinitionPair where
  chapter : String
  version : String
  unit : String
  scope : ScopeKind
  termA : String
  termAZh : String
  termB : String
  termBZh : String
  bothAfterMarker : Bool
  deriving Repr, DecidableEq, BEq

/-- Primary key uniquely identifying a pair row within a chapter unit. -/
def DefinitionPair.key (p : DefinitionPair) : String × String × String × String :=
  (p.chapter, p.unit, p.termA, p.termB)

/-- Headwords of a pair in `(English, Traditional Chinese)` tuple form
matching `HKLaw.DefinitionChecks`. -/
def DefinitionPair.headwords (p : DefinitionPair) : List (String × String) :=
  [(p.termA, p.termAZh), (p.termB, p.termBZh)]

/-- All 296 reciprocal definition pairs in exact `results/definition-pairs.tsv` order. -/
def pairs : List DefinitionPair := [
  ⟨"102", "2024-06-16T00:00:00", "s2", .ordinance, "connexion to the main", "總水管接駁裝配", "fire service", "消防供水系統", true⟩,
  ⟨"102", "2024-06-16T00:00:00", "s2", .ordinance, "connexion to the main", "總水管接駁裝配", "inside service", "內部供水系統", true⟩,
  ⟨"102", "2024-06-16T00:00:00", "s2", .ordinance, "connexion to the main", "總水管接駁裝配", "main", "總水管", true⟩,
  ⟨"102", "2024-06-16T00:00:00", "s2", .ordinance, "fire service", "消防供水系統", "premises", "處所", true⟩,
  ⟨"102", "2024-06-16T00:00:00", "s2", .ordinance, "inside service", "內部供水系統", "premises", "處所", true⟩,
  ⟨"106", "2024-10-01T00:00:00", "s2_1", .ordinance, "telecommunications installation", "電訊裝置", "telecommunications system", "電訊系統", true⟩,
  ⟨"1066", "2022-10-06T00:00:00", "s2", .ordinance, "constitution", "章程", "executive committee", "執行委員會", true⟩,
  ⟨"1068", "2022-09-15T00:00:00", "s2", .ordinance, "board of directors", "董事局", "constitution", "章程", true⟩,
  ⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "ashes", "骨灰", "human remains", "人類遺骸", true⟩,
  ⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "exhumable lot", "須起回骨殖墓地", "grave space", "墳墓用地", true⟩,
  ⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "grave space", "墳墓用地", "ordinary lot", "普通墓地", true⟩,
  ⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "grave space", "墳墓用地", "subscriber lot", "值理墓地", true⟩,
  ⟨"113A", "2022-12-15T00:00:00", "s2", .bylaws, "hospital", "醫院", "public hospital", "公營醫院", true⟩,
  ⟨"1143", "2023-11-30T00:00:00", "s2", .ordinance, "assembly", "總會", "constitution", "章程", true⟩,
  ⟨"1154", "2023-11-30T00:00:00", "s2_1", .ordinance, "excluded property", "除外財產", "undertaking", "業務", true⟩,
  ⟨"1156", "2022-11-10T00:00:00", "s2", .ordinance, "corporation", "公司", "kadoorie farm and botanic garden", "嘉道理農場暨植物園", true⟩,
  ⟨"1157", "2023-01-19T00:00:00", "s2", .ordinance, "constitution and canons", "憲章及規例", "province", "敎省", true⟩,
  ⟨"1159", "2023-01-19T00:00:00", "s2", .ordinance, "constitution and canons", "憲章及規例", "province", "敎省", true⟩,
  ⟨"1160", "2021-07-29T00:00:00", "s2_1", .ordinance, "appointed day", "指定日期", "mitsubishi bank", "三菱銀行", true⟩,
  ⟨"1169", "2021-07-29T00:00:00", "s2_1", .ordinance, "appointed day", "指定日期", "corporate business bank", "實業商務銀行", true⟩,
  ⟨"117", "2026-11-16T00:00:00", "s19_16", .section, "specified payment", "指明付款", "stock borrowing and lending agreement", "證券借用及借出協議", true⟩,
  ⟨"117", "2026-11-16T00:00:00", "s19_16", .section, "stock return", "證券交還", "transaction", "交易", false⟩,
  ⟨"117", "2026-11-16T00:00:00", "s2_1", .ordinance, "loan capital", "借貸資本", "stock", "證券", true⟩,
  ⟨"117", "2026-11-16T00:00:00", "s5AAB_9", .section, "purchase", "購買", "sale", "售賣", true⟩,
  ⟨"1177", "2020-10-08T00:00:00", "s2_1", .ordinance, "corporate banking business", "公司銀行業務", "retail banking business", "零售銀行業務", true⟩,
  ⟨"1177", "2020-10-08T00:00:00", "s2_1", .ordinance, "private banking business", "私人銀行業務", "retail banking business", "零售銀行業務", true⟩,
  ⟨"118", "2026-09-17T00:00:00", "s2", .ordinance, "demised", "批租", "lease", "租契", true⟩,
  ⟨"123", "2026-03-01T00:00:00", "s2_1", .ordinance, "composite building", "綜合用途建築物", "domestic", "住用", false⟩,
  ⟨"123", "2026-03-01T00:00:00", "s2_1", .ordinance, "composite building", "綜合用途建築物", "non-domestic", "非住用", false⟩,
  ⟨"123", "2026-03-01T00:00:00", "s53E", .part, "amending ordinance", "修訂條例", "relevant date", "有關日期", false⟩,
  ⟨"123F", "2026-09-17T00:00:00", "s2_1", .regulation, "floor", "樓面", "storey", "樓層", true⟩,
  ⟨"123L", "2021-05-13T00:00:00", "s2", .regulation, "hearing", "聆訊", "preliminary hearing", "初步聆訊", true⟩,
  ⟨"125", "2025-05-22T00:00:00", "s2", .ordinance, "owner", "擁有人", "relevant interest", "有關權益", true⟩,
  ⟨"126", "2019-12-12T00:00:00", "s2", .ordinance, "owner", "擁有人", "relevant interest", "有關權益", true⟩,
  ⟨"132AC", "2014-04-10T00:00:00", "s3", .regulation, "full licence", "正式牌照", "licence", "牌照", true⟩,
  ⟨"132AC", "2014-04-10T00:00:00", "s3", .regulation, "licence", "牌照", "provisional licence", "暫准牌照", true⟩,
  ⟨"132AF", "2023-12-01T00:00:00", "s2", .regulation, "condensed milk", "煉奶", "milk", "奶類", true⟩,
  ⟨"132AF", "2023-12-01T00:00:00", "s2", .regulation, "dried milk", "奶粉", "milk", "奶類", true⟩,
  ⟨"132AF", "2023-12-01T00:00:00", "s2", .regulation, "milk", "奶類", "milk beverage", "奶類飲品", true⟩,
  ⟨"132AF", "2023-12-01T00:00:00", "s2", .regulation, "milk", "奶類", "reconstituted milk", "再造奶", true⟩,
  ⟨"132AI", "2018-09-20T00:00:00", "s2", .regulation, "deputy", "替手", "hawker", "小販", true⟩,
  ⟨"132AK", "2022-02-17T00:00:00", "s2", .regulation, "fresh", "新鮮", "game", "野味", true⟩,
  ⟨"132AK", "2022-02-17T00:00:00", "s2", .regulation, "fresh", "新鮮", "meat", "肉類", true⟩,
  ⟨"132AK", "2022-02-17T00:00:00", "s2", .regulation, "fresh", "新鮮", "poultry", "家禽", true⟩,
  ⟨"132AQ", "2022-07-01T00:00:00", "s3", .regulation, "full licence", "正式牌照", "licence", "牌照", true⟩,
  ⟨"132AQ", "2022-07-01T00:00:00", "s3", .regulation, "licence", "牌照", "provisional licence", "暫准牌照", true⟩,
  ⟨"132AQ", "2022-07-01T00:00:00", "s3", .regulation, "heat-treatment", "熱處理", "processing", "加工處理", true⟩,
  ⟨"132W", "2026-09-17T00:00:00", "s2_1", .regulation, "catering establishment", "飲食供應機構", "ultimate consumer", "最後消費者", true⟩,
  ⟨"132W", "2026-09-17T00:00:00", "s2_1", .regulation, "nutrient comparative claim", "營養素比較聲稱", "nutrition claim", "營養聲稱", true⟩,
  ⟨"132W", "2026-09-17T00:00:00", "s2_1", .regulation, "nutrient content claim", "營養素含量聲稱", "nutrition claim", "營養聲稱", true⟩,
  ⟨"132W", "2026-09-17T00:00:00", "s2_1", .regulation, "nutrient function claim", "營養素功能聲稱", "nutrition claim", "營養聲稱", true⟩,
  ⟨"134", "2026-11-27T00:00:00", "s2_1", .ordinance, "opium", "鴉片", "opium dross", "鴉片煙渣", true⟩,
  ⟨"134", "2026-11-27T00:00:00", "s2_1", .ordinance, "opium", "鴉片", "prepared opium", "熟鴉片", true⟩,
  ⟨"134", "2026-11-27T00:00:00", "s2_1", .ordinance, "opium", "鴉片", "raw opium", "生鴉片", true⟩,
  ⟨"139B", "2018-02-01T00:00:00", "s2", .regulation, "animal trader licence", "動物售賣商牌照", "licence", "牌照", true⟩,
  ⟨"155", "2026-09-17T00:00:00", "s2_1", .ordinance, "dealing service", "交易服務", "money broker", "貨幣經紀", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s227_1", .part, "originator", "發起人", "underlying exposures", "組成項目", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s227_1", .part, "re-securitization transaction", "再證券化交易", "underlying exposures", "組成項目", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s227_1", .part, "securitization transaction", "證券化交易", "underlying exposures", "組成項目", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s2_1", .rules, "basel framework", "巴塞爾框架", "current basel framework", "現行巴塞爾框架", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s2_1", .rules, "credit protection", "信用保障", "securitization exposure", "證券化類別風險承擔", true⟩,
  ⟨"155L", "2026-01-01T00:00:00", "s2_1", .rules, "foreign public sector entity", "非本地公營單位", "public sector entity", "公營單位", true⟩,
  ⟨"155Q", "2025-05-23T00:00:00", "s39", .division, "margin lending transaction", "保證金借出交易", "secured lending transaction", "有抵押借出交易", true⟩,
  ⟨"155Q", "2025-05-23T00:00:00", "s39", .division, "small business customer", "小型企業客户", "total aggregated funding", "整體借款總額", false⟩,
  ⟨"159A", "2022-10-01T00:00:00", "s2", .rules, "firm", "律師行", "solicitor", "律師", true⟩,
  ⟨"159F", "2022-10-01T00:00:00", "s2", .rules, "firm", "律師行", "solicitor", "律師", true⟩,
  ⟨"159M", "2022-10-01T00:00:00", "s2", .rules, "indemnified", "獲彌償保障者", "practice", "執業業務", true⟩,
  ⟨"159M", "2022-10-01T00:00:00", "s2", .rules, "former solicitor", "前律師", "indemnity", "彌償", true⟩,
  ⟨"161F", "2018-09-20T00:00:00", "s2_1", .regulation, "by-election", "補選", "election", "選舉", true⟩,
  ⟨"161F", "2018-09-20T00:00:00", "s2_1", .regulation, "election", "選舉", "ordinary election", "一般選舉", true⟩,
  ⟨"161F", "2018-09-20T00:00:00", "s2_1", .regulation, "ordinary election", "一般選舉", "term of office", "任期", true⟩,
  ⟨"177", "2018-04-26T00:00:00", "s1A_1", .ordinance, "identity card", "身分證", "permanent identity card", "永久性居民身分證", true⟩,
  ⟨"20", "2021-11-04T00:00:00", "s2", .ordinance, "bill of sale", "賣據", "personal chattels", "非土地實產", true⟩,
  ⟨"200A", "2012-08-02T00:00:00", "s2", .regulation, "ship", "船舶", "vessel", "船隻", true⟩,
  ⟨"234", "2019-12-12T00:00:00", "s2", .ordinance, "chief officer", "總懲教主任", "senior officer", "高級人員", true⟩,
  ⟨"234", "2019-12-12T00:00:00", "s2", .ordinance, "senior officer", "高級人員", "superintendent", "監督", true⟩,
  ⟨"238", "2025-07-25T00:00:00", "s2_1", .ordinance, "licence", "牌照", "licence for possession", "管有權牌照", true⟩,
  ⟨"25", "2025-03-28T00:00:00", "s2", .ordinance, "authorized officer", "獲授權人員", "conciliation", "調停", true⟩,
  ⟨"25", "2025-03-28T00:00:00", "s2", .ordinance, "claimant", "申索人", "defendant", "被告人", true⟩,
  ⟨"25", "2025-03-28T00:00:00", "s2", .ordinance, "claimant", "申索人", "representative claim", "代表申索", true⟩,
  ⟨"25", "2025-03-28T00:00:00", "s2", .ordinance, "contract of employment", "僱傭合約", "employee", "僱員", true⟩,
  ⟨"254", "2023-03-02T00:00:00", "s2_1", .ordinance, "duty", "職責", "training", "訓練", true⟩,
  ⟨"254", "2023-03-02T00:00:00", "s2_1", .ordinance, "duty", "職責", "voluntary duty", "志願職責", true⟩,
  ⟨"272", "2025-08-24T00:00:00", "s2", .ordinance, "authorized insurer", "獲授權保險人", "insurer", "保險人", true⟩,
  ⟨"272A", "2025-08-24T00:00:00", "s14", .part, "motor vehicle", "汽車", "visitor", "到港人士", true⟩,
  ⟨"281", "2025-08-24T00:00:00", "s2", .ordinance, "junk", "中式帆船", "vessel", "船隻", true⟩,
  ⟨"282", "2026-05-14T00:00:00", "s3_1", .ordinance, "compensation", "補償", "interim payment", "臨時付款", true⟩,
  ⟨"283", "2026-03-31T00:00:00", "s2", .ordinance, "owner", "擁有人", "registered mortgagee", "註冊承按人", true⟩,
  ⟨"295G", "2026-08-03T00:00:00", "s3", .part, "mode a licence", "甲類牌照", "store and use licence", "貯存暨使用牌照", true⟩,
  ⟨"295G", "2026-08-03T00:00:00", "s3", .part, "mode b licence", "乙類牌照", "store and use licence", "貯存暨使用牌照", true⟩,
  ⟨"311R", "2023-03-30T00:00:00", "s2_1", .regulation, "notifiable work", "應呈報工程", "regulatory work", "規管工程", true⟩,
  ⟨"311W", "2022-03-17T00:00:00", "s2", .regulation, "aerosol coating", "噴霧塗料", "coating", "塗料", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "agent", "代理人", "owner", "擁有人", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "aid to navigation", "助航設備", "beacon", "航標", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "aid to navigation", "助航設備", "buoy", "浮標", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "beacon", "航標", "buoy", "浮標", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "beacon", "航標", "lighthouse", "燈塔", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "buoy", "浮標", "lighthouse", "燈塔", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "dead ship", "廢船", "laid-up vessel", "閑置船隻", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "junk", "中式帆船", "vessel", "船隻", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "marine construction", "海上建造工程", "works", "工程", true⟩,
  ⟨"313", "2025-08-24T00:00:00", "s2", .ordinance, "repairs", "修理", "works", "工程", true⟩,
  ⟨"313A", "2026-11-27T00:00:00", "s3", .part, "seaward limits of the vessel traffic service coverage", "船隻航行監察服務範圍的朝海界限", "vessel traffic service", "船隻航行監察服務", true⟩,
  ⟨"318", "2025-07-11T00:00:00", "s2", .ordinance, "clothing item", "成衣製品", "manufactured", "製造", false⟩,
  ⟨"330", "2023-12-22T00:00:00", "s2_1", .ordinance, "locally assembled vehicle", "本地裝配汽車", "specified additions", "指明附加物", true⟩,
  ⟨"332", "2026-01-05T00:00:00", "s2", .ordinance, "branch", "分會", "funds", "經費", false⟩,
  ⟨"332", "2026-01-05T00:00:00", "s2", .ordinance, "funds", "經費", "welfare fund", "福利經費", true⟩,
  ⟨"337", "2020-10-08T00:00:00", "s2_1", .ordinance, "protected building", "受保障建築物", "the relevant date", "有關日期", false⟩,
  ⟨"338", "2025-03-28T00:00:00", "s2", .ordinance, "claim", "申索", "claimant", "申索人", true⟩,
  ⟨"338", "2025-03-28T00:00:00", "s2", .ordinance, "claim", "申索", "defendant", "被告人", true⟩,
  ⟨"338", "2025-03-28T00:00:00", "s2", .ordinance, "claimant", "申索人", "defendant", "被告人", true⟩,
  ⟨"338", "2025-03-28T00:00:00", "s2", .ordinance, "claimant", "申索人", "representative claim", "代表申索", true⟩,
  ⟨"344", "2025-07-13T00:00:00", "s2_1", .ordinance, "owner", "業主", "registered mortgagee", "已登記承按人", true⟩,
  ⟨"344", "2025-07-13T00:00:00", "s2_1", .ordinance, "owner", "業主", "share", "份數", true⟩,
  ⟨"348", "2025-01-01T00:00:00", "s2_1", .ordinance, "accommodation", "住房", "hotel", "酒店", true⟩,
  ⟨"354", "2026-08-03T00:00:00", "s2_1", .ordinance, "animal waste", "動物廢物", "waste", "廢物", true⟩,
  ⟨"354", "2026-08-03T00:00:00", "s2_1", .ordinance, "clinical waste", "醫療廢物", "waste", "廢物", true⟩,
  ⟨"354", "2026-08-03T00:00:00", "s2_1", .ordinance, "household waste", "住戶廢物", "waste", "廢物", true⟩,
  ⟨"354", "2026-08-03T00:00:00", "s2_1", .ordinance, "trade waste", "行業廢物", "waste", "廢物", true⟩,
  ⟨"354", "2026-08-03T00:00:00", "s2_1", .ordinance, "livestock keeper", "禽畜飼養人", "livestock premises", "禽畜飼養場", true⟩,
  ⟨"354A", "2021-07-15T00:00:00", "s2", .regulation, "liquid livestock waste", "液體禽畜廢物", "solid livestock waste", "固體禽畜廢物", true⟩,
  ⟨"362", "2026-08-24T00:00:00", "s2_1", .ordinance, "commercial practice", "營業行為", "trader", "商戶", true⟩,
  ⟨"369AL", "2022-06-30T00:00:00", "s1_2", .regulation, "bulkhead deck", "艙壁甲板", "watertight", "水密", true⟩,
  ⟨"369AL", "2022-06-30T00:00:00", "s1_2", .regulation, "floodable length", "可浸長度", "margin line", "限界線", true⟩,
  ⟨"369AM", "2025-08-24T00:00:00", "s1_2", .regulation, "alteration", "改動", "constructed", "建造", false⟩,
  ⟨"369AM", "2025-08-24T00:00:00", "s1_2", .regulation, "bulkhead deck", "艙壁甲板", "watertight", "水密", true⟩,
  ⟨"369AM", "2025-08-24T00:00:00", "s1_2", .regulation, "emergency source of electrical power", "應急電源", "emergency switchboard", "應急配電板", true⟩,
  ⟨"369AM", "2025-08-24T00:00:00", "s1_2", .regulation, "main source of electrical power", "主電源", "main switchboard", "主配電板", true⟩,
  ⟨"369AX", "2024-06-20T00:00:00", "s1", .regulation, "chemical tanker", "化學品液貨船", "oil tanker", "油輪", true⟩,
  ⟨"369BD", "2026-01-01T00:00:00", "s2_1", .regulation, "alteration", "改動", "constructed", "建造", false⟩,
  ⟨"369R", "2024-08-18T00:00:00", "s1_2", .regulation, "alteration", "改動", "constructed", "建造", false⟩,
  ⟨"369S", "2024-08-18T00:00:00", "s1_2", .regulation, "alteration", "改動", "constructed", "建造", false⟩,
  ⟨"369S", "2024-08-18T00:00:00", "s1_2", .regulation, "emergency source of electrical power", "應急電源", "emergency switchboard", "應急配電板", true⟩,
  ⟨"369S", "2024-08-18T00:00:00", "s1_2", .regulation, "main source of electrical power", "主電源", "main switchboard", "主配電板", true⟩,
  ⟨"369Y", "2022-11-01T00:00:00", "s1_3", .regulation, "alteration", "改動", "constructed", "建造", false⟩,
  ⟨"372", "2024-08-18T00:00:00", "s2_1", .ordinance, "north-west transit service area", "西北鐵路服務範圍", "plan", "圖則", false⟩,
  ⟨"374", "2026-08-03T00:00:00", "s2", .ordinance, "display ticket", "泊車票", "pay and display machine", "憑票泊車機", true⟩,
  ⟨"374", "2026-08-03T00:00:00", "s2", .ordinance, "parking meter", "停車收費錶", "space sensor", "車位感應器", true⟩,
  ⟨"374", "2026-08-03T00:00:00", "s2", .ordinance, "pay and display machine", "憑票泊車機", "space sensor", "車位感應器", true⟩,
  ⟨"374", "2026-08-03T00:00:00", "s2", .ordinance, "semi-trailer", "半拖車", "trailer", "拖車", true⟩,
  ⟨"374", "2026-08-03T00:00:00", "s2", .ordinance, "vehicle", "車輛", "vehicle of the north-west railway", "西北鐵路車輛", true⟩,
  ⟨"374F", "2026-02-06T00:00:00", "s2_1", .regulation, "automatically locking retractor", "自動鎖緊式回卷器", "retractable belt", "可回卷安全帶", true⟩,
  ⟨"374F", "2026-02-06T00:00:00", "s2_1", .regulation, "emergency locking retractor", "緊急鎖緊式回卷器", "retractable belt", "可回卷安全帶", true⟩,
  ⟨"376", "2022-07-01T00:00:00", "s2", .ordinance, "club", "會社", "club-house", "會址", true⟩,
  ⟨"384", "2022-01-31T00:00:00", "s2", .ordinance, "dangerous goods", "危險品", "technical instructions", "技術指令", true⟩,
  ⟨"400", "2024-08-18T00:00:00", "s2", .ordinance, "intruder", "侵擾者", "intruder alarm system", "侵擾者警報系統", true⟩,
  ⟨"401", "2024-03-23T00:00:00", "s2_1", .ordinance, "deferred pension", "延付退休金", "pension", "退休金", true⟩,
  ⟨"401", "2024-03-23T00:00:00", "s2_1", .ordinance, "dependant pension", "受養人退休金", "pension", "退休金", true⟩,
  ⟨"401", "2024-03-23T00:00:00", "s2_1", .ordinance, "pensionable emoluments", "可供計算退休金的薪酬", "pensionable emoluments enjoyed or drawn", "享有或支取的可供計算退休金的薪酬", true⟩,
  ⟨"403B", "2025-04-11T00:00:00", "s2", .regulation, "refrigerant charge", "製冷劑量", "refrigeration equipment", "冷凍設備", true⟩,
  ⟨"406G", "2025-08-24T00:00:00", "s2_1", .regulation, "accreditation", "審定", "accreditation body", "審定團體", true⟩,
  ⟨"406G", "2025-08-24T00:00:00", "s2_1", .regulation, "plug", "插頭", "socket", "插座", true⟩,
  ⟨"413O", "2024-05-01T00:00:00", "s2_1", .regulation, "all plastics", "全塑料", "garbage", "廢物", true⟩,
  ⟨"413O", "2024-05-01T00:00:00", "s2_1", .regulation, "garbage", "廢物", "incinerator ashes", "焚化爐灰燼", true⟩,
  ⟨"414", "2023-07-21T00:00:00", "s2_1", .ordinance, "pollution damage", "污染損害", "preventive measures", "預防措施", true⟩,
  ⟨"415", "2025-05-23T00:00:00", "s2_1", .ordinance, "demise charter", "轉管租約", "demise charterer", "轉管租約承租人", true⟩,
  ⟨"41O", "2025-05-23T00:00:00", "s2", .rules, "laws relating to regulatory capital", "與規管資本有關的法律", "regulated entity", "受規管實體", true⟩,
  ⟨"426", "2025-05-23T00:00:00", "s2_1", .ordinance, "declared return", "已公布收益", "defined contribution scheme", "界定供款計劃", false⟩,
  ⟨"426K", "2019-12-12T00:00:00", "s2_2", .rules, "contribution", "供款", "contribution requirements", "供款規定", true⟩,
  ⟨"435", "2022-07-01T00:00:00", "s2_1", .ordinance, "amusement game centre", "遊戲機中心", "machine or device", "機器或裝置", true⟩,
  ⟨"446", "2023-09-01T00:00:00", "s2", .ordinance, "bank", "堤岸", "watercourse", "水道", true⟩,
  ⟨"453", "2021-09-17T00:00:00", "s2", .ordinance, "authorized officer", "獲授權人員", "conciliation", "調停", true⟩,
  ⟨"453", "2021-09-17T00:00:00", "s2", .ordinance, "claimant", "申索人", "defendant", "被告人", true⟩,
  ⟨"453", "2021-09-17T00:00:00", "s2", .ordinance, "claimant", "申索人", "representative claim", "代表申索", true⟩,
  ⟨"459A", "2026-10-14T00:00:00", "s2", .regulation, "ancillary worker", "助理員", "care worker", "護理員", true⟩,
  ⟨"465", "2022-07-01T00:00:00", "s5DA_3", .section, "beneficiary", "受益人", "dyad", "兩人組合", true⟩,
  ⟨"47", "2022-03-31T00:00:00", "s2", .ordinance, "apprentice", "學徒", "contract of apprenticeship", "學徒訓練合約", true⟩,
  ⟨"470", "2021-02-25T00:00:00", "s2_1", .ordinance, "platform", "平台", "tower working platform", "塔式工作平台", true⟩,
  ⟨"473", "2024-08-18T00:00:00", "s2", .ordinance, "authorized land surveyor", "認可土地測量師", "registration", "註冊", true⟩,
  ⟨"480", "2026-08-01T00:00:00", "s2_1", .ordinance, "education", "敎育", "training", "訓練", true⟩,
  ⟨"484", "2026-05-21T00:00:00", "s2_1", .ordinance, "judge", "法官", "non-permanent judge", "非常任法官", true⟩,
  ⟨"484", "2026-05-21T00:00:00", "s2_1", .ordinance, "judge", "法官", "permanent judge", "常任法官", true⟩,
  ⟨"485", "2026-10-05T00:00:00", "s2_1", .ordinance, "associate", "有聯繫者", "controller", "控權人", false⟩,
  ⟨"485", "2026-10-05T00:00:00", "s2_1", .ordinance, "employer sponsored scheme", "僱主營辦計劃", "registered scheme", "註冊計劃", true⟩,
  ⟨"485", "2026-10-05T00:00:00", "s2_1", .ordinance, "master trust scheme", "集成信託計劃", "registered scheme", "註冊計劃", true⟩,
  ⟨"485", "2026-10-05T00:00:00", "s2_1", .ordinance, "provident fund scheme", "公積金計劃", "scheme", "計劃", true⟩,
  ⟨"485", "2026-10-05T00:00:00", "s2_1", .ordinance, "relevant income", "有關入息", "self-employed person", "自僱人士", true⟩,
  ⟨"485A", "2026-10-05T00:00:00", "s21_1", .part, "applicant", "申請人", "the scheme", "計劃", false⟩,
  ⟨"486", "2022-10-01T00:00:00", "s2_1", .ordinance, "personal data", "個人資料", "processing", "處理", false⟩,
  ⟨"487", "2024-08-18T00:00:00", "s2_1", .ordinance, "education", "敎育", "training", "訓練", true⟩,
  ⟨"494A", "2019-12-12T00:00:00", "s2", .regulation, "airport restricted area", "機場禁區", "restricted area", "禁區", true⟩,
  ⟨"494A", "2019-12-12T00:00:00", "s2", .regulation, "restricted area", "禁區", "tenant restricted area", "租戶禁區", true⟩,
  ⟨"498", "2025-09-15T00:00:00", "s2", .ordinance, "management agreement", "管理協議", "operator", "營運者", true⟩,
  ⟨"51", "2022-07-01T00:00:00", "s2", .ordinance, "gas main", "供氣主喉", "service pipe", "供氣分喉", true⟩,
  ⟨"51", "2022-07-01T00:00:00", "s2", .ordinance, "primary meter", "主錶", "secondary meter", "分錶", true⟩,
  ⟨"51", "2022-07-01T00:00:00", "s2", .ordinance, "service pipe", "供氣分喉", "service valve", "供氣分喉閥", true⟩,
  ⟨"515", "2025-05-22T00:00:00", "s2", .ordinance, "lease", "租契", "short term tenancy", "短期租約", true⟩,
  ⟨"522", "2025-08-24T00:00:00", "s2_1", .ordinance, "design", "外觀設計", "designer", "設計人", false⟩,
  ⟨"541B", "2025-05-02T00:00:00", "s2_1", .regulation, "election committee omissions list", "選舉委員會取消登記名單", "omissions list", "取消登記名單", true⟩,
  ⟨"541B", "2025-05-02T00:00:00", "s2_1", .regulation, "functional constituencies omissions list", "功能界別取消登記名單", "omissions list", "取消登記名單", true⟩,
  ⟨"541B", "2025-05-02T00:00:00", "s2_1", .regulation, "omissions list", "取消登記名單", "subsector omissions list", "界別分組取消登記名單", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "existing villages provisional register", "現有鄉村臨時選民登記冊", "provisional register", "臨時選民登記冊", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "indigenous villages and composite indigenous villages provisional register", "原居鄉村暨共有代表鄉村臨時選民登記冊", "provisional register", "臨時選民登記冊", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "market towns provisional register", "墟鎮臨時選民登記冊", "provisional register", "臨時選民登記冊", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "final register", "正式選民登記冊", "final register for existing villages", "現有鄉村正式選民登記冊", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "final register", "正式選民登記冊", "final register for market towns", "墟鎮正式選民登記冊", true⟩,
  ⟨"541K", "2022-07-15T00:00:00", "s1_1", .regulation, "final register", "正式選民登記冊", "indigenous villages and composite indigenous villages final register", "原居鄉村暨共有代表鄉村正式選民登記冊", true⟩,
  ⟨"541M", "2024-01-01T00:00:00", "s2_1", .regulation, "by-election", "補選", "dc election", "區議會選舉", true⟩,
  ⟨"541M", "2024-01-01T00:00:00", "s2_1", .regulation, "by-election", "補選", "lc election", "立法會選舉", false⟩,
  ⟨"541M", "2024-01-01T00:00:00", "s2_1", .regulation, "dc election", "區議會選舉", "election", "選舉", true⟩,
  ⟨"541M", "2024-01-01T00:00:00", "s2_1", .regulation, "election", "選舉", "lc election", "立法會選舉", true⟩,
  ⟨"542", "2026-08-24T00:00:00", "s3_1", .ordinance, "by-election", "補選", "election", "選舉", true⟩,
  ⟨"542", "2026-08-24T00:00:00", "s3_1", .ordinance, "elector", "選民", "registered", "登記", true⟩,
  ⟨"547", "2026-07-17T00:00:00", "s2", .ordinance, "by-election", "補選", "election", "選舉", true⟩,
  ⟨"547", "2026-07-17T00:00:00", "s2", .ordinance, "election", "選舉", "ordinary election", "一般選舉", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "aid to navigation", "助航設備", "beacon", "航標", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "aid to navigation", "助航設備", "buoy", "浮標", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "beacon", "航標", "buoy", "浮標", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "beacon", "航標", "lighthouse", "燈塔", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "buoy", "浮標", "lighthouse", "燈塔", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "dynamically supported craft", "動力承托的航行器", "vessel", "船隻", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "junk", "中式帆船", "vessel", "船隻", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "marine construction", "海上建造工程", "works", "工程", true⟩,
  ⟨"548", "2025-08-24T00:00:00", "s2", .ordinance, "repairs", "修理", "works", "工程", true⟩,
  ⟨"548F", "2026-11-27T00:00:00", "s2", .regulation, "seaward limits of the vessel traffic service coverage", "船隻航行監察服務範圍的朝海界限", "vessel traffic service", "船隻航行監察服務", true⟩,
  ⟨"549F", "2026-05-21T00:00:00", "s2", .regulation, "excipient", "賦形劑", "ingredient", "成分", true⟩,
  ⟨"55", "2013-04-25T00:00:00", "s2", .ordinance, "conciliation", "調停", "conciliation officer", "調停員", true⟩,
  ⟨"55", "2013-04-25T00:00:00", "s2", .ordinance, "employee", "僱員", "employer", "僱主", true⟩,
  ⟨"55", "2013-04-25T00:00:00", "s2", .ordinance, "special conciliation", "特別調停", "special conciliation officer", "特派調停員", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "asymmetric cryptosystem", "非對稱密碼系統", "digital signature", "數碼簽署", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "asymmetric cryptosystem", "非對稱密碼系統", "key pair", "配對密碼匙", false⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "certificate", "證書", "certification authority", "核證機關", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "digital signature", "數碼簽署", "private key", "私人密碼匙", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "key pair", "配對密碼匙", "private key", "私人密碼匙", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "key pair", "配對密碼匙", "public key", "公開密碼匙", true⟩,
  ⟨"553", "2026-11-16T00:00:00", "s2_1", .ordinance, "public key", "公開密碼匙", "verify a digital signature", "核實數碼簽署", true⟩,
  ⟨"556", "2023-12-22T00:00:00", "s2_1", .ordinance, "mass transit railway", "地下鐵路", "railway", "鐵路", true⟩,
  ⟨"563", "2023-09-01T00:00:00", "s2", .ordinance, "project", "項目", "proposal", "提案", true⟩,
  ⟨"566", "2021-11-04T00:00:00", "s2", .ordinance, "drug dependence", "藥物倚賴", "drug dependent person", "藥物倚賴者", true⟩,
  ⟨"57", "2026-05-14T00:00:00", "s2_1", .ordinance, "alternative holiday", "另定假日", "holiday", "假日", true⟩,
  ⟨"57", "2026-05-14T00:00:00", "s2_1", .ordinance, "holiday", "假日", "statutory holiday", "法定假日", true⟩,
  ⟨"57", "2026-05-14T00:00:00", "s2_1", .ordinance, "holiday", "假日", "substituted holiday", "代替假日", true⟩,
  ⟨"57", "2026-05-14T00:00:00", "s2_1", .ordinance, "contract of employment", "僱傭合約", "employer", "僱主", true⟩,
  ⟨"57", "2026-05-14T00:00:00", "s2_1", .ordinance, "tips and service charges", "小費及服務費", "wages", "工資", true⟩,
  ⟨"571", "2026-11-16T00:00:00", "s101A", .part, "clearing obligation", "結算責任", "prescribed person", "訂明人士", true⟩,
  ⟨"571", "2026-11-16T00:00:00", "s101A", .part, "prescribed person", "訂明人士", "record keeping obligation", "備存紀錄責任", true⟩,
  ⟨"571", "2026-11-16T00:00:00", "s101A", .part, "prescribed person", "訂明人士", "reporting obligation", "匯報責任", true⟩,
  ⟨"571", "2026-11-16T00:00:00", "s308_1", .part, "equity derivatives", "股本衍生工具", "underlying shares", "相關股份", false⟩,
  ⟨"571N", "2025-08-24T00:00:00", "s2_1", .rules, "controlled asset", "受管制資產", "relevant prohibition", "相關禁制", true⟩,
  ⟨"571X", "2018-12-13T00:00:00", "s2_1", .rules, "collateral", "抵押品", "relevant agreement", "有關協議", true⟩,
  ⟨"571X", "2018-12-13T00:00:00", "s2_1", .rules, "equivalent shares", "相等股份", "shares", "股份", true⟩,
  ⟨"572", "2024-12-13T00:00:00", "s3_1", .ordinance, "composite building", "綜合用途建築物", "domestic purposes", "住用用途", false⟩,
  ⟨"572", "2024-12-13T00:00:00", "s3_1", .ordinance, "composite building", "綜合用途建築物", "non-domestic purposes", "非住用用途", false⟩,
  ⟨"572", "2024-12-13T00:00:00", "s3_1", .ordinance, "domestic building", "住用建築物", "domestic purposes", "住用用途", false⟩,
  ⟨"576", "2024-03-23T00:00:00", "s2_1", .ordinance, "election", "選舉", "rural by-election", "鄉郊補選", true⟩,
  ⟨"576", "2024-03-23T00:00:00", "s2_1", .ordinance, "election", "選舉", "rural ordinary election", "鄉郊一般選舉", true⟩,
  ⟨"577", "2022-07-01T00:00:00", "s2_1", .ordinance, "ngong ping terminal", "昂坪終點站", "terminal", "終點站", true⟩,
  ⟨"577", "2022-07-01T00:00:00", "s2_1", .ordinance, "terminal", "終點站", "tung chung terminal", "東涌終點站", true⟩,
  ⟨"579", "2021-03-11T00:00:00", "s2_1", .ordinance, "film", "影片", "still film", "定畫影片", true⟩,
  ⟨"584", "2025-05-23T00:00:00", "s2", .ordinance, "clearing and settlement system", "結算及交收系統", "obligations", "義務", false⟩,
  ⟨"584", "2025-05-23T00:00:00", "s2", .ordinance, "default arrangements", "違責處理安排", "obligations", "義務", false⟩,
  ⟨"59", "2023-04-28T00:00:00", "s2_1", .ordinance, "container", "貨櫃", "corner fittings", "夾角接頭", true⟩,
  ⟨"593", "2014-12-05T00:00:00", "s2_1", .ordinance, "domain name", "域名", "domain name authority", "域名當局", true⟩,
  ⟨"593", "2014-12-05T00:00:00", "s2_1", .ordinance, "electronic address", "電子地址", "electronic mail address", "電郵地址", true⟩,
  ⟨"593", "2014-12-05T00:00:00", "s2_1", .ordinance, "electronic address", "電子地址", "electronic message", "電子訊息", true⟩,
  ⟨"594", "2025-09-15T00:00:00", "s2_1", .ordinance, "control area", "管制區", "tunnel", "隧道", true⟩,
  ⟨"594", "2025-09-15T00:00:00", "s2_1", .ordinance, "owner", "車主", "registered owner", "登記車主", true⟩,
  ⟨"598", "2023-09-01T00:00:00", "s2", .ordinance, "disposition", "處置", "specified premises", "指明處所", true⟩,
  ⟨"59AC", "2023-04-28T00:00:00", "s3_1", .regulation, "climber", "爬升器", "lifting appliance", "起重機械", true⟩,
  ⟨"59M", "2024-07-25T00:00:00", "s3_1", .regulation, "decant lock", "覆壓減壓室", "medical lock", "高壓醫療室", true⟩,
  ⟨"59M", "2024-07-25T00:00:00", "s3_1", .regulation, "man-lock", "員工氣壓調節室", "working chamber", "氣壓施工室", true⟩,
  ⟨"59Z", "2023-04-28T00:00:00", "s2", .regulation, "ship", "船舶", "vessel", "船隻", true⟩,
  ⟨"6", "2025-07-14T00:00:00", "s2", .ordinance, "ordinary resolution", "普通決議", "resolution", "決議", true⟩,
  ⟨"60", "2025-09-19T00:00:00", "s2", .ordinance, "cargo", "貨物", "owner", "擁有人", true⟩,
  ⟨"602", "2026-08-01T00:00:00", "s2_1", .ordinance, "education", "教育", "training", "訓練", true⟩,
  ⟨"604", "2022-10-01T00:00:00", "s3_1", .ordinance, "reportable complaint", "須匯報投訴", "request for review", "覆核要求", true⟩,
  ⟨"605", "2023-07-21T00:00:00", "s2_1", .ordinance, "pollution damage", "污染損害", "preventive measures", "預防措施", true⟩,
  ⟨"606", "2025-08-24T00:00:00", "s2_1", .ordinance, "civil service pay scale", "公務員薪級表", "pay scale", "薪級表", true⟩,
  ⟨"606", "2025-08-24T00:00:00", "s2_1", .ordinance, "hospital authority pay scale", "醫院管理局薪級表", "pay scale", "薪級表", true⟩,
  ⟨"606", "2025-08-24T00:00:00", "s2_1", .ordinance, "icac pay scale", "廉署人員薪級表", "pay scale", "薪級表", true⟩,
  ⟨"609", "2022-12-16T00:00:00", "s98F", .part, "potential third party funder", "潛在出資第三者", "third party funder", "出資第三者", true⟩,
  ⟨"60A", "2026-05-14T00:00:00", "s6DA", .part, "kimberley process", "金伯利進程", "scheme", "計劃", true⟩,
  ⟨"610", "2026-09-20T00:00:00", "s2_1", .ordinance, "composite building", "綜合用途建築物", "residential building", "住宅建築物", true⟩,
  ⟨"613A", "2026-10-14T00:00:00", "s2", .regulation, "ancillary worker", "助理員", "care worker", "護理員", true⟩,
  ⟨"622", "2026-11-16T00:00:00", "s274_1", .division, "financial assistance", "資助", "net assets", "淨資產", true⟩,
  ⟨"622F", "2019-02-01T00:00:00", "s2_1", .regulation, "original financial statements", "原財務報表", "revised financial statements", "經修改財務報表", true⟩,
  ⟨"622F", "2019-02-01T00:00:00", "s2_1", .regulation, "original statement of financial position", "原財務狀況表", "revised statement of financial position", "經修改財務狀況表", true⟩,
  ⟨"622F", "2019-02-01T00:00:00", "s2_1", .regulation, "original summary financial report", "原財務摘要報告", "revised summary financial report", "經修改財務摘要報告", true⟩,
  ⟨"622J", "2025-05-23T00:00:00", "s10_1", .part, "original accounts", "原有帳目", "revised accounts", "經修改帳目", true⟩,
  ⟨"628B", "2025-05-23T00:00:00", "s2_1", .rules, "preferred resolution strategy", "首選處置策略", "resolution group", "處置集團", false⟩,
  ⟨"628C", "2025-05-23T00:00:00", "s2", .rules, "covered contract", "受涵蓋合約", "termination right", "終止權", false⟩,
  ⟨"635A", "2020-09-10T00:00:00", "s2_1", .regulation, "export licence", "出口許可證", "licence", "許可證", true⟩,
  ⟨"635A", "2020-09-10T00:00:00", "s2_1", .regulation, "import licence", "進口許可證", "licence", "許可證", true⟩,
  ⟨"635A", "2020-09-10T00:00:00", "s2_1", .regulation, "licence", "許可證", "re-export licence", "再出口許可證", true⟩,
  ⟨"637", "2025-05-23T00:00:00", "s2", .ordinance, "general partner", "普通合夥人", "partner", "合夥人", true⟩,
  ⟨"637", "2025-05-23T00:00:00", "s82A_1", .part, "application date", "申請日期", "non-hong kong fund", "非香港基金", false⟩,
  ⟨"646", "2023-11-02T00:00:00", "s2_1", .ordinance, "cfi judge", "原訟法庭法官", "judge", "法官", true⟩,
  ⟨"646", "2023-11-02T00:00:00", "s2_1", .ordinance, "family judge", "家事法官", "judge", "法官", true⟩,
  ⟨"646", "2023-11-02T00:00:00", "s2_1", .ordinance, "registrar", "司法常務官", "registrar of the district court", "區域法院司法常務官", true⟩,
  ⟨"646", "2023-11-02T00:00:00", "s2_1", .ordinance, "registrar", "司法常務官", "registrar of the high court", "高等法院司法常務官", true⟩,
  ⟨"649", "2025-05-22T00:00:00", "s2_1", .ordinance, "junk", "中式帆船", "vessel", "船隻", true⟩,
  ⟨"651", "2026-07-31T00:00:00", "s2_1", .ordinance, "advance medical directive", "預設醫療指示", "specified precondition", "指明先決條件", false⟩,
  ⟨"658", "2026-03-01T00:00:00", "s2_1", .ordinance, "approved building plan", "獲准建築圖則", "building", "建築物", true⟩,
  ⟨"66", "2019-09-19T00:00:00", "s2", .ordinance, "foreign exchange", "外匯", "freely convertible", "可自由兌換", true⟩,
  ⟨"7", "2024-04-19T00:00:00", "s120AA_1", .part, "building", "建築物", "building plan", "建築圖則", true⟩,
  ⟨"99", "2024-03-23T00:00:00", "s2_1", .ordinance, "pensionable emoluments", "可供計算退休金的薪酬", "pensionable emoluments enjoyed or drawn", "享有或支取的可供計算退休金的薪酬", true⟩
]

/-- Count pairs whose `bothAfterMarker` flag equals `flag`. -/
def countAfterMarker (ps : List DefinitionPair) (flag : Bool) : Nat :=
  (ps.filter fun p => p.bothAfterMarker == flag).length

/-- Count pairs whose scope equals `s`. -/
def countByScope (ps : List DefinitionPair) (s : ScopeKind) : Nat :=
  (ps.filter fun p => p.scope == s).length

/-- Filter rows belonging to a specific chapter number string (e.g. `"1112A"`). -/
def forChapter (ch : String) : List DefinitionPair :=
  pairs.filter fun p => p.chapter == ch

/-- Distinct chapter strings appearing in `pairs`, preserving first-seen order. -/
def uniqueChapters : List String :=
  (pairs.map (·.chapter)).eraseDups

/-- Check that English and Traditional Chinese headwords are each distinct. -/
def isDistinctTerms (p : DefinitionPair) : Bool :=
  p.termA != p.termB && p.termAZh != p.termBZh

/-- Check strict canonical English order (`termA < termB`) and distinct
Traditional Chinese headwords. -/
def isCanonicalPair (p : DefinitionPair) : Bool :=
  decide (p.termA < p.termB) && p.termAZh != p.termBZh

/-- Check metadata formatting on one row: `unit` starts with `"s"`, and
`version` is a 19-character timestamp ending with `"T00:00:00"`. -/
def hasWellFormedMetadata (p : DefinitionPair) : Bool :=
  p.unit.startsWith "s" && p.version.length == 19 && p.version.endsWith "T00:00:00"

/-- Check that all four bilingual term strings are non-empty. -/
def hasNonemptyTerms (p : DefinitionPair) : Bool :=
  !p.termA.isEmpty && !p.termAZh.isEmpty && !p.termB.isEmpty && !p.termBZh.isEmpty

/-- Check that a list of strings is non-decreasing (adjacent comparison). -/
def isSortedLE : List String → Bool
  | [] => true
  | [_] => true
  | x :: y :: rest => (x ≤ y) && isSortedLE (y :: rest)

/-- Check uniqueness of keys within each contiguous chapter run. -/
private def blockKeysNodup : String → List (String × String × String × String) → List DefinitionPair → Bool
  | _, _, [] => true
  | ch, seen, p :: ps =>
      if p.chapter == ch then
        !seen.contains p.key && blockKeysNodup ch (p.key :: seen) ps
      else
        blockKeysNodup p.chapter [p.key] ps

/-- Entry point checking key uniqueness across contiguous sorted chapter blocks. -/
private def keysSortedGroupedNodup (ps : List DefinitionPair) : Bool :=
  match ps with
  | [] => true
  | p :: rest => blockKeysNodup p.chapter [p.key] rest

private theorem mem_le_of_isSortedLE :
    ∀ {xs : List String} {a : String}, isSortedLE (a :: xs) = true → ∀ b ∈ xs, a ≤ b
  | [], _, _, _, h => by cases h
  | x :: rest, a, hs, b, hb => by
      simp only [isSortedLE, Bool.and_eq_true, decide_eq_true_eq] at hs
      rcases List.mem_cons.mp hb with rfl | hrest
      · exact hs.1
      · exact Std.le_trans hs.1 (mem_le_of_isSortedLE hs.2 b hrest)

private theorem blockKeysNodup_sound :
    ∀ (ch : String) (seen : List (String × String × String × String))
      (ps : List DefinitionPair),
      blockKeysNodup ch seen ps = true →
      isSortedLE (ch :: ps.map (·.chapter)) = true →
      (∀ k ∈ seen, k.1 = ch) →
      seen.Nodup →
      (seen ++ ps.map DefinitionPair.key).Nodup
  | _, _, [], _, _, _, hnodup => by simpa using hnodup
  | ch, seen, p :: ps, hblk, hsort, hseen, hnodup => by
      simp only [List.map_cons, isSortedLE, Bool.and_eq_true, decide_eq_true_eq] at hsort
      by_cases hch : p.chapter = ch
      · simp only [blockKeysNodup, hch, beq_self_eq_true, ↓reduceIte, Bool.and_eq_true,
          Bool.not_eq_true'] at hblk
        have hnotmem : p.key ∉ seen := by
          intro hm
          have hc : seen.contains p.key = true := List.contains_iff_mem.mpr hm
          rw [hc] at hblk
          cases hblk.1
        have hseen' : ∀ k ∈ p.key :: seen, k.1 = ch := by
          intro k hk
          rcases List.mem_cons.mp hk with rfl | hrest
          · exact hch
          · exact hseen k hrest
        have hnodup' : (p.key :: seen).Nodup := List.nodup_cons.mpr ⟨hnotmem, hnodup⟩
        have hsort' : isSortedLE (ch :: ps.map (·.chapter)) = true := by
          simpa [hch] using hsort.2
        have ih := blockKeysNodup_sound ch (p.key :: seen) ps hblk.2 hsort' hseen' hnodup'
        have heq : (p.key :: seen) ++ ps.map DefinitionPair.key =
            p.key :: (seen ++ ps.map DefinitionPair.key) := rfl
        rw [heq, List.nodup_cons] at ih
        rw [List.map_cons, List.nodup_append]
        have ihApp := List.nodup_append.mp ih.2
        refine ⟨hnodup,
          List.nodup_cons.mpr ⟨fun hmp => ih.1 (List.mem_append_right seen hmp), ihApp.2.1⟩,
          fun a ha b hb => ?_⟩
        rcases List.mem_cons.mp hb with rfl | hbps
        · exact fun h => hnotmem (h ▸ ha)
        · exact ihApp.2.2 a ha b hbps
      · simp only [blockKeysNodup, beq_eq_false_iff_ne.mpr hch, Bool.false_eq_true,
          ↓reduceIte] at hblk
        have hseen_p : ∀ k ∈ [p.key], k.1 = p.chapter := by
          intro k hk
          rcases List.mem_cons.mp hk with rfl | hnil
          · rfl
          · cases hnil
        have ih := blockKeysNodup_sound p.chapter [p.key] ps hblk hsort.2 hseen_p (by simp)
        rw [List.map_cons, List.nodup_append]
        refine ⟨hnodup, by simpa using ih, ?_⟩
        intro a ha b hb heq
        have ha_ch : a.1 = ch := hseen a ha
        have hb_ge : p.chapter ≤ b.1 := by
          rcases List.mem_cons.mp hb with rfl | hbps
          · exact Std.le_refl _
          · rcases List.mem_map.mp hbps with ⟨q, hq, rfl⟩
            exact mem_le_of_isSortedLE hsort.2 q.chapter (List.mem_map_of_mem hq)
        have hch_eq : ch = b.1 := ha_ch.symm.trans (congrArg Prod.fst heq)
        have hle_back : p.chapter ≤ ch := hch_eq ▸ hb_ge
        exact hch (Std.le_antisymm hle_back hsort.1)

private theorem keys_nodup_of_checks (ps : List DefinitionPair)
    (hsort : isSortedLE (ps.map (·.chapter)) = true)
    (hblk : keysSortedGroupedNodup ps = true) :
    (ps.map DefinitionPair.key).Nodup := by
  cases ps with
  | nil => exact List.nodup_nil
  | cons p rest =>
      have h := blockKeysNodup_sound p.chapter [p.key] rest hblk hsort
        (by intro k hk; rcases List.mem_cons.mp hk with rfl | hnil; rfl; cases hnil)
        (by simp)
      simpa using h

private theorem nodup_of_map {α β : Type} (f : α → β) :
    ∀ {xs : List α}, (xs.map f).Nodup → xs.Nodup
  | [], _ => List.nodup_nil
  | x :: xs, h => by
      rw [List.map_cons, List.nodup_cons] at h
      exact List.nodup_cons.mpr ⟨fun hx => h.1 (List.mem_map_of_mem hx), nodup_of_map f h.2⟩

/-- Check that every row in a contiguous chapter run shares one `version`. -/
private def blockChapterVersion : String → String → List DefinitionPair → Bool
  | _, _, [] => true
  | ch, ver, p :: ps =>
      if p.chapter == ch then
        (p.version == ver) && blockChapterVersion ch ver ps
      else
        blockChapterVersion p.chapter p.version ps

private def chapterVersionConsistent (ps : List DefinitionPair) : Bool :=
  match ps with
  | [] => true
  | p :: rest => blockChapterVersion p.chapter p.version rest

private theorem blockChapterVersion_sound :
    ∀ (ch ver : String) (ps : List DefinitionPair),
      blockChapterVersion ch ver ps = true →
      isSortedLE (ch :: ps.map (·.chapter)) = true →
      (∀ p ∈ ps, p.chapter = ch → p.version = ver) ∧
      (∀ p ∈ ps, ∀ q ∈ ps, p.chapter = q.chapter → p.version = q.version)
  | _, _, [], _, _ => ⟨(fun _ h => nomatch h), (fun _ h => nomatch h)⟩
  | ch, ver, p :: ps, hblk, hsort => by
      simp only [List.map_cons, isSortedLE, Bool.and_eq_true, decide_eq_true_eq] at hsort
      by_cases hch : p.chapter = ch
      · simp only [blockChapterVersion, hch, beq_self_eq_true, ↓reduceIte,
          Bool.and_eq_true, beq_iff_eq] at hblk
        have hsort' : isSortedLE (ch :: ps.map (·.chapter)) = true := by simpa [hch] using hsort.2
        have ⟨hmatch, hpair⟩ := blockChapterVersion_sound ch ver ps hblk.2 hsort'
        refine ⟨fun r hr hrc => ?_, fun r hr s hs hrs => ?_⟩
        · rcases List.mem_cons.mp hr with rfl | hrest
          · exact hblk.1
          · exact hmatch r hrest hrc
        · rcases List.mem_cons.mp hr with rfl | hr' <;> rcases List.mem_cons.mp hs with rfl | hs'
          · rfl
          · exact hblk.1.trans (hmatch s hs' (hrs.symm.trans hch)).symm
          · exact (hmatch r hr' (hrs.trans hch)).trans hblk.1.symm
          · exact hpair r hr' s hs' hrs
      · simp only [blockChapterVersion, beq_eq_false_iff_ne.mpr hch, Bool.false_eq_true,
          ↓reduceIte] at hblk
        have ⟨hmatch, hpair⟩ := blockChapterVersion_sound p.chapter p.version ps hblk hsort.2
        have hnot_ch : ∀ r ∈ p :: ps, r.chapter ≠ ch := by
          intro r hr heq
          have hge : p.chapter ≤ r.chapter := by
            rcases List.mem_cons.mp hr with rfl | hr'
            · exact Std.le_refl _
            · exact mem_le_of_isSortedLE hsort.2 r.chapter (List.mem_map_of_mem hr')
          exact hch (Std.le_antisymm (heq ▸ hge) hsort.1)
        refine ⟨fun r hr hrc => absurd hrc (hnot_ch r hr), fun r hr s hs hrs => ?_⟩
        rcases List.mem_cons.mp hr with rfl | hr' <;> rcases List.mem_cons.mp hs with rfl | hs'
        · rfl
        · exact (hmatch s hs' hrs.symm).symm
        · exact hmatch r hr' hrs
        · exact hpair r hr' s hs' hrs

private theorem chapter_version_of_checks (ps : List DefinitionPair)
    (hsort : isSortedLE (ps.map (·.chapter)) = true)
    (hchk : chapterVersionConsistent ps = true) :
    ∀ p ∈ ps, ∀ q ∈ ps, p.chapter = q.chapter → p.version = q.version := by
  cases ps with
  | nil => intro p hp; cases hp
  | cons p rest =>
      have ⟨hmatch, hpair⟩ := blockChapterVersion_sound p.chapter p.version rest hchk hsort
      intro r hr s hs hrs
      rcases List.mem_cons.mp hr with rfl | hr' <;> rcases List.mem_cons.mp hs with rfl | hs'
      · rfl
      · exact (hmatch s hs' hrs.symm).symm
      · exact hmatch r hr' hrs
      · exact hpair r hr' s hs' hrs

private def unitScopeConsistent (seen : List (String × ScopeKind)) (u : String) (s : ScopeKind) : Bool :=
  seen.all fun kv => kv.1 != u || decide (kv.2 = s)

private theorem unitScopeConsistent_sound {seen : List (String × ScopeKind)} {u : String} {s : ScopeKind}
    (h : unitScopeConsistent seen u s = true) :
    ∀ kv ∈ seen, kv.1 = u → kv.2 = s := by
  intro kv hkv hu
  have := List.all_eq_true.mp h kv hkv
  simp [hu] at this
  exact this

/-- Check that each `(unit, scope)` pair within a contiguous chapter run is consistent. -/
private def blockChapterUnitScope : String → List (String × ScopeKind) → List DefinitionPair → Bool
  | _, _, [] => true
  | ch, seen, p :: ps =>
      if p.chapter == ch then
        unitScopeConsistent seen p.unit p.scope &&
          blockChapterUnitScope ch ((p.unit, p.scope) :: seen) ps
      else
        blockChapterUnitScope p.chapter [(p.unit, p.scope)] ps

private def chapterUnitScopeConsistent (ps : List DefinitionPair) : Bool :=
  match ps with
  | [] => true
  | p :: rest => blockChapterUnitScope p.chapter [(p.unit, p.scope)] rest

private theorem blockChapterUnitScope_sound :
    ∀ (ch : String) (seen : List (String × ScopeKind)) (ps : List DefinitionPair),
      blockChapterUnitScope ch seen ps = true →
      isSortedLE (ch :: ps.map (·.chapter)) = true →
      (∀ kv ∈ seen, ∀ p ∈ ps, p.chapter = ch → kv.1 = p.unit → kv.2 = p.scope) ∧
      (∀ p ∈ ps, ∀ q ∈ ps, p.chapter = q.chapter → p.unit = q.unit → p.scope = q.scope)
  | _, _, [], _, _ => ⟨(fun _ _ _ h => nomatch h), (fun _ h => nomatch h)⟩
  | ch, seen, p :: ps, hblk, hsort => by
      simp only [List.map_cons, isSortedLE, Bool.and_eq_true, decide_eq_true_eq] at hsort
      by_cases hch : p.chapter = ch
      · simp only [blockChapterUnitScope, hch, beq_self_eq_true, ↓reduceIte,
          Bool.and_eq_true] at hblk
        have hsort' : isSortedLE (ch :: ps.map (·.chapter)) = true := by simpa [hch] using hsort.2
        have ⟨hseen, hpair⟩ := blockChapterUnitScope_sound ch ((p.unit, p.scope) :: seen) ps hblk.2 hsort'
        refine ⟨fun kv hkv r hr hrc hku => ?_, fun r hr s hs hrs hru => ?_⟩
        · rcases List.mem_cons.mp hr with rfl | hr'
          · exact unitScopeConsistent_sound hblk.1 kv hkv hku
          · exact hseen kv (List.mem_cons_of_mem _ hkv) r hr' hrc hku
        · rcases List.mem_cons.mp hr with hr_eq | hr' <;> rcases List.mem_cons.mp hs with hs_eq | hs'
          · rw [hr_eq, hs_eq]
          · rw [hr_eq] at hrs hru ⊢
            exact hseen (p.unit, p.scope) List.mem_cons_self s hs' (hrs.symm.trans hch) hru
          · rw [hs_eq] at hrs hru ⊢
            exact (hseen (p.unit, p.scope) List.mem_cons_self r hr' (hrs.trans hch) hru.symm).symm
          · exact hpair r hr' s hs' hrs hru
      · simp only [blockChapterUnitScope, beq_eq_false_iff_ne.mpr hch, Bool.false_eq_true,
          ↓reduceIte] at hblk
        have ⟨hseen, hpair⟩ := blockChapterUnitScope_sound p.chapter [(p.unit, p.scope)] ps hblk hsort.2
        have hnot_ch : ∀ r ∈ p :: ps, r.chapter ≠ ch := by
          intro r hr heq
          have hge : p.chapter ≤ r.chapter := by
            rcases List.mem_cons.mp hr with rfl | hr'
            · exact Std.le_refl _
            · exact mem_le_of_isSortedLE hsort.2 r.chapter (List.mem_map_of_mem hr')
          exact hch (Std.le_antisymm (heq ▸ hge) hsort.1)
        refine ⟨fun _ _ r hr hrc _ => absurd hrc (hnot_ch r hr), fun r hr s hs hrs hru => ?_⟩
        rcases List.mem_cons.mp hr with hr_eq | hr' <;> rcases List.mem_cons.mp hs with hs_eq | hs'
        · rw [hr_eq, hs_eq]
        · rw [hr_eq] at hrs hru ⊢
          exact hseen (p.unit, p.scope) List.mem_cons_self s hs' hrs.symm hru
        · rw [hs_eq] at hrs hru ⊢
          exact (hseen (p.unit, p.scope) List.mem_cons_self r hr' hrs hru.symm).symm
        · exact hpair r hr' s hs' hrs hru

private theorem chapter_unit_scope_of_checks (ps : List DefinitionPair)
    (hsort : isSortedLE (ps.map (·.chapter)) = true)
    (hchk : chapterUnitScopeConsistent ps = true) :
    ∀ p ∈ ps, ∀ q ∈ ps, p.chapter = q.chapter → p.unit = q.unit → p.scope = q.scope := by
  cases ps with
  | nil => intro p hp; cases hp
  | cons p rest =>
      have ⟨hseen, hpair⟩ := blockChapterUnitScope_sound p.chapter [(p.unit, p.scope)] rest hchk hsort
      intro r hr s hs hrs hru
      rcases List.mem_cons.mp hr with hr_eq | hr' <;> rcases List.mem_cons.mp hs with hs_eq | hs'
      · rw [hr_eq, hs_eq]
      · rw [hr_eq] at hrs hru ⊢
        exact hseen (p.unit, p.scope) List.mem_cons_self s hs' hrs.symm hru
      · rw [hs_eq] at hrs hru ⊢
        exact (hseen (p.unit, p.scope) List.mem_cons_self r hr' hrs hru.symm).symm
      · exact hpair r hr' s hs' hrs hru

set_option maxRecDepth 4096
set_option maxHeartbeats 2000000

/-- Every `ScopeKind` round-trips cleanly through its Traditional Chinese TSV label. -/
theorem scope_roundtrip : ∀ s : ScopeKind, ScopeKind.ofChinese? s.toChinese = some s := by
  intro s
  cases s <;> rfl

/-- The embedded dataset contains all 296 reciprocal pairs from the TSV. -/
theorem pairs_length : pairs.length = 296 := by
  rfl

/-- Counts of pairs with both directions after a definition marker in both texts. -/
theorem both_after_marker_counts :
    countAfterMarker pairs true = 265 ∧
    countAfterMarker pairs false = 31 ∧
    countAfterMarker pairs true + countAfterMarker pairs false = pairs.length := by
  decide +kernel

/-- Exact counts by matching scope cue, summing to 296. -/
theorem scope_counts :
    countByScope pairs .ordinance = 176 ∧
    countByScope pairs .regulation = 76 ∧
    countByScope pairs .rules = 18 ∧
    countByScope pairs .part = 18 ∧
    countByScope pairs .section = 4 ∧
    countByScope pairs .division = 3 ∧
    countByScope pairs .bylaws = 1 ∧
    (allScopes.map (countByScope pairs)).sum = pairs.length := by
  decide +kernel

/-- Rows in `pairs` are sorted in non-decreasing chapter order. -/
theorem pairs_chapters_sorted : isSortedLE (pairs.map (·.chapter)) = true := by
  decide +kernel

/-- Exact distinct chapter count across all 296 reciprocal pairs. -/
theorem chapter_count : uniqueChapters.length = 157 := by
  decide +kernel

/-- Every row has non-empty English and Traditional Chinese headwords. -/
theorem all_terms_nonempty :
    ∀ p ∈ pairs, p.termA ≠ "" ∧ p.termAZh ≠ "" ∧ p.termB ≠ "" ∧ p.termBZh ≠ "" := by
  have hall : pairs.all hasNonemptyTerms = true := by decide +kernel
  intro p hp
  have h := List.all_eq_true.mp hall p hp
  simp only [hasNonemptyTerms, Bool.and_eq_true, Bool.not_eq_true',
    String.isEmpty_eq_false_iff] at h
  exact ⟨h.1.1.1, h.1.1.2, h.1.2, h.2⟩

/-- Every row stores its pair in strict canonical English order (`termA < termB`),
ruling out swapped-pair duplicates, and has distinct Traditional Chinese headwords. -/
theorem all_terms_canonical_order :
    ∀ p ∈ pairs, p.termA < p.termB ∧ p.termAZh ≠ p.termBZh := by
  have hall : pairs.all isCanonicalPair = true := by decide +kernel
  intro p hp
  have h := List.all_eq_true.mp hall p hp
  simp only [isCanonicalPair, Bool.and_eq_true, decide_eq_true_eq, bne_iff_ne] at h
  exact h

/-- No row pairs a term with itself in either English or Traditional Chinese. -/
theorem all_distinct_terms :
    ∀ p ∈ pairs, p.termA ≠ p.termB ∧ p.termAZh ≠ p.termBZh := by
  intro p hp
  have h := all_terms_canonical_order p hp
  exact ⟨fun heq => Std.lt_irrefl (heq ▸ h.1), h.2⟩

/-- Strict canonical order rules out swapped `(termB, termA)` duplicates within
any `(chapter, unit)`. -/
theorem pairs_no_swapped_duplicates :
    ∀ p ∈ pairs, ∀ q ∈ pairs,
      p.chapter = q.chapter → p.unit = q.unit →
      ¬(p.termA = q.termB ∧ p.termB = q.termA) := by
  intro p hp q hq _ _ ⟨h1, h2⟩
  have hlt_p := (all_terms_canonical_order p hp).1
  have hlt_q := (all_terms_canonical_order q hq).1
  rw [h1, h2] at hlt_p
  exact Std.lt_irrefl (Std.lt_trans hlt_p hlt_q)

/-- Every row has well-formed metadata: `unit` starts with `"s"`, and `version`
has length 19 and ends with `"T00:00:00"`. -/
theorem all_metadata_well_formed :
    ∀ p ∈ pairs,
      p.unit.startsWith "s" = true ∧
      p.version.length = 19 ∧
      p.version.endsWith "T00:00:00" = true := by
  have hall : pairs.all hasWellFormedMetadata = true := by decide +kernel
  intro p hp
  have h := List.all_eq_true.mp hall p hp
  simp only [hasWellFormedMetadata, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- Within `pairs`, each chapter has a single HKeL version timestamp. -/
theorem chapter_determines_version :
    ∀ p ∈ pairs, ∀ q ∈ pairs, p.chapter = q.chapter → p.version = q.version := by
  apply chapter_version_of_checks pairs pairs_chapters_sorted
  decide +kernel

/-- Within `pairs`, each `(chapter, unit)` has a single scope cue. -/
theorem chapter_unit_determines_scope :
    ∀ p ∈ pairs, ∀ q ∈ pairs,
      p.chapter = q.chapter → p.unit = q.unit → p.scope = q.scope := by
  apply chapter_unit_scope_of_checks pairs pairs_chapters_sorted
  decide +kernel

/-- All 296 rows have pairwise distinct `(chapter, unit, termA, termB)` keys. -/
theorem pairs_keys_nodup : (pairs.map DefinitionPair.key).Nodup := by
  apply keys_nodup_of_checks pairs pairs_chapters_sorted
  decide +kernel

/-- All 296 rows in `pairs` are pairwise distinct. -/
theorem pairs_nodup : pairs.Nodup :=
  nodup_of_map DefinitionPair.key pairs_keys_nodup

/-- Representative `bothAfterMarker = true` witness: Cap. 1112A r. 3(1)
`ashes` / `骨灰` and `human remains` / `人類遺骸` (an express exclusion where both
directions still appear after the definition marker in both texts). -/
theorem cap1112A_ashes_witness :
    (⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "ashes", "骨灰", "human remains", "人類遺骸", true⟩ : DefinitionPair) ∈ pairs := by
  have h : pairs.any (fun q => decide (q = ⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "ashes", "骨灰", "human remains", "人類遺骸", true⟩)) = true := by
    decide +kernel
  rcases List.any_eq_true.mp h with ⟨q, hq, heq⟩
  exact (of_decide_eq_true heq) ▸ hq

/-- Representative `bothAfterMarker = false` witness: Cap. 123 s. 2(1)
`composite building` / `綜合用途建築物` and `domestic` / `住用` (where the reverse
reference sets context before the definition marker). -/
theorem cap123_composite_domestic_witness :
    (⟨"123", "2026-03-01T00:00:00", "s2_1", .ordinance, "composite building", "綜合用途建築物", "domestic", "住用", false⟩ : DefinitionPair) ∈ pairs := by
  have h : pairs.any (fun q => decide (q = ⟨"123", "2026-03-01T00:00:00", "s2_1", .ordinance, "composite building", "綜合用途建築物", "domestic", "住用", false⟩)) = true := by
    decide +kernel
  rcases List.any_eq_true.mp h with ⟨q, hq, heq⟩
  exact (of_decide_eq_true heq) ▸ hq

/-- Representative `bothAfterMarker = false` witness under `.section` scope:
Cap. 117 s. 19(16) `stock return` / `證券交還` and `transaction` / `交易`. -/
theorem cap117_stock_return_witness :
    (⟨"117", "2026-11-16T00:00:00", "s19_16", .section, "stock return", "證券交還", "transaction", "交易", false⟩ : DefinitionPair) ∈ pairs := by
  have h : pairs.any (fun q => decide (q = ⟨"117", "2026-11-16T00:00:00", "s19_16", .section, "stock return", "證券交還", "transaction", "交易", false⟩)) = true := by
    decide +kernel
  rcases List.any_eq_true.mp h with ⟨q, hq, heq⟩
  exact (of_decide_eq_true heq) ▸ hq

/-- `(chapter, unit, scope)` does not determine `bothAfterMarker`:
Cap. 117 s. 19(16) under `.section` contains both a `true` row
(`specified payment` / `stock borrowing and lending agreement`) and a
`false` row (`stock return` / `transaction`). -/
theorem cap117_s19_16_non_uniform :
    ∃ p ∈ pairs, ∃ q ∈ pairs,
      p.chapter = "117" ∧ p.unit = "s19_16" ∧ p.scope = .section ∧
      q.chapter = "117" ∧ q.unit = "s19_16" ∧ q.scope = .section ∧
      p.bothAfterMarker = true ∧ q.bothAfterMarker = false := by
  refine ⟨⟨"117", "2026-11-16T00:00:00", "s19_16", .section,
      "specified payment", "指明付款",
      "stock borrowing and lending agreement", "證券借用及借出協議", true⟩, ?_,
    ⟨"117", "2026-11-16T00:00:00", "s19_16", .section,
      "stock return", "證券交還", "transaction", "交易", false⟩,
    cap117_stock_return_witness,
    rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩
  have h : pairs.any (fun r => decide (r = ⟨"117", "2026-11-16T00:00:00", "s19_16", .section,
      "specified payment", "指明付款",
      "stock borrowing and lending agreement", "證券借用及借出協議", true⟩)) = true := by
    decide +kernel
  rcases List.any_eq_true.mp h with ⟨r, hr, heq⟩
  exact (of_decide_eq_true heq) ▸ hr

/-- Headword agreement between `pairs` and `HKLaw.DefinitionChecks.cap106_s2_1_group1`. -/
theorem cap106_headwords_agree :
    (forChapter "106").map DefinitionPair.headwords =
      [HKLaw.DefinitionChecks.cap106_s2_1_group1] := by
  decide +kernel

/-- Headword agreement between `pairs` and `HKLaw.DefinitionChecks.cap1112A_s3_1_group1`
(`ashes` / `骨灰` and `human remains` / `人類遺骸`). -/
theorem cap1112A_ashes_headwords_agree :
    ∃ p ∈ forChapter "1112A",
      p.bothAfterMarker = true ∧
      p.headwords = HKLaw.DefinitionChecks.cap1112A_s3_1_group1 := by
  refine ⟨⟨"1112A", "2025-08-01T00:00:00", "s3_1", .rules, "ashes", "骨灰",
    "human remains", "人類遺骸", true⟩, ?_, rfl, rfl⟩
  have h : (forChapter "1112A").any (fun q => decide (q = ⟨"1112A", "2025-08-01T00:00:00",
      "s3_1", .rules, "ashes", "骨灰", "human remains", "人類遺骸", true⟩)) = true := by
    decide +kernel
  rcases List.any_eq_true.mp h with ⟨q, hq, heq⟩
  exact (of_decide_eq_true heq) ▸ hq

/-- Cap. 1005 s. 2 forms a 3-term strongly connected cycle certified by
`HKLaw.DefinitionChecks.cap1005_s2_group1_checked`, yet has no direct
reciprocal pair in `pairs`. -/
theorem three_term_cycle_without_reciprocal_pair :
    HKLaw.DefinitionChecks.cap1005_s2_group1.length = 3 ∧
    HKLaw.DefinitionChecks.check
      HKLaw.DefinitionChecks.cap1005_s2_group1.length
      [(0, 2), (1, 0), (1, 1), (2, 1), (2, 2)]
      [(0, 2), (2, 1)]
      [(0, 1), (1, 2)] = true ∧
    forChapter "1005" = [] :=
  ⟨rfl, HKLaw.DefinitionChecks.cap1005_s2_group1_checked, by decide +kernel⟩

end HKLaw.DefinitionPairs
