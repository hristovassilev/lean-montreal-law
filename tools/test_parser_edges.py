"""Boundary cases for the housing, drinking-water and Charter transcription tools."""
import hashlib
import importlib.util
import io
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock
import zipfile

from articles import article_range_targets, relative_target
from bylaw_inventory import printed_instrument, printed_repeal_scope
import charter

spec = importlib.util.spec_from_file_location(
    "charter_links_parser_tests", Path(__file__).with_name("charter-links.py")
)
charter_links = importlib.util.module_from_spec(spec)
spec.loader.exec_module(charter_links)


class ArticleTargetTests(unittest.TestCase):
    def test_relative_boundaries_remain_unresolved(self):
        ids = ["1", "1.1", "2"]
        self.assertEqual(relative_target(ids, "1", "précédent"), "")
        self.assertEqual(relative_target(ids, "2", "suivant"), "")
        self.assertEqual(relative_target(ids, "1.1", "présent"), "1.1")
        self.assertEqual(relative_target(ids, "1", "suivant"), "1.1")
        self.assertEqual(relative_target(ids, "2", "précédent"), "1.1")

    def test_ranges_include_printed_insertions_and_keep_missing_endpoints(self):
        ids = ["1", "2", "2.1", "2.10", "3"]
        self.assertEqual(article_range_targets(ids, "2", "3"), ids[1:])
        self.assertEqual(article_range_targets(ids, "1.1", "2.1"), ["1.1", "2", "2.1"])
        self.assertEqual(article_range_targets(ids, "2", "2.9"), ["2", "2.1", "2.9"])
        self.assertEqual(article_range_targets(ids, "1.1", "2.9"), ["1.1", "2", "2.1", "2.9"])
        self.assertEqual(article_range_targets(ids, "4", "4"), ["4"])

    def test_reversed_range_fails_explicitly(self):
        with self.assertRaisesRegex(ValueError, "Reversed article range"):
            article_range_targets(["1", "2", "2.10"], "2.10", "2.1")


class BylawNumberTests(unittest.TestCase):
    def test_repeal_scope_comes_from_the_object_not_a_term_in_the_title(self):
        self.assertEqual(printed_repeal_scope("le règlement no 416 concernant l’article 4"), "whole")
        self.assertEqual(printed_repeal_scope("les articles 25 et 26 du Règlement no 944"), "provisions")
        with self.assertRaisesRegex(ValueError, "Unrecognized repeal wording"):
            printed_repeal_scope("sous réserve de l’article 4, certaines dispositions")

    def test_selects_the_governing_instrument(self):
        self.assertEqual(printed_instrument("article 175 du Règlement no 1175"), "1175")
        self.assertEqual(printed_instrument("Règlement no 175.2"), "175.2")
        self.assertEqual(printed_instrument("Règlement no 175-4"), "175-4")
        self.assertEqual(printed_instrument("Règlement no 175; annexe"), "175")
        self.assertEqual(printed_instrument("article 90 (R.R.V.M., chapitre C-1.1)."), "C-1.1")
        self.assertIsNone(printed_instrument("articles 1175 et 175"))


class CharterPinTests(unittest.TestCase):
    def test_visible_language_and_chapter_must_match_href(self):
        fr = 'www.legisquebec.gouv.qc.ca/fr/showDoc/cs/C-24.1?&digest='
        self.assertEqual(charter_links.citation_chapter('fr', 'chapitre C‐24.1', fr), 'C-24.1')
        with self.assertRaisesRegex(ValueError, 'Visible citation'):
            charter_links.citation_chapter('fr', 'chapitre C-24.2', fr)
        with self.assertRaisesRegex(ValueError, 'Unrecognized en chapter href'):
            charter_links.citation_chapter('en', 'chapter C-24.1', fr)

    def test_chapter_heading_omitted_from_typographic_extraction(self):
        fixture = io.BytesIO()
        with zipfile.ZipFile(fixture, 'w') as z:
            z.writestr('OPF/content.opf', '''<package xmlns="http://www.idpf.org/2007/opf"
                xmlns:d="http://purl.org/dc/elements/1.1/"><metadata><d:language>en</d:language></metadata>
                <manifest><item id="cover" href="cover.xhtml"/><item id="c1" href="page1.xhtml"/></manifest>
                <spine><itemref idref="cover"/><itemref idref="c1"/></spine></package>''')
            z.writestr('OPF/toc.ncx', '''<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/"><navMap>
                <navPoint><navLabel><text>CHAPTER I</text></navLabel>
                <content src="page1.xhtml"/></navPoint></navMap></ncx>''')
            z.writestr('OPF/page1.xhtml', '''<body xmlns="http://www.w3.org/1999/xhtml">
                <div id="se:1"><p><span style="margin-right: 4mm">1.</span> First.</p></div>
                <div id="se:2"><p><span>2.</span> Second.</p></div></body>''')
        with self.assertRaisesRegex(ValueError, 'Tagged and printed sections disagree'):
            charter.read_epub(fixture, 'en')

    def test_either_changed_input_stops_before_extraction_or_output(self):
        for lang in ("fr", "en"):
            for flag in ([], ["--check"]):
                with self.subTest(lang=lang, flag=flag), tempfile.TemporaryDirectory() as folder:
                    root = Path(folder)
                    paths = {l: root / (l + ".epub") for l in ("fr", "en")}
                    hashes = {l: hashlib.sha256(l.encode()).hexdigest() for l in paths}
                    for l, path in paths.items():
                        path.write_bytes(b"changed" if l == lang else l.encode())
                    output = root / "data" / "charter-links.csv"
                    output.parent.mkdir()
                    output.write_bytes(b"existing output")
                    args = ["charter-links", str(paths["fr"]), str(paths["en"])] + flag
                    with mock.patch.dict(charter.EPUB_SHA256, hashes), \
                         mock.patch.object(charter_links, "extract") as extract, \
                         mock.patch.object(charter_links, "ROOT", root), \
                         mock.patch.object(sys, "argv", args):
                        with self.assertRaisesRegex(SystemExit, lang + " edition hash differs"):
                            charter_links.main()
                        extract.assert_not_called()
                    self.assertEqual(output.read_bytes(), b"existing output")
                    self.assertEqual(set(root.rglob("*")), set(paths.values()) | {output.parent, output})

    def test_extractor_receives_the_verified_bytes(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "fr.epub"
            path.write_bytes(b"verified bytes")
            expected = hashlib.sha256(path.read_bytes()).hexdigest()
            with mock.patch.dict(charter.EPUB_SHA256, {"fr": expected}):
                snapshot, digest = charter.pinned_epub(path, "fr")
            path.write_bytes(b"replacement input")
            self.assertEqual(snapshot.read(), b"verified bytes")
            self.assertEqual(digest, expected)


if __name__ == "__main__":
    unittest.main()
