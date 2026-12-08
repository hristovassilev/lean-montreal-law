import Std

/-!
# Two penalties for the same cycle-path rule

Mercier–Hochelaga-Maisonneuve, C-4.1, April 2023 consolidation, pp. 9, 21–23.
Assume that a person has contravened article 24, first paragraph. Walking on a
multipurpose path is expressly permitted and falls outside that assumption.
Article 76(2°) covers a pedestrian, article 78(2°) a nonpedestrian. Neither
clause prints a separate repeat rate. Article 89, added by C-4.1-7, art. 5,
addresses contraventions of article 24 or 24.1 by any person.

The model compares the fine amounts printed in those clauses, in cents.
It does not decide liability, the criteria for a repeat offence, which clause
a prosecutor or court would select, or any additional costs.
-/
namespace MontrealLaw.TrafficPenaltyConflict

inductive OffenceStage
  | firstOffence | firstRepeat | additionalRepeat

structure FineRange where
  lowerCents : Nat
  upperCents : Nat
  deriving DecidableEq

def FineRange.includes (r : FineRange) (cents : Nat) : Prop :=
  r.lowerCents ≤ cents ∧ cents ≤ r.upperCents

def dollars (lo hi : Nat) : FineRange := ⟨100 * lo, 100 * hi⟩

/-- Article 76(2°) gives a single range for the assumed pedestrian offence. -/
def article76 : FineRange := dollars 15 30

/-- Article 78(2°) gives a single range for the assumed nonpedestrian offence. -/
def article78 : FineRange := dollars 100 200

/-- Article 89 gives three ranges based on offence history. -/
def article89 : OffenceStage → FineRange
  | .firstOffence => dollars 30 50
  | .firstRepeat => dollars 50 100
  | .additionalRepeat => dollars 100 200

/-- No fine, even allowing individual cents, is inside both first-offence ranges. -/
theorem first_offence_disjoint (cents : Nat) :
    ¬ (article78.includes cents ∧ (article89 .firstOffence).includes cents) := by
  simp only [FineRange.includes, article78, article89, dollars]
  omega

/-- On a first repeat, exactly $100 is in both ranges. -/
theorem first_repeat_intersection (cents : Nat) :
    (article78.includes cents ∧ (article89 .firstRepeat).includes cents) ↔
      cents = 10000 := by
  simp only [FineRange.includes, article78, article89, dollars]
  omega

/-- On any additional repeat, the two published ranges are identical. -/
theorem additional_repeat_ranges_equal : article78 = article89 .additionalRepeat := rfl

/-- A pedestrian’s first-offence ranges meet at exactly $30. -/
theorem pedestrian_first_intersection (cents : Nat) :
    (article76.includes cents ∧ (article89 .firstOffence).includes cents) ↔
      cents = 3000 := by
  simp only [FineRange.includes, article76, article89, dollars]
  omega

/-- The pedestrian range and article 89 share no amount at either repeat stage. -/
theorem pedestrian_repeat_disjoint (stage : OffenceStage) (repeatStage : stage ≠ .firstOffence)
    (cents : Nat) : ¬ (article76.includes cents ∧ (article89 stage).includes cents) := by
  cases stage with
  | firstOffence => exact (repeatStage rfl).elim
  | firstRepeat =>
    simp only [FineRange.includes, article76, article89, dollars]
    omega
  | additionalRepeat =>
    simp only [FineRange.includes, article76, article89, dollars]
    omega

end MontrealLaw.TrafficPenaltyConflict
