import Std

/-!
# Residential heating in Montréal

Bylaw 03-096, ss. 1, 34, 37 and 38, consolidated September 1, 2026,
and bylaw 23-016, s. 14, consolidated January 1, 2026.
Temperatures are signed integers in tenths of a degree Celsius.
Assume an ordinary dwelling within the bylaw's scope. See `notes/housing.md`.
-/
namespace MontrealLaw.Housing

/-- Section 37 sets a minimum heating *capacity* for an occupied habitable room.
Below −23°C the section supplies no numerical fallback. -/
def capacityTarget (outside : Int) : Option Int :=
  if -230 ≤ outside then some 210 else none

/-- Section 38 applies to these areas. Its minimum concerns the temperature
maintained by the installation, even in weather below the s. 37 cutoff. -/
inductive Section38Area where
  | vacantDwelling | nonHabitable
  deriving DecidableEq, Repr

def maintainedTarget (_area : Section38Area) : Int := 150

/-- Test s. 37 against the capacity of working, permanently installed equipment. -/
def habitableHeat (outside : Int) (workingPermanent : Bool)
    (canMaintain : Int) : Prop :=
  workingPermanent = true ∧
    match capacityTarget outside with
    | some minimum => minimum ≤ canMaintain
    | none => True

/-- Under s. 38 the last argument is the temperature the installation actually
maintains. A single spot measurement need not establish this value. -/
def heatMaintained (area : Section38Area) (permanent : Bool)
    (maintainedTemperature : Int) : Prop :=
  permanent = true ∧ maintainedTarget area ≤ maintainedTemperature

theorem habitableHeat_iff (outside capacity : Int) (working : Bool) :
    habitableHeat outside working capacity ↔
      working = true ∧ (-230 ≤ outside → 210 ≤ capacity) := by
  by_cases weather : -230 ≤ outside <;> simp [habitableHeat, capacityTarget, weather]

/-- Apply the capability test to each of two occupied habitable rooms in one dwelling. -/
def bothRooms (outside : Int) (first second : Int) : Prop :=
  habitableHeat outside true first ∧ habitableHeat outside true second

/-- The wording is strictly "below". A tenth of a degree crosses the boundary. -/
theorem exact_cold_boundary :
    capacityTarget (-230) = some 210 ∧
    capacityTarget (-231) = none := by decide

/-- Even in deeper cold, section 37 still requires working permanent equipment. -/
theorem failed_equipment_never_passes (outside capacity : Int) :
    ¬ habitableHeat outside false capacity := by
  intro h
  exact Bool.noConfusion h.1

/-- At and above the cutoff, one under-capacity room defeats the two-room test,
regardless of the other room's heating capacity. -/
theorem one_cold_room (outside first second : Int)
    (weather : -230 ≤ outside) (shortfall : second < 210) :
    ¬ bothRooms outside first second := by
  intro h
  have enough : 210 ≤ second := ((habitableHeat_iff _ _ _).mp h.2).2 weather
  omega

/-- The average of 22°C and 20°C is 21°C, but one room still misses the s. 37 test. -/
theorem average_is_insufficient :
    (220 + 200 : Int) = 2 * 210 ∧ ¬ bothRooms (-230) 220 200 := by
  exact ⟨by decide, one_cold_room _ _ _ (by decide) (by decide)⟩

/-- At 15.0°C the numerical floor is met in either s. 38 area. At 14.9°C
it is missed. This test has no outdoor-temperature input. -/
theorem section38_boundary (area : Section38Area) :
    heatMaintained area true 150 ∧ ¬ heatMaintained area true 149 := by
  simp [heatMaintained, maintainedTarget]

/-- Bylaw 23-016, s. 14, in a wholly vacant building designed for heating.
The installation is permanent and in good condition throughout. At every
instant it must both permit and actually maintain at least 10°C. For comparison
with a dwelling, the scenario has spatially uniform indoor temperature. -/
def vacantBuildingHeat {Time : Type} (permanent working : Bool)
    (capacity maintained : Time → Int) : Prop :=
  permanent = true ∧ working = true ∧
    ∀ t, 100 ≤ capacity t ∧ 100 ≤ maintained t

/-- On a history the installation can actually sustain, adding 03-096, s. 38
for a vacant dwelling raises the joint floor to 15°C at every instant. -/
theorem overlapping_floors_iff {Time : Type} (permanent working : Bool)
    (capacity maintained : Time → Int) (feasible : ∀ t, maintained t ≤ capacity t) :
    vacantBuildingHeat permanent working capacity maintained ∧
      (∀ t, heatMaintained .vacantDwelling permanent (maintained t)) ↔
    permanent = true ∧ working = true ∧ ∀ t, 150 ≤ maintained t := by
  constructor
  · rintro ⟨⟨hp, hw, _⟩, hDwelling⟩
    exact ⟨hp, hw, fun t => (hDwelling t).2⟩
  · rintro ⟨hp, hw, hFloor⟩
    constructor
    · refine ⟨hp, hw, fun t => ?_⟩
      have ten : 100 ≤ maintained t := Int.le_trans (by decide : (100 : Int) ≤ 150) (hFloor t)
      exact ⟨Int.le_trans ten (feasible t), ten⟩
    · exact fun t => ⟨hp, hFloor t⟩

/-- A steady 12°C satisfies the building floor and misses the dwelling floor.
A steady 15°C satisfies both. Both examples use a permanent working system
capable of 21°C throughout. -/
theorem vacant_heat_witnesses {Time : Type} :
    vacantBuildingHeat true true (fun _ : Time => 210) (fun _ => 120) ∧
    ¬ heatMaintained .vacantDwelling true 120 ∧
    vacantBuildingHeat true true (fun _ : Time => 210) (fun _ => 150) ∧
    heatMaintained .vacantDwelling true 150 := by
  simp [vacantBuildingHeat, heatMaintained, maintainedTarget]

end MontrealLaw.Housing
