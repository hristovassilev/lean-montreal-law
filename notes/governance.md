# What counts as two thirds at Montréal city council?

Québec's [Charter of Ville de Montréal, metropolis of Québec](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) sets two different denominators for votes in city council. The official consolidation consulted on December 8, 2026 was current to October 15, 2026. [Élections Montréal](https://elections.montreal.ca/en/roles-of-elected-members/) lists 65 city council members. The examples assume all 65 offices are filled.

| Decision | Which votes count? | Minimum yes votes if 45 of 65 cast ballots |
| --- | --- | ---: |
| City exercises a borough power for exactly two years, s. 85.5 | More than half of all council members | 33 |
| The same declaration is extended by one month, s. 85.5 | At least two thirds of all council members | 44 |
| Amend the Montréal Charter of Rights and Responsibilities, s. 86.1 | At least two thirds of the votes cast | 30 |

**A unanimous vote can still fall short.** With 43 in favour, zero against and 22 members who did not vote, council clears the voting threshold for a municipal rights-charter amendment. The same tally falls one vote short for a 25-month borough-power declaration. At full membership the rounding matters: 43 is less than two thirds of 65.

**A short extension can require the larger majority.** Section 85.5 looks at the resulting duration of the same declaration. If a declaration already covers two years, adding a month crosses the boundary. The rule concerns a power the law assigns to **all** borough councils. The city council must consider the move in the general interest of the city and act for all boroughs.

**Where this comes up.** On October 19, 2026, council used s. 85.5 to extend its jurisdiction for two years over certain workplace respect rules and complaint-handling mechanisms. [Resolution CM26 1111, October minutes p. 55, reproduced on PDF p. 95 of the November 16 council packet](https://ville.montreal.qc.ca/documents/Adi_Public/CM/CM_ODJ_LPP_ORDI_2026-11-16_13h00_FR.pdf#page=95) records unanimous adoption. The counts above are hypothetical. They do not reconstruct that vote.

## What Lean checks

[Governance.lean](../MontrealLaw/Governance.lean) partitions members among yes votes, no votes and members who did not vote. It proves the three threshold values in the table, the effect of combining the original and extension periods, and the unanimous counterexample. It also proves that meeting the longer declaration's voting threshold always meets the municipal rights-charter voting threshold for the same tally.

For every tally, `different_two_thirds_outcomes_iff` gives the exact circumstances in which the two tests differ. At least one ballot must be cast. There must be at least two yes votes per no vote, but fewer than two yes votes per member who voted no or did not vote. If everyone votes, the two tests always agree. The two sections govern different motions.

The duration arithmetic covers whole calendar months with matching endpoints. The predicates assume a properly constituted meeting and a legally eligible motion. They do not determine quorum, eligibility to vote, validity of absences, disputes over dates, vacancies or whether a step is a new declaration or an extension. The rights charter in s. 86.1 is a municipal instrument. Québec enacted the provincial statute that prescribes how it may be amended.
