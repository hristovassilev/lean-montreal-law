"""Exercise traffic extraction at missing endpoints, headings with decimals and alinéas."""
import unittest
from unittest.mock import patch

import traffic


class TrafficEdgeTests(unittest.TestCase):
    def setUp(self):
        self.parts = {
            "24": [(4, "Première règle."), (5, "Cet exemple décrit la seconde règle.")],
            "45.1": [(8, "Abrogé.")],
            "45.10": [(8, "Abrogé.")],
            "45.2": [(8, "Abrogé.")],
            "63": [(9, "Voir les articles 45 à 46.")],
            "76": [(20, "2° un piéton qui contrevient au premier alinéa de l’article 24 et une"),
                   (21, "personne en patins à roulettes qui contrevient au deuxième alinéa de cet article;")],
        }
        self.heads = {key: (lines[0][0], "repealed" if lines[0][1]=="Abrogé." else "text")
                      for key, lines in sorted(self.parts.items(), key=lambda item: traffic.article_key(item[0]))}

    def test_missing_range_endpoints_survive_and_decimal_repeals_sort(self):
        with patch.object(traffic, "get_articles", return_value=(self.heads, self.parts, 26)):
            data = traffic.extract(None, "test")
        stats = traffic.counts(*data)
        targets = [row[3] for row in data[1] if row[1] == "63"]
        self.assertEqual(targets, ["45", "45.1", "45.2", "45.10", "46"])
        self.assertEqual([row[3] for row in stats["missing_article_targets"] if row[1] == "63"],
                         ["45", "46"])
        self.assertEqual(stats["repealed_articles"], ["45.1", "45.2", "45.10"])

    def test_skater_citation_records_ordinal_and_actual_target_text(self):
        self.assertEqual(traffic.skating_alinea("test", self.parts),
                         ("test", "76", 2, 21, "24", 2, 5, "Cet exemple décrit la seconde règle.",
                          "exemple décrit la seconde règle."))

    def test_unknown_target_layout_requires_inspection(self):
        self.parts["24"].append((5, "Troisième règle."))
        with self.assertRaisesRegex(ValueError, "paragraphs"):
            traffic.skating_alinea("test", self.parts)

    def test_ordinal_change_requires_inspection(self):
        page, line = self.parts["76"][1]
        self.parts["76"][1] = (page, line.replace("deuxième", "troisième"))
        with self.assertRaisesRegex(ValueError, "citation"):
            traffic.skating_alinea("test", self.parts)


if __name__ == "__main__":
    unittest.main()
