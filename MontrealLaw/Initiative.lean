import Std
import Std.Time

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

/-- Both the article 15 benchmark and a guide that requires at least 5,000
signatures accept 5,000. The issue is whether *fewer* signatures suffice. -/
theorem guide_and_borough_benchmark_can_both_be_met (eligiblePopulation : Nat)
    (enoughSigners : 5000 ≤ eligiblePopulation) :
    ∃ signatures, signatures ≤ eligiblePopulation ∧ 5000 ≤ signatures ∧
      MeetsBoroughBenchmark eligiblePopulation signatures :=
  ⟨5000, enoughSigners, Nat.le_refl _, cap_limits_every_borough eligiblePopulation⟩

/-- Under the conservative whole-signature benchmark, requiring 5,000 is
equivalent for every count precisely when even 4,999 is below five percent. -/
theorem five_thousand_is_minimum_iff (eligiblePopulation : Nat) :
    (∀ signatures, MeetsBoroughBenchmark eligiblePopulation signatures ↔ 5000 ≤ signatures) ↔
      99980 < eligiblePopulation := by
  constructor
  · intro h
    have at4999 := h 4999
    unfold MeetsBoroughBenchmark at at4999
    omega
  · intro h signatures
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

/-- Outcome of a completed earlier project on the same subject. Classify each
project separately so a notice for one cannot be attached to another. -/
inductive PriorOutcome where
  | noLaunchNotice
  | noticeWithoutCompliantFiling
  | noticeWithCompliantFiling
  deriving DecidableEq

/-- Annex B, art. 3(9°). The time input refers to receipt of the earlier
project during the two years before the new filing. -/
def priorProjectExcludes (receivedInWindow : Bool) (outcome : PriorOutcome) : Prop :=
  receivedInWindow = true ∧ outcome = .noticeWithoutCompliantFiling

/-- Literal reading of the Aug. 21, 2026 guide's two-year item, which asks
about receipt and a compliant filing but omits publication. -/
def guidePriorProjectExcludes (receivedInWindow : Bool) (outcome : PriorOutcome) : Prop :=
  receivedInWindow = true ∧ outcome ≠ .noticeWithCompliantFiling

/-- Exactly the histories where this one guide item rejects a project that
article 3(9°) would leave unaffected. Other exclusions remain independent. -/
theorem prior_project_screen_disagrees_iff (receivedInWindow : Bool) (outcome : PriorOutcome) :
    (guidePriorProjectExcludes receivedInWindow outcome ∧
      ¬ priorProjectExcludes receivedInWindow outcome) ↔
        receivedInWindow = true ∧ outcome = .noLaunchNotice := by
  cases receivedInWindow <;> cases outcome <;>
    simp [guidePriorProjectExcludes, priorProjectExcludes]

namespace Election
open Std.Time

/-- A by-election confirmed relevant to the petition. The call and opening
of the electoral period are separately sourced events; neither can follow the poll. -/
structure ByElection where
  called : PlainDate
  electoralStart : PlainDate
  poll : PlainDate
  callBeforePoll : called.toEpochDay.val ≤ poll.toEpochDay.val
  startBeforePoll : electoralStart.toEpochDay.val ≤ poll.toEpochDay.val

/-- Article 5(1), January 1 through November 15 of a general election year. -/
def annualWindow (day : PlainDate) : Prop :=
  day.month.val < 11 ∨ (day.month.val = 11 ∧ day.day.val ≤ 15)

/-- Civil dates during the electoral period, evaluated before close of polling
on polling day. Dates come from the authority's timetable. -/
def ByElection.electoralPeriod (e : ByElection) (day : PlainDate) : Prop :=
  e.electoralStart.toEpochDay.val ≤ day.toEpochDay.val ∧ day.toEpochDay.val ≤ e.poll.toEpochDay.val

/-- Article 5(2). Model both readings of the endpoint on the day after the
poll. They agree on every other day. Signature solicitation is expressly barred
for the duration of the suspension. -/
def ByElection.suspends (e : ByElection) (includeDayAfter : Bool) (day : PlainDate) : Prop :=
  e.called.toEpochDay.val ≤ day.toEpochDay.val ∧
    day.toEpochDay.val ≤ e.poll.toEpochDay.val + (if includeDayAfter then 1 else 0)

def solicitationSuspended (elections : List ByElection) (includeDayAfter : Bool)
    (day : PlainDate) : Prop :=
  ∃ e ∈ elections, e.suspends includeDayAfter day

/-- The day after polling is the only date on which the two endpoint readings
change the result for this election, regardless of when it was called. -/
theorem suspension_readings_differ_iff (e : ByElection) (day : PlainDate) :
    (e.suspends true day ∧ ¬ e.suspends false day) ↔
      day.toEpochDay.val = e.poll.toEpochDay.val + 1 := by
  have order := e.callBeforePoll
  simp only [ByElection.suspends, if_true, Bool.false_eq_true, if_false, Int.add_zero]
  omega

/-- Filing an initial project is barred during either express filing restriction
or when a by-election suspends the procedure as a whole. The elections supplied
are the ones applicable to this process. -/
def article5HoldsFiling (generalYear : Bool) (elections : List ByElection)
    (includeDayAfter : Bool) (day : PlainDate) : Prop :=
  (generalYear = true ∧ annualWindow day) ∨
    (∃ e ∈ elections, e.electoralPeriod day) ∨ solicitationSuspended elections includeDayAfter day

/-- The August 2026 guide applies the annual window to a by-election year
as well. For this comparison a by-election's year is the year of its poll. -/
def guideHoldsFiling (generalYear : Bool) (elections : List ByElection) (day : PlainDate) : Prop :=
  (generalYear = true ∨ ∃ e ∈ elections, e.poll.year = day.year) ∧ annualWindow day

/-- Exactly when the guide would delay a filing the article 5 screen allows.
This covers multiple applicable elections and either suspension endpoint. -/
theorem guide_only_hold_iff (generalYear : Bool) (elections : List ByElection)
    (includeDayAfter : Bool) (day : PlainDate) :
    (guideHoldsFiling generalYear elections day ∧
      ¬ article5HoldsFiling generalYear elections includeDayAfter day) ↔
    generalYear = false ∧ annualWindow day ∧ (∃ e ∈ elections, e.poll.year = day.year) ∧
      (∀ e ∈ elections, ¬ e.electoralPeriod day ∧ ¬ e.suspends includeDayAfter day) := by
  cases generalYear <;> simp [guideHoldsFiling, article5HoldsFiling, solicitationSuspended] <;> grind

/-- Exactly when the bylaw puts a filing on hold after the guide's November
cutoff, the converse discrepancy. -/
theorem after_annual_window (generalYear : Bool) (elections : List ByElection)
    (includeDayAfter : Bool) (day : PlainDate) (outside : ¬ annualWindow day) :
    (article5HoldsFiling generalYear elections includeDayAfter day ∧
      ¬ guideHoldsFiling generalYear elections day) ↔
      (∃ e ∈ elections, e.electoralPeriod day ∨ e.suspends includeDayAfter day) := by
  simp [guideHoldsFiling, article5HoldsFiling, solicitationSuspended, outside]
  grind

/-- Official 2023 L'Île-Bizard–Sainte-Geneviève electoral timetable. Vary
the call rather than identifying it with a resignation, notice, or period start. -/
def island2023 (called : PlainDate) (h : called.toEpochDay.val ≤ date("2023-12-17").toEpochDay.val) :
    ByElection :=
  ⟨called, date("2023-11-03"), date("2023-12-17"), h, by decide⟩

/-- Replay the current guide and source edition on this historical calendar,
for a borough filing with this one applicable by-election. March 1 is before
the vacancy, December 1 is inside the electoral period, and January 10 of the
next year is after the suspension. None of the outcomes depend on the disputed
endpoint or the exact call date between vacancy and polling day. -/
theorem island_calendar_witnesses (called : PlainDate) (includeDayAfter : Bool)
    (vacancy : date("2023-08-24").toEpochDay.val ≤ called.toEpochDay.val)
    (byPoll : called.toEpochDay.val ≤ date("2023-12-17").toEpochDay.val) :
    let es := [island2023 called byPoll]
    (guideHoldsFiling false es date("2023-03-01") ∧
      ¬ article5HoldsFiling false es includeDayAfter date("2023-03-01")) ∧
    (¬ guideHoldsFiling false es date("2023-12-01") ∧
      article5HoldsFiling false es includeDayAfter date("2023-12-01")) ∧
    (¬ guideHoldsFiling false es date("2024-01-10") ∧
      ¬ article5HoldsFiling false es includeDayAfter date("2024-01-10")) := by
  have marchBefore : date("2023-03-01").toEpochDay.val < date("2023-08-24").toEpochDay.val := by decide
  cases includeDayAfter <;>
    simp +decide [guideHoldsFiling, article5HoldsFiling, solicitationSuspended, annualWindow,
      ByElection.electoralPeriod, ByElection.suspends, island2023] <;>
    exact Int.lt_of_lt_of_le marchBefore vacancy

end Election

end MontrealLaw.Initiative
