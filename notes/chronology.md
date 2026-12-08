# When catalogue links run both ways

In L’Île-Bizard–Sainte-Geneviève, one traffic and parking [consolidation](https://montreal.ca/reglements-municipaux/recherche/676460fe7ff8934a34af4df6) and each of eight amendments to CA28 0018 link to one another in both directions. The numbered amendments run from [CA28 0018-1, adopted in 2009](https://montreal.ca/reglements-municipaux/recherche/60d7c7a2fd65310f9a59a605), to [CA28 0018-8, adopted in 2023](https://montreal.ca/reglements-municipaux/recherche/644fab5b1bdef8daf062f64b). The nine records make up the largest group in which every record can reach every other by following the published links.

Across the snapshot there are eight such groups with two or more records. Their sizes are nine, three and six pairs. There are also 15 pairs linked directly in both directions. Counting mutually linked pairs answers a different question from counting groups of any size connected by paths.

## Why the adoption date matters

The catalogue cannot be read as a chronological history of amendments. Of the 34,992 distinct source–target pairs for which both records are present, 315 point to a later-dated record. In 131 of those cases the target's French title contains *codification*. For example, a [2009 LaSalle zoning amendment](https://montreal.ca/reglements-municipaux/recherche/67c0c0687ff8934a34b42cf8) points to a [consolidation of zoning bylaw 2098](https://montreal.ca/reglements-municipaux/recherche/66c7850a023aafb9a8e77393) whose catalogue adoption date is August 3, 2026. An administrative consolidation can incorporate earlier changes. That association alone does not imply a legal or chronological error.

| Target record’s adoption date compared with source | Distinct pairs |
|---|---:|
| Earlier | 32,143 |
| Same date | 205 |
| Later | 315 |
| At least one date missing | 2,329 |

[The executable analysis](../tools/chronology.py) follows the direction of the published `modifiedBylaws` field, collapses repeated pairs and excludes absent targets. It compares only the recorded adoption dates. It reads neither the coming-into-force dates nor the issue or publication dates of the linked PDFs. The [machine-readable report](../results/chronology.json) lists every later-dated pair and every multi-record strongly connected component, including its members and internal edges. Reproduce the Python results with `python3 tools/chronology.py --check`. These particular comparisons are outside the Lean proof.
