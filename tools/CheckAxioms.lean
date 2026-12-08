import MontrealLaw

/- This diagnostic is part of the published guarantee. A changed message,
   including a newly reported axiom, makes this check fail. -/
/-- info: 'MontrealLaw.Catalogue.summary_checked' does not depend on any axioms -/
#guard_msgs in
#print axioms MontrealLaw.Catalogue.summary_checked
