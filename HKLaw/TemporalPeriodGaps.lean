import HKLaw.TemporalPeriodsData

/-!
# Held temporal periods and missing day definitions · 暫緩覆核的時限條文與欠缺日數定義

Derived from `results/temporal-periods.json` for Hong Kong e-Legislation release
`a06088fd2679d2bf48262ac6`.

Source credit: Department of Justice, Hong Kong e-Legislation, via DATA.GOV.HK.
The Government of the Hong Kong Special Administrative Region and relevant
organisations retain intellectual property rights in the data.

資料來源：律政司「電子版香港法例」（經 DATA.GOV.HK 發布）。香港特別行政區
政府及有關機構保留資料的知識產權。
-/

namespace HKLaw.TemporalPeriodGaps

open HKLaw.TemporalPeriods

/-- Snapshot release identifier recorded in `results/temporal-periods.json`. -/
def releaseId : String := "a06088fd2679d2bf48262ac6"

/-- Top-level counts recorded in `results/temporal-periods.json`. -/
def chapters : Nat := 585
def sections : Nat := 2122
def pairedBlocks : Nat := 2785
def unconditionalDeadlines : Nat := 0
def withoutDayDefinition : Nat := 75

/-- Counts by day-definition profile (`profiles`).
    按「工作日／營業日」定義類別統計。 -/
structure ProfileCounts where
  ordinary : Nat
  saturday : Nat
  unresolved : Nat
  weather : Nat
  weatherSaturday : Nat
  deriving DecidableEq, Repr

def ProfileCounts.total (c : ProfileCounts) : Nat :=
  c.ordinary + c.saturday + c.unresolved + c.weather + c.weatherSaturday

def profileCounts : ProfileCounts :=
  { ordinary := 2625
    saturday := 6
    unresolved := 75
    weather := 36
    weatherSaturday := 43 }

/-- Counts by classification route (`routes`).
    按分類路徑統計。 -/
structure RouteCounts where
  after : Nat
  ordinal : Nat
  review : Nat
  startReview : Nat
  deriving DecidableEq, Repr

def RouteCounts.total (c : RouteCounts) : Nat :=
  c.after + c.ordinal + c.review + c.startReview

def routeCounts : RouteCounts :=
  { after := 2397
    ordinal := 5
    review := 13
    startReview := 370 }

/-- Counts by English unit (`english_units`).
    按英文本時間單位統計。 -/
structure EnglishUnitCounts where
  business : Nat
  day : Nat
  month : Nat
  week : Nat
  working : Nat
  deriving DecidableEq, Repr

def EnglishUnitCounts.total (c : EnglishUnitCounts) : Nat :=
  c.business + c.day + c.month + c.week + c.working

def englishUnitCounts : EnglishUnitCounts :=
  { business := 82
    day := 1673
    month := 885
    week := 67
    working := 78 }

/-- All 13 `held` locations recorded in `results/temporal-periods.json`.
    全部 13 個須暫緩作人手覆核（`held`）的條文位置。 -/
def heldLocations : List String := [
  "20/s8",
  "272/s10_2_c_ii",
  "463/s13_3",
  "480/s69_5",
  "481/s11_1",
  "481/s8_3",
  "484A/s52_2",
  "484A/s60_5",
  "484A/s9_2",
  "486/s42_4",
  "49/s5_1_f",
  "603B/s35_4_a",
  "603B/s37_1"
]

/-- Result of checking whether a business-day or working-day period has an
    express day definition before computing any deadline.
    檢查「營業日／工作日」時限是否具明確定義的結果。 -/
inductive DeadlineGateResult where
  | eligible (profile : Profile)
  | withheldNoDayDefinition
  | notBusinessOrWorkingDay
  deriving DecidableEq, Repr

def isBusinessOrWorking : TemporalPeriods.Unit → Bool
  | .business | .working => true
  | _ => false

/-- Gate business/working day deadline computation on an explicit resolved
    day definition. Missing (`none`) or `.unresolved` definitions withhold
    deadline calculation rather than assuming an ordinary or calendar day.
    欠缺或未獲解決的定義時，暫緩計算期限，不得假定為一般曆日。 -/
def evaluateDayPeriodDeadline
    (unit : TemporalPeriods.Unit) (dayDefinition : Option Profile) : DeadlineGateResult :=
  if !isBusinessOrWorking unit then .notBusinessOrWorkingDay
  else match dayDefinition with
    | none => .withheldNoDayDefinition
    | some .unresolved => .withheldNoDayDefinition
    | some p => .eligible p

/-- All three partitions sum to `2785 = Snapshot.rows.length`, `heldLocations`
    contains 13 distinct entries matching `routes.review`, and `profiles.unresolved`
    equals `75 = withoutDayDefinition`.
    三項分類均合計 2,785（與 `Snapshot.rows.length` 相同），`heldLocations`
    共 13 個不重複位置（與 `review` 相同），未定義數目為 75。 -/
theorem temporal_partition_totals :
    profileCounts.total = pairedBlocks ∧
    routeCounts.total = pairedBlocks ∧
    englishUnitCounts.total = pairedBlocks ∧
    pairedBlocks = Snapshot.rows.length ∧
    heldLocations.length = 13 ∧
    heldLocations.length = routeCounts.review ∧
    heldLocations.Nodup ∧
    profileCounts.unresolved = 75 ∧
    profileCounts.unresolved = withoutDayDefinition ∧
    unconditionalDeadlines = 0 ∧
    englishUnitCounts.business + englishUnitCounts.working ≥ withoutDayDefinition := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · decide
  · decide
  · decide
  · exact Snapshot.size.symm
  · decide
  · decide
  · decide +kernel
  · decide
  · decide
  · rfl
  · decide

/-- Business-day and working-day periods with `dayDefinition = none` (or
    `some .unresolved`) return `.withheldNoDayDefinition`, `workingOffset`
    refuses `.unresolved`, and `unconditionalDeadlines` remains `0`.
    「營業日／工作日」欠缺日數定義時必回傳 `.withheldNoDayDefinition`，
    且不產生無條件限期（`unconditionalDeadlines = 0`）。 -/
theorem unresolved_day_profile_blocks_deadline
    (unit : TemporalPeriods.Unit) (h : unit = .business ∨ unit = .working) :
    evaluateDayPeriodDeadline unit none = .withheldNoDayDefinition ∧
    evaluateDayPeriodDeadline unit (some .unresolved) = .withheldNoDayDefinition ∧
    (∀ (n : Nat) (days : List Days.Day), workingOffset .unresolved n days = none) ∧
    unconditionalDeadlines = 0 := by
  refine ⟨?_, ?_, noProfile, rfl⟩
  · rcases h with rfl | rfl <;> rfl
  · rcases h with rfl | rfl <;> rfl

/-- Any row placed on the `.review` route (as with all 13 `held` locations)
    has both `actLimit` and `expiryDate` withheld.
    所有列於 `.review` 路徑（含全部 13 個 `held` 位置）的條文均暫緩計算期限。 -/
theorem held_route_blocks_limits
    (r : Row) (x : Review) (a : Nat) (ds : List Observation)
    (h : r.route = .review) :
    r.actLimit x a ds = none ∧ r.expiryDate x a ds = none :=
  withheld r x a ds h

/-- The exported held row `cap20_s8` sits on `.review` and is listed in `heldLocations`. -/
theorem cap20_s8_is_held :
    "20/s8" ∈ heldLocations ∧ Snapshot.cap20_s8.route = .review := by
  decide +kernel

end HKLaw.TemporalPeriodGaps
