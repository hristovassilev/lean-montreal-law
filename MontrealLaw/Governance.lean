import Std

/-!
# Montréal city council voting thresholds

Québec's Montréal Charter, C-11.4, ss. 85.5 and 86.1, as consolidated
on 2026-10-15. See `notes/governance.md` for sources and limits.
These predicates test the numerical conditions at an otherwise valid sitting.
-/

namespace MontrealLaw.Governance

/-- Members are partitioned by their vote on the question. `didNotVote` includes absences. -/
structure Tally where
  yes : Nat
  no : Nat
  didNotVote : Nat
  deriving Repr, DecidableEq

def Tally.cast (t : Tally) : Nat := t.yes + t.no
def Tally.members (t : Tally) : Nat := t.cast + t.didNotVote

/-- A nonempty denominator and at least two thirds in favour. -/
def twoThirds (yes denominator : Nat) : Prop :=
  0 < denominator ∧ 2 * denominator ≤ 3 * yes

/-- Section 85.5, for declarations and extensions expressed in whole calendar months.
Set `priorMonths` to zero for an initial declaration. For an extension, it is
the existing duration of the same declaration immediately before the extension. -/
def boroughPowerVote (t : Tally) (priorMonths addedMonths : Nat) : Prop :=
  if priorMonths + addedMonths ≤ 24 then t.members < 2 * t.yes
  else twoThirds t.yes t.members

/-- Section 86.1, last paragraph. This amends the municipal charter of rights
and responsibilities, a different instrument from the provincial statute. -/
def rightsCharterVote (t : Tally) : Prop := twoThirds t.yes t.cast

/-- Any extension is tested as an initial declaration of the resulting total duration. -/
theorem extension_uses_total (t : Tally) (prior added : Nat) :
    boroughPowerVote t prior added ↔ boroughPowerVote t 0 (prior + added) := by
  simp [boroughPowerVote]

/-- Meeting the members-based two-thirds test always meets the votes-cast test. -/
theorem long_declaration_implies_rights_vote (t : Tally) (prior added : Nat)
    (duration : 24 < prior + added) (passed : boroughPowerVote t prior added) :
    rightsCharterVote t := by
  have h := passed
  simp only [boroughPowerVote, if_neg (Nat.not_le_of_lt duration), twoThirds,
    Tally.members, Tally.cast] at h
  unfold rightsCharterVote twoThirds Tally.cast
  omega

/-- For any tally, characterize when the votes cast suffice for a rights-charter
amendment yet the same yes votes fall short for a long borough declaration. -/
theorem different_two_thirds_outcomes_iff (t : Tally) (prior added : Nat)
    (duration : 24 < prior + added) :
    (rightsCharterVote t ∧ ¬ boroughPowerVote t prior added) ↔
      0 < t.cast ∧ 2 * t.no ≤ t.yes ∧ t.yes < 2 * (t.no + t.didNotVote) := by
  simp only [rightsCharterVote, boroughPowerVote, if_neg (Nat.not_le_of_lt duration),
    twoThirds, Tally.members, Tally.cast]
  omega

/-- If 65 are members, the shorter declaration needs at least 33 votes. -/
theorem short_threshold_65 (t : Tally) (h : t.members = 65) :
    boroughPowerVote t 0 24 ↔ 33 ≤ t.yes := by
  simp [boroughPowerVote, h]
  omega

/-- One more month on the same declaration raises that minimum to 44. -/
theorem extended_threshold_65 (t : Tally) (h : t.members = 65) :
    boroughPowerVote t 24 1 ↔ 44 ≤ t.yes := by
  simp [boroughPowerVote, twoThirds, h]
  omega

/-- If 45 members vote, a rights-charter amendment needs at least 30 votes. -/
theorem rights_threshold_45 (t : Tally) (h : t.cast = 45) :
    rightsCharterVote t ↔ 30 ≤ t.yes := by
  simp [rightsCharterVote, twoThirds, h]
  omega

/-- 30 to 15 clears the rights-charter threshold and misses even the shorter
declaration threshold on a council of 65. -/
theorem same_tally_different_outcomes :
    let t : Tally := ⟨30, 15, 20⟩
    rightsCharterVote t ∧ ¬ boroughPowerVote t 0 24 ∧ ¬ boroughPowerVote t 24 1 := by
  simp [rightsCharterVote, boroughPowerVote, twoThirds, Tally.members, Tally.cast]

/-- Even a unanimous 43–0 clears the municipal rights-charter vote threshold
but falls one member short on a 25-month borough-power declaration. -/
theorem unanimous_cast_can_fall_short :
    let t : Tally := ⟨43, 0, 22⟩
    rightsCharterVote t ∧ ¬ boroughPowerVote t 0 25 := by
  simp [rightsCharterVote, boroughPowerVote, twoThirds, Tally.members, Tally.cast]

end MontrealLaw.Governance
