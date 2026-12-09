import Std

/-! Generated from the February 2001 consolidation and the April 2023 Mercier–Hochelaga-Maisonneuve consolidation.
    See notes/traffic.md for source pins, scope and the paragraph findings. -/
namespace MontrealLaw.Traffic


structure AlineaRef where
  sourceArticle : String
  sourceItem : Nat
  targetArticle : String
  targetAlinea : Nat
  targetOpening : String
  targetEnding : String
  deriving DecidableEq

def baseArticles : List (String × Bool) := [
  ("1", false), ("2", false), ("3", false), ("4", false), ("5", false),
  ("6", false), ("7", false), ("8", false), ("9", false), ("10", false),
  ("11", false), ("12", false), ("13", false), ("14", false), ("15", false),
  ("16", false), ("17", false), ("18", false), ("19", false), ("20", false),
  ("21", false), ("22", false), ("23", false), ("24", false), ("25", false),
  ("26", false), ("27", false), ("28", false), ("29", false), ("30", false),
  ("31", false), ("32", false), ("33", false), ("34", false), ("35", false),
  ("36", false), ("37", false), ("38", false), ("39", false), ("40", false),
  ("41", false), ("42", false), ("43", false), ("44", true), ("45", true),
  ("45.1", false), ("46", false), ("47", false), ("48", false), ("49", false),
  ("50", false), ("51", false), ("52", false), ("53", false), ("54", false),
  ("55", false), ("56", false), ("57", false), ("58", false), ("59", false),
  ("60", false), ("61", false), ("62", false), ("63", false), ("64", false),
  ("65", false), ("66", false), ("67", false), ("68", false), ("69", false),
  ("70", false), ("71", false), ("72", false), ("73", false), ("74", false),
  ("75", false), ("76", false), ("77", false), ("78", false), ("79", false),
  ("80", false), ("81", false), ("82", false), ("83", false), ("84", false),
  ("85", false), ("86", false), ("87", false), ("88", false)
]

def baseRefs : List (String × String) := [
  ("3", "72"), ("4", "41"), ("4", "33"), ("23", "22"), ("28", "26"),
  ("30", "3"), ("33", "30"), ("33", "46"), ("33", "55"), ("33", "30"),
  ("34", "30"), ("35", "30"), ("36", "46"), ("36", "51"), ("36", "55"),
  ("37", "39"), ("42", "4"), ("42", "4"), ("43", "42"), ("43", "4"),
  ("47", "46"), ("52", "51"), ("56", "55"), ("58", "58"), ("61", "62"),
  ("61", "63"), ("63", "59"), ("63", "60"), ("65", "63"), ("66", "63"),
  ("67", "63"), ("73", "72"), ("74", "72"), ("75", "72"), ("76", "5"),
  ("76", "24"), ("76", "25"), ("76", "24"), ("77", "13"), ("77", "26"),
  ("78", "7"), ("78", "22"), ("78", "23"), ("78", "24"), ("78", "5"),
  ("78", "12"), ("78", "14"), ("78", "15"), ("78", "16"), ("78", "25"),
  ("78", "26"), ("79", "9"), ("79", "10"), ("79", "11"), ("80", "17"),
  ("80", "18"), ("80", "19"), ("80", "20"), ("80", "21"), ("81", "29"),
  ("82", "46"), ("82", "51"), ("82", "55"), ("83", "30"), ("83", "31"),
  ("83", "37"), ("83", "38"), ("83", "39"), ("83", "40"), ("83", "41"),
  ("83", "43"), ("83", "49"), ("83", "50"), ("83", "53"), ("83", "58"),
  ("83", "59"), ("83", "60"), ("84", "30"), ("85", "30"), ("86", "32"),
  ("87", "48"), ("87", "54"), ("87", "57"), ("88", "64"), ("88", "65"),
  ("88", "66"), ("88", "67"), ("88", "68"), ("88", "69"), ("88", "70"),
  ("88", "71"), ("88", "72"), ("88", "73"), ("88", "74"), ("Annex A", "8")
]

def baseParagraphs : List (String × String × Nat × String) := [
  ("3", "72", 1, "text"), ("23", "22", 1, "text"), ("23", "22", 2, "text"), ("30", "3", 5, "text"), ("30", "3", 6, "text"),
  ("33", "30", 1, "text"), ("33", "30", 1, "text"), ("35", "30", 4, "text"), ("42", "4", 7, "text"), ("42", "4", 7, "text"),
  ("43", "4", 7, "text"), ("73", "72", 1, "text"), ("74", "72", 1, "text"), ("75", "72", 1, "text"), ("75", "72", 2, "text"),
  ("75", "72", 3, "text"), ("75", "72", 4, "text"), ("75", "72", 5, "text"), ("83", "30", 1, "text"), ("83", "30", 2, "text"),
  ("83", "30", 3, "text"), ("83", "30", 5, "text"), ("83", "30", 6, "text"), ("83", "30", 7, "text"), ("83", "30", 8, "text"),
  ("84", "30", 4, "text"), ("85", "30", 9, "text")
]

def baseSkaterRefs : List AlineaRef := [
  ⟨"76", 2, "24", 2, "Les personnes qui circulent en patins à roulettes", "à la circulation des bicyclettes."⟩
]

/-- Article 76, opening, PDF p. 21. Endpoints in dollars. -/
abbrev mhmArticle76Dollars : Nat × Nat := (15, 30)

/-- Article 78, opening, PDF p. 22. Endpoints in dollars. -/
abbrev mhmArticle78Dollars : Nat × Nat := (100, 200)

/-- Article 89, 1, PDF p. 23. Endpoints in dollars. -/
abbrev mhmArticle89FirstDollars : Nat × Nat := (30, 50)

/-- Article 89, 2, PDF p. 23. Endpoints in dollars. -/
abbrev mhmArticle89RepeatDollars : Nat × Nat := (50, 100)

/-- Article 89, 3, PDF p. 23. Endpoints in dollars. -/
abbrev mhmArticle89AdditionalDollars : Nat × Nat := (100, 200)

def mhmArticles : List (String × Bool) := [
  ("1", false), ("2", false), ("3", false), ("4", false), ("5", false),
  ("6", false), ("7", false), ("8", false), ("9", false), ("10", false),
  ("11", false), ("12", false), ("13", false), ("14", false), ("15", false),
  ("16", false), ("17", false), ("18", false), ("19", false), ("20", false),
  ("21", false), ("22", false), ("23", false), ("24", false), ("24.1", false),
  ("25", false), ("26", false), ("27", false), ("28", false), ("29", false),
  ("30", false), ("31", false), ("32", false), ("33", false), ("34", false),
  ("35", false), ("36", false), ("37", false), ("38", false), ("39", false),
  ("40", false), ("40.1", false), ("40.2", false), ("40.3", false), ("40.4", false),
  ("41", false), ("42", false), ("43", false), ("44", true), ("45", true),
  ("45.1", false), ("46", false), ("47", false), ("48", false), ("49", false),
  ("50", false), ("51", false), ("52", false), ("53", false), ("54", false),
  ("55", false), ("56", false), ("57", false), ("58", false), ("59", false),
  ("60", false), ("61", true), ("62", true), ("63", true), ("64", true),
  ("65", true), ("66", true), ("67", true), ("68", true), ("69", true),
  ("70", true), ("71", true), ("72", true), ("73", true), ("74", true),
  ("75", true), ("76", false), ("77", false), ("78", false), ("79", false),
  ("80", false), ("81", false), ("82", false), ("83", false), ("84", false),
  ("85", false), ("85.1", false), ("86", false), ("87", false), ("88", true),
  ("89", false)
]

def mhmRefs : List (String × String) := [
  ("3", "4"), ("4", "41"), ("4", "33"), ("23", "22"), ("28", "26"),
  ("30", "3"), ("33", "30"), ("33", "46"), ("33", "55"), ("33", "30"),
  ("34", "30"), ("35", "30"), ("36", "46"), ("36", "51"), ("36", "55"),
  ("37", "39"), ("40.2", "40.1"), ("40.3", "40.1"), ("40.4", "40.1"), ("40.4", "40.3"),
  ("42", "4"), ("42", "4"), ("43", "42"), ("43", "4"), ("47", "46"),
  ("52", "51"), ("56", "55"), ("58", "58"), ("76", "5"), ("76", "24"),
  ("76", "25"), ("76", "24"), ("77", "13"), ("77", "26"), ("78", "7"),
  ("78", "22"), ("78", "23"), ("78", "24"), ("78", "5"), ("78", "12"),
  ("78", "14"), ("78", "15"), ("78", "16"), ("78", "25"), ("78", "26"),
  ("79", "9"), ("79", "10"), ("79", "11"), ("80", "17"), ("80", "18"),
  ("80", "19"), ("80", "20"), ("80", "21"), ("81", "29"), ("82", "46"),
  ("82", "51"), ("82", "55"), ("83", "30"), ("83", "31"), ("83", "37"),
  ("83", "38"), ("83", "39"), ("83", "40"), ("83", "41"), ("83", "43"),
  ("83", "49"), ("83", "50"), ("83", "53"), ("83", "58"), ("83", "59"),
  ("83", "60"), ("84", "30"), ("85", "30"), ("85.1", "40.1"), ("86", "32"),
  ("87", "48"), ("87", "54"), ("87", "57"), ("89", "24"), ("89", "24.1"),
  ("Annex A", "8")
]

def mhmParagraphs : List (String × String × Nat × String) := [
  ("3", "4", 7, "text"), ("23", "22", 1, "text"), ("23", "22", 2, "text"), ("30", "3", 5, "repealed"), ("30", "3", 6, "text"),
  ("33", "30", 1, "text"), ("33", "30", 1, "text"), ("35", "30", 4, "text"), ("42", "4", 7, "text"), ("42", "4", 7, "text"),
  ("43", "4", 7, "text"), ("83", "30", 1, "text"), ("83", "30", 2, "text"), ("83", "30", 3, "text"), ("83", "30", 5, "text"),
  ("83", "30", 6, "text"), ("83", "30", 7, "text"), ("83", "30", 8, "text"), ("83", "30", 10, "text"), ("84", "30", 4, "text"),
  ("85", "30", 9, "text")
]

def mhmSkaterRefs : List AlineaRef := [
  ⟨"76", 2, "24", 2, "Malgré l’alinéa précédent, il est permis de circuler", "pied sur un sentier polyvalent."⟩
]

def badArticleRefs (a : List (String × Bool)) (r : List (String × String)) :=
  r.filter (fun edge => !a.contains (edge.2, false))
def badParagraphRefs (r : List (String × String × Nat × String)) :=
  r.filter (fun x => x.2.2.2 != "text")
set_option maxRecDepth 12000
set_option maxHeartbeats 5000000

theorem distinct_article_ids :
    (baseArticles.map Prod.fst).Nodup ∧ (mhmArticles.map Prod.fst).Nodup := by decide
theorem heading_counts : baseArticles.length = 89 ∧ mhmArticles.length = 96 := by decide
theorem no_broken_article_links :
    badArticleRefs baseArticles baseRefs = [] ∧ badArticleRefs mhmArticles mhmRefs = [] := by decide
theorem broken_numbered_paragraph_links :
    badParagraphRefs baseParagraphs = [] ∧
    badParagraphRefs mhmParagraphs = [("30", "3", 5, "repealed")] := by decide
theorem same_towing_article_different_status :
    ("69", false) ∈ baseArticles ∧ ("69", true) ∈ mhmArticles := by decide
/-- The same penalty cites the second alinéa in each edition. The source text at that
    location has changed. Only the extracted words are compared here. -/
theorem skating_reference_kept_while_destination_changed :
    baseSkaterRefs = [⟨"76", 2, "24", 2, "Les personnes qui circulent en patins à roulettes",
      "à la circulation des bicyclettes."⟩] ∧
    mhmSkaterRefs = [⟨"76", 2, "24", 2, "Malgré l’alinéa précédent, il est permis de circuler",
      "pied sur un sentier polyvalent."⟩] := by decide

theorem new_penalty_points_to_new_skating_rule :
    ("76", "24") ∈ baseRefs ∧ ("76", "24") ∈ mhmRefs ∧
    ("89", "24.1") ∈ mhmRefs ∧ ("24.1", false) ∈ mhmArticles := by decide

end MontrealLaw.Traffic
