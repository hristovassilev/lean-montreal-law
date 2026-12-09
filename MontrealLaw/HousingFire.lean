import Std

/-! Selected conditions in housing bylaw 03-096, September 1, 2026 edition,
pp. 20, 22–24. These are ways to use specific exceptions for stairs or corridors.
Assume the building is already within chapter X.1's territorial, residential
and exemption rules (arts. 3–6.1), with no different measures applied by the
director under art. 18.1. The source and scope are in notes/articles.md. -/
namespace MontrealLaw.HousingFire

/-- For art. 64.11(3°) use the detectors in the corridor leading to the exit stair.
For art. 64.22(1°) use those in the stair enclosure. The second trigger is left
open so the caller can test either reading of the reference to art. 64.45. -/
def detectorCondition (systemExists requiredBy6445 detectorsConnected : Prop) : Prop :=
  (systemExists ∨ requiredBy6445) → detectorsConnected

/-- An existing system triggers the connection condition under either reading. -/
theorem existing_system_requires_connection {existsAlready citedRequirement connected : Prop}
    (h : existsAlready) :
    detectorCondition existsAlready citedRequirement connected ↔ connected :=
  ⟨fun condition => condition (Or.inl h), fun detectors _ => detectors⟩

/-- Facts about one dead-end corridor serving as the only access to the two
required exits. The detector and door facts cover every relevant corridor/door. -/
structure Corridor where
  lengthMm : Nat
  noncombustible : Bool
  alarmSystem : Prop
  commonCorridorDetectorsConnected : Prop
  dwellingDoorsDoNotAutolock : Prop
  protectedBySprinklers : Prop
  dwellingSprinklerNearDoor : Prop
  directBalconyFromEachDeadEndDwelling : Prop

/-- Art. 64.28(1°–3°). Paragraph 1 states the alarm requirement directly;
paragraphs 2 and 3 add independent detector and door conditions. -/
def commonConditions (c : Corridor) : Prop :=
  c.alarmSystem ∧ c.commonCorridorDetectorsConnected ∧ c.dwellingDoorsDoNotAutolock

/-- Art. 64.28 and the three provisions that incorporate its numbered conditions.
Lengths use exact integer millimetres. This predicate tests these exceptions
to art. 64.27 only. Shorter corridors and other grounds are outside the test. -/
def corridorException (c : Corridor) : Prop :=
  commonConditions c ∧
    ((c.noncombustible = true ∧ 6000 < c.lengthMm ∧ c.lengthMm ≤ 15000) ∨  -- 64.28
     (c.noncombustible = true ∧ 15000 < c.lengthMm ∧                       -- 64.29
       ((c.protectedBySprinklers ∧ c.dwellingSprinklerNearDoor) ∨
        c.directBalconyFromEachDeadEndDwelling)) ∨
     (c.noncombustible = false ∧ 6000 < c.lengthMm ∧ c.lengthMm ≤ 15000 ∧  -- 64.30
       c.protectedBySprinklers ∧ c.dwellingSprinklerNearDoor) ∨
     (c.noncombustible = false ∧ 15000 < c.lengthMm ∧ c.protectedBySprinklers)) -- 64.31

/-- The explicit alarm condition carries through all four exceptions regardless
of what other rules, including any successor to art. 64.45, require. -/
theorem corridor_exception_requires_alarm {c : Corridor} (h : corridorException c) :
    c.alarmSystem := h.1.1

/-- At more than 15 metres in noncombustible construction, balconies may
satisfy the alternative to sprinklers. The alarm and other common conditions
still apply to that route. -/
theorem long_noncombustible_without_sprinklers (c : Corridor)
    (construction : c.noncombustible = true) (length : 15000 < c.lengthMm)
    (noSprinklers : ¬ c.protectedBySprinklers) :
    corridorException c ↔ commonConditions c ∧ c.directBalconyFromEachDeadEndDwelling := by
  have exceeds : ¬ c.lengthMm ≤ 15000 := by omega
  simp [corridorException, construction, exceeds, length, noSprinklers]

/-- Witness that the balcony alternative can satisfy the model. -/
example : corridorException
    ⟨15001, true, True, True, True, False, False, True⟩ := by
  simp [corridorException, commonConditions]

end MontrealLaw.HousingFire
