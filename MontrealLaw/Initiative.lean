import Std

/-!
# Montréal petitions for a public consultation

Selected rules of bylaw 05-056, Annex B. See `notes/initiative.md` for the
source edition, article references, empirical inputs, and unmodelled conditions.
-/

namespace MontrealLaw.Initiative

/-- Article 1. The input describes a natural person. Territory means the City of
Montréal for a central matter, or the specific borough for a borough matter. -/
def EligibleSigner (age : Nat) (livesInTerritory : Bool) : Prop :=
  15 ≤ age ∧ livesInTerritory = true

theorem signer_age_boundary :
    EligibleSigner 15 true ∧ ¬ EligibleSigner 14 true ∧ ¬ EligibleSigner 15 false := by
  simp [EligibleSigner]

/-- Article 15. An integer count that reaches 5% or the cap of 5,000 meets this
arithmetic benchmark. The inequality handles fractional percentages without
rounding down. The clerk's article 10 notice supplies the actual filing number. -/
def MeetsBoroughBenchmark (eligiblePopulation signatures : Nat) : Prop :=
  eligiblePopulation ≤ 20 * signatures ∨ 5000 ≤ signatures

theorem cap_limits_every_borough (eligiblePopulation : Nat) :
    MeetsBoroughBenchmark eligiblePopulation 5000 := Or.inr (Nat.le_refl _)

theorem high_population_requires_cap (eligiblePopulation signatures : Nat)
    (h : 100000 ≤ eligiblePopulation) :
    MeetsBoroughBenchmark eligiblePopulation signatures ↔ 5000 ≤ signatures := by
  unfold MeetsBoroughBenchmark
  omega

/-- The Québec population decree's all-age figure is used here as a deliberately
generous hypothetical bound. This is not the statutory profile or a filing target. -/
theorem anjou_2291_reaches_benchmark (eligiblePopulation : Nat) (h : eligiblePopulation ≤ 45817) :
    MeetsBoroughBenchmark eligiblePopulation 2291 ∧ (2291 : Nat) < 5000 := by
  unfold MeetsBoroughBenchmark
  omega

/-- Articles 11 and 13. Each petition uses either the official paper form or
the official electronic form. Counts are already eligible, timely signatures. -/
inductive Medium where
  | paper
  | electronic

def signaturesOn : Medium → Nat → Nat → Nat
  | .paper, paper, _ => paper
  | .electronic, _, electronic => electronic

/-- Article 15. Applies to the full petition for a central matter. -/
def centralTarget : Nat := 15000

/-- Number of valid signatures on the single official medium used for the
full central petition. Other filing and admissibility rules are separate. -/
def MeetsCentralSignatureCount (eligibleSignatures : Nat) : Prop :=
  centralTarget ≤ eligibleSignatures

theorem splitting_central_petition_fails :
    (7500 + 7500 : Nat) = centralTarget ∧
    ∀ m : Medium, signaturesOn m 7500 7500 < centralTarget := by
  constructor
  · decide
  · intro m
    cases m <;> decide

/-- Article 6(3). Count eligible signers of the initial project, before the
public notice opens signature collection for the full petition. -/
def MeetsInitialSignatureCount (eligibleSigners : Nat) : Prop := 25 ≤ eligibleSigners

theorem initial_25_do_not_meet_central_target :
    ¬ MeetsInitialSignatureCount 24 ∧ MeetsInitialSignatureCount 25 ∧
      ¬ MeetsCentralSignatureCount 25 := by
  simp [MeetsInitialSignatureCount, MeetsCentralSignatureCount, centralTarget]

/-- Selected necessary conditions only. The budget flag means the subject is
essentially budgetary (art. 3(3)), not merely that a proposal costs money. -/
def PassesSelectedCentralChecks (essentiallyBudgetary : Bool) (m : Medium)
    (paper electronic : Nat) : Prop :=
  essentiallyBudgetary = false ∧ MeetsCentralSignatureCount (signaturesOn m paper electronic)

theorem budget_exclusion_survives_any_signature_count (m : Medium) (paper electronic : Nat) :
    ¬ PassesSelectedCentralChecks true m paper electronic := by
  simp [PassesSelectedCentralChecks]

end MontrealLaw.Initiative
