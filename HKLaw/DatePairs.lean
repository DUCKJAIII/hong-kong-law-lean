import HKLaw.Qualifications

/-!
# Paired Gregorian dates in HKeL

These checks concern ordered token lists. Equal tokens leave identity of the
associated event, the application of the provision and any legal effect open.
-/
namespace HKLaw.DatePairs
open HKLaw.Charter

inductive Comparison where
  | same | reordered | multiplicity | englishOnly | chineseOnly | subset | different | invalid
  deriving DecidableEq, BEq, Repr

def sameBag : List Nat → List Nat → Bool
  | [], ys => ys.isEmpty
  | x :: xs, ys => ys.contains x && sameBag xs (ys.erase x)

/-- 'different' is narrow. Each text has at least one day absent from
    the other. Variations in order, multiplicity or omission are separate. -/
def classify (xs ys : List Nat) : Comparison :=
  if (xs.isEmpty && ys.isEmpty) || !xs.all validDate || !ys.all validDate then .invalid
  else if xs.isEmpty then .chineseOnly
  else if ys.isEmpty then .englishOnly
  else if xs == ys then .same
  else if sameBag xs ys then .reordered
  else if xs.all ys.contains && ys.all xs.contains then .multiplicity
  else if xs.all ys.contains || ys.all xs.contains then .subset
  else .different

structure Group where
  body : Nat
  note : Nat
  en : List Nat
  tc : List Nat
  expected : Comparison

def shared (n m : Nat) (xs : List Nat) : Group := ⟨n, m, xs, xs, .same⟩

def Group.check (g : Group) : Bool :=
  g.body + g.note != 0 && classify g.en g.tc == g.expected

structure Counts where
  groups : Nat := 0
  body : Nat := 0
  note : Nat := 0
  en : Nat := 0
  tc : Nat := 0
  same : Nat := 0
  reordered : Nat := 0
  multiplicity : Nat := 0
  englishOnly : Nat := 0
  chineseOnly : Nat := 0
  subset : Nat := 0
  different : Nat := 0
  invalid : Nat := 0
  deriving DecidableEq, Repr

def Counts.add (a b : Counts) : Counts :=
  ⟨a.groups + b.groups, a.body + b.body, a.note + b.note, a.en + b.en, a.tc + b.tc,
   a.same + b.same, a.reordered + b.reordered, a.multiplicity + b.multiplicity,
   a.englishOnly + b.englishOnly, a.chineseOnly + b.chineseOnly,
   a.subset + b.subset, a.different + b.different, a.invalid + b.invalid⟩

def Group.tally (g : Group) : Counts :=
  let n := g.body + g.note
  let weight := fun k => if g.expected == k then n else 0
  ⟨1, g.body, g.note, n * g.en.length, n * g.tc.length, weight .same, weight .reordered,
   weight .multiplicity, weight .englishOnly, weight .chineseOnly, weight .subset,
   weight .different, weight .invalid⟩

def subtotal (batch : List Group) := batch.foldl (fun z g => z.add g.tally) ({} : Counts)

inductive Context where
  | editorial | body | interval | sharedYear
  deriving DecidableEq, BEq, Repr

structure Question where
  chapter : String
  address : String
  context : Context
  en : Nat
  tc : Nat
  deriving DecidableEq, Repr

set_option maxRecDepth 8192
set_option maxHeartbeats 8000000

-- BEGIN weighted date pairs
namespace Snapshot

def batch00 : List Group := [
  ⟨0, 1, [], [19830902], .chineseOnly⟩,
  ⟨1, 0, [], [19951106], .chineseOnly⟩,
  ⟨0, 1, [], [19951115], .chineseOnly⟩,
  ⟨0, 1, [], [19951215], .chineseOnly⟩,
  ⟨1, 0, [], [20020101], .chineseOnly⟩,
  ⟨0, 1, [], [20180420], .chineseOnly⟩,
  shared 1 0 [18650501],
  shared 1 0 [18681007],
  shared 1 0 [18731013],
  shared 1 0 [18830320],
  shared 1 0 [18840314],
  shared 0 1 [18850515],
  shared 1 0 [18930101],
  shared 1 0 [18990729],
  shared 1 0 [19000723],
  shared 1 0 [19010701],
  shared 1 0 [19020523],
  shared 1 0 [19050318, 19050318, 19050318],
  shared 1 0 [19070507],
  shared 1 0 [19071018],
  shared 0 1 [19081231],
  shared 1 0 [19101028],
  shared 1 0 [19120101],
  shared 1 0 [19160101],
  shared 1 0 [19160101, 20060211, 19160101, 19210502],
  shared 1 0 [19200424, 19250429],
  shared 1 0 [19210101],
  shared 3 0 [19211202],
  shared 1 0 [19220203],
  shared 1 0 [19240825],
  shared 1 0 [19240825, 19680223],
  ⟨1, 0, [19240825, 19680223], [19680223, 19240825], .reordered⟩,
  shared 1 0 [19240825, 19680223, 19791221],
  ⟨1, 0, [19260101, 19510401], [19260101, 19510401, 19510401], .multiplicity⟩,
  shared 1 0 [19280410, 19280410],
  shared 3 0 [19281122],
  shared 1 0 [19291012],
  ⟨1, 0, [19291012, 19550928], [19550928, 19291012], .reordered⟩,
  shared 1 0 [19300101],
  shared 4 0 [19310227],
  shared 1 0 [19310504, 19500501],
  shared 1 0 [19310701],
  shared 1 0 [19310701, 19210101],
  shared 0 1 [19320226],
  shared 1 0 [19330125],
  shared 1 0 [19330125, 19350913],
  shared 2 0 [19330701],
  shared 0 1 [19340810]
]
theorem batch00_checked : batch00.all Group.check = true := by decide +kernel

def batch01 : List Group := [
  shared 1 0 [19350913],
  shared 1 0 [19360320],
  shared 1 0 [19360730, 19980511],
  shared 0 1 [19370101],
  shared 1 0 [19370531],
  shared 2 0 [19370701],
  shared 1 0 [19390324],
  shared 1 0 [19390830],
  shared 2 0 [19390903, 19500630],
  shared 1 0 [19411207],
  shared 2 0 [19411207, 19411208, 19460302],
  shared 2 0 [19411207, 19411225],
  shared 1 0 [19411207, 19450901],
  shared 1 0 [19411207, 19450901, 19411207],
  ⟨2, 0, [19411207, 19460302], [19411207, 19460302, 19460302], .multiplicity⟩,
  shared 1 0 [19411208, 19450916],
  shared 1 0 [19411208, 19451015],
  shared 5 0 [19411225],
  ⟨1, 0, [19411225, 19411225, 19411225, 19411225, 19411201, 19470523, 19470523], [19470523, 19470523, 19411225, 19411225, 19411225, 19411225, 19411201], .reordered⟩,
  shared 1 0 [19411225, 19450901],
  shared 1 0 [19411225, 19470331, 19460315, 19470331],
  shared 2 0 [19411230],
  shared 2 0 [19420203, 19450901],
  shared 1 0 [19421126, 19450901],
  shared 5 0 [19441207],
  shared 1 0 [19450626],
  shared 4 0 [19450816],
  shared 1 0 [19450816, 19450816],
  shared 1 0 [19450816, 19470523, 19411225],
  shared 2 0 [19450817],
  shared 1 0 [19450913],
  shared 1 0 [19451001],
  shared 1 0 [19460101],
  shared 1 0 [19460301, 19451022],
  shared 1 0 [19460712, 19460723, 19470816, 19470923],
  shared 1 0 [19460901],
  shared 1 0 [19461202],
  shared 2 0 [19470101],
  shared 1 0 [19470101, 19470101],
  shared 1 0 [19470101, 19491209],
  shared 1 0 [19470320],
  shared 1 0 [19470523],
  shared 1 0 [19470523, 19470523],
  shared 1 0 [19470523, 19470523, 19470523],
  shared 2 0 [19470701],
  ⟨1, 0, [19471121, 19771004, 19670714], [19471121, 19670714, 19770926], .different⟩,
  ⟨1, 0, [19471121, 19950101, 19940415], [19471121, 19940415, 19950101], .reordered⟩,
  shared 1 0 [19471121, 20000923]
]
theorem batch01_checked : batch01.all Group.check = true := by decide +kernel

def batch02 : List Group := [
  shared 1 0 [19471121, 20000928, 20000928],
  shared 1 0 [19480204, 19480515, 19600626, 19600816, 19671201, 19671201],
  shared 1 0 [19480515],
  shared 0 2 [19480618],
  ⟨1, 0, [19480618, 19411208], [19480618, 19411208, 19411208], .multiplicity⟩,
  shared 1 0 [19481209],
  shared 1 0 [19490318],
  shared 1 0 [19490421],
  shared 1 0 [19490520, 19490520],
  shared 1 0 [19490812, 19490812, 19490812, 19490812],
  shared 3 0 [19490919],
  shared 1 1 [19491209],
  shared 1 0 [19500301],
  shared 2 0 [19500701],
  shared 2 0 [19500701, 19500701],
  shared 2 0 [19500701, 19500701, 19500701],
  shared 2 0 [19500901],
  shared 0 1 [19510215],
  shared 3 0 [19511026],
  shared 0 1 [19520502],
  shared 1 0 [19521119],
  shared 1 0 [19521119, 19650526],
  shared 0 1 [19521128],
  shared 0 1 [19530206],
  shared 0 1 [19540212],
  shared 0 4 [19541015],
  shared 0 1 [19550304],
  shared 1 0 [19550630],
  shared 1 0 [19550916],
  ⟨1, 0, [19550928, 19610918, 19550928, 19990528, 19291012], [19610918, 19550928, 19291012, 19550928, 19990528], .reordered⟩,
  shared 1 0 [19560401],
  shared 1 0 [19560724],
  shared 1 0 [19570401],
  shared 0 2 [19570601],
  shared 1 0 [19570615, 19670714, 19770513, 19790928],
  shared 1 0 [19570918],
  shared 0 10 [19571101],
  shared 1 0 [19580610, 19850621, 20060707],
  shared 0 1 [19580905],
  shared 0 2 [19590130],
  shared 0 1 [19590201, 19320226],
  shared 1 0 [19590630, 19590701],
  shared 1 0 [19590630, 19650401, 19590701],
  shared 3 0 [19590701],
  shared 0 1 [19600506],
  shared 0 1 [19600601],
  shared 0 1 [19601209],
  shared 1 0 [19601223, 19601111]
]
theorem batch02_checked : batch02.all Group.check = true := by decide +kernel

def batch03 : List Group := [
  shared 1 0 [19610330, 19710221, 19881220],
  shared 2 0 [19610418],
  shared 0 1 [19610707],
  shared 0 1 [19610818],
  shared 1 0 [19610918],
  shared 3 0 [19611206, 19900626],
  shared 0 1 [19620201],
  shared 1 0 [19620414],
  shared 0 1 [19620501],
  shared 1 0 [19620615],
  shared 0 1 [19620629],
  shared 0 1 [19621221],
  shared 1 0 [19630101],
  shared 1 0 [19630101, 19720401],
  shared 0 2 [19630111],
  shared 1 0 [19630215],
  shared 0 1 [19630301],
  shared 1 0 [19630424],
  shared 1 0 [19630424, 19970701],
  shared 0 1 [19630425],
  shared 0 1 [19630510],
  shared 2 1 [19630524],
  shared 1 0 [19630905],
  shared 1 0 [19630914, 19701216, 19711223],
  shared 0 1 [19631108],
  shared 0 1 [19631213],
  shared 6 0 [19640101],
  shared 1 0 [19640630],
  shared 0 1 [19641023],
  shared 0 1 [19641204],
  shared 2 0 [19650331],
  shared 2 0 [19650401],
  shared 0 1 [19650415],
  shared 2 0 [19650526],
  shared 1 0 [19650526, 19800525],
  shared 0 1 [19650611],
  shared 2 0 [19650630],
  shared 0 2 [19650820],
  shared 1 0 [19651022],
  shared 0 1 [19651101],
  ⟨1, 0, [19660405, 19741101], [19741101, 19660405], .reordered⟩,
  shared 3 0 [19660527],
  shared 4 0 [19660527, 19721117],
  shared 1 0 [19660701, 19670630],
  shared 1 0 [19660901, 19670831],
  shared 0 1 [19660930],
  shared 1 0 [19661028],
  shared 0 2 [19661209]
]
theorem batch03_checked : batch03.all Group.check = true := by decide +kernel

def batch04 : List Group := [
  ⟨1, 0, [19670105, 19650331, 19411225, 19470331, 19411225], [19670105, 19411225, 19470331, 19411225, 19650331], .reordered⟩,
  shared 0 1 [19670120],
  shared 0 2 [19670203],
  shared 0 1 [19670217],
  shared 1 0 [19670331],
  shared 0 1 [19670501],
  shared 1 0 [19670519],
  shared 1 0 [19670527],
  ⟨1, 0, [19670714, 19890627, 18830320], [18830320, 19890627, 19670714], .reordered⟩,
  shared 0 2 [19670922],
  shared 2 0 [19671101],
  shared 0 2 [19671201],
  shared 3 0 [19671231],
  shared 2 0 [19680101],
  shared 4 0 [19680331],
  shared 0 1 [19680503],
  shared 1 0 [19681008],
  shared 0 2 [19681108],
  shared 0 6 [19690228],
  shared 1 0 [19690801],
  shared 0 4 [19690815],
  shared 0 2 [19690901],
  shared 0 3 [19691001],
  shared 0 1 [19691205],
  shared 1 0 [19691215],
  shared 2 2 [19700101],
  shared 1 0 [19700105],
  shared 0 1 [19700213],
  shared 0 4 [19700228],
  shared 3 0 [19700313],
  shared 0 1 [19700313, 19951103],
  shared 0 1 [19700601],
  shared 1 0 [19700601, 19770401],
  shared 1 0 [19700701, 19591001],
  shared 1 0 [19700801],
  shared 0 1 [19710212],
  shared 2 0 [19710331],
  shared 1 0 [19710820],
  shared 16 15 [19711007],
  ⟨1, 0, [19711007, 18430405], [18430405, 19711007], .reordered⟩,
  ⟨1, 0, [19711007, 19330125, 19350913, 19601223, 19601111], [19330125, 19350913, 19601223, 19601111, 19711007], .reordered⟩,
  shared 1 0 [19720101],
  shared 2 0 [19720401],
  shared 3 0 [19720630],
  shared 1 0 [19720630, 19720701],
  shared 2 1 [19720701],
  shared 0 1 [19720707],
  shared 1 0 [19720816, 19720816]
]
theorem batch04_checked : batch04.all Group.check = true := by decide +kernel

def batch05 : List Group := [
  shared 0 1 [19721001, 19870605],
  shared 2 0 [19721113],
  shared 9 0 [19721117],
  shared 3 0 [19721117, 19660527],
  shared 1 0 [19721202],
  shared 2 0 [19721231],
  shared 6 1 [19730101],
  shared 1 0 [19730101, 19711007],
  shared 2 2 [19730301],
  shared 1 0 [19730303],
  shared 1 4 [19730401],
  shared 1 0 [19730401, 19730401],
  shared 1 0 [19730401, 19750401, 19730401, 19750401],
  shared 1 0 [19730620],
  shared 4 0 [19730630],
  shared 1 0 [19730630, 18980701],
  shared 7 0 [19730701],
  shared 1 0 [19730703],
  shared 1 0 [19731005],
  ⟨1, 0, [19731005, 19710324], [19710324, 19731005], .reordered⟩,
  shared 2 0 [19731102],
  shared 1 0 [19731102, 19780217],
  shared 0 1 [19731116],
  shared 0 4 [19731214],
  shared 1 0 [19731214, 19791218],
  shared 2 0 [19740101],
  shared 1 0 [19740101, 19740630],
  shared 1 0 [19740101, 19741231],
  shared 1 0 [19740215],
  shared 1 0 [19740406],
  shared 1 0 [19740621],
  shared 0 2 [19740815],
  shared 11 0 [19741101],
  ⟨1, 0, [19741101, 19660405], [19660405, 19741101], .reordered⟩,
  shared 3 0 [19741101, 19780217, 19881111, 19881109, 19951129],
  shared 1 0 [19741101, 19780217, 19881111, 19951129],
  shared 1 0 [19741101, 19960604, 19980701, 19980701],
  ⟨1, 0, [19741101, 20081204, 19840901, 19840901, 19920201, 19980701, 19940101, 19941001, 19980701, 19741101, 19780217, 19881111, 19881109, 19951129, 19741101, 19780217, 19881111, 19951129], [19920201, 19940101, 19941001, 19980701, 19980701, 19741101, 20081204, 19741101, 19780217, 19881111, 19881109, 19951129, 19741101, 19780217, 19881111, 19951129, 19840901, 19840901], .reordered⟩,
  shared 1 0 [19741213, 19761119, 19761119, 19960502],
  shared 1 0 [19750101],
  shared 1 0 [19750201, 19750201, 19781231],
  shared 1 0 [19750319],
  shared 4 0 [19750331],
  shared 1 0 [19750401],
  shared 0 1 [19750701],
  shared 1 0 [19750701, 19770701, 19750701, 19790101],
  shared 1 0 [19750701, 19781231, 19800525],
  shared 1 0 [19750701, 19790101]
]
theorem batch05_checked : batch05.all Group.check = true := by decide +kernel

def batch06 : List Group := [
  shared 1 0 [19750717],
  shared 0 1 [19750905],
  shared 1 0 [19750919, 19770217, 19770217, 19780922, 19780922, 19781124, 19781124, 19790216, 19790216, 19790504, 19790504, 19791026, 19791026, 19800411, 19800411],
  shared 0 1 [19751121],
  shared 0 5 [19751205],
  shared 0 1 [19751212],
  shared 2 0 [19760401],
  shared 1 0 [19760401, 19761031],
  shared 0 1 [19760430],
  shared 0 1 [19760709],
  shared 1 0 [19760730],
  shared 2 0 [19760801],
  shared 1 0 [19760806],
  shared 2 1 [19760903],
  shared 0 1 [19760926],
  shared 0 1 [19761224],
  shared 3 0 [19770101],
  shared 1 0 [19770201, 19770201, 19770201],
  shared 4 0 [19770331],
  shared 1 0 [19770331, 19800101],
  shared 2 0 [19770401],
  shared 3 0 [19770401, 19770401],
  shared 0 1 [19770603, 19940401],
  ⟨1, 0, [19770630, 19770701], [19770701, 19770630], .reordered⟩,
  shared 2 0 [19770701],
  shared 2 0 [19770701, 19780101],
  shared 1 0 [19770701, 19780101, 19770701, 19780101],
  shared 1 3 [19770715],
  shared 0 1 [19771101],
  shared 2 0 [19771105],
  shared 1 0 [19771116],
  shared 0 3 [19771201],
  shared 5 5 [19780101],
  shared 0 1 [19780217],
  shared 1 0 [19780331],
  shared 0 1 [19780512],
  shared 0 2 [19780526],
  shared 1 0 [19780707],
  shared 0 2 [19780721],
  shared 0 1 [19781229],
  shared 0 3 [19790131],
  shared 1 0 [19790302],
  shared 1 0 [19790323],
  shared 1 0 [19790501],
  shared 2 0 [19790501, 19790501],
  shared 1 0 [19790504],
  shared 7 0 [19790601],
  shared 1 0 [19790622]
]
theorem batch06_checked : batch06.all Group.check = true := by decide +kernel

def batch07 : List Group := [
  shared 2 1 [19790701],
  shared 0 1 [19790706],
  shared 0 1 [19790720],
  shared 6 0 [19791218],
  ⟨1, 0, [19791218], [19791218, 19791218], .multiplicity⟩,
  shared 2 0 [19791218, 19731214],
  shared 1 0 [19791218, 19760709],
  shared 1 0 [19791218, 19791218],
  shared 1 0 [19791221],
  shared 3 0 [19791231],
  shared 6 0 [19791231, 19791231],
  shared 1 0 [19791231, 19791231, 19791231, 19791231],
  shared 4 0 [19800101],
  shared 3 0 [19800101, 19770401],
  shared 0 1 [19800215],
  shared 1 0 [19800411],
  shared 1 0 [19800501],
  ⟨1, 0, [19800520, 19840901], [], .englishOnly⟩,
  shared 8 0 [19800525],
  shared 1 0 [19800525, 19800525],
  shared 1 0 [19800525, 19800525, 19910523],
  shared 28 0 [19800525, 19840901],
  shared 1 0 [19800525, 19840901, 19800525, 19840901],
  shared 0 1 [19800711],
  ⟨1, 0, [19800731, 19890101], [19890101, 19890101, 19800731], .multiplicity⟩,
  shared 1 0 [19800801],
  shared 2 0 [19800901],
  shared 2 0 [19801025],
  shared 0 1 [19801028, 19801103],
  shared 0 1 [19801030],
  ⟨0, 1, [19801101, 19811101, 19830701, 19880708, 19881006, 19890101, 19960701, 19970101, 20000801, 20080901], [19801101, 19811101, 19830701, 19880708, 19881006, 19890101, 19960701, 19970701, 20000801, 20080901], .different⟩,
  shared 5 1 [19810101],
  shared 0 3 [19810112],
  shared 0 1 [19810123],
  shared 1 0 [19810215],
  shared 0 2 [19810313],
  shared 0 5 [19810410],
  shared 1 0 [19810501],
  shared 0 2 [19810529],
  shared 2 0 [19810601],
  shared 0 1 [19810608],
  shared 2 0 [19810619],
  shared 0 1 [19810731],
  shared 2 1 [19810901],
  shared 1 0 [19811021],
  shared 0 3 [19811113],
  shared 3 0 [19811218],
  shared 2 0 [19811219]
]
theorem batch07_checked : batch07.all Group.check = true := by decide +kernel

def batch08 : List Group := [
  shared 1 1 [19820101],
  shared 1 0 [19820101, 19820701],
  shared 1 0 [19820101, 19990101],
  shared 1 0 [19820120],
  shared 0 1 [19820215],
  shared 1 0 [19820223],
  shared 0 1 [19820312],
  shared 1 0 [19820331],
  shared 2 0 [19820401],
  shared 0 1 [19820507],
  shared 0 3 [19820521],
  shared 19 0 [19820601],
  shared 1 0 [19820601, 19820601, 19791231],
  shared 0 1 [19820604],
  shared 0 2 [19820624, 19850412],
  shared 1 0 [19820702],
  shared 0 2 [19820716],
  shared 0 3 [19820730],
  shared 1 0 [19820901],
  shared 0 3 [19821203],
  shared 0 1 [19821224, 20071202],
  shared 2 0 [19821231],
  shared 2 0 [19830101],
  shared 0 1 [19830110],
  ⟨1, 0, [19830201, 19581022, 19831231], [19830201, 19831231, 19581022], .reordered⟩,
  shared 0 1 [19830301],
  shared 1 0 [19830318],
  shared 2 0 [19830331],
  shared 1 3 [19830401],
  shared 0 1 [19830429],
  shared 1 0 [19830520],
  shared 1 0 [19830601],
  shared 0 1 [19830609],
  shared 15 0 [19830610],
  shared 2 0 [19830610, 19830610],
  ⟨1, 0, [19830617, 19830617, 20140522, 19830617, 19741101], [19741101, 19830617, 19830617, 20140522, 19830617], .reordered⟩,
  shared 3 0 [19830617, 20150611],
  shared 4 1 [19830701],
  shared 1 0 [19830812],
  shared 2 0 [19830831],
  shared 0 1 [19830902],
  shared 0 1 [19830928],
  shared 0 1 [19831101, 20220617],
  shared 0 1 [19831205],
  shared 1 0 [19831219],
  shared 0 1 [19831223],
  shared 9 1 [19840101],
  shared 0 5 [19840113]
]
theorem batch08_checked : batch08.all Group.check = true := by decide +kernel

def batch09 : List Group := [
  shared 0 3 [19840317],
  shared 1 0 [19840417, 19960926],
  shared 1 0 [19840601],
  shared 0 1 [19840615],
  shared 0 1 [19840629],
  shared 8 0 [19840630],
  shared 1 0 [19840630, 19840630],
  shared 10 1 [19840701],
  shared 0 1 [19840727],
  shared 1 0 [19840801],
  shared 0 2 [19840824],
  shared 4 5 [19840825],
  shared 0 1 [19840825, 19900701, 19950801, 19970620],
  shared 0 1 [19840829],
  shared 1 0 [19840830],
  shared 10 5 [19840831],
  shared 0 1 [19840831, 19850419, 19961206],
  shared 0 1 [19840831, 19850419, 19961206, 20110101],
  shared 0 2 [19840831, 20040213],
  shared 50 0 [19840901],
  ⟨1, 0, [19840901, 19800525, 19741101, 19780217, 19881111, 19951129], [19741101, 19780217, 19881111, 19951129, 19800525, 19840901], .reordered⟩,
  shared 6 0 [19840901, 19840901],
  ⟨1, 0, [19840901, 19840901, 19741101, 20090101, 20090101, 20020701, 20090101, 20020701, 20090101], [20090101, 20090101, 19741101, 20020701, 20090101, 20020701, 20090101, 19840901, 19840901], .reordered⟩,
  shared 1 0 [19840901, 19840901, 19840901],
  ⟨2, 0, [19840901, 19840901, 19840901, 20020701, 19840901, 20020701, 19840901, 19840901, 19840901, 20020701, 19840901, 20020701, 20170101, 20190530, 20170101, 20190530], [19840901, 19840901, 19840901, 20020701, 19840901, 20020701, 20170101, 20190530, 20170101, 20190530, 19840901, 19840901, 19840901, 20020701, 19840901, 20020701], .reordered⟩,
  shared 2 0 [19840901, 19941001],
  shared 2 0 [19840901, 19971001],
  ⟨5, 0, [19840901, 19971001], [19971001, 19840901], .reordered⟩,
  shared 2 0 [19840901, 19980701],
  shared 1 0 [19840901, 19980701, 19980701],
  shared 0 1 [19840901, 20000501],
  ⟨3, 0, [19840901, 20001001], [20001001, 19840901], .reordered⟩,
  ⟨1, 0, [19840901, 20020701], [19840901, 20020630], .different⟩,
  shared 3 0 [19840901, 20020701],
  ⟨1, 0, [19840901, 20020701, 19840901], [19840901, 20020630, 19840901], .different⟩,
  ⟨1, 0, [19840901, 20020701, 19840901, 20020701, 19900429, 19920201, 19940101, 19941001, 19970701, 19970701, 19741101, 19780217, 19881111, 19881109, 19951129, 19741101, 19780217, 19881111, 19951129], [19900429, 19920201, 19940101, 19941001, 19741101, 19780217, 19881111, 19881109, 19951129, 19741101, 19780217, 19881111, 19951129, 19840901, 20020701, 19840901, 20020701, 19970701, 19970701], .reordered⟩,
  ⟨1, 0, [19840901, 20051001], [20051001, 19840901], .reordered⟩,
  ⟨1, 0, [19840901, 20101001], [20101001, 19840901], .reordered⟩,
  shared 2 16 [19841101],
  shared 1 0 [19841101, 19841101],
  shared 0 1 [19841101, 19880603],
  shared 2 0 [19841210],
  shared 2 0 [19841219],
  shared 0 1 [19841228],
  shared 1 0 [19841231],
  shared 5 1 [19850101],
  shared 1 0 [19850218],
  shared 0 1 [19850315]
]
theorem batch09_checked : batch09.all Group.check = true := by decide +kernel

def batch10 : List Group := [
  shared 1 0 [19850401],
  ⟨1, 0, [19850601, 19830601], [19830601, 19850601], .reordered⟩,
  shared 0 1 [19850608],
  shared 0 2 [19850628],
  shared 11 0 [19850701],
  shared 0 1 [19850712, 20141205],
  shared 0 1 [19850726],
  shared 0 1 [19850802],
  shared 0 1 [19850809, 19980403],
  shared 0 2 [19850827],
  shared 1 0 [19851219],
  shared 1 0 [19851231],
  shared 1 0 [19860101, 19810101, 19840101],
  shared 0 7 [19860401],
  shared 0 1 [19860425],
  shared 3 0 [19860601],
  shared 0 1 [19860606],
  shared 9 0 [19860701],
  shared 1 0 [19860701, 19870630],
  shared 1 0 [19860701, 19941001],
  shared 0 1 [19860711],
  shared 4 0 [19860801],
  shared 3 0 [19860901],
  shared 0 1 [19860912],
  shared 1 0 [19860917, 19961209, 19961216],
  shared 1 0 [19861219],
  shared 1 0 [19870116, 19870430],
  shared 1 0 [19870210],
  ⟨1, 0, [19870301, 19870301], [19870301, 19870301, 19870301], .multiplicity⟩,
  ⟨1, 0, [19870301, 19870301, 19870301, 19870301], [19870301, 19870301, 19870301, 19870301, 19870301, 19870301], .multiplicity⟩,
  shared 0 1 [19870313],
  shared 0 1 [19870327],
  shared 1 0 [19870331],
  shared 5 1 [19870401],
  shared 2 0 [19870401, 19870331],
  shared 1 0 [19870401, 19880331],
  shared 1 0 [19870501, 19871105],
  shared 1 0 [19870605],
  shared 0 1 [19870612],
  shared 1 0 [19870630],
  ⟨1, 0, [19870701], [], .englishOnly⟩,
  shared 30 7 [19870701],
  ⟨1, 0, [19870701, 19970701, 19970701, 19970701, 19970701], [19970701, 19970701, 19970701, 19970701, 19870701], .reordered⟩,
  shared 0 1 [19870703],
  shared 1 1 [19870710],
  shared 1 0 [19870916],
  shared 1 0 [19871029, 19880630],
  shared 1 0 [19871106, 19880505]
]
theorem batch10_checked : batch10.all Group.check = true := by decide +kernel

def batch11 : List Group := [
  shared 1 0 [19871202],
  shared 0 1 [19871224],
  shared 1 0 [19880101],
  shared 1 0 [19880108, 19890107],
  shared 1 0 [19880125, 20100527],
  shared 1 0 [19880126, 20040607, 20040721],
  shared 0 1 [19880226],
  shared 1 0 [19880301],
  shared 1 0 [19880301, 19890301],
  shared 1 0 [19880310],
  shared 1 0 [19880331, 19880401],
  shared 1 0 [19880401],
  shared 0 1 [19880425],
  shared 1 0 [19880427, 19880930],
  shared 1 0 [19880506, 19891005],
  shared 0 4 [19880617],
  ⟨0, 1, [19880617, 20140303], [20140303, 19880617], .reordered⟩,
  shared 1 0 [19880621],
  shared 1 0 [19880624, 19960523, 19960801],
  shared 0 1 [19880701],
  shared 1 0 [19880801],
  shared 2 0 [19880901],
  shared 1 0 [19880901, 19880901],
  shared 1 0 [19880902],
  ⟨0, 1, [19881001], [], .englishOnly⟩,
  shared 0 1 [19881104],
  shared 0 1 [19881110, 19940114],
  shared 1 0 [19881220],
  shared 1 0 [19890101],
  shared 1 0 [19890331],
  shared 1 0 [19890401],
  shared 1 1 [19890701],
  shared 3 0 [19890801],
  shared 1 0 [19890901],
  shared 2 0 [19890930],
  shared 2 0 [19891001, 19891001],
  ⟨1, 0, [19891001, 19900930, 19861001, 19860930, 19861001, 19891001, 19871001], [19860930, 19861001, 19891001, 19900930, 19861001, 19891001, 19871001], .reordered⟩,
  ⟨1, 0, [19891006], [19891006, 19891006], .multiplicity⟩,
  shared 1 0 [19891006, 19900614],
  shared 1 0 [19891011],
  shared 1 0 [19891101],
  shared 1 0 [19891201],
  shared 0 1 [19891215],
  shared 0 2 [19891231, 20141205],
  shared 4 0 [19900101],
  shared 2 0 [19900101, 19900701],
  shared 0 5 [19900112],
  shared 1 0 [19900117]
]
theorem batch11_checked : batch11.all Group.check = true := by decide +kernel

def batch12 : List Group := [
  shared 0 5 [19900119],
  shared 0 2 [19900201],
  shared 3 0 [19900401],
  shared 1 1 [19900529],
  shared 1 0 [19900615, 19910725],
  shared 1 1 [19900701],
  shared 1 0 [19900701, 19910701],
  shared 1 0 [19900701, 19970630],
  shared 0 8 [19900727],
  shared 0 1 [19900727, 19910125],
  shared 1 0 [19900915],
  shared 0 1 [19901001],
  shared 0 1 [19901102, 19911116],
  shared 1 0 [19901123],
  shared 2 3 [19901201],
  shared 1 1 [19901203],
  shared 1 0 [19910101],
  ⟨0, 1, [19910101], [19910901], .different⟩,
  shared 0 1 [19910115],
  shared 0 1 [19910125],
  shared 0 1 [19910201],
  shared 1 0 [19910213],
  shared 1 0 [19910222, 19960720, 19960724],
  shared 1 9 [19910401],
  shared 0 5 [19910510],
  shared 1 0 [19910531],
  shared 2 0 [19910601],
  shared 4 1 [19910701],
  shared 1 0 [19910703],
  shared 1 0 [19910726, 19920430],
  shared 0 1 [19910801, 19991119],
  shared 0 2 [19910802],
  shared 1 2 [19910816],
  shared 2 0 [19910901],
  shared 1 0 [19911106, 19911106],
  shared 1 0 [19911121],
  shared 1 0 [19911213],
  shared 2 0 [19920101],
  shared 3 0 [19920109],
  shared 1 0 [19920201],
  shared 1 0 [19920201, 19941001, 19950201, 19741101, 19780217, 19881111, 19881109, 19951129, 19741101, 19780217, 19881111, 19951129],
  shared 1 0 [19920201, 20020701],
  shared 1 0 [19920201, 20090101],
  shared 1 0 [19920207, 19990101, 19920207],
  shared 1 0 [19920331],
  shared 2 0 [19920401],
  shared 0 1 [19920403],
  shared 1 0 [19920409]
]
theorem batch12_checked : batch12.all Group.check = true := by decide +kernel

def batch13 : List Group := [
  shared 1 0 [19920424, 20081120, 20251212],
  shared 0 2 [19920501],
  shared 1 0 [19920501, 19921022],
  shared 2 0 [19920505],
  ⟨0, 1, [19920601], [], .englishOnly⟩,
  shared 1 2 [19920601],
  shared 1 0 [19920605, 20000129],
  shared 0 1 [19920717],
  shared 0 1 [19920801],
  shared 0 1 [19920930, 19921030, 20010728],
  shared 1 0 [19921001],
  shared 0 2 [19921016],
  shared 1 0 [19921023, 19950727],
  shared 0 1 [19921120],
  shared 3 0 [19921203],
  shared 0 1 [19921218],
  shared 1 0 [19921222],
  shared 1 0 [19930113],
  shared 11 2 [19930201],
  shared 0 1 [19930301],
  shared 0 3 [19930305],
  shared 2 3 [19930401],
  shared 0 1 [19930423],
  shared 0 1 [19930508],
  shared 2 0 [19930519],
  shared 1 0 [19930529],
  shared 4 0 [19930601],
  shared 0 4 [19930619],
  shared 0 1 [19930702],
  shared 0 1 [19930709],
  shared 0 1 [19930709, 20080418],
  shared 1 0 [19930731],
  shared 0 1 [19930806],
  shared 0 1 [19930827],
  shared 5 1 [19931015],
  shared 0 1 [19931029],
  shared 0 3 [19931119],
  shared 0 1 [19931126],
  shared 4 0 [19931201],
  shared 0 2 [19931231],
  shared 0 2 [19931231, 20020524],
  shared 1 2 [19940101],
  shared 0 2 [19940114],
  shared 0 1 [19940114, 19951117],
  shared 0 1 [19940301],
  shared 2 0 [19940318],
  shared 0 1 [19940331],
  shared 0 2 [19940401]
]
theorem batch13_checked : batch13.all Group.check = true := by decide +kernel

def batch14 : List Group := [
  shared 0 2 [19940401, 19970701],
  shared 0 2 [19940513],
  shared 0 1 [19940601],
  shared 0 1 [19940603],
  shared 0 3 [19940624],
  shared 1 0 [19940630, 19950701],
  shared 3 3 [19940701],
  shared 0 4 [19940708],
  shared 0 1 [19940715],
  shared 2 0 [19940717],
  shared 2 0 [19940718],
  shared 0 1 [19940826],
  shared 1 0 [19940902],
  shared 2 0 [19941001],
  shared 1 0 [19941001, 19941001],
  shared 1 0 [19941001, 20001001],
  shared 1 0 [19941001, 20160701],
  shared 0 1 [19941028],
  shared 1 0 [19941101],
  shared 1 0 [19941109, 19970630],
  shared 0 1 [19941116],
  shared 0 1 [19941208],
  shared 2 0 [19941209],
  shared 0 1 [19941230],
  shared 0 3 [19950120],
  shared 1 0 [19950201],
  shared 1 0 [19950305],
  shared 0 1 [19950317],
  shared 1 0 [19950331],
  shared 2 0 [19950401],
  shared 1 0 [19950429],
  shared 2 0 [19950429, 19900429],
  shared 0 2 [19950505],
  shared 1 0 [19950505, 19970508],
  shared 1 0 [19950510],
  shared 1 0 [19950519, 19950629],
  shared 1 0 [19950630, 19960701],
  shared 2 2 [19950701],
  shared 0 1 [19950701, 20100701],
  shared 0 4 [19950707],
  shared 0 3 [19950728],
  shared 1 0 [19950728, 19980611],
  shared 0 1 [19950801],
  shared 1 0 [19950901],
  shared 0 7 [19950908],
  shared 1 0 [19951001],
  shared 1 0 [19951015, 19960115],
  shared 0 2 [19951020]
]
theorem batch14_checked : batch14.all Group.check = true := by decide +kernel

def batch15 : List Group := [
  shared 1 0 [19951102],
  shared 0 6 [19951103],
  ⟨1, 0, [19951106], [], .englishOnly⟩,
  shared 3 0 [19951106],
  shared 0 1 [19951115],
  shared 1 0 [19951117],
  shared 0 1 [19951201],
  shared 1 0 [19951204],
  shared 0 1 [19951222, 20050212],
  shared 0 1 [19951230],
  shared 1 0 [19960101, 19960101, 20020701],
  shared 1 0 [19960101, 20020701, 20020701],
  ⟨0, 1, [19960115], [], .englishOnly⟩,
  shared 0 1 [19960115],
  shared 0 1 [19960226],
  shared 1 0 [19960329],
  shared 2 0 [19960401],
  shared 2 0 [19960515],
  shared 0 1 [19960524],
  shared 2 0 [19960601],
  shared 0 1 [19960603],
  shared 0 2 [19960624],
  shared 1 0 [19960630],
  shared 1 0 [19960701],
  shared 0 1 [19960701, 20000801],
  shared 5 0 [19960706],
  shared 0 5 [19960719],
  shared 0 1 [19960802],
  shared 0 1 [19960901],
  shared 0 1 [19960901, 19970124, 19970124],
  shared 0 10 [19960902],
  shared 0 1 [19961018],
  shared 0 1 [19961101],
  shared 1 0 [19961201],
  shared 0 1 [19961202],
  shared 0 1 [19961206],
  shared 0 3 [19961220],
  shared 1 0 [19970325],
  shared 1 0 [19970331],
  shared 1 0 [19970401],
  shared 1 0 [19970424],
  shared 5 0 [19970501],
  shared 1 0 [19970502],
  shared 0 3 [19970509],
  shared 0 1 [19970522],
  shared 0 3 [19970530],
  shared 0 1 [19970602],
  shared 1 0 [19970605]
]
theorem batch15_checked : batch15.all Group.check = true := by decide +kernel

def batch16 : List Group := [
  shared 0 8 [19970613],
  shared 0 2 [19970616],
  shared 0 2 [19970620],
  shared 1 15 [19970627],
  shared 2 0 [19970628],
  shared 4 3 [19970630],
  shared 1 0 [19970630, 19970701],
  shared 0 1 [19970630, 19991203, 20250516],
  shared 29 3 [19970701],
  ⟨1, 0, [19970701, 19451012, 19460501, 19970701, 19970701, 19970701, 19841219], [19970701, 19970701, 19451012, 19460501, 19970701, 19970701, 19841219], .reordered⟩,
  shared 2 0 [19970701, 19970701],
  shared 1 0 [19970701, 19970701, 20010630],
  shared 1 0 [19970701, 20470630],
  shared 0 1 [19970704],
  shared 1 0 [19970725],
  shared 0 1 [19970808, 19970808],
  shared 0 1 [19970822],
  shared 3 0 [19970901],
  shared 1 0 [19970930],
  shared 24 0 [19971001],
  shared 4 0 [19971031],
  shared 0 1 [19971031, 19971031],
  shared 1 0 [19971031, 19971111],
  shared 0 1 [19971201],
  shared 1 0 [19980101],
  shared 1 0 [19980101, 19931231],
  shared 1 0 [19980101, 19980401],
  shared 1 0 [19980108],
  shared 4 0 [19980306],
  shared 1 0 [19980319],
  shared 1 2 [19980401],
  shared 1 0 [19980401, 20020701],
  ⟨1, 0, [19980402, 19980409, 19980430, 19980611, 19990716, 19971215, 19980828, 19990409], [19971215, 19980828, 19990409, 19980402, 19980409, 19980430, 19980611, 19990716], .reordered⟩,
  shared 0 1 [19980504],
  shared 1 0 [19980612, 20020530],
  shared 2 0 [19980620],
  shared 2 0 [19980622],
  shared 23 1 [19980701],
  shared 1 0 [19980701, 19840901],
  shared 1 0 [19980701, 20090101],
  shared 1 0 [19980703],
  shared 0 1 [19980907],
  shared 2 0 [19980910, 20010522],
  shared 1 0 [19981019],
  shared 3 0 [19981101],
  shared 2 0 [19981231],
  shared 5 0 [19990101],
  shared 1 0 [19990101, 19911231]
]
theorem batch16_checked : batch16.all Group.check = true := by decide +kernel

def batch17 : List Group := [
  shared 1 0 [19990101, 19990101, 20011231],
  ⟨1, 0, [19990101, 20020101], [19990101, 20010101], .different⟩,
  shared 1 0 [19990122],
  shared 0 1 [19990201],
  shared 0 2 [19990205],
  shared 0 3 [19990226],
  shared 1 0 [19990301],
  shared 1 0 [19990301, 19990301],
  shared 1 0 [19990301, 19990301, 20160701],
  shared 2 0 [19990301, 20160701, 20160701],
  shared 0 1 [19990326],
  shared 1 2 [19990401],
  shared 1 0 [19990401, 19991231],
  shared 1 0 [19990531],
  shared 1 1 [19990601],
  shared 0 1 [19990625],
  shared 0 1 [19990703],
  shared 0 2 [19990723],
  shared 0 2 [19990730],
  shared 0 1 [19990901],
  shared 2 0 [19990903],
  shared 1 0 [19991015, 19991015],
  shared 1 0 [19991015, 20110617, 20151217],
  shared 0 1 [19991022, 19990730],
  ⟨1, 0, [19991030, 19991116, 19970701], [19970701, 19991030, 19991116], .reordered⟩,
  shared 1 0 [19991031],
  shared 5 7 [19991101],
  shared 0 6 [19991119],
  shared 2 0 [19991201],
  shared 1 0 [19991222],
  shared 1 0 [19991231],
  shared 2 4 [20000101],
  shared 1 0 [20000101, 19881231],
  shared 2 0 [20000101, 20000101],
  ⟨1, 0, [20000101, 20020101], [20020101, 20000101], .reordered⟩,
  shared 8 0 [20000103],
  shared 0 1 [20000107, 20000407],
  shared 2 0 [20000314],
  shared 0 2 [20000504],
  shared 0 4 [20000519],
  shared 1 0 [20000602],
  shared 0 3 [20000615],
  shared 0 1 [20000617],
  shared 0 1 [20000626, 20000726],
  shared 0 2 [20000630],
  shared 0 1 [20000701],
  shared 0 1 [20000728],
  shared 0 4 [20000801]
]
theorem batch17_checked : batch17.all Group.check = true := by decide +kernel

def batch18 : List Group := [
  shared 2 0 [20000901],
  ⟨0, 1, [20000928], [], .englishOnly⟩,
  shared 1 0 [20000928],
  shared 18 0 [20001001],
  shared 1 0 [20001018],
  shared 1 0 [20001018, 20001018],
  shared 1 0 [20001024],
  shared 1 0 [20001025],
  shared 1 0 [20001102],
  shared 1 2 [20001201],
  shared 1 0 [20010101],
  shared 1 0 [20010101, 19841231],
  shared 0 2 [20010316],
  shared 1 0 [20010323],
  shared 1 0 [20010401],
  shared 1 0 [20010430],
  shared 0 3 [20010501],
  ⟨0, 1, [20010507, 20140303], [20140303, 20010507], .reordered⟩,
  shared 1 2 [20010701],
  shared 0 1 [20010921],
  shared 1 0 [20011022],
  shared 1 0 [20011022, 20161021],
  shared 1 0 [20011031, 20010101, 20011031],
  shared 0 1 [20011101],
  ⟨1, 0, [20011114, 20030830, 19670714, 18830320, 19700619, 20051206, 19950101], [18830320, 20051206, 19950101, 20011114, 19670714, 19700619, 20030830], .reordered⟩,
  shared 1 1 [20011214],
  shared 2 0 [20011231],
  shared 2 0 [20020101],
  shared 1 0 [20020101, 19791231],
  shared 1 0 [20020101, 20021231],
  shared 2 0 [20020201],
  shared 0 1 [20020301],
  shared 0 4 [20020401],
  shared 1 0 [20020401, 20030331],
  shared 0 3 [20020401, 20030331, 20030801, 20031130],
  shared 1 0 [20020401, 20030401],
  shared 1 0 [20020425],
  shared 1 4 [20020524],
  ⟨1, 0, [20020524, 20081204, 19741101], [19741101, 20081204, 20020524], .reordered⟩,
  shared 1 0 [20020531, 20051117],
  shared 1 0 [20020601],
  shared 1 2 [20020607],
  shared 34 2 [20020701],
  shared 1 0 [20020701, 19970701],
  shared 1 0 [20020701, 20020701],
  shared 0 1 [20020701, 20040401],
  shared 1 0 [20020701, 20070701],
  shared 1 0 [20020701, 20090101]
]
theorem batch18_checked : batch18.all Group.check = true := by decide +kernel

def batch19 : List Group := [
  shared 1 0 [20020701, 20190301, 20020701, 20190301],
  shared 0 1 [20020719],
  shared 1 0 [20020826, 20030723, 20030724],
  shared 1 0 [20021105],
  shared 0 1 [20021212],
  ⟨1, 0, [20021212, 19741101], [19741101, 20021212], .reordered⟩,
  shared 0 2 [20021227],
  shared 5 0 [20030101],
  shared 0 1 [20030108],
  shared 1 0 [20030113],
  shared 0 2 [20030228],
  shared 1 0 [20030314],
  shared 0 2 [20030328],
  shared 1 3 [20030401],
  shared 0 3 [20030404],
  ⟨0, 1, [20030505], [20030530], .different⟩,
  shared 0 1 [20030509],
  shared 1 0 [20030522],
  shared 0 2 [20030601, 20040531, 20090701, 20100630],
  shared 2 0 [20030623],
  shared 1 0 [20030623, 20030623],
  shared 1 0 [20030623, 20061016],
  shared 1 0 [20030623, 20070115],
  shared 1 0 [20030626],
  shared 0 1 [20030701],
  shared 0 1 [20030704],
  shared 1 0 [20030801],
  shared 1 0 [20030908, 20031007],
  shared 1 0 [20031001],
  shared 1 0 [20031013],
  shared 1 0 [20031016],
  shared 1 0 [20031128],
  shared 1 1 [20031201],
  shared 1 0 [20031204],
  shared 1 0 [20031210],
  shared 0 1 [20031229],
  shared 0 1 [20040101],
  shared 1 0 [20040123],
  shared 1 0 [20040206, 20041231, 20211231, 20210715],
  shared 4 1 [20040213],
  shared 1 0 [20040326],
  shared 0 2 [20040401],
  shared 1 0 [20040407],
  shared 1 0 [20040408, 20050329],
  shared 0 1 [20040507],
  shared 1 0 [20040521],
  shared 0 1 [20040522],
  shared 0 3 [20040618]
]
theorem batch19_checked : batch19.all Group.check = true := by decide +kernel

def batch20 : List Group := [
  shared 0 2 [20040716],
  shared 1 0 [20040730],
  shared 3 0 [20040801],
  shared 1 0 [20040809],
  shared 1 0 [20040828],
  shared 0 1 [20040908, 20221001],
  shared 0 1 [20041001],
  shared 1 0 [20041209],
  shared 1 1 [20041231],
  shared 0 1 [20041231, 20041231, 20051231],
  shared 5 0 [20050101],
  shared 1 0 [20050101, 20050101],
  shared 0 1 [20050212],
  shared 0 1 [20050225],
  shared 1 0 [20050329],
  shared 1 0 [20050331],
  shared 0 4 [20050501],
  shared 2 0 [20050519, 20050519, 20200101, 20200101],
  shared 0 1 [20050610],
  shared 0 4 [20050630],
  shared 1 0 [20050715],
  shared 3 0 [20050715, 20060211],
  shared 2 0 [20050901, 20050901],
  shared 1 0 [20050907],
  shared 2 0 [20051001],
  shared 1 0 [20051111],
  shared 1 0 [20051118, 20060223],
  shared 0 2 [20051201],
  shared 3 0 [20051229],
  shared 0 1 [20051231, 19900915, 20051101, 20010101, 20061101, 20010101, 20071101, 20081101, 20081101, 20091101],
  shared 1 0 [20051231, 20060101, 20061031],
  shared 0 2 [20060125],
  shared 3 0 [20060201],
  ⟨2, 0, [20060201, 20060201], [20060201], .multiplicity⟩,
  shared 14 0 [20060211],
  shared 2 0 [20060213],
  shared 1 0 [20060223],
  shared 1 0 [20060223, 19460627],
  shared 1 0 [20060224, 20060831],
  shared 1 0 [20060301],
  shared 0 1 [20060310],
  shared 0 2 [20060809],
  shared 1 0 [20060811],
  shared 1 0 [20060821],
  shared 1 0 [20060901, 20071227],
  shared 6 0 [20060925],
  shared 4 0 [20060925, 20110101],
  shared 2 0 [20061001]
]
theorem batch20_checked : batch20.all Group.check = true := by decide +kernel

def batch21 : List Group := [
  shared 1 0 [20061001, 20061001, 20070930],
  shared 1 0 [20061001, 20070930],
  shared 1 0 [20061014],
  shared 1 0 [20061024],
  shared 1 0 [20061120],
  shared 0 1 [20061130],
  shared 0 5 [20061201],
  shared 0 1 [20061215],
  shared 3 0 [20070101],
  shared 0 13 [20070102],
  shared 0 1 [20070102, 20070102],
  shared 1 0 [20070130],
  shared 1 0 [20070226],
  shared 4 0 [20070401],
  shared 2 0 [20070401, 20071231],
  shared 1 0 [20070401, 20071231, 20070401, 20081231, 20070401, 20091231],
  shared 1 0 [20070401, 20081231],
  shared 1 0 [20070401, 20081231, 20080101, 20090101],
  shared 1 0 [20070401, 20090101],
  shared 0 1 [20070515],
  shared 0 1 [20070701],
  shared 1 0 [20070701, 20220701],
  shared 0 1 [20070706],
  shared 0 1 [20070713, 20080113],
  shared 0 3 [20070801],
  shared 0 6 [20070827],
  shared 1 0 [20070917],
  shared 0 1 [20071001],
  shared 1 0 [20071016],
  shared 1 0 [20071102],
  shared 1 0 [20071119],
  shared 0 3 [20071123],
  shared 0 1 [20071202, 20140303],
  shared 1 0 [20071228, 20080313],
  shared 2 5 [20080101],
  shared 1 0 [20080101, 20090101, 20100101],
  shared 0 1 [20080111, 20080111],
  ⟨1, 0, [20080130, 20060821], [20060821, 20080130], .reordered⟩,
  shared 1 0 [20080314, 20080529],
  shared 2 0 [20080331],
  shared 0 2 [20080418],
  shared 1 0 [20080501, 20080501],
  shared 0 7 [20080523],
  shared 1 0 [20080530, 20081211],
  shared 5 0 [20080601],
  shared 0 1 [20080711],
  shared 5 2 [20080801],
  shared 1 0 [20080801, 20080801]
]
theorem batch21_checked : batch21.all Group.check = true := by decide +kernel

def batch22 : List Group := [
  shared 1 0 [20080801, 20080801, 20090731],
  shared 1 0 [20080801, 20090731],
  shared 2 0 [20080801, 20090731, 20090801],
  shared 0 2 [20080801, 20240129],
  shared 1 0 [20081001, 20090701, 20090701, 20090701, 20110702],
  shared 1 0 [20081024],
  shared 2 0 [20081121],
  shared 1 0 [20081130],
  shared 0 1 [20081201],
  shared 2 0 [20081204],
  shared 1 0 [20081216],
  shared 4 0 [20090101],
  shared 1 0 [20090101, 20090101],
  shared 0 1 [20090209],
  shared 0 2 [20090301],
  shared 2 0 [20090331],
  shared 1 0 [20090401],
  shared 0 5 [20090402],
  shared 2 0 [20090501],
  shared 1 0 [20090501, 20090501],
  ⟨1, 0, [20090501, 20100430, 19990101], [19990101, 20090501, 20100430], .reordered⟩,
  shared 0 5 [20090601],
  shared 1 0 [20090611],
  shared 0 1 [20090701, 20100630],
  shared 0 3 [20090710],
  shared 1 0 [20090801, 20100731],
  shared 1 0 [20090930, 20110929],
  shared 1 0 [20091029],
  shared 0 1 [20091109],
  shared 1 0 [20091203],
  shared 16 1 [20100101],
  shared 1 0 [20100101, 20071231, 20071231, 20100101, 20091231],
  shared 1 0 [20100101, 20120331],
  shared 1 0 [20100101, 20120401, 20110101, 20120401],
  shared 0 3 [20100122],
  shared 0 1 [20100212, 20100416],
  shared 1 0 [20100225],
  shared 1 0 [20100320],
  shared 1 0 [20100322],
  shared 1 0 [20100323],
  shared 3 0 [20100331],
  shared 0 1 [20100409],
  shared 2 0 [20100512],
  shared 2 0 [20100513],
  shared 2 0 [20100525],
  shared 1 0 [20100525, 20100525, 20120625],
  shared 1 0 [20100527],
  shared 2 0 [20100621]
]
theorem batch22_checked : batch22.all Group.check = true := by decide +kernel

def batch23 : List Group := [
  shared 2 0 [20100622],
  shared 3 0 [20100701],
  shared 3 0 [20100801],
  shared 2 0 [20100812],
  shared 1 0 [20101001],
  shared 2 0 [20101021],
  shared 0 1 [20101029],
  shared 2 0 [20101109],
  shared 1 0 [20101111],
  shared 0 1 [20101112],
  shared 2 0 [20101120],
  shared 2 0 [20101201],
  ⟨1, 0, [20101201, 20170615, 20170628], [20170615, 20170628, 20101201], .reordered⟩,
  shared 2 0 [20101210],
  shared 3 1 [20101231],
  shared 18 1 [20110101],
  ⟨1, 0, [20110101, 20110101], [20110101], .multiplicity⟩,
  shared 1 0 [20110101, 20110101],
  shared 0 1 [20110301],
  shared 2 0 [20110322],
  shared 4 0 [20110331],
  shared 2 0 [20110401],
  shared 2 0 [20110416, 20110715, 20111231, 20110715],
  shared 0 1 [20110513, 20140303],
  shared 1 0 [20110606],
  shared 1 0 [20110617],
  shared 1 0 [20110623],
  shared 0 3 [20110630],
  shared 2 0 [20110701],
  shared 0 2 [20110801],
  shared 0 1 [20110901],
  shared 1 0 [20110916, 20110916, 20110916, 20110916, 20110226, 20110317, 20140319, 20181105, 20200211, 20260414],
  shared 1 0 [20110930, 20210929],
  shared 3 0 [20111001],
  shared 1 0 [20111001, 20111231],
  shared 2 0 [20111004],
  shared 1 0 [20111018],
  shared 2 0 [20111108],
  shared 1 0 [20111118],
  shared 1 0 [20111130],
  shared 2 0 [20111201, 20161130],
  shared 0 1 [20111230],
  shared 1 0 [20120101],
  shared 1 0 [20120101, 20131231],
  shared 0 2 [20120201],
  shared 1 0 [20120217],
  shared 2 0 [20120331],
  shared 5 3 [20120401]
]
theorem batch23_checked : batch23.all Group.check = true := by decide +kernel

def batch24 : List Group := [
  shared 1 0 [20120401, 20121231],
  shared 0 2 [20120413],
  shared 2 0 [20120425],
  shared 1 0 [20120518],
  shared 1 0 [20120531],
  shared 11 0 [20120615],
  shared 4 0 [20120615, 20120615],
  shared 2 0 [20120618],
  shared 0 1 [20120629],
  shared 0 2 [20120703],
  shared 2 0 [20120801],
  shared 7 0 [20120921],
  shared 6 0 [20121027],
  shared 1 0 [20121027, 20121027],
  shared 2 0 [20121111],
  shared 0 1 [20121130],
  shared 0 1 [20121203, 20210801],
  shared 1 0 [20121213, 20121213],
  shared 1 0 [20121231],
  shared 0 4 [20130101],
  shared 2 0 [20130114],
  shared 4 0 [20130223],
  shared 1 0 [20130223, 20130223],
  shared 2 0 [20130331],
  shared 0 1 [20130401],
  shared 0 1 [20130422],
  shared 0 1 [20130429],
  shared 2 0 [20130513],
  shared 0 2 [20130628],
  shared 1 0 [20130630],
  shared 0 1 [20130719],
  shared 1 0 [20130827],
  shared 1 0 [20130901],
  shared 1 0 [20130902],
  shared 0 7 [20131201],
  shared 1 0 [20131205, 20180130],
  shared 1 0 [20131231],
  shared 2 0 [20140101],
  shared 1 0 [20140101, 20250101],
  shared 1 0 [20140113],
  shared 0 1 [20140127],
  shared 1 0 [20140201],
  shared 1 0 [20140226, 20150414, 20210225, 20220228],
  shared 0 1 [20140228],
  ⟨0, 1, [20140303], [], .englishOnly⟩,
  shared 2 72 [20140303],
  shared 0 1 [20140303, 19861101],
  shared 0 1 [20140303, 19870701]
]
theorem batch24_checked : batch24.all Group.check = true := by decide +kernel

def batch25 : List Group := [
  shared 0 1 [20140303, 20190201],
  shared 2 0 [20140325],
  shared 0 1 [20140404],
  shared 1 0 [20140522],
  ⟨1, 0, [20140618, 20170630], [20170630, 20140618], .reordered⟩,
  shared 2 0 [20140701],
  shared 1 0 [20140701, 19660405],
  shared 2 0 [20140708],
  shared 1 0 [20140715],
  shared 0 2 [20140718],
  shared 0 1 [20140725],
  shared 6 0 [20140822],
  shared 1 0 [20141001],
  shared 1 0 [20141010],
  shared 2 0 [20141014, 20141014],
  shared 0 1 [20141121],
  shared 1 0 [20141210],
  shared 2 0 [20141211],
  shared 1 0 [20141231],
  shared 0 1 [20150101],
  shared 1 0 [20150104],
  shared 0 1 [20150130],
  shared 1 0 [20150227],
  shared 1 0 [20150303],
  shared 1 2 [20150401],
  shared 2 0 [20150611],
  shared 1 0 [20150629],
  shared 1 0 [20150714, 20150720],
  shared 0 1 [20150717],
  shared 0 2 [20150801],
  ⟨1, 0, [20150801], [20150801, 20150803], .subset⟩,
  shared 2 0 [20150803],
  ⟨1, 0, [20150803, 20150802], [20150802, 20150803], .reordered⟩,
  ⟨1, 0, [20150803, 20150803], [20150803], .multiplicity⟩,
  shared 2 0 [20150901],
  shared 1 0 [20151013],
  shared 1 0 [20151109],
  shared 0 2 [20151113],
  shared 1 0 [20151118],
  shared 2 0 [20151130],
  shared 6 0 [20151205],
  shared 1 0 [20151205, 20151205],
  shared 1 0 [20151221],
  shared 1 0 [20151231],
  shared 8 0 [20160101],
  shared 2 0 [20160118],
  shared 3 0 [20160201],
  shared 1 0 [20160301]
]
theorem batch25_checked : batch25.all Group.check = true := by decide +kernel

def batch26 : List Group := [
  ⟨1, 0, [20160301, 20160301, 20160301, 20130101, 20130101, 20130701, 20150701, 20081010, 20190901, 20190901], [20190901, 20190901, 20160301, 20160301, 20160301, 20081010, 20130101, 20130701, 20150701, 20130101], .reordered⟩,
  shared 0 1 [20160324],
  shared 0 1 [20160401],
  shared 1 0 [20160504],
  shared 1 0 [20160512],
  shared 0 1 [20160527],
  shared 1 0 [20160621],
  ⟨0, 2, [20160701], [], .englishOnly⟩,
  shared 4 0 [20160701],
  shared 1 0 [20160701, 20160701],
  shared 0 1 [20160901],
  shared 0 1 [20161001],
  shared 3 0 [20161022, 20311021],
  shared 0 1 [20161024],
  shared 2 0 [20161101],
  shared 3 0 [20161105],
  shared 1 0 [20161105, 20161105],
  shared 1 0 [20161111, 20061014, 20090612, 20130122, 20130307, 20160302, 20161130, 20170602, 20170805, 20170911, 20171222],
  shared 0 2 [20161113],
  shared 1 0 [20161124, 20170607],
  shared 1 0 [20161201],
  shared 1 0 [20161201, 20161201, 20161201],
  shared 1 0 [20161201, 20161201, 20161231],
  shared 4 0 [20161201, 20161231],
  shared 2 0 [20161223],
  shared 5 0 [20170101],
  shared 0 1 [20170127],
  shared 0 3 [20170213],
  shared 0 1 [20170331],
  shared 1 0 [20170401],
  shared 3 0 [20170412],
  shared 1 0 [20170412, 20170412],
  shared 1 0 [20170425],
  shared 1 0 [20170620],
  shared 0 1 [20170626],
  shared 2 0 [20170701],
  shared 0 1 [20170707],
  shared 2 0 [20170824],
  shared 1 0 [20170905],
  shared 1 0 [20171001],
  shared 1 0 [20171118, 20171227, 20081128, 20081205, 20090430, 20090508, 20091030, 20091106, 20140926, 20141003],
  shared 1 0 [20171221, 20180620, 20171221],
  shared 12 0 [20180101],
  shared 0 1 [20180119],
  shared 0 1 [20180215],
  shared 1 0 [20180319, 20180319],
  shared 3 0 [20180401],
  shared 1 0 [20180524, 20180524]
]
theorem batch26_checked : batch26.all Group.check = true := by decide +kernel

def batch27 : List Group := [
  shared 0 1 [20180525],
  shared 1 0 [20180529],
  shared 0 1 [20180622],
  shared 1 0 [20180625],
  shared 2 0 [20180701],
  shared 1 0 [20180701, 20180701],
  shared 0 1 [20180717],
  shared 1 0 [20180731],
  shared 0 1 [20180801],
  shared 0 1 [20180904],
  shared 4 0 [20181001, 20210228],
  shared 0 1 [20181006],
  shared 0 1 [20181019],
  shared 3 0 [20181126],
  shared 1 0 [20181130],
  shared 0 2 [20181220],
  shared 1 0 [20181227],
  shared 2 0 [20181227, 20190330],
  shared 3 0 [20190101],
  shared 0 1 [20190118],
  shared 0 3 [20190201],
  shared 7 0 [20190301],
  shared 0 1 [20190329, 20200515, 20210709, 20221014, 20240328, 20250718, 20261106],
  shared 4 0 [20190401],
  shared 7 1 [20190531],
  shared 1 0 [20190531, 20200601],
  shared 1 0 [20190601],
  shared 45 1 [20190701],
  shared 1 0 [20190701, 20190701],
  shared 1 0 [20190701, 20190701, 20190701, 20190701, 20190701],
  shared 2 0 [20190701, 20190930],
  shared 5 0 [20190701, 20191231],
  shared 1 0 [20190702, 20191231],
  shared 0 1 [20190712, 20200515, 20210528, 20220527, 20230525, 20240328, 20250124, 20260911],
  shared 1 0 [20190719],
  shared 8 0 [20190901],
  shared 0 1 [20190923],
  shared 1 0 [20190925, 20190925],
  shared 2 0 [20190930],
  shared 0 1 [20191001],
  shared 0 1 [20191001, 20140303, 20221001],
  shared 1 0 [20191005],
  shared 0 1 [20191025, 20200911, 20211029, 20220923, 20230929, 20241025, 20250926, 20261009],
  shared 0 1 [20191129, 20201113, 20211126, 20221223],
  shared 2 0 [20191201, 20230731],
  shared 0 6 [20191206],
  shared 0 2 [20191219],
  shared 1 0 [20191223]
]
theorem batch27_checked : batch27.all Group.check = true := by decide +kernel

def batch28 : List Group := [
  shared 1 0 [20191231],
  shared 10 1 [20200101],
  ⟨1, 0, [20200101, 20200101], [20200101], .multiplicity⟩,
  shared 2 0 [20200102, 20200430],
  shared 1 0 [20200215],
  shared 1 0 [20200218, 20200926],
  shared 1 0 [20200221],
  shared 1 0 [20200226],
  shared 0 1 [20200320],
  shared 4 0 [20200429],
  shared 2 0 [20200503],
  shared 1 0 [20200503, 20210705],
  shared 1 0 [20200503, 20210919],
  shared 0 1 [20200515, 20201113, 20211029, 20221223, 20231215, 20250221, 20251121, 20261120],
  shared 1 0 [20200531],
  shared 1 0 [20200612],
  shared 0 2 [20200619],
  shared 1 0 [20200619, 20200619],
  shared 0 6 [20200626],
  shared 2 0 [20200630],
  shared 1 0 [20200731],
  shared 8 0 [20200801],
  shared 0 1 [20200813],
  shared 1 0 [20200831],
  shared 7 0 [20200901],
  shared 4 0 [20201001],
  shared 0 1 [20201106],
  shared 1 0 [20201115],
  shared 4 0 [20201126],
  shared 1 0 [20201224],
  shared 1 0 [20201231],
  shared 1 0 [20210101],
  shared 1 0 [20210111],
  shared 1 0 [20210112, 20360111],
  shared 0 1 [20210118],
  shared 1 0 [20210224],
  shared 1 0 [20210226],
  shared 0 1 [20210301],
  shared 2 0 [20210331],
  shared 1 0 [20210430],
  shared 1 0 [20210502],
  shared 2 0 [20210511],
  shared 1 0 [20210511, 20210919],
  shared 1 0 [20210511, 20210919, 20210511, 20210718],
  shared 1 0 [20210511, 20220711, 20210919, 20210718, 20220711],
  shared 1 1 [20210531],
  shared 1 0 [20210601],
  shared 1 1 [20210702]
]
theorem batch28_checked : batch28.all Group.check = true := by decide +kernel

def batch29 : List Group := [
  shared 1 0 [20210702, 20221231],
  shared 4 0 [20210705],
  shared 1 0 [20210706, 20220602],
  shared 2 0 [20210717, 20220616],
  shared 1 0 [20210718, 20210801],
  shared 1 0 [20210722],
  shared 2 0 [20210723],
  shared 2 0 [20210728],
  shared 1 0 [20210731],
  shared 1 0 [20210831],
  shared 2 0 [20210901],
  shared 2 0 [20210912],
  shared 1 0 [20210920, 20220602],
  shared 1 0 [20210925, 20210725],
  shared 1 0 [20210926],
  shared 3 0 [20210926, 20211023],
  shared 2 0 [20210929],
  ⟨1, 0, [20210929, 20210930, 20360929], [20210930, 20360929, 20210929], .reordered⟩,
  shared 2 0 [20210930],
  shared 2 0 [20210930, 20360929],
  shared 0 1 [20211001],
  shared 0 2 [20211008],
  shared 2 0 [20211009],
  shared 3 0 [20211011],
  shared 0 2 [20211015],
  shared 2 0 [20211020],
  shared 3 0 [20211022],
  shared 1 0 [20211022, 20261021],
  shared 1 1 [20211029],
  shared 1 2 [20211101],
  shared 1 0 [20211110],
  shared 1 0 [20211119],
  shared 1 0 [20211201],
  shared 2 0 [20211219],
  shared 1 0 [20211219, 20200801, 20200906],
  shared 1 0 [20211231, 20211231],
  shared 2 0 [20220101],
  shared 0 1 [20220122],
  shared 1 0 [20220127],
  shared 0 7 [20220215],
  shared 3 0 [20220224],
  shared 1 0 [20220224, 20220327, 20220508],
  shared 1 0 [20220228],
  shared 1 0 [20220301],
  shared 2 0 [20220327],
  shared 0 7 [20220331],
  shared 2 0 [20220401],
  shared 2 0 [20220403, 20220416]
]
theorem batch29_checked : batch29.all Group.check = true := by decide +kernel

def batch30 : List Group := [
  shared 1 0 [20220404, 20220610],
  shared 0 1 [20220501],
  shared 2 0 [20220508],
  shared 1 0 [20220525],
  shared 5 0 [20220531],
  shared 1 0 [20220601],
  shared 1 0 [20220601, 20221130],
  shared 2 0 [20220602],
  shared 0 1 [20220624],
  shared 2 0 [20220630],
  shared 1 0 [20220701],
  shared 0 1 [20220704],
  shared 2 0 [20220711],
  shared 1 0 [20220730],
  shared 1 0 [20220731],
  shared 1 0 [20220831],
  shared 1 0 [20220901],
  shared 1 0 [20220914, 20221107, 20220914, 20221107],
  shared 0 3 [20221001],
  shared 1 0 [20221021],
  shared 1 0 [20221021, 20251017],
  shared 2 0 [20221101],
  shared 1 0 [20221209],
  shared 1 0 [20221231],
  shared 4 0 [20230101],
  shared 1 0 [20230222],
  shared 1 0 [20230223],
  shared 0 1 [20230303, 20240223, 20250509, 20260911],
  shared 4 0 [20230401],
  shared 1 0 [20230401, 20240331, 20240401, 20250331, 20250401, 20260331, 20260401, 20270331, 20270401, 20280331],
  shared 0 2 [20230501],
  shared 1 0 [20230601],
  shared 0 2 [20230616],
  shared 0 3 [20230630],
  shared 1 0 [20230701],
  shared 0 1 [20230703],
  shared 1 0 [20230731],
  shared 1 0 [20230830],
  shared 1 0 [20230831],
  shared 27 0 [20230901],
  shared 4 0 [20230901, 20230901],
  shared 1 0 [20230930],
  shared 1 0 [20230930, 20250831],
  shared 1 0 [20231012],
  shared 1 0 [20231020],
  shared 3 0 [20231025],
  shared 1 0 [20231030],
  shared 1 0 [20231115]
]
theorem batch30_checked : batch30.all Group.check = true := by decide +kernel

def batch31 : List Group := [
  shared 3 0 [20231201],
  shared 1 0 [20231223],
  shared 0 3 [20231229],
  shared 1 0 [20240101],
  shared 1 0 [20240124, 20240124],
  shared 0 5 [20240129],
  shared 2 0 [20240228],
  shared 0 1 [20240301],
  shared 1 0 [20240303],
  shared 1 3 [20240323],
  shared 0 1 [20240323, 19970630],
  shared 1 0 [20240330],
  shared 1 0 [20240401, 20250401],
  shared 0 2 [20240428],
  shared 1 0 [20240624, 20240624],
  shared 5 5 [20240701],
  shared 0 1 [20240701, 20240701],
  shared 1 0 [20240701, 20240701, 20240701, 20240701],
  shared 1 0 [20240705],
  shared 1 0 [20240705, 20240705, 20301231, 20240705, 20310101, 20241231, 20240705, 20240705],
  shared 1 0 [20240705, 20301231],
  shared 1 0 [20240705, 20301231, 20240705],
  shared 1 0 [20240705, 20301231, 20241231],
  shared 1 0 [20240731],
  shared 0 1 [20240818],
  shared 1 0 [20240924, 20240924],
  shared 2 1 [20241001],
  shared 1 0 [20241018],
  shared 0 5 [20241108],
  shared 1 0 [20241115],
  shared 0 2 [20241206],
  shared 0 3 [20241213],
  shared 1 0 [20241230],
  shared 1 0 [20241230, 20241230],
  shared 1 0 [20241230, 20241230, 20261229],
  shared 2 0 [20241231],
  shared 3 24 [20250101],
  shared 1 0 [20250116],
  shared 1 0 [20250201],
  shared 0 1 [20250214],
  shared 2 0 [20250226],
  shared 4 0 [20250301],
  shared 0 3 [20250328],
  shared 0 3 [20250411],
  shared 0 5 [20250501],
  shared 1 0 [20250506],
  shared 1 0 [20250512],
  shared 0 2 [20250523]
]
theorem batch31_checked : batch31.all Group.check = true := by decide +kernel

def batch32 : List Group := [
  shared 1 0 [20250529],
  shared 1 1 [20250530],
  shared 1 0 [20250531],
  shared 0 2 [20250615],
  shared 0 1 [20250620],
  shared 1 0 [20250624],
  shared 0 11 [20250711],
  shared 0 6 [20250713],
  shared 0 1 [20250725],
  shared 1 0 [20250731],
  shared 0 1 [20250801],
  shared 0 3 [20250824],
  shared 1 0 [20250901],
  shared 1 0 [20250905],
  shared 1 0 [20250905, 20270305],
  shared 0 3 [20251001],
  shared 0 1 [20251003],
  shared 1 0 [20251012],
  shared 1 0 [20251013, 20260413],
  shared 4 1 [20251101],
  shared 1 0 [20251115],
  shared 5 0 [20251126],
  shared 3 0 [20251201],
  shared 1 0 [20251201, 20251201, 20251201],
  shared 1 0 [20251231],
  shared 7 1 [20260101],
  ⟨1, 0, [20260101, 20251231], [20251231, 20260101], .reordered⟩,
  shared 1 0 [20260101, 20261231],
  ⟨1, 0, [20260101, 20270101], [20270101, 20260101], .reordered⟩,
  shared 3 0 [20260115],
  shared 5 0 [20260115, 20270114],
  shared 0 1 [20260120],
  shared 4 0 [20260125],
  shared 1 0 [20260226],
  shared 1 0 [20260226, 20260226],
  shared 4 0 [20260228],
  shared 2 0 [20260301],
  shared 1 0 [20260331],
  shared 1 0 [20260501],
  shared 1 0 [20260514, 20260601],
  ⟨0, 1, [20260529], [], .englishOnly⟩,
  shared 2 0 [20260531],
  shared 1 0 [20260630],
  shared 1 0 [20260717],
  shared 12 0 [20260731],
  shared 0 1 [20260731, 20260731],
  shared 1 0 [20260731, 20260731, 20260731, 20260731, 20260731, 20260731, 20260731],
  shared 5 0 [20260801]
]
theorem batch32_checked : batch32.all Group.check = true := by decide +kernel

def batch33 : List Group := [
  shared 2 0 [20260803],
  shared 1 0 [20260803, 20260803, 20260803, 20260803],
  shared 1 0 [20260901],
  shared 0 1 [20260920],
  shared 1 0 [20261021],
  shared 1 0 [20261114],
  shared 0 1 [20261116],
  shared 3 0 [20261127],
  shared 1 0 [20261127, 20261127],
  shared 1 0 [20261204],
  shared 1 0 [20270101],
  shared 3 0 [20270114],
  shared 1 0 [20270115],
  shared 1 0 [20270301],
  shared 1 0 [20270329],
  shared 1 0 [20270531],
  shared 1 0 [20270630, 20250101, 20240701, 20250101],
  shared 1 0 [20270731],
  shared 1 0 [20270801],
  shared 2 0 [20271231],
  shared 11 0 [20280101],
  shared 1 0 [20280520],
  shared 1 0 [20280521, 20280531],
  shared 1 0 [20280531],
  shared 1 0 [20280731],
  shared 1 0 [20280801],
  shared 1 0 [20290701],
  shared 7 0 [20470630]
]
theorem batch33_checked : batch33.all Group.check = true := by decide +kernel

def batches : List (List Group) := [batch00, batch01, batch02, batch03, batch04, batch05, batch06, batch07, batch08, batch09, batch10, batch11, batch12, batch13, batch14, batch15, batch16, batch17, batch18, batch19, batch20, batch21, batch22, batch23, batch24, batch25, batch26, batch27, batch28, batch29, batch30, batch31, batch32, batch33]

theorem allChecked : batches.all (fun xs => xs.all Group.check) = true := by
  simp only [batches, List.all_cons, List.all_nil, Bool.and_true,
    batch00_checked, batch01_checked, batch02_checked, batch03_checked, batch04_checked,
    batch05_checked, batch06_checked, batch07_checked, batch08_checked, batch09_checked,
    batch10_checked, batch11_checked, batch12_checked, batch13_checked, batch14_checked,
    batch15_checked, batch16_checked, batch17_checked, batch18_checked, batch19_checked,
    batch20_checked, batch21_checked, batch22_checked, batch23_checked, batch24_checked,
    batch25_checked, batch26_checked, batch27_checked, batch28_checked, batch29_checked,
    batch30_checked, batch31_checked, batch32_checked, batch33_checked]

theorem totals : (batches.map subtotal).foldl Counts.add {} =
    ⟨1612, 2310, 1154, 4447, 4447, 3373, 52, 14, 11, 6, 1, 7, 0⟩ := by decide +kernel

def questions : List Question := [
  ⟨"282", "s55", .editorial, 19970101, 19970701⟩,
  ⟨"386", "s7", .editorial, 19910101, 19910901⟩,
  ⟨"413H", "s16_1", .interval, 20020701, 20020630⟩,
  ⟨"413H", "s19B_1", .interval, 20020701, 20020630⟩,
  ⟨"50A", "s38_4", .body, 20020101, 20010101⟩,
  ⟨"558N", "s2", .sharedYear, 19771004, 19770926⟩,
  ⟨"60A", "s6H", .editorial, 20030505, 20030530⟩
]
end Snapshot
-- END weighted date pairs
inductive Side where
  | en | tc
  deriving Repr

/-- Lookup is deliberately limited to the reviewed unmatched tokens. A missing
    or non-unique question does not supply a cut-off. -/
def candidate (cap key : String) (kind : Context) (side : Side) : Option Nat :=
  match Snapshot.questions.filter (fun r =>
      r.chapter == cap && r.address == key && r.context == kind) with
  | [r] => some (match side with | .en => r.en | .tc => r.tc)
  | _ => none

def consensus (en tc : Option Bool) : Option Bool :=
  if en == tc then en else none

theorem splitIsUnknown (a b : Option Bool) (h : a ≠ b) : consensus a b = none := by
  simp [consensus, h]

theorem sameTokensStillNeedContext :
    classify [19841219, 19970701] [19970701, 19841219] = .reordered ∧
    classify [19970701, 19970701] [19970701] = .multiplicity ∧
    classify [19970701] [19970701, 19970702] = .subset ∧
    classify [19000229] [19000229] = .invalid ∧
    classify [20000229] [20000229] = .same := by decide +kernel

/-! ## Two controls for apparent differences -/
/-- At day precision the two endpoint formulations at Cap. 413H ss. 16(1)
    and 19B(1) describe the same interval. The gap between YYYYMMDD integers
    includes invalid June dates and July day zero. -/
theorem equivalentIntervals (day : Nat) (h : validDate day = true) :
    (19840901 ≤ day ∧ day < 20020701) ↔ (19840901 ≤ day ∧ day ≤ 20020630) := by
  obtain ⟨_, _, lo, hi⟩ := (HKLaw.Charter.validity day).mp h
  constructor
  · intro condition
    refine ⟨condition.1, ?_⟩
    by_cases bigger : day ≤ 20020630
    · exact bigger
    have june : day / 100 % 100 = 6 := by omega
    rw [june] at hi
    change day % 100 ≤ 30 at hi
    omega
  · omega

theorem intervalSources :
    candidate "413H" "s16_1" .interval .en = some 20020701 ∧
    candidate "413H" "s16_1" .interval .tc = some 20020630 ∧
    candidate "413H" "s19B_1" .interval .en = some 20020701 ∧
    candidate "413H" "s19B_1" .interval .tc = some 20020630 := by decide +kernel

/-- A manual same-year hypothesis for the WIPO meeting in Cap. 558N s. 2.
    The omitted component is MMDD. No cross-year inference is attempted. -/
def sameYearEndpoint (full mmdd : Nat) : Option Nat :=
  let day := (full / 10000) * 10000 + mmdd
  if validDate full && decide (mmdd < 10000) && validDate day then some day else none

theorem sharedYearControl :
    candidate "558N" "s2" .sharedYear .en = some 19771004 ∧
    candidate "558N" "s2" .sharedYear .tc = some 19770926 ∧
    sameYearEndpoint 19771004 926 = some 19770926 ∧
    sameYearEndpoint 19770926 1004 = some 19771004 ∧
    sameYearEndpoint 19770926 931 = none := by decide +kernel

/-! ## Cap. 50A by-law 38

Assume a registered student and an Institute examination. These tests concern
the named restrictions only. The programme, requirements and event dates
need evidence for the period under consideration. -/
namespace Examination

inductive Exam where
  | hksaNamedIn3
  | otherWithin4
  | otherInstituteExam
  deriving DecidableEq, Repr

structure Facts where
  application : Nat
  examination : Nat
  exam : Option Exam
  feePaidForExamYear : Option Bool
  councilRulesMet : Option Bool
  accountancyDegreeFromApprovedInstitute : Option Bool
  completedApprovedStudy : Option Bool
  deriving Repr

def earlierApplicant (f : Facts) : Option Bool :=
  if Qualifications.dated f.examination && Qualifications.dated f.application &&
      decide (f.application ≤ f.examination) then some (decide (f.application < 19990101))
  else none

/-- The exercise takes the stated range in paragraph (3) as inclusive. -/
def paragraph3 (f : Facts) : Option Bool :=
  conj (earlierApplicant f) (conj (f.exam.map (fun e => decide (e = .hksaNamedIn3)))
    (some (decide (19990101 ≤ f.examination ∧ f.examination ≤ 20011231))))

def applies4 (f : Facts) (side : Side) : Option Bool :=
  let start := candidate "50A" "s38_4" .body side
  conj (earlierApplicant f) (conj (f.exam.map (fun e => decide (e ≠ .otherInstituteExam)))
    (start.bind (Qualifications.since f.examination)))

def requirements4 (f : Facts) : Option Bool :=
  conj (conj f.feePaidForExamYear f.councilRulesMet)
    (disj f.accountancyDegreeFromApprovedInstitute f.completedApprovedStudy)

/-- A positive result identifies a restriction under (3) or (4). Failure
    to establish one gives no positive admission decision. -/
def restricted (f : Facts) (side : Side) : Option Bool :=
  disj (paragraph3 f) (conj (applies4 f side) ((requirements4 f).map (!·)))

theorem independentBar (f : Facts) (h : paragraph3 f = some true) (s : Side) :
    restricted f s = some true := by simp [restricted, h, disj]

def student : Facts :=
  ⟨19981101, 20010501, some .hksaNamedIn3, some true, some true, some false, some false⟩

theorem examDaySensitivity (day : Nat) (h : Qualifications.dated day = true) :
    Qualifications.since day 20020101 ≠ Qualifications.since day 20010101 ↔
      20010101 ≤ day ∧ day < 20020101 := by
  have a : Qualifications.dated 20010101 = true := by decide +kernel
  have b : Qualifications.dated 20020101 = true := by decide +kernel
  simp [Qualifications.since, Qualifications.before, h, a, b]
  omega

theorem differentTriggerCommonRestriction :
    applies4 student .en = some false ∧ applies4 student .tc = some true ∧
    restricted student .en = some true ∧ restricted student .tc = some true ∧
    restricted { student with examination := 20020101, completedApprovedStudy := some true } .en =
      some false ∧
    restricted { student with
      examination := 20020101
      feePaidForExamYear := some false
      completedApprovedStudy := some true } .tc = some true ∧
    restricted { student with examination := 20020101, completedApprovedStudy := none } .en =
      none := by decide +kernel

end Examination

/-! ## Three editorial questions. A comparison cannot appoint a commencement day. -/
namespace Editorial

/-- The local marker in Cap. 282 concerns s. 55(7) and Ord. 67 of 1996 only. -/
def accident67 (day : Nat) (side : Side) :=
  Qualifications.Saving.accident (Qualifications.Saving.exampleAccident day)
    (candidate "282" "s55" .editorial side)

theorem sameAccidentControl :
    accident67 19970501 .en = .outside ∧
    accident67 19970501 .tc = .engaged (.excludeChangesAndKeepPriorLaw .ord67of1996) ∧
    Qualifications.Saving.accident (Qualifications.Saving.exampleAccident 19970501) none =
      .unknown := by decide +kernel

/-- Cap. 386 s. 7(2)(a). Evidence of having been the relevant Fund beneficiary
    immediately before a specified operation day. The record does not impute
    an observation for a different day. -/
structure PriorStatus where
  operationDay : Nat
  beneficiaryImmediatelyBefore : Bool
  deriving Repr

def fundGround (day : Option Nat) (status : List PriorStatus) : Option Bool := do
  let d ← day
  if !(Qualifications.dated d) then none else
    match status.filter (·.operationDay == d) with
    | [x] => some x.beneficiaryImmediatelyBefore
    | _ => none

inductive Stage where
  | consultBeforeDetermination | oneGroundShown | groundAbsent | unknown
  deriving DecidableEq, Repr

/-- Only this evidential route to s. 7(2) is tested. Assume a s. 7(1)
    application and the specified level of proof for each recorded fact.
    Section 8 calls for consultation before determining an application. -/
def fund (status : List PriorStatus) (consulted : Option Bool) (side : Side) : Stage :=
  match fundGround (candidate "386" "s7" .editorial side) status with
  | some false => .groundAbsent
  | none => .unknown
  | some true => match consulted with
    | some false => .consultBeforeDetermination
    | some true => .oneGroundShown
    | none => .unknown

theorem distinctOccasions :
    fund [⟨19910901, true⟩] (some false) .tc = .consultBeforeDetermination ∧
    fund [⟨19910901, true⟩] (some true) .en = .unknown ∧
    fund [⟨19910101, false⟩, ⟨19910901, true⟩] (some true) .en = .groundAbsent ∧
    fund [⟨19910101, false⟩, ⟨19910901, true⟩] (some true) .tc = .oneGroundShown ∧
    fundGround (some 19910901) [⟨19910901, true⟩, ⟨19910901, false⟩] = none := by decide +kernel

/-- Cap. 60A reg. 6H. An end notice must cover the relevant class. Evidence
    that no endpoint has been reached can only be used through the checked day.
    A day-only query leaves the midnight boundary itself for review. -/
inductive EndEvidence where
  | relevantNotice (midnightDay : Nat)
  | stillOpenThrough (verifiedDay : Nat)
  | missing
  deriving Repr

def schedule8 (day : Nat) (evidence : EndEvidence) (side : Side) : Option Bool := do
  let start ← candidate "60A" "s6H" .editorial side
  let started ← Qualifications.since day start
  if !started then return false
  match evidence with
  | .missing => none
  | .stillOpenThrough verified =>
    if Qualifications.dated verified && decide (day ≤ verified) then some true else none
  | .relevantNotice last =>
    if !(Qualifications.dated last) || decide (last < start) || last == day then none
    else some (decide (day < last))

theorem classSpecificEnd :
    schedule8 20030520 (.stillOpenThrough 20030530) .en = some true ∧
    schedule8 20030520 (.stillOpenThrough 20030530) .tc = some false ∧
    schedule8 20030601 .missing .tc = none ∧
    schedule8 20030601 (.stillOpenThrough 20030530) .tc = none ∧
    schedule8 20030601 (.relevantNotice 20030601) .en = none ∧
    schedule8 20030602 (.relevantNotice 20030601) .tc = some false := by decide +kernel

end Editorial
end HKLaw.DatePairs
