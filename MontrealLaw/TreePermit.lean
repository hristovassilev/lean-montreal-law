import Std

/-!
# Private tree felling in Le Sud-Ouest: the diameter cutoffs

Compare the size exemption in certificate bylaw RCA11 22007, art. 34.18, with
the size condition in zoning bylaw 01-280, art. 397.1, and the borough's text on
Montréal's permit page as displayed December 8, 2026. Article 1 of RCA11 22007
specifies the measurement heights. See `notes/sud-ouest-tree-permits.md`.

Assume felling in the ordinary sense, on private land, of a non-ash tree.
Use diameters in centimetres at 1.3 m and 15 cm above the ground, respectively.
15 cm is both the height printed in the guide and an allowable stump height in
the certificate bylaw. Rationals represent exact input measurements, including
fractions of a centimetre. Uncertainty in a field measurement is outside the model.
The zoning predicate covers only the size condition; grounds for authorization
and whether a certificate has actually been issued are separate questions.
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

end MontrealLaw.TreePermit
