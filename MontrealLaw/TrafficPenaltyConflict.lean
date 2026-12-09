import MontrealLaw.Traffic

/-!
# Cycle-path conduct and competing fine ranges

Mercier–Hochelaga-Maisonneuve, C-4.1, April 2023 consolidation, articles 24,
24.1, 76(2°), 78(2°), 89, pp. 9–10 and 21–23. C-4.1-7, arts. 3–5, enacted
the two cycling provisions and article 89. Source pages and assumptions are
in notes/traffic.md. All conduct is in the borough, by an ordinary traveller
without a separate exemption. Road and vehicle classifications are inputs.
The model covers only the first-paragraph pedestrian limb of 76(2°).

Offence history and breach of the incorporated bicycle rules are supplied
facts. The propositions below distinguish a fine satisfying two schedules for
one incident from a fine satisfying one of the two. Choosing the legally
controlling provision, costs and enforcement are outside the model.
-/
namespace MontrealLaw.TrafficPenaltyConflict
open MontrealLaw.Traffic

inductive OffenceStage
  | firstOffence | firstRepeat | additionalRepeat

structure FineRange where
  lowerCents : Nat
  upperCents : Nat
  deriving DecidableEq, Repr

def FineRange.includes (r : FineRange) (cents : Nat) : Prop :=
  r.lowerCents ≤ cents ∧ cents ≤ r.upperCents

def dollars (lo hi : Nat) : FineRange := ⟨100 * lo, 100 * hi⟩

/-- Convert the two dollar amounts extracted from the identified PDF clause to cents. -/
private abbrev printed (endpoints : Nat × Nat) : FineRange :=
  dollars endpoints.1 endpoints.2

/-- Article 76(2°) gives a single range for the assumed pedestrian offence. -/
def article76 : FineRange := printed mhmArticle76Dollars

/-- Article 78(2°) gives a single range for the assumed nonpedestrian offence. -/
def article78 : FineRange := printed mhmArticle78Dollars

/-- Article 89 gives three ranges based on offence history. -/
def article89 : OffenceStage → FineRange
  | .firstOffence => printed mhmArticle89FirstDollars
  | .firstRepeat => printed mhmArticle89RepeatDollars
  | .additionalRepeat => printed mhmArticle89AdditionalDollars

/-- "Bande cyclable", "piste cyclable", "sentier polyvalent", or elsewhere. -/
inductive Place
  | cycleLane | cycleTrack | multipurposePath | elsewhere
  deriving DecidableEq

/-- The equipment named in articles 24 and 24.1, grouped where the rules agree.
    A wheelchair in the text may be powered or unpowered. -/
inductive TravelMode
  | onFoot | bicycle | inlineSkates | wheelchair | triporteur | quadriporteur
  | gasolineMotorcycle | otherNonpedestrian
  deriving DecidableEq

structure Trip where
  place : Place
  mode : TravelMode
  violatesBicycleRules : Bool

/-- Article 24, with the second paragraph's walking exception applied. -/
def Trip.breaches24 (t : Trip) : Bool :=
  match t.place, t.mode with
  | .elsewhere, _ => false
  | .multipurposePath, .onFoot => false
  | _, .onFoot | _, .gasolineMotorcycle | _, .otherNonpedestrian => true
  | _, _ => false

/-- Article 24.1 incorporates the Code's bicycle rules for these named users. -/
def Trip.breaches24_1 (t : Trip) : Bool :=
  match t.place, t.mode with
  | .elsewhere, _ => false
  | _, .inlineSkates | _, .wheelchair | _, .triporteur | _, .quadriporteur =>
      t.violatesBicycleRules
  | _, _ => false

inductive Clause
  | pedestrian76 | nonpedestrian78 | anyone89
  deriving DecidableEq

def Clause.applies (c : Clause) (t : Trip) : Bool :=
  match c with
  | .pedestrian76 => t.mode == .onFoot && t.breaches24
  | .nonpedestrian78 => t.mode != .onFoot && t.breaches24
  | .anyone89 => t.breaches24 || t.breaches24_1

def Clause.range (c : Clause) (stage : OffenceStage) : FineRange :=
  match c with
  | .pedestrian76 => article76
  | .nonpedestrian78 => article78
  | .anyone89 => article89 stage

/-- The clause covers this trip and the amount is in its printed range. -/
def Clause.permitsFine (c : Clause) (t : Trip) (stage : OffenceStage) (cents : Nat) : Prop :=
  c.applies t = true ∧ (c.range stage).includes cents

/-- An article 24 violation always triggers article 89 and exactly one of the
    two road-user branches. Holds for every modelled trip. -/
theorem article24_triggers (t : Trip) (h : t.breaches24 = true) :
    Clause.anyone89.applies t = true ∧
    ((Clause.pedestrian76.applies t = true ∧ Clause.nonpedestrian78.applies t = false) ∨
     (Clause.pedestrian76.applies t = false ∧ Clause.nonpedestrian78.applies t = true)) := by
  cases hm : t.mode <;> simp [Clause.applies, h, hm]

/-- Simply walking on a multipurpose path triggers none of these branches. -/
theorem multipurpose_walk_triggers_none (c : Clause) (b : Bool) :
    c.applies ⟨.multipurposePath, .onFoot, b⟩ = false := by
  cases c <;> rfl

/-- Inline skating is a listed use. Breaching an incorporated bicycle rule
    triggers only article 89 among the three branches modelled here. -/
theorem inline_skater_code_breach :
    let trip : Trip := ⟨.cycleLane, .inlineSkates, true⟩
    Clause.pedestrian76.applies trip = false ∧
    Clause.nonpedestrian78.applies trip = false ∧ Clause.anyone89.applies trip = true :=
  ⟨rfl, rfl, rfl⟩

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

/-- The same ordinary ride activates both printed texts. -/
def motorcycleOnTrack : Trip := ⟨.cycleTrack, .gasolineMotorcycle, false⟩

/-- Requiring one first-offence amount to lie in both schedules is impossible. -/
theorem motorcycle_no_joint_first_fine :
    ¬ ∃ cents, Clause.nonpedestrian78.permitsFine motorcycleOnTrack .firstOffence cents ∧
               Clause.anyone89.permitsFine motorcycleOnTrack .firstOffence cents := by
  rintro ⟨cents, left, right⟩
  exact first_offence_disjoint cents ⟨left.2, right.2⟩

/-- If a decision maker selects one schedule, each has an available amount
    for this very trip ($100 under 78, $30 under 89). -/
theorem motorcycle_separate_first_fines :
    Clause.nonpedestrian78.permitsFine motorcycleOnTrack .firstOffence 10000 ∧
    Clause.anyone89.permitsFine motorcycleOnTrack .firstOffence 3000 := by
  simp [Clause.permitsFine, Clause.applies, Clause.range, motorcycleOnTrack,
    Trip.breaches24, article78, article89, dollars, FineRange.includes]

/-- Context matters for pedestrians. On a cycle track the shared first-offence
    amount is exactly $30, while the multipurpose-path case above has no trigger. -/
theorem pedestrian_track_first_fine (cents : Nat) :
    let walk : Trip := ⟨.cycleTrack, .onFoot, false⟩
    (Clause.pedestrian76.permitsFine walk .firstOffence cents ∧
     Clause.anyone89.permitsFine walk .firstOffence cents) ↔ cents = 3000 := by
  change ((true = true ∧ article76.includes cents) ∧
          (true = true ∧ (article89 .firstOffence).includes cents)) ↔ cents = 3000
  simpa only [true_and, eq_self] using pedestrian_first_intersection cents

/-- The same conduct on a first repeat admits a single shared fine of $100. -/
theorem motorcycle_joint_first_repeat (cents : Nat) :
    (Clause.nonpedestrian78.permitsFine motorcycleOnTrack .firstRepeat cents ∧
     Clause.anyone89.permitsFine motorcycleOnTrack .firstRepeat cents) ↔ cents = 10000 := by
  change ((true = true ∧ article78.includes cents) ∧
          (true = true ∧ (article89 .firstRepeat).includes cents)) ↔ cents = 10000
  simpa only [true_and, eq_self] using first_repeat_intersection cents

/-- Possible answers to the joint-schedule question. No clause applies to an
ordinary walk on a multipurpose path; disjoint schedules mean clauses do apply. -/
inductive FineComparison where
  | noClause
  | disjoint
  | shared (amounts : FineRange)
  deriving DecidableEq, Repr

def FineComparison.allows : FineComparison → Nat → Prop
  | .shared amounts, cents => amounts.includes cents
  | _, _ => False

/-- Intersect as closed intervals of whole cents. Meeting at a single endpoint
counts. This works for any input endpoints, including an empty range. -/
def FineRange.intersect (a b : FineRange) : FineComparison :=
  let lower := max a.lowerCents b.lowerCents
  let upper := min a.upperCents b.upperCents
  if lower ≤ upper then .shared ⟨lower, upper⟩ else .disjoint

theorem intersection_correct (a b : FineRange) (cents : Nat) :
    (a.intersect b).allows cents ↔ a.includes cents ∧ b.includes cents := by
  simp only [FineRange.intersect]
  split <;> simp [FineComparison.allows, FineRange.includes] <;> omega

private theorem intersect_ne_noClause (a b : FineRange) : a.intersect b ≠ .noClause := by
  simp only [FineRange.intersect]
  split <;> simp

/-- Compute the shared schedule for the selected clauses for one trip.
For art. 24 the first paragraph distinguishes pedestrians from all other users.
Only art. 89 covers a breach of 24.1 alone. -/
def compareFines (trip : Trip) (stage : OffenceStage) : FineComparison :=
  if trip.breaches24 then
    let userRange := if trip.mode == .onFoot then article76 else article78
    userRange.intersect (article89 stage)
  else if trip.breaches24_1 then .shared (article89 stage)
  else .noClause

/-- Independent specification: at least one clause is triggered and every
triggered clause admits this amount. The existence test rules out vacuous fines. -/
def satisfiesAllApplicable (trip : Trip) (stage : OffenceStage) (cents : Nat) : Prop :=
  (∃ clause : Clause, clause.applies trip = true) ∧
    ∀ clause : Clause, clause.applies trip = true → (clause.range stage).includes cents

private theorem exists_clause (p : Clause → Prop) :
    (∃ c, p c) ↔ p .pedestrian76 ∨ p .nonpedestrian78 ∨ p .anyone89 := by
  constructor
  · rintro ⟨c, h⟩
    cases c <;> simp [h]
  · rintro (h | h | h)
    · exact ⟨_, h⟩
    · exact ⟨_, h⟩
    · exact ⟨_, h⟩

private theorem forall_clause (p : Clause → Prop) :
    (∀ c, p c) ↔ p .pedestrian76 ∧ p .nonpedestrian78 ∧ p .anyone89 :=
  ⟨fun h => ⟨h _, h _, h _⟩, fun h c => by cases c <;> simp_all⟩

/-- Soundness and completeness for every modelled trip, history and amount.
The comparison computes exactly the amounts satisfying the clause specification. -/
theorem compareFines_correct (trip : Trip) (stage : OffenceStage) (cents : Nat) :
    (compareFines trip stage).allows cents ↔ satisfiesAllApplicable trip stage cents := by
  cases h : trip.breaches24 <;> cases k : trip.breaches24_1 <;> cases m : trip.mode <;>
    simp [compareFines, satisfiesAllApplicable, h, k, m, exists_clause, forall_clause,
      Clause.applies, Clause.range, intersection_correct] <;> simp [FineComparison.allows]

/-- The result reports no clause exactly when all three triggers are false. -/
theorem noClause_iff (trip : Trip) (stage : OffenceStage) :
    compareFines trip stage = .noClause ↔ ∀ clause : Clause, clause.applies trip = false := by
  cases h : trip.breaches24 <;> cases k : trip.breaches24_1 <;>
    simp [compareFines, Clause.applies, forall_clause, h, k, intersect_ne_noClause]

-- Regression cases for four distinct public-facing outcomes, including an
-- article 24.1 offence for which a single schedule applies.
#guard compareFines ⟨.multipurposePath, .onFoot, false⟩ .firstOffence == .noClause
#guard compareFines motorcycleOnTrack .firstOffence == .disjoint
#guard compareFines motorcycleOnTrack .firstRepeat == .shared (dollars 100 100)
#guard compareFines ⟨.cycleLane, .inlineSkates, true⟩ .firstOffence == .shared (dollars 30 50)

end MontrealLaw.TrafficPenaltyConflict
