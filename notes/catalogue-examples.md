# Six ways to misread Montréal’s bylaw catalogue

The examples use the [frozen catalogue](../data/catalogue.csv) from the [Ville de Montréal open-data release](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux). They describe the published records. For a legal question, consult the instrument, its amendments and any commencement order.

### 1. “Bylaw 1488” could mean river safety or employee pensions

In LaSalle, [1488 concerns safe use of the St. Lawrence River and its banks](https://montreal.ca/reglements-municipaux/recherche/60d7c878fd65312f6059aa04). Verdun used the same number for [its municipal employee pension plan](https://ville.montreal.qc.ca/documents/Adi_Public/CM/CM_PV_ORDI_2010-06-14_19h00_FR.pdf#page=67). The catalogue gives them distinct record IDs, `60d7c878fd65312f6059aa04` and `60d7d18efd6531815c59d980`. Searching by number alone loses the territory and subject. All 29,962 internal record IDs in the snapshot are unique.

### 2. Why does a housing subsidy adopted in 2021 show a start date in 2099?

The CSV gives December 31, 2099 as the commencement date for RCG 21-022. The [City’s live record](https://montreal.ca/reglements-municipaux/recherche/615b392fee486000110b28d5) expressly says this date is fictitious and was entered solely to publish the record online. The warning has no column in the CSV. Under article 41, an executive committee ordinance sets the actual date. The [clerk’s signed notice of October 5, 2021, p. 2](https://applicatif.ville.montreal.qc.ca/som-fr/pdf_avis/pdfav31988.pdf#page=2) confirms that procedure and expressly excludes this bylaw from the group taking effect that day. We did not locate a subsequent commencement order in the sources reviewed. These records do not establish when the bylaw came into force.

### 3. A single resolution lists 127 links and describes 295 borrowing bylaws

The catalogue title of record `630fab9f7a6a4300192dd6e9` is simply “Résolution CM22 0984.” Its `modifiedBylaws` field lists 127 distinct targets, the largest such list in the snapshot. The [city council minutes of August 23, 2022, p. 133](https://ville.montreal.qc.ca/documents/Adi_Public/CM/CM_PV_ORDI_2022-08-22_13h00_FR.pdf#page=133) describe the cancellation of unused borrowing balances associated with 295 borrowing bylaws and 25 repeals. This was an adjustment to borrowing authority. It does not mean the city wrote off 295 debts. To enumerate the affected instruments, consult the annex to the resolution.

### 4. A single left turn is one of 1,003 records linked to a traffic bylaw

The most frequently referenced record is C-4.1, the traffic and parking bylaw (`60d7608ffd6531478e577c59`). It receives links from 887 ordinances and 116 bylaws. One is OCA26 17065 (`6b1310a9b7088cb1cfb9aaa7`), a Côte-des-Neiges–Notre-Dame-de-Grâce order about a left turn at avenues Notre-Dame-de-Grâce and Royal. Another covers commercial parking permits on Sherbrooke Street West. Counting links tells us how often a record is referenced in this field. It does not establish that the text was rewritten 1,003 times.

### 5. Following the links can bring you back to the starting record

Four records include their own ID in `modifiedBylaws`. Anjou bylaw 112, whose title identifies it as an amendment to building bylaw 40, lists both another ID and its own (`62af47a4ac29ab001a4d9a35`). There are also 15 distinct pairs of different records linking in both directions. For example, the two LaSalle tariff records LAS-0121 and LAS-0141 link to one another. The latter's title says that it repeals the former. A reciprocal catalogue link does not mean that each legally repealed the other.

The counts use one directed link per source ID and listed target ID. All 35,122 pairs are distinct. Of those, 130 refer to a total of 28 target IDs absent from the snapshot. The counts describe links in this particular export and do not imply a complete legislative history.

### 6. One four-digit year makes 29 targets look centuries newer

The [catalogue record for CA28 0023-32](https://montreal.ca/reglements-municipaux/recherche/60d7f15cfd65315c035a6534), a L’Île-Bizard–Sainte-Geneviève zoning amendment about structures on golf courses, gives the adoption date as `0202-09-01`. All 29 resolved targets appear later than that. Borough council [adopted the amendment on September 1, 2020, minutes p. 19](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Ibs/CA_Ibs_PV_ORDI_2020-09-01_19h30_FR.pdf#page=19). Using that date for this example puts 28 targets before the amendment and one on the same day. The [chronology report](chronology.md) shows how all 16 pre-1800 adoption dates affect the overall counts, without changing the source file.
