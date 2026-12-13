import HKLaw.Charter
import HKLaw.Timeline

/-!
# Civil dates at the input boundary

Public readers use Gregorian dates encoded as YYYYMMDD, without time zone
conversion. A valid date alone supplies no evidence of legal commencement.
-/
namespace HKLaw.Charter

def validDate (n : Nat) : Bool := decide (1000 ≤ n / 10000) && Timeline.validDay n

def validNumber (book key : String) (n : Nat) : Bool :=
  if key.endsWith "Date" then
    validDate n && (book != "AnnexIII" || key != "eventDate" || decide (n ≤ Data.observedThrough))
  else if key == "minuteOfDay" then decide (n < 1440)
  else true

theorem validity (n : Nat) :
    validDate n = true ↔ 1000 ≤ n / 10000 ∧ n / 10000 ≤ 9999 ∧
      1 ≤ n % 100 ∧ n % 100 ≤ Timeline.monthDays (n / 10000) (n / 100 % 100) := by
  simp [validDate, Timeline.validDay]
  omega

theorem dateChecks :
    validDate 19000229 = false ∧ validDate 20000229 = true ∧ validDate 20240229 = true ∧
    validDate 20260229 = false ∧ validDate 20261301 = false ∧ validDate 20260431 = false ∧
    validDate 20260300 = false ∧ validNumber "AnnexIII" "eventDate" 20261212 = true ∧
    validNumber "AnnexIII" "eventDate" 20261213 = false ∧
    validNumber "BL" "leaseExpiryDate" 20470630 = true ∧
    validNumber "AnnexIII" "minuteOfDay" 1440 = false := by decide +kernel

end HKLaw.Charter
