import Std

/-!
# Outremont AO-637, articles 32–34 (September 2025), printed pp. 17–18

One vehicle, inside the borough, in one assessment period of 60 minutes.
Use total stationary engine-running time in that period, expressed in seconds.
The factual circumstances below must hold for the time being assessed. Mixed
uses, changing circumstances and disputed classifications require separate
assessment. The temperature input is the hourly Montréal–Trudeau observation
specified by article 34. See notes/outremont-idling.md.
-/
namespace MontrealLaw.Idling

inductive Month
  | jan | feb | mar | apr | may | jun | jul | aug | sep | oct | nov | dec
  deriving DecidableEq

/-- Article 33(2°): 1 November through 31 March. -/
def Month.winterTaxiSeason : Month → Bool
  | .nov | .dec | .jan | .feb | .mar => true
  | _ => false

inductive Power
  | combustion | hybrid | electric
  deriving DecidableEq

/-- The uses and conditions in article 33(1°–10°) can overlap. -/
structure Facts where
  power : Power := .combustion
  stationary : Bool := true
  month : Month
  airportCelsius : Rat
  occupantPresent : Bool := false
  /-- The engine heats or cools the cabin because of the occupant's presence. -/
  climateForOccupant : Bool := false
  emergencyVehicle : Bool := false
  taxiInUse : Bool := false
  enginePreservesFoodTemperature : Bool := false
  stoppedByTrafficOrSignal : Bool := false
  frostOrGlazeDuringNecessarySafetyWork : Bool := false
  armouredSecurityVehicle : Bool := false
  heavyVehicleRequiredPretripInspection : Bool := false
  publicUtilityWork : Bool := false
  publicOrSchoolTransport : Bool := false

/-- Excluded entirely from this subsection, including hybrid vehicles under 33(7°). -/
def excluded (f : Facts) : Bool :=
  f.emergencyVehicle || (f.taxiInUse && f.month.winterTaxiSeason && f.occupantPresent) ||
  f.enginePreservesFoodTemperature || f.stoppedByTrafficOrSignal ||
  f.frostOrGlazeDuringNecessarySafetyWork || f.armouredSecurityVehicle ||
  (f.power != .combustion) || f.heavyVehicleRequiredPretripInspection ||
  f.publicUtilityWork || f.publicOrSchoolTransport

/-- Article 33(11°) has strict temperature cutoffs and separate occupancy and use tests. -/
def climateAllowance (f : Facts) : Bool :=
  (decide (f.airportCelsius < 0) || decide (25 < f.airportCelsius)) &&
  f.occupantPresent && f.climateForOccupant

inductive Limit
  | outsideRule
  | capped (seconds : Nat)
  deriving DecidableEq, Repr

def limit (f : Facts) : Limit :=
  if !f.stationary || excluded f then .outsideRule
  else if climateAllowance f then .capped 180 else .capped 10

/-- An observed total in a single 60-minute period. Exact fractional seconds are allowed. -/
abbrev PeriodSeconds := {s : Rat // 0 ≤ s ∧ s ≤ 3600}

def exceedsLimit (f : Facts) (elapsed : PeriodSeconds) : Bool :=
  match limit f with
  | .outsideRule => false
  | .capped n => decide ((n : Rat) < elapsed.val)

/-- Paragraph-by-paragraph legal specification of article 33(1°–10°).
The facts are shared with the evaluator; the connective structure and the
calendar and power tests here are given directly as propositions. -/
def listedExclusion (f : Facts) : Prop :=
  f.emergencyVehicle = true ∨
  (f.taxiInUse = true ∧ f.occupantPresent = true ∧
    (f.month = .nov ∨ f.month = .dec ∨ f.month = .jan ∨ f.month = .feb ∨ f.month = .mar)) ∨
  f.enginePreservesFoodTemperature = true ∨ f.stoppedByTrafficOrSignal = true ∨
  f.frostOrGlazeDuringNecessarySafetyWork = true ∨ f.armouredSecurityVehicle = true ∨
  (f.power = .hybrid ∨ f.power = .electric) ∨ f.heavyVehicleRequiredPretripInspection = true ∨
  f.publicUtilityWork = true ∨ f.publicOrSchoolTransport = true

def qualifyingClimateUse (f : Facts) : Prop :=
  (f.airportCelsius < 0 ∨ 25 < f.airportCelsius) ∧
    f.occupantPresent = true ∧ f.climateForOccupant = true

private theorem winter_iff (m : Month) : m.winterTaxiSeason = true ↔
    m = .nov ∨ m = .dec ∨ m = .jan ∨ m = .feb ∨ m = .mar := by cases m <;> decide

private theorem combustion_test (p : Power) : (p != .combustion) = true ↔
    p = .hybrid ∨ p = .electric := by cases p <;> decide

theorem excluded_iff (f : Facts) : excluded f = true ↔ listedExclusion f := by
  simp only [excluded, listedExclusion, Bool.or_eq_true, Bool.and_eq_true,
    winter_iff, combustion_test]
  grind

theorem climate_iff (f : Facts) : climateAllowance f = true ↔ qualifyingClimateUse f := by
  simp [climateAllowance, qualifyingClimateUse, and_assoc]

/-- Independent clause reading: first meet art. 32's positive elements, then
rule out both the exclusions and the specific three-minute allowance. -/
def nuisanceUnder32 (f : Facts) (elapsed : PeriodSeconds) : Prop :=
  f.stationary = true ∧ 10 < elapsed.val ∧ ¬ listedExclusion f ∧
    ¬ (qualifyingClimateUse f ∧ elapsed.val ≤ 180)

theorem exceeds_iff_nuisance (f : Facts) (elapsed : PeriodSeconds) :
    exceedsLimit f elapsed = true ↔ nuisanceUnder32 f elapsed := by
  unfold nuisanceUnder32
  rw [← excluded_iff, ← climate_iff]
  cases hs : f.stationary <;> cases he : excluded f <;> cases hc : climateAllowance f <;>
    simp [exceedsLimit, limit, hs, he, hc] <;> grind

/-- For every ordinary in-scope case, requiring both the city guide's general
three-minute limit and the borough limit always has a feasible duration. -/
theorem ten_seconds_meets_both (f : Facts) (elapsed : PeriodSeconds) (short : elapsed.val ≤ 10) :
    elapsed.val ≤ 180 ∧ exceedsLimit f elapsed = false := by
  constructor
  · grind
  · cases h : exceedsLimit f elapsed
    · rfl
    · have breach := (exceeds_iff_nuisance f elapsed).mp h
      have tooLong := breach.2.1
      grind

/-- Compare with a fixed three-minute ceiling. The public guide comparison in
the notes is limited to ordinary gasoline cars to which that nominal figure applies. -/
theorem three_minute_comparison_iff (f : Facts) (elapsed : PeriodSeconds)
    (stopped : f.stationary = true) (ordinary : excluded f = false) :
    (elapsed.val ≤ 180 ∧ exceedsLimit f elapsed = true) ↔
      climateAllowance f = false ∧ 10 < elapsed.val ∧ elapsed.val ≤ 180 := by
  rw [exceeds_iff_nuisance]
  unfold nuisanceUnder32
  rw [← excluded_iff, ← climate_iff]
  cases climateAllowance f <;> simp [stopped, ordinary] <;> grind

private def summerCar : Facts := {month := .jul, airportCelsius := 30}
private def oneMinute : PeriodSeconds := ⟨60, by decide⟩
#guard exceedsLimit summerCar oneMinute
#guard !exceedsLimit { summerCar with occupantPresent := true, climateForOccupant := true } oneMinute
#guard exceedsLimit { summerCar with airportCelsius := 25, occupantPresent := true, climateForOccupant := true } oneMinute
#guard limit { summerCar with airportCelsius := 0, occupantPresent := true, climateForOccupant := true } == .capped 10
#guard limit { summerCar with month := .mar, taxiInUse := true, occupantPresent := true } == .outsideRule
#guard limit { summerCar with month := .apr, taxiInUse := true, occupantPresent := true } == .capped 10
#guard limit { summerCar with power := .hybrid } == .outsideRule

end MontrealLaw.Idling
