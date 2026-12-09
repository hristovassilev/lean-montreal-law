import MontrealLaw

/- In addition to the repository-wide standard-axiom check, the catalogue
   summary has the stronger guarantee that it uses no axioms at all. -/
/-- info: 'MontrealLaw.Catalogue.summary_checked' does not depend on any axioms -/
#guard_msgs in
#print axioms MontrealLaw.Catalogue.summary_checked
