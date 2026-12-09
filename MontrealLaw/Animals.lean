import Std

/-!
# Identification tags and rabbit sterilization

Montréal bylaw 21-012, December 16, 2025 consolidation. Scope: ordinary pets
kept by individuals in Montréal and the separate community-cat category.
Visiting pets, institutional custody and special permits for dangerous dogs
are outside the model. The pet cat or dog already has its current article 9
permit. Each result concerns only the named clauses. See notes/animal-guidance.md.
-/
namespace MontrealLaw.Animals

/-- Whether the chip's information actually allows the permit number to be verified. -/
inductive Chip
  | absent | unverifiable | verifiesPermit
  deriving DecidableEq

inductive Animal
  | petCat (chip : Chip)
  | dog (chip : Chip)
  | communityCat
  deriving DecidableEq

/-- Article 9, p. 7, distinguishes a community cat from a licensed pet. -/
def permitRequired : Animal → Bool
  | .communityCat => false
  | .petCat _ | .dog _ => true

inductive TagOutcome
  | outsidePermitSection | satisfied | breached
  deriving DecidableEq

/-- Article 20, para. 2, p. 12. The tag means the valid municipal tag in para. 1. -/
def article20 (animal : Animal) (wearsTag : Bool) : TagOutcome :=
  match animal with
  | .communityCat => .outsidePermitSection
  | .petCat .verifiesPermit => .satisfied
  | .petCat _ | .dog _ => if wearsTag then .satisfied else .breached

/-- Article 36(1°), p. 18. Only the nuisance of lacking the required tag. -/
def missingTagNuisance (animal : Animal) (wearsTag : Bool) : Bool :=
  !wearsTag && match animal with
  | .communityCat => false
  | .petCat chip => chip != .verifiesPermit
  | .dog _ => true

theorem nuisance_iff_tag_breach (a : Animal) (wearsTag : Bool) :
    missingTagNuisance a wearsTag = true ↔ article20 a wearsTag = .breached := by
  cases a with
  | petCat chip => cases chip <;> cases wearsTag <;> decide
  | dog chip => cases chip <;> cases wearsTag <;> decide
  | communityCat => cases wearsTag <;> decide

/-- A verified chip relieves only the pet cat's tag duty. Dogs remain subject to
    the tag duty; the community cat is outside the entire permit section. -/
theorem chip_and_community_cases :
    permitRequired (.petCat .verifiesPermit) = true ∧
    article20 (.petCat .verifiesPermit) false = .satisfied ∧
    article20 (.dog .verifiesPermit) false = .breached ∧
    permitRequired .communityCat = false ∧ article20 .communityCat false = .outsidePermitSection :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

inductive CatGuide
  | permitPage | ownerPage
  deriving DecidableEq

/-- Literal tag instructions on the two dated City pages for an ordinary licensed cat. -/
def guideTagPasses (guide : CatGuide) (chip : Chip) (wearsTag : Bool) : Bool :=
  match guide with
  | .permitPage => wearsTag
  | .ownerPage => wearsTag || chip != .absent

/-- The permit page is stricter precisely for an untagged cat with a verifiable
    chip. The owner's page is looser precisely for an untagged cat with a chip
    whose information does not verify the permit. -/
theorem guide_tag_disagreement_iff (guide : CatGuide) (chip : Chip) (wearsTag : Bool) :
    ¬ (guideTagPasses guide chip wearsTag = true ↔
       article20 (.petCat chip) wearsTag = .satisfied) ↔
    wearsTag = false ∧ ((guide = .permitPage ∧ chip = .verifiesPermit) ∨
                        (guide = .ownerPage ∧ chip = .unverifiable)) := by
  cases guide <;> cases chip <;> cases wearsTag <;> decide

/-- A currently applicable written veterinary opinion on the prescribed form.
    The medical case includes the stated reasons. Determining veterinary facts
    and checking the authenticity of the document are outside the model. -/
inductive RabbitNotice
  | none | ageDeferral | medicalContraindication
  deriving DecidableEq

/-- Article 26, para. 1, p. 14, assessed at expiry of the initial 15-day
    period. Day zero covers surgery completed on or before the trigger; the
    other numbers count the legally applicable days after acquisition or
    establishment of the place of keeping. The caller supplies that trigger. -/
def rabbitMeets26 (procedureDay : Option Nat) (hasWrittenProof : Bool)
    (notice : RabbitNotice) : Bool :=
  (notice != .none) || (hasWrittenProof && match procedureDay with
    | none => false
    | some day => decide (day ≤ 15))

/-- Without a veterinary notice, a documented surgery must fall on time. -/
theorem rabbit_documented_timing_iff (day : Nat) (hasProof : Bool) :
    rabbitMeets26 (some day) hasProof .none = true ↔
      day ≤ 15 ∧ hasProof = true := by
  simp [rabbitMeets26, and_comm]

/-- For a rabbit still unsterilized at expiry, either valid Schedule 5 notice
    suffices under this paragraph and age alone supplies neither notice. -/
theorem unsterilized_rabbit_iff_notice (hasProof : Bool) (notice : RabbitNotice) :
    rabbitMeets26 none hasProof notice = true ↔
      notice = .ageDeferral ∨ notice = .medicalContraindication := by
  cases notice <;> cases hasProof <;> decide

end MontrealLaw.Animals
