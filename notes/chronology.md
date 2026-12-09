# When catalogue links run both ways

In L’Île-Bizard–Sainte-Geneviève, one traffic and parking [consolidation](https://montreal.ca/reglements-municipaux/recherche/676460fe7ff8934a34af4df6) and each of eight amendments to CA28 0018 link to one another in both directions. The numbered amendments run from [CA28 0018-1, adopted in 2009](https://montreal.ca/reglements-municipaux/recherche/60d7c7a2fd65310f9a59a605), to [CA28 0018-8, adopted in 2023](https://montreal.ca/reglements-municipaux/recherche/644fab5b1bdef8daf062f64b). The nine records make up the largest group in which every record can reach every other by following the published links.

Across the snapshot there are eight such groups with two or more records. Their sizes are nine, three and six pairs. There are also 15 pairs linked directly in both directions. A reciprocal catalogue link can connect an amendment and its consolidation without imposing any duty on a resident. Counting mutually linked pairs answers a different question from counting groups of any size connected by paths.

## Why the adoption date matters

Of the 34,992 distinct links between records in the export, **315** point to targets with later recorded adoption dates. That raw count includes implausible years. **282** remain when links touching a record with an adoption year before 1800 are set aside. The 1800 cutoff is a data-quality screen. It does not certify the dates that survive or supply missing years.

| Target adoption date compared with source | As published | Set aside for a pre-1800 year at either end | Remaining |
| --- | ---: | ---: | ---: |
| Earlier | 32,143 | 22 | 32,121 |
| Same date | 205 | 0 | 205 |
| Later | 315 | 33 | 282 |
| At least one date missing | 2,329 | 0 | 2,329 |
| **Total** | **34,992** | **55** | **34,937** |

Sixteen records have a pre-1800 adoption date. One explains 29 of the 33 affected later-date links. The [record for CA28 0023-32](https://montreal.ca/reglements-municipaux/recherche/60d7f15cfd65315c035a6534) lists adoption on `0202-09-01` and commencement on `2020-12-17`. The [borough council minutes, p. 19](https://ville.montreal.qc.ca/documents/Adi_Public/CA_Ibs/CA_Ibs_PV_ORDI_2020-09-01_19h30_FR.pdf#page=19) record its adoption on **September 1, 2020**. Compared with that documented date, 28 of the 29 targets are earlier and one has the same date. The downloadable report preserves the CSV values.

Even after screening, 131 later targets contain *codification* in their French titles. A [2009 LaSalle zoning amendment](https://montreal.ca/reglements-municipaux/recherche/67c0c0687ff8934a34b42cf8) points to a [consolidation of zoning bylaw 2098](https://montreal.ca/reglements-municipaux/recherche/66c7850a023aafb9a8e77393) whose recorded adoption date is August 3, 2026. An administrative consolidation can incorporate earlier changes. A link to a later record therefore warrants examining the records’ roles before drawing a conclusion about the law.

[The executable analysis](../tools/chronology.py) follows the direction of the published `modifiedBylaws` field, counts each pair once and excludes absent targets. Both comparisons use the recorded adoption dates. A blank date stays missing. Coming-into-force and publication dates are not substitutes for adoption. The [machine-readable report](../results/chronology.json) lists every raw later-date pair, the 16 flagged records under `adoption_date_sensitivity`, and the members and edges of each multi-record strongly connected component. Run `python3 tools/chronology.py --check` to reproduce the report. These date and graph comparisons were performed in Python.
