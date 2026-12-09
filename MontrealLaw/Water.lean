import Std
import Std.Time

/-!
# Montréal bylaw 13-023, articles 3, 8, 10, 11 and 17

The portable-watering evaluator takes a Montréal local date and clock time,
equipment, vegetation, weather, works, runoff and applicable notice terms.
The original dry-evening examples are preserved as special cases.
See notes/water.md for the clause map and limits.
-/

namespace MontrealLaw.Water

/-- The day is one-based. Construction as an offset excludes dates 0 and 32.
Month length and the actual civil date remain external facts. -/
structure DayOfMonth where
  offset : Fin 31
  deriving DecidableEq, Repr

def dayNumber (d : DayOfMonth) : Nat := d.offset.val + 1

/-- Article 8 compares the building number to the calendar day, which restarts
at one each month. -/
def sameParity (address : Nat) (day : DayOfMonth) : Bool :=
  address % 2 == dayNumber day % 2

structure Evening where
  address : Nat
  day : DayOfMonth
  /-- Factual input: this lawn is new and falls in article 11's 15-day period. -/
  qualifyingNewLawn : Bool := false
  /-- The watering would send water into the street or onto a neighbour's property. -/
  runoff : Bool := false
  /-- A public notice prohibits this use at this location and time. -/
  prohibitedByNotice : Bool := false
  deriving Repr

/-- Competing readings of art. 11 for a qualifying new lawn in dry weather. -/
inductive Article11Hours where
  | retainWindow
  | waiveWindow
  deriving DecidableEq, Repr

/-- Competing readings of art. 11's effect on art. 8's rain condition. -/
inductive Article11Rain where
  | retainDryWeather
  | waiveDryWeather
  deriving DecidableEq, Repr

/-- Art. 8 is the ordinary route. Art. 11 supplies a separate route that
always waives parity. Its effects on the hours and rain conditions are explicit. -/
def portableSchedule (parity withinWindow dry qualifies : Bool)
    (hours : Article11Hours) (rain : Article11Rain) : Bool :=
  (dry && withinWindow && parity) ||
    (qualifies && (withinWindow || hours == .waiveWindow) &&
      (dry || rain == .waiveDryWeather))

/-- The caller supplies whether the time falls within art. 8's 20:00–23:00
window. Both readings waive address parity for a qualifying new lawn. -/
def passesInDryWeather (e : Evening) (withinWindow : Bool) (reading : Article11Hours) :
    Bool :=
  !e.prohibitedByNotice && !e.runoff &&
    portableSchedule (sameParity e.address e.day) withinWindow true e.qualifyingNewLawn
      reading .retainDryWeather

/-- The original 21:00 scenario is strictly inside the art. 8 time window. -/
def passes (e : Evening) : Bool := passesInDryWeather e true .retainWindow

/-- Both readings give exactly the same answer at 21:00 for every input. -/
theorem evening_readings_agree (e : Evening) :
    passes e = passesInDryWeather e true .waiveWindow := by
  simp [passes, passesInDryWeather, portableSchedule]

/-- Precisely when the interpretation matters. At noon on a dry day the
readings diverge for a qualifying new lawn unless runoff or a notice blocks it. -/
theorem hours_readings_differ_iff (e : Evening) (withinWindow : Bool) :
    passesInDryWeather e withinWindow .retainWindow ≠
      passesInDryWeather e withinWindow .waiveWindow ↔
    withinWindow = false ∧ e.qualifyingNewLawn = true ∧
      e.prohibitedByNotice = false ∧ e.runoff = false := by
  cases withinWindow <;> cases hn : e.qualifyingNewLawn <;>
    cases hp : e.prohibitedByNotice <;> cases hr : e.runoff <;>
    simp [passesInDryWeather, portableSchedule, hn, hp, hr]

/-- A qualifying new lawn passes the date test on any day, but runoff and
a notice covering this use still defeat it. -/
theorem new_lawn_iff (e : Evening) (h : e.qualifyingNewLawn = true) :
    passes e = true ↔ e.prohibitedByNotice = false ∧ e.runoff = false := by
  simp [passes, passesInDryWeather, portableSchedule, h]

theorem runoff_blocks (e : Evening) (h : e.runoff = true) : passes e = false := by
  simp [passes, passesInDryWeather, portableSchedule, h]

theorem applicable_notice_blocks (e : Evening) (h : e.prohibitedByNotice = true) :
    passes e = false := by
  simp [passes, passesInDryWeather, portableSchedule, h]

private def evening (address : Nat) (n : Fin 31) : Evening :=
  { address, day := ⟨n⟩ }

/-- July 31 and August 1 are consecutive odd dates. -/
theorem odd_address_two_evenings :
    passes (evening 101 30) = true ∧ passes (evening 101 0) = true := by decide

/-- July 30 and August 2 work for 100; neither intervening evening does. -/
theorem even_address_three_day_gap :
    passes (evening 100 29) = true ∧ passes (evening 100 30) = false ∧
    passes (evening 100 0) = false ∧ passes (evening 100 1) = true := by decide

/-- A qualifying new lawn changes the outcome of the August 1 example. -/
theorem new_lawn_changes_even_address_example :
    passes (evening 100 0) = false ∧
    passes { evening 100 0 with qualifyingNewLawn := true } = true := by decide

open Std.Time

/-- The text gives 20:00 to 23:00. Both conventions start at 20:00.
This switch affects only the exact instant 23:00:00, including nanoseconds. -/
inductive ClosingInstant where
  | exclude | include
  deriving DecidableEq, Repr

def article8Window (closing : ClosingInstant) (clock : PlainTime) : Bool :=
  let now := clock.toNanoseconds.val
  let first := time("20:00:00").toNanoseconds.val
  let last := time("23:00:00").toNanoseconds.val
  decide (first ≤ now ∧ (now < last ∨ (now = last ∧ closing = .include)))

inductive FirstWorkDay where
  | startDate | followingDate
  deriving DecidableEq, Repr

/-- Fifteen successive local civil dates. The start-date reading still
requires the work to have begun at the time of watering. -/
def inWorkPeriod (first : FirstWorkDay) (began now : PlainDateTime) : Bool :=
  let elapsed := now.date.toEpochDay.val - began.date.toEpochDay.val
  let firstOffset : Int := if first = .startDate then 0 else 1
  decide (began.toWallTime.toNanoseconds.val ≤ now.toWallTime.toNanoseconds.val ∧
    firstOffset ≤ elapsed ∧ elapsed < firstOffset + 15)

inductive Equipment where
  | portableSprinkler | soakerHose | handWatering | automatic | other
  deriving DecidableEq, Repr

inductive Planting where
  | ordinaryVegetation
  | newLawn (workBegan : PlainDateTime)
  | newTreeOrShrubPlanting (workBegan : PlainDateTime)
  | newLandscaping (workBegan : PlainDateTime)
  | nonVegetation
  deriving Repr

def qualifiesUnder11 (planting : Planting) (first : FirstWorkDay) (now : PlainDateTime) : Bool :=
  match planting with
  | .newLawn began | .newTreeOrShrubPlanting began | .newLandscaping began =>
    inWorkPeriod first began now
  | .ordinaryVegetation | .nonVegetation => false

inductive Purpose where
  | ordinary | commercialOrInstitutionalHorticulturalProduction | fireProtection
  deriving DecidableEq, Repr

inductive Weather where
  | raining | notRaining
  deriving DecidableEq, Repr

/-- Terms of an actual art. 17 public notice, normalized to local inclusive
start and exclusive end. The spatial and use exclusions come from the notice. -/
structure Notice where
  coversUseAndSector : Bool
  starts : PlainDateTime
  endsBefore : PlainDateTime
  deriving Repr

def Notice.blocks (notice : Notice) (now : PlainDateTime) : Bool :=
  let t := now.toWallTime.toNanoseconds.val
  notice.coversUseAndSector && decide
    (notice.starts.toWallTime.toNanoseconds.val ≤ t ∧ t < notice.endsBefore.toWallTime.toNanoseconds.val)

structure Watering where
  now : PlainDateTime
  address : Nat
  equipment : Equipment
  planting : Planting
  weather : Weather
  inCity : Bool
  aqueductWater : Bool
  purpose : Purpose
  /-- Art. 10: water flows into the street or onto a neighbouring property. -/
  runoff : Bool
  notices : List Notice
  deriving Repr

def inPortableScope (w : Watering) : Bool :=
  w.inCity && w.aqueductWater && w.purpose == .ordinary &&
    (w.equipment == .portableSprinkler || w.equipment == .soakerHose) &&
    (match w.planting with | .nonVegetation => false | _ => true)

structure Reading where
  closing : ClosingInstant
  firstWorkDay : FirstWorkDay
  hours : Article11Hours
  rain : Article11Rain
  deriving Repr

/-- Entry point: none means this portable-watering analysis is inapplicable.
A true result covers only the selected clauses and the stated reading. -/
def assessPortable (w : Watering) (r : Reading) : Option Bool :=
  if !inPortableScope w then none else
  let parity := w.address % 2 == w.now.date.day.val.toNat % 2
  some (!w.runoff && !(w.notices.any (fun n => n.blocks w.now)) &&
    portableSchedule parity (article8Window r.closing w.now.time) (w.weather == .notRaining)
      (qualifiesUnder11 w.planting r.firstWorkDay w.now) r.hours r.rain)

/-- A characterization of the ordinary rule on *every* in-scope established
planting, for all valid dates, clocks, equipment and lists of notice terms. -/
theorem established_article8_iff (w : Watering) (r : Reading)
    (scope : inPortableScope w = true) (established : w.planting = .ordinaryVegetation) :
    assessPortable w r = some true ↔
      w.runoff = false ∧ (∀ n ∈ w.notices, n.blocks w.now = false) ∧
      w.weather = .notRaining ∧ article8Window r.closing w.now.time = true ∧
      w.address % 2 = w.now.date.day.val.toNat % 2 := by
  simp [assessPortable, scope, established, qualifiesUnder11, portableSchedule, and_assoc]

/-- The regular window opens at 20:00, and the instant after 23:00 lies outside
under either convention. At exactly 23:00 the endpoint choice is observable. -/
theorem article8_clock_boundaries (closing : ClosingInstant) :
    article8Window closing time("19:59:59") = false ∧
    article8Window closing time("20:00:00") = true ∧
    article8Window closing time("22:59:59") = true ∧
    article8Window .exclude time("23:00:00") = false ∧
    article8Window .include time("23:00:00") = true ∧
    article8Window closing time("23:00:01") = false := by
  cases closing <;> decide

/-- July 31 work crossing a month boundary. Both readings cover August 14;
only the following-date reading covers August 15. Neither covers August 16
or the morning before the works actually began. -/
theorem work_period_boundaries (first : FirstWorkDay) :
    let began := datetime("2026-07-31T14:00:00")
    inWorkPeriod first began datetime("2026-07-31T09:00:00") = false ∧
    inWorkPeriod .startDate began datetime("2026-07-31T21:00:00") = true ∧
    inWorkPeriod .followingDate began datetime("2026-07-31T21:00:00") = false ∧
    inWorkPeriod first began datetime("2026-08-14T21:00:00") = true ∧
    inWorkPeriod .startDate began datetime("2026-08-15T21:00:00") = false ∧
    inWorkPeriod .followingDate began datetime("2026-08-15T21:00:00") = true ∧
    inWorkPeriod first began datetime("2026-08-16T21:00:00") = false := by
  cases first <;> decide

private def july15 : Watering := {
  now := datetime("2026-07-15T21:00:00"), address := 101, equipment := .portableSprinkler,
  planting := .ordinaryVegetation, weather := .notRaining, inCity := true,
  aqueductWater := true, purpose := .ordinary, runoff := false, notices := [] }

/-- One clause at a time changes the answer on an established residential lawn.
Hand watering and commercial horticultural production are outside this evaluator. -/
theorem article8_counterexamples (r : Reading) :
    assessPortable july15 r = some true ∧
    assessPortable { july15 with weather := .raining } r = some false ∧
    assessPortable { july15 with address := 100 } r = some false ∧
    assessPortable { july15 with now := datetime("2026-07-15T12:00:00") } r = some false ∧
    assessPortable { july15 with runoff := true } r = some false ∧
    assessPortable { july15 with equipment := .soakerHose } r = some true ∧
    assessPortable { july15 with equipment := .handWatering } r = none ∧
    assessPortable { july15 with purpose := .commercialOrInstitutionalHorticulturalProduction } r = none := by
  rcases r with ⟨closing, first, hours, rain⟩
  cases closing <;> exact ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

private def julyNotice : Notice := {
  coversUseAndSector := true
  starts := datetime("2026-07-15T20:30:00")
  endsBefore := datetime("2026-07-15T22:00:00") }

/-- Changing the notice's sector or the end of its effective period changes
the result without any change in schedule, weather, property or equipment. -/
theorem applicable_notice_witnesses (r : Reading) :
    assessPortable { july15 with notices := [julyNotice] } r = some false ∧
    assessPortable { july15 with notices := [{ julyNotice with coversUseAndSector := false }] } r =
      some true ∧
    assessPortable { july15 with now := datetime("2026-07-15T22:00:00"), notices := [julyNotice] } r =
      some true := by
  rcases r with ⟨closing, first, hours, rain⟩
  cases closing <;> exact ⟨rfl, rfl, rfl⟩

/-- A newly seeded lawn on a wrong-parity rainy noon inside the 15-day period.
Passing this scenario requires **both** the hours waiver and the rain waiver. -/
theorem new_lawn_rainy_noon (r : Reading) :
    let w := { july15 with
      address := 100, now := datetime("2026-07-15T12:00:00"), weather := .raining,
      planting := .newLawn datetime("2026-07-02T09:00:00") }
    assessPortable w r = some true ↔ r.hours = .waiveWindow ∧ r.rain = .waiveDryWeather := by
  rcases r with ⟨closing, first, hours, rain⟩
  cases closing <;> cases first <;> cases hours <;> cases rain <;> decide

end MontrealLaw.Water
