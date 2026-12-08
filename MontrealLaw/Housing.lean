import Std

/-!
# Residential heating in Montréal

Bylaw 03-096, ss. 1, 34, 37 and 38, consolidated September 1, 2026.
Temperatures are signed integers in tenths of a degree Celsius.
Assume an ordinary dwelling within the bylaw's scope. See `notes/housing.md`.
-/
namespace MontrealLaw.Housing

/-- For s. 37 the target concerns what the heating system can maintain.
Section 38 separately specifies a temperature to maintain. -/
inductive Area where
  | occupiedHabitable | vacantDwelling | nonHabitable
  deriving DecidableEq, Repr

/-- Only the numerical requirement in the indicated provision.
`none` means that this wording supplies no numeric target in the case. -/
def target (area : Area) (outside : Int) : Option Int :=
  match area with
  | .occupiedHabitable => if -230 ≤ outside then some 210 else none
  | .vacantDwelling | .nonHabitable => some 150

/-- A missing or nonfunctional permanent installation cannot pass the equipment test.
The cold-weather threshold changes only the numerical part of s. 37. -/
def habitableHeat (outside : Int) (workingPermanent : Bool)
    (canMaintain : Int) : Prop :=
  workingPermanent = true ∧ (-230 ≤ outside → 210 ≤ canMaintain)

/-- Apply the capability test to each of two occupied habitable rooms in one dwelling. -/
def bothRooms (outside : Int) (first second : Int) : Prop :=
  habitableHeat outside true first ∧ habitableHeat outside true second

/-- The wording is strictly "below". A tenth of a degree crosses the boundary. -/
theorem exact_cold_boundary :
    target .occupiedHabitable (-230) = some 210 ∧
    target .occupiedHabitable (-231) = none := by decide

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
  have enough : 210 ≤ second := h.2.2 weather
  omega

/-- The average of 22°C and 20°C is 21°C, but one room still misses the s. 37 test. -/
theorem average_is_insufficient :
    (220 + 200 : Int) = 2 * 210 ∧ ¬ bothRooms (-230) 220 200 := by
  exact ⟨by decide, one_cold_room _ _ _ (by decide) (by decide)⟩

/-- Section 38 states no outdoor-temperature cutoff for either category. -/
theorem vacancy_and_nonhabitable_target (outside : Int) :
    target .vacantDwelling outside = some 150 ∧
    target .nonHabitable outside = some 150 := by
  exact ⟨rfl, rfl⟩

end MontrealLaw.Housing
