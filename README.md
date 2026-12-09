# Reading Montréal’s bylaws

[Français](README.fr.md) · [Findings and sources](notes/) · [What Lean proves](notes/proof-coverage.md) · [Download the catalogue](data/catalogue.csv) · [Run the checks](#reproduce-the-checks)

Montréal’s bylaw catalogue has nearly 30,000 entries. One borough’s traffic bylaw gives two fine ranges for the same motorcycle ride. A housing subsidy adopted in 2021 has a start date of 2099. The City explains that date on its website, but the explanation never made it into the spreadsheet.

I used Python to check every record and link in the City’s December 7, 2026 catalogue export. For nine subjects, I also translated selected provisions into [Lean](https://lean-lang.org/), a tool that checks mathematical proofs. I found outdated references and gaps in the City’s guides. **I haven’t found a case where obeying one binding rule forces someone to break another.**

## What’s the fine for riding a motorcycle on a bike path?

In Mercier–Hochelaga-Maisonneuve’s April 2023 edition of traffic bylaw C-4.1, article 24 excludes an ordinary rider on a gasoline motorcycle from a cycle path. Two penalty clauses cover that ride. Here’s what each one says.

| Offence history | Article 78(2°) | Article 89 | Amounts allowed by both |
| --- | ---: | ---: | ---: |
| First offence | $100–$200 | $30–$50 | None |
| First repeat offence | $100–$200 | $50–$100 | $100 only |
| Further repeat offence | $100–$200 | $100–$200 | $100–$200 |

The trail goes back to 2013. The borough rewrote article 24 and added article 89 under a heading about towing. The older penalty in article 78(2°) still appears in the 2023 text. Lean proves the last column for any fine expressed in cents. For a first offence, $30 works under article 89 and $100 works under article 78. **No amount works under both.** Which clause governs a ticket is a question of legal interpretation. [Article 78, p. 22](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=22) · [Article 89, p. 23](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55#page=23) · [2013 amendment](https://montreal.ca/reglements-municipaux/recherche/60d7d63ffd6531c24959f02b) · [Extracted fines](results/traffic-tariffs.csv) · [Lean proof](MontrealLaw/TrafficPenaltyConflict.lean) · [Two possible amendments](notes/conflicts-and-simplifications.md)

The same amendment moved the rule for inline skaters to article 24.1. The old penalty in article 76(2°) still points to the second paragraph of article 24. In 2001 that paragraph told skaters to follow the bicycle rules. In the 2023 borough edition it tells pedestrians they may walk on a multipurpose path. A separate parking provision points to a subparagraph marked “repealed.” [Borough text, pp. 9–10 and 21](https://api.montreal.ca/api/legal-affairs/legislation/publishing/v1/documentsContent/644034aa1bdef875eb624b55) · [Comparison of the two editions](notes/traffic.md)

## What else turned up?

**Three housing rules still send readers to an article repealed in 2012.** Every one of the 74 internal references checked in housing bylaw 03-096 leads to a numbered heading. The trouble is what’s under one of those headings. Where article 64.45 used to be, the September 2026 edition says “repealed.” Articles 64.11(3°), 64.22(1°) and 64.28(1°) still cite it. The last of those also says in its own words that the exception for certain dead-end corridors requires a fire alarm system. [Housing bylaw](https://montreal.ca/reglements-municipaux/recherche/60d7656afd6531443f578d96) · [2012 repeal, art. 10](https://montreal.ca/reglements-municipaux/recherche/60d7d01efd65318b1959d2be) · [Article-by-article check](notes/articles.md)

**The two editions of Montréal’s charter send readers to different chapters of Québec law.** Schedule C, section 267 exempts the City from up to **$800,000 a year** in registration fees for its own vehicles used for municipal purposes. Both editions give that amount. For the Highway Safety Code, the French cites chapter **C-24.1** and the English **C-24.2**. Québec’s publisher says the second code replaced the first, subject to exceptions. [French text](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4) · [English text](https://www.legisquebec.gouv.qc.ca/fr/document/lc/C-11.4?langCont=en) · [Québec’s notice](https://www.legisquebec.gouv.qc.ca/fr/pdf/cs/C-24.1.pdf#page=1) · [All 442 chapter citations](notes/charter-links.md)

**Does Anjou really need 5,000 signatures for a public consultation?** The City’s guide lists 5,000. Bylaw 05-056 sets the borough threshold at **5% of residents aged 15 or older, up to 5,000**. For a sense of scale, Québec’s 2026 population decree gives Anjou 45,817 residents *of all ages*. Five per cent of even that total, rounded up, is **2,291**. The bylaw uses a different population source, the City’s census profile. For an actual petition, the clerk’s notice gives the required count. [City guide](https://montreal.ca/demander-la-tenue-dune-consultation-publique-au-moyen-du-droit-dinitiative) · [Bylaw, Annex B, art. 15](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Vsm/CA_Vsm_ODJ_LPP_ORDI_2021-09-07_18h30_FR.pdf#page=90) · [Population decree, p. 25](https://www.publicationsduquebec.gouv.qc.ca/fileadmin/gazette/pdf_encrypte/lois_reglements/2025F/86980.pdf#page=25) · [Calculation and proof](notes/initiative.md)

**A 43–0 vote can fall one vote short at city council.** Suppose all 65 seats are filled. For the City to exercise a power assigned to all borough councils for two years, 33 councillors must vote yes. Extend the same declaration by one month and it takes 44. If 43 vote yes and the other 22 don’t vote, the extension falls short. The very same tally clears the threshold for amending the Montréal Charter of Rights and Responsibilities, which counts only votes cast. [The two voting rules and a real example of a two-year extension](notes/governance.md)

## Where the City’s guides differ from the bylaws

- **Idling in Outremont.** The City’s page gives gasoline cars three minutes per hour and leaves Outremont off its list of exceptions. At 15°C, an ordinary gasoline car parked there with no exemption gets **ten seconds per hour**. [Borough rule and exceptions](notes/outremont-idling.md)
- **Heating a spare bedroom.** The tenant guide groups vacant rooms with non-habitable spaces. An unused bedroom in an occupied apartment is still a habitable room. At −23°C outside, the heating system must be able to keep that bedroom at 21°C. A living room that can reach 22°C doesn’t make up for a bedroom that can only reach 20°C. [Guide wording](notes/housing-guidance.md) · [Heating rules](notes/housing.md)
- **Cutting down a tree in Le Sud-Ouest.** Take a private maple measuring exactly 8 cm across at chest height and 9 cm near the stump. The borough guide says *more than* 8 cm at chest height or *more than* 10 cm near the stump. The bylaws say *at least*, so the owner needs a certificate to cut down this tree. [Bylaws and dated screenshot](notes/sud-ouest-tree-permits.md)
- **Filing a petition after a by-election.** The guide gives borough by-elections the January 1–November 15 filing restriction for general elections. The bylaw ties the borough restriction to its electoral period. In a year without a general election, a March by-election alone would leave July open for filing. [Guide and filing rules](notes/petition-guidance.md)
- **Putting a tag on a cat.** The permit page says a pet cat must always wear its tag. Another City page exempts microchipped cats. The bylaw gives the deciding detail. A licensed cat can go without its tag **if the chip lets someone verify its permit number**. [Both pages and the bylaw](notes/animal-guidance.md)

[Suggested French wording for the City’s guides](notes/conflicts-and-simplifications.md)

## What’s in the catalogue?

The export contains **29,962 records** covering 24,950 bylaws, 4,773 orders and 239 resolutions. It lists the records published on the City’s website, with titles, dates and links between them. To read an article or establish what was in force on a particular date, you need the legal text and its amendments. [City’s dataset description](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux) · [Catalogue notes](notes/catalogue.md)

| What the data says | What turned up on closer inspection |
| --- | --- |
| A housing subsidy adopted in 2021 takes effect on December 31, 2099. | The City says it used a fictitious date to publish the record online. The clerk’s notice says an executive committee order sets the actual date. The spreadsheet omits that explanation. [City record](https://montreal.ca/reglements-municipaux/recherche/615b392fee486000110b28d5) · [Clerk’s notice](https://applicatif.ville.montreal.qc.ca/som-fr/pdf_avis/pdfav31988.pdf#page=2) |
| 130 of 35,122 links point to IDs missing from the export. | Those links lead to 28 different IDs. One accounts for 43 links, all from L’Île-Bizard–Sainte-Geneviève. Four records also link to themselves. [Full list](results/catalogue-exceptions.csv) |
| 315 links point to records with a later adoption date. | A zoning amendment entered as year **0202** accounts for 29. The borough minutes give **2020**. Even after setting aside all links involving a pre-1800 date, 282 remain. You need the text to tell whether one law amended the other. [Date analysis](notes/chronology.md) |
| 1,003 records point to the same traffic bylaw. | They include 887 orders and 116 bylaws. One order deals with a single left turn at avenues Notre-Dame-de-Grâce and Royal. [Six catalogue examples](notes/catalogue-examples.md) |

## What the proofs cover

The nine hand-written models cover traffic fines, tree permits, idling, watering, heating, housing fire safety, petitions, council votes and animal rules. Some results answer questions about a whole class of cases. For example, the tree proof identifies *every* pair of diameters the guide’s size test misses. Other results show how two rules can both hold. In a wholly vacant apartment building with suitable permanent heating, maintaining 15°C throughout can satisfy both the building’s 10°C minimum and the dwelling’s 15°C minimum. At 12°C, only the lower threshold is met. The watering model shows how an odd-numbered address can meet the sprinkler schedule on two evenings in a row, July 31 and August 1, when the other conditions are met. [Questions and assumptions for each model](notes/proof-coverage.md) · [Heating](notes/housing.md) · [Watering](notes/water.md)

There are also inventories of legal texts. The housing inventory covers 149 numbered articles, eight marked repealed. The traffic inventory covers 89 articles in the 2001 edition and 96 in the 2023 borough edition, with 176 internal references across the two. The drinking-water bylaw has 32 articles and eight internal references. Its repeal clause names nine older instruments, while its catalogue entry has one outgoing link. The two editions of Québec’s Montréal charter each have 695 numbered provisions. In Schedule C, three provisions are labelled *replaced* in French and *repealed* in English. The amendment itself replaced four sections with one. [Housing](notes/articles.md) · [Traffic](notes/traffic.md) · [Water](notes/bylaw-inventory.md) · [Charter](notes/charter.md)

I used AI to help find passages worth comparing and to draft the models. Lean checks what follows from each rule as written in code. A reader can still challenge how a clause was translated, whether an exception applies or whether a later amendment changed the answer. Each note names the edition and the authority responsible. The review did not examine individual tickets or court decisions about them. The catalogue work builds on [Lean Canadian Law](https://github.com/richardsondx/lean-canadian-law).

## Look up a record

LaSalle and Verdun each have a bylaw numbered 1488. LaSalle’s concerns river safety. Verdun’s sets out the employee pension plan. The offline lookup tool lets you search either language, narrow by territory or go straight to a record ID.

```sh
# Find the eight Verdun entries mentioning 1488, including amendments
python3 tools/lookup.py --search 1488 --territory Verdun

# Open the Verdun pension bylaw
python3 tools/lookup.py --id 60d7d18efd6531815c59d980 --limit 2

# Show three of the 43 records pointing to the same missing ID
python3 tools/lookup.py --id 60d7ee30fd6531d8a35a5841 --limit 3
```

## Reproduce the checks

Install the version of Lean named in [lean-toolchain](lean-toolchain) with [elan](https://github.com/leanprover/elan). From the repository root, run the following commands.

```sh
# Run the tests, including regenerating five Lean files from their CSV inventories
python3 -m unittest discover -s tools -p 'test_*.py'
# Check the catalogue and date reports against the saved export
python3 tools/catalogue.py --check
python3 tools/chronology.py --check
# Build the project and check the proofs
lake build
# Check what assumptions the proofs and other public declarations depend on
lake env lean -DwarningAsError=true tools/CheckAxioms.lean
lake env python3 tools/check_public_axioms.py .lake/build/lib/lean
```

The last two checks flag any public result that relies on an unfinished proof (`sorry`) or on axioms beyond the standard ones the project allows. The catalogue summary theorem, `summary_checked`, uses no axioms. The build needs no Mathlib. To check one file at a time with an existing Lean installation, run `sh tools/check-lean.sh`. To repeat the extraction from the four original PDFs and two EPUBs, see the [source manifest and recovery instructions](notes/source-preservation.md). They also list the thirteen supporting documents.

[![Verify](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml/badge.svg)](https://github.com/hristovassilev/lean-montreal-law/actions/workflows/check.yml) · [Code licence (MIT)](LICENSE) · [Catalogue licence (CC BY 4.0) and credits](NOTICE.md)
