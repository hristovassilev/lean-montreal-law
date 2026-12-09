import MontrealLaw

/- This diagnostic is part of the published guarantee. A changed message,
   including a newly reported axiom, makes this check fail. -/
/-- info: 'MontrealLaw.Catalogue.summary_checked' does not depend on any axioms -/
#guard_msgs in
#print axioms MontrealLaw.Catalogue.summary_checked

/- The selected rule proofs use ordinary Lean foundations. Track their exact
   dependencies so an admitted proof, a project axiom or a trusted external
   computation cannot silently replace the derivation. -/

/-- info: 'MontrealLaw.TrafficPenaltyConflict.motorcycle_no_joint_first_fine' depends on axioms: [propext, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.TrafficPenaltyConflict.motorcycle_no_joint_first_fine

/-- info: 'MontrealLaw.TrafficPenaltyConflict.motorcycle_separate_first_fines' depends on axioms: [propext, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.TrafficPenaltyConflict.motorcycle_separate_first_fines

/-- info: 'MontrealLaw.TreePermit.guide_omission_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.TreePermit.guide_omission_iff

/-- info: 'MontrealLaw.Housing.overlapping_floors_iff' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.Housing.overlapping_floors_iff

/-- info: 'MontrealLaw.HousingFire.long_noncombustible_without_sprinklers' depends on axioms: [propext, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.HousingFire.long_noncombustible_without_sprinklers

/-- info: 'MontrealLaw.Initiative.five_thousand_is_minimum_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.Initiative.five_thousand_is_minimum_iff

/-- info: 'MontrealLaw.Initiative.prior_project_screen_disagrees_iff' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.Initiative.prior_project_screen_disagrees_iff

/-- info: 'MontrealLaw.Governance.different_two_thirds_outcomes_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.Governance.different_two_thirds_outcomes_iff

/-- info: 'MontrealLaw.Water.hours_readings_differ_iff' depends on axioms: [propext] -/
#guard_msgs (whitespace := lax) in
#print axioms MontrealLaw.Water.hours_readings_differ_iff
