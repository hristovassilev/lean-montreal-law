import Std

/-!
# Montréal bylaw 13-023, articles 3, 8, 10, 11 and 17

A portable sprinkler or soaker hose on an ordinary residential lawn at **21:00
on a dry evening**. A real calendar date, municipal water in the city, and the
occupant's numeric building address are assumed. Article 11 is modelled only
where the lawn qualifies and the time and weather already satisfy article 8.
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

/-- Passes the selected tests at 21:00 when it is not raining. -/
def passes (e : Evening) : Bool :=
  !e.prohibitedByNotice && !e.runoff &&
    (e.qualifyingNewLawn || sameParity e.address e.day)

/-- A qualifying new lawn passes the date test on any day, but runoff and
a notice covering this use still defeat it. -/
theorem new_lawn_iff (e : Evening) (h : e.qualifyingNewLawn = true) :
    passes e = true ↔ e.prohibitedByNotice = false ∧ e.runoff = false := by
  simp [passes, h]

theorem runoff_blocks (e : Evening) (h : e.runoff = true) : passes e = false := by
  simp [passes, h]

theorem applicable_notice_blocks (e : Evening) (h : e.prohibitedByNotice = true) :
    passes e = false := by
  simp [passes, h]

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

end MontrealLaw.Water
