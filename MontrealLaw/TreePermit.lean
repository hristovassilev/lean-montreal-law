import Std

/-!
# Private tree felling in Le Sud-Ouest

Compare the size exemption in certificate bylaw RCA11 22007, art. 34.18, with
the size condition in zoning bylaw 01-280, art. 397.1, and the borough's text on
Montréal's permit page as displayed December 8, 2026. Article 1 of RCA11 22007
specifies the measurement heights. See `notes/sud-ouest-tree-permits.md`.

Assume a non-ash tree on private land in the borough.
Use diameters in centimetres at 1.3 m and 15 cm above the ground, respectively.
15 cm is both the height printed in the guide and an allowable stump height in
the certificate bylaw. Rationals represent exact input measurements, including
fractions of a centimetre. Uncertainty in a field measurement is outside the model.
Articles 397 and 397.1 are modeled from enacted amendment 01-280-65, art. 36,
pp. 9–10, checked against the August 2025 consolidation, pp. 147–148. The
assessment is limited to this zoning prohibition and its express exceptions.
Inputs describe established site facts: dimensions and slopes are nonnegative,
and shares removed or severed are between 0 and 100 percent. The assessment rejects measurements outside those domains.
-/
namespace MontrealLaw.TreePermit

/-- Article 34.18 generally requires a certificate for felling. Its exception
requires the tree to be below both thresholds. -/
def certificateRequired (chestCm stumpCm : Rat) : Prop :=
  ¬ (chestCm < 8 ∧ stumpCm < 10)

/-- Opening size condition in zoning article 397.1. -/
def zoningSizeCondition (chestCm stumpCm : Rat) : Prop :=
  8 ≤ chestCm ∨ 10 ≤ stumpCm

/-- Size bullet on the borough permit page. The guide's general introduction
also tells readers to obtain a permit; this predicate tests only the bullet. -/
def guideSizeCondition (chestCm stumpCm : Rat) : Prop :=
  8 < chestCm ∨ 10 < stumpCm

theorem bylaws_agree_on_size (chestCm stumpCm : Rat) :
    certificateRequired chestCm stumpCm ↔ zoningSizeCondition chestCm stumpCm := by
  unfold certificateRequired zoningSizeCondition
  grind

/-- The guide's size bullet misses a required certificate exactly at one or both
boundaries, provided neither diameter already exceeds its threshold. -/
theorem guide_omission_iff (chestCm stumpCm : Rat) :
    (certificateRequired chestCm stumpCm ∧ ¬ guideSizeCondition chestCm stumpCm) ↔
      (chestCm ≤ 8 ∧ stumpCm ≤ 10 ∧ (chestCm = 8 ∨ stumpCm = 10)) := by
  unfold certificateRequired guideSizeCondition
  grind

theorem guide_size_implies_certificate (chestCm stumpCm : Rat) :
    guideSizeCondition chestCm stumpCm → certificateRequired chestCm stumpCm := by
  unfold guideSizeCondition certificateRequired
  grind

/-- The omission described in the source note has actual input values. -/
theorem eight_and_nine_omitted :
    certificateRequired 8 9 ∧ ¬ guideSizeCondition 8 9 := by
  rw [guide_omission_iff]
  decide

/-- Activities may overlap. Percentages refer to the living crown and the
whole root system respectively, not counts of branches or roots. The fill is
the depth covering the root system; zero if the system is not covered. -/
structure Operation where
  ordinaryFelling : Bool := false
  livingCrownRemovedPct : Rat := 0
  cutAnchorRootsImpairStability : Bool := false
  rootSystemSeveredPct : Rat := 0
  rootCoverFillCm : Rat := 0
  otherActionEliminatesTree : Bool := false
  deriving Inhabited

/-- Article 397, including the ordinary meaning and each of items 1°–5°. -/
def countsAsFelling (o : Operation) : Bool :=
  o.ordinaryFelling || decide (50 < o.livingCrownRemovedPct) ||
    o.cutAnchorRootsImpairStability || decide (40 < o.rootSystemSeveredPct) ||
    decide (20 ≤ o.rootCoverFillCm) || o.otherActionEliminatesTree

inductive ProjectKind
  | construction | retainingWall | fence | sign | pool | terrace | outbuilding
  deriving DecidableEq

/-- One proposed work. Distance to its footprint is zero inside the footprint
and is the nonnegative distance to its nearest point otherwise. -/
structure ProposedWork where
  kind : ProjectKind
  distanceMetres : Rat

/-- A conclusion about the need to fell this tree from an expert arboricultural
study. Several conclusions can be supplied. Ordinary inconveniences include
leaf fall, exposed surface roots, insects, shade, odours, sap and pollen. -/
inductive ExpertConclusion
  | irreversibleDisease | uncorrectableStructuralDefectAffectingStability
  | seriousDamageCausedToProperty | ordinaryInconvenience | other
  deriving DecidableEq

/-- A positive answer to a necessity field includes the causal link to the
proposed felling. False/empty inputs mean a circumstance has been assessed and
is absent. They must not be used to stand in for unknown evidence. -/
structure Circumstances where
  dead : Bool := false
  irreversiblyDeclining : Bool := false
  proposedWorks : List ProposedWork := []
  inFrontYard : Bool := false
  inProposedPathFootprint : Bool := false
  proposedPathGivesBuildingEntry : Bool := false
  otherSpaceForPath : Bool := true
  expertConclusions : List ExpertConclusion := []
  fellingNeededForDiseaseSpreadRisk : Bool := false
  fellingNeededForInvasiveSpeciesSpreadRisk : Bool := false
  fellingNeededForShoreWaterAccess : Bool := false
  accessWidthMetres : Rat := 0
  shoreSlopePct : Rat := 0
  deriving Inhabited

def spreadGround (c : Circumstances) : Bool :=
  c.fellingNeededForDiseaseSpreadRisk || c.fellingNeededForInvasiveSpeciesSpreadRisk

private def qualifyingWork (w : ProposedWork) : Bool :=
  (w.kind == .construction || w.kind == .retainingWall) && decide (w.distanceMetres < 3)

private def qualifyingConclusion : ExpertConclusion → Bool
  | .irreversibleDisease | .uncorrectableStructuralDefectAffectingStability
  | .seriousDamageCausedToProperty => true
  | .ordinaryInconvenience | .other => false

/-- Matches each of the six enumerated situations. For item 6° this recognizes
the expressly described five-metre opening. Other widths are handled below. -/
def hasExpressGround (c : Circumstances) : Bool :=
  c.dead || c.irreversiblyDeclining || c.proposedWorks.any qualifyingWork ||
  (c.inFrontYard && c.inProposedPathFootprint && c.proposedPathGivesBuildingEntry &&
    !c.otherSpaceForPath) ||
  c.expertConclusions.any qualifyingConclusion || spreadGround c ||
  (c.fellingNeededForShoreWaterAccess && decide (c.shoreSlopePct < 30) &&
    decide (c.accessWidthMetres = 5))

/-- A paragraph-by-paragraph specification. Items 2° and 4° require a
qualifying individual work or a qualifying conclusion from an expert study. -/
def ExpressGround (c : Circumstances) : Prop :=
  (c.dead = true ∨ c.irreversiblyDeclining = true) ∨
  (∃ w ∈ c.proposedWorks, (w.kind = .construction ∨ w.kind = .retainingWall) ∧
    w.distanceMetres < 3) ∨
  (c.inFrontYard = true ∧ c.inProposedPathFootprint = true ∧
    c.proposedPathGivesBuildingEntry = true ∧ c.otherSpaceForPath = false) ∨
  (.irreversibleDisease ∈ c.expertConclusions ∨
    .uncorrectableStructuralDefectAffectingStability ∈ c.expertConclusions ∨
    .seriousDamageCausedToProperty ∈ c.expertConclusions) ∨
  (c.fellingNeededForDiseaseSpreadRisk = true ∨
    c.fellingNeededForInvasiveSpeciesSpreadRisk = true) ∨
  (c.fellingNeededForShoreWaterAccess = true ∧ c.accessWidthMetres = 5 ∧ c.shoreSlopePct < 30)

theorem hasExpressGround_iff (c : Circumstances) : hasExpressGround c = true ↔ ExpressGround c := by
  have expert : ∀ e, qualifyingConclusion e = true ↔ e = .irreversibleDisease ∨
      e = .uncorrectableStructuralDefectAffectingStability ∨ e = .seriousDamageCausedToProperty := by
    intro e
    cases e <;> decide
  simp [hasExpressGround, ExpressGround, spreadGround, qualifyingWork, expert]
  grind

structure FellingCase where
  operation : Operation
  chestCm : Rat
  stumpCm : Rat
  circumstances : Circumstances

/-- Domain of the input measurements. A shore grade, unlike a fraction of
the crown or root system, may exceed 100 percent. -/
def MeasurementsValid (f : FellingCase) : Prop :=
  0 ≤ f.chestCm ∧ 0 ≤ f.stumpCm ∧ 0 ≤ f.operation.rootCoverFillCm ∧
  (0 ≤ f.operation.livingCrownRemovedPct ∧ f.operation.livingCrownRemovedPct ≤ 100) ∧
  (0 ≤ f.operation.rootSystemSeveredPct ∧ f.operation.rootSystemSeveredPct ≤ 100) ∧
  0 ≤ f.circumstances.accessWidthMetres ∧ 0 ≤ f.circumstances.shoreSlopePct ∧
  ∀ w ∈ f.circumstances.proposedWorks, 0 ≤ w.distanceMetres

instance (f : FellingCase) : Decidable (MeasurementsValid f) := by
  unfold MeasurementsValid
  infer_instance

inductive Assessment
  | invalidMeasurements | outsideArticle | prohibited | expressGround | checkShorelineWidth
  deriving DecidableEq

/-- An answer specific to article 397.1. If a different width could change the
answer, return it for interpretation. An independent express ground suffices. -/
def assess (f : FellingCase) : Assessment :=
  if ¬ MeasurementsValid f then .invalidMeasurements
  else if countsAsFelling f.operation && (decide (8 ≤ f.chestCm) || decide (10 ≤ f.stumpCm)) then
    if hasExpressGround f.circumstances then .expressGround
    else if f.circumstances.fellingNeededForShoreWaterAccess &&
      decide (f.circumstances.shoreSlopePct < 30) then .checkShorelineWidth
    else .prohibited
  else .outsideArticle

/-- Felling in the ordinary sense or under any of the five extensions in 397. -/
def FellingWithinChapter (o : Operation) : Prop :=
  o.ordinaryFelling = true ∨ 50 < o.livingCrownRemovedPct ∨
  o.cutAnchorRootsImpairStability = true ∨ 40 < o.rootSystemSeveredPct ∨
  20 ≤ o.rootCoverFillCm ∨ o.otherActionEliminatesTree = true

theorem countsAsFelling_iff (o : Operation) :
    countsAsFelling o = true ↔ FellingWithinChapter o := by
  simp [countsAsFelling, FellingWithinChapter, or_assoc]

private theorem covered_iff (f : FellingCase) :
    (countsAsFelling f.operation && (decide (8 ≤ f.chestCm) || decide (10 ≤ f.stumpCm))) = true ↔
      FellingWithinChapter f.operation ∧ zoningSizeCondition f.chestCm f.stumpCm := by
  simp [countsAsFelling_iff, zoningSizeCondition]

theorem invalid_measurements_iff (f : FellingCase) :
    assess f = .invalidMeasurements ↔ ¬ MeasurementsValid f := by
  unfold assess
  repeat' split
  all_goals simp_all

theorem express_assessment_iff (f : FellingCase) :
    assess f = .expressGround ↔ MeasurementsValid f ∧ FellingWithinChapter f.operation ∧
      zoningSizeCondition f.chestCm f.stumpCm ∧ ExpressGround f.circumstances := by
  unfold assess
  repeat' split
  all_goals grind [covered_iff, hasExpressGround_iff]

theorem prohibited_assessment_iff (f : FellingCase) :
    assess f = .prohibited ↔ MeasurementsValid f ∧ FellingWithinChapter f.operation ∧
      zoningSizeCondition f.chestCm f.stumpCm ∧ ¬ ExpressGround f.circumstances ∧
      ¬ (f.circumstances.fellingNeededForShoreWaterAccess = true ∧
        f.circumstances.shoreSlopePct < 30) := by
  unfold assess
  repeat' split
  all_goals grind [covered_iff, hasExpressGround_iff]

/-- Consequence of 397.1(5°) if this felling is carried out. Other replacement
obligations elsewhere in the bylaw are outside this predicate. -/
def replacementUnderItemFive (f : FellingCase) : Bool :=
  decide (assess f = .expressGround) && spreadGround f.circumstances

/-- When ground 5° applies to a covered felling, another ground cannot suppress
the replacement obligation in that paragraph. -/
theorem replacement_under_item_five_iff (f : FellingCase) :
    replacementUnderItemFive f = true ↔ MeasurementsValid f ∧ FellingWithinChapter f.operation ∧
      zoningSizeCondition f.chestCm f.stumpCm ∧
      (f.circumstances.fellingNeededForDiseaseSpreadRisk = true ∨
       f.circumstances.fellingNeededForInvasiveSpeciesSpreadRisk = true) := by
  simp [replacementUnderItemFive, spreadGround, express_assessment_iff]
  unfold ExpressGround
  grind

private def exampleTree (c : Circumstances) : FellingCase :=
  ⟨{ rootCoverFillCm := 20 }, 8, 9, c⟩

/-- Same tree, same fill operation. An eligible work 2.99 m away qualifies.
Exactly 3 m is outside the distance condition. A pool at 0 m is excluded. -/
theorem construction_boundaries :
    assess (exampleTree { proposedWorks := [⟨.construction, 299/100⟩] }) = .expressGround ∧
    assess (exampleTree { proposedWorks := [⟨.construction, 3⟩] }) = .prohibited ∧
    assess (exampleTree { proposedWorks := [⟨.pool, 0⟩] }) = .prohibited := by decide +kernel

theorem measurement_boundaries :
    let tree := exampleTree {}
    assess (exampleTree { proposedWorks := [⟨.construction, -1⟩] }) = .invalidMeasurements ∧
    assess { tree with chestCm := -1 } = .invalidMeasurements ∧
    assess { tree with operation := { livingCrownRemovedPct := 101 } } = .invalidMeasurements ∧
    assess { tree with operation := { rootSystemSeveredPct := -1 } } = .invalidMeasurements ∧
    assess (exampleTree { shoreSlopePct := 120 }) = .prohibited := by decide +kernel

theorem activity_boundaries :
    countsAsFelling { livingCrownRemovedPct := 50, rootSystemSeveredPct := 40 } = false ∧
    countsAsFelling { livingCrownRemovedPct := 51 } = true ∧
    countsAsFelling { rootSystemSeveredPct := 41 } = true ∧
    countsAsFelling { cutAnchorRootsImpairStability := true, rootSystemSeveredPct := 20 } = true := by
  decide +kernel

theorem alternative_path_and_tree_condition :
    let path : Circumstances := {
      inFrontYard := true, inProposedPathFootprint := true, proposedPathGivesBuildingEntry := true }
    assess (exampleTree path) = .prohibited ∧
    assess (exampleTree { path with otherSpaceForPath := false }) = .expressGround ∧
    assess (exampleTree { dead := true }) = .expressGround := by decide +kernel

theorem cause_and_replacement :
    assess (exampleTree { expertConclusions := [.ordinaryInconvenience] }) = .prohibited ∧
    assess (exampleTree { expertConclusions := [.seriousDamageCausedToProperty] }) = .expressGround ∧
    replacementUnderItemFive (exampleTree { dead := true, fellingNeededForDiseaseSpreadRisk := true }) = true := by decide +kernel

theorem shoreline_limits :
    assess (exampleTree { fellingNeededForShoreWaterAccess := true, accessWidthMetres := 5, shoreSlopePct := 29 }) = .expressGround ∧
    assess (exampleTree { fellingNeededForShoreWaterAccess := true, accessWidthMetres := 5, shoreSlopePct := 30 }) = .prohibited ∧
    assess (exampleTree { fellingNeededForShoreWaterAccess := true, accessWidthMetres := 4, shoreSlopePct := 29 }) = .checkShorelineWidth := by decide +kernel

end MontrealLaw.TreePermit
