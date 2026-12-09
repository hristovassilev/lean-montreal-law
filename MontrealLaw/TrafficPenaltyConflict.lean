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
  deriving DecidableEq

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

end MontrealLaw.TrafficPenaltyConflict
