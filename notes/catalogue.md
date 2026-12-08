# The municipal register

The source is [*Règlements municipaux*](https://www.donneesquebec.ca/recherche/fr/dataset/vmtl-reglements-municipaux), published by Ville de Montréal, Service du greffe / Arrondissements. Its scope is the records published to the City's bylaw website, including orders and certain resolutions. The publisher explicitly says the dataset omits some municipal regulations. The [municipal search service](https://montreal.ca/services/recherche-de-reglements) is the starting point for inspecting an actual instrument.

The project keeps the [unaltered source CSV](../data/catalogue.csv), retrieved December 8, 2026 from the [daily export](https://donnees.montreal.ca/dataset/f8d1c621-f784-4380-994c-97c4369bb17f/resource/5802b643-487b-49c7-955e-7d61ad38f1c8/download/reglements-municipaux.csv). Its SHA-256 is `52bc58ef8ff6d76429577d058f7453935892b0a2a50c38a40b22f4010da30f78`. The nine fields contain French and English titles, a unique record ID, instrument type, two dates, geographical application, adopting authority and references to other records. There is no field for operative status and no section text. The two title fields are metadata. They cannot establish whether the bylaws were enacted or published in both languages. See [reuse and attribution](../NOTICE.md).

## What the snapshot shows

| Observation | Count |
|---|---:|
| Municipal records | 29,962 |
| Records classified as bylaws / orders / resolutions | 24,950 / 4,773 / 239 |
| Source records with at least one declared link | 15,909 |
| Links in the `modifiedBylaws` field | 35,122 |
| Links whose target occurs in the register | 34,992 |
| Links whose target is absent | 130 |
| Distinct absent target IDs | 28 |
| Links from a record to itself | 4 |

Three examples show how to interpret the figures.

- The [traffic and parking bylaw C-4.1](https://montreal.ca/reglements-municipaux/recherche/60d7608ffd6531478e577c59) is the most frequent target. It appears in 1,003 source records, including 887 orders and 116 bylaws. One such [local order](https://montreal.ca/reglements-municipaux/recherche/6b130df54d68de3dc9db340e) concerns daily residential parking permits in Côte-des-Neiges–Notre-Dame-de-Grâce. A metadata link says which record the publisher associated with an instrument. Counting 1,003 links cannot establish 1,003 changes to the text.
- **One absent ID accounts for 43 of the 130 unresolved links.** All 43 source rows have L’Île-Bizard–Sainte-Geneviève in the geographical field. One is [zoning amendment CA28 0023-47](https://montreal.ca/reglements-municipaux/recherche/64d51f17b47825e3b1c32962). The missing ID is `60d7ee30fd6531d8a35a5841`. The borough’s [promulgated text of CA28 0023-47, p. 1](https://portail-m4s.s3.montreal.ca/pdf/promulgation_ca28-0023-47_ibsg.pdf#page=1) expressly amends zoning bylaw CA28 0023. That [base bylaw has its own row](https://montreal.ca/reglements-municipaux/recherche/60d7cbc6fd653120a059bcb9). The amendment’s export row points to it **and** to the missing ID, at positions 1 and 42 respectively. This example identifies a broken join in the export while leaving the identity of that missing target open.
- [City council resolution CM22 0984](https://montreal.ca/reglements-municipaux/recherche/630fab9f7a6a4300192dd6e9), adopted August 23, 2022, lists **127 distinct targets**, the most outgoing links on one record. Separately, [Villeray zoning amendment 01-283-1](https://montreal.ca/reglements-municipaux/recherche/60d7cb47fd6531884959b9ef) is one of four records whose link list includes its own catalogue ID. That is an observation about the registry, without a conclusion about the legal effect.

The [full edge list](../results/amendments.csv) identifies each source and target, with a one-based position in its original field. The [exception list](../results/catalogue-exceptions.csv) gives one line for each missing-target or self-link occurrence. The [summary JSON](../results/catalogue.json) includes record types, source digest, incoming and outgoing rankings, missing targets by territory and title-field counts. To open a record, append its 24-character ID to `https://montreal.ca/reglements-municipaux/recherche/`.

## From CSV to proof

1. [The importer](../tools/catalogue.py) reads the semicolon-delimited CSV with normal CSV quoting, preserving all rows and every link occurrence. The reference field encodes a sequence of single-quoted ID objects. An empty field supplies zero declared links. The importer rejects duplicate record IDs, missing columns, malformed objects and unexpected IDs. It does not infer references from titles, discard duplicates among the links or follow the live links.
2. It groups source IDs by target and splits the register and the targets into 256 buckets by the final byte of the ID. The [Lean library](../MontrealLaw/Catalogue/Basic.lean) represents each validated 24-digit hexadecimal string as a natural number. Since the input width is fixed, this preserves identity, including leading zeros. The checked projections include every record ID and every source and target on a declared link. Non-ID fields stay in the CSV.
3. Lean confirms that each bucket contains strictly increasing record and target keys, that every key has the designated final byte and that all target groups are nonempty. It then computes the exact absent target IDs with their multiplicities, all self-link IDs and the largest incoming group. Buckets are disjoint by construction and by the final-byte check. For example, a target absent from its assigned bucket cannot be a record in any other checked bucket.
4. The [combined theorem](../MontrealLaw/Catalogue.lean) totals all eight shards. Each bucket theorem uses `decide`, and the combined proof rewrites with the bucket and shard results. The kernel checks the integers and reference lists embedded in the generated Lean. Reading the CSV, transforming it into those lists, counting record types and associating French titles with IDs are operations performed by Python. The reproduction check below can detect a mismatch between committed generated files and the snapshot. It cannot validate the City's recordkeeping.

## Reproduce

From the repository root, run these commands with Python 3 and the Lean version in `lean-toolchain`.

```sh
python3 -m unittest discover -s tools -p 'test_*.py'
python3 tools/catalogue.py --check
lake build
```

For a new release, download the municipal CSV, inspect its schema and source date, replace the snapshot, then run `python3 tools/catalogue.py` and repeat the checks. Review the changed figures, SHA-256, rankings, legal source notes and README before publication. Errors from a changed schema must be investigated. A new daily export need not match this one byte for byte.
