import Std

/-! Generated from the pinned 13-023 consolidation. See notes/bylaw-inventory.md. -/
namespace MontrealLaw.BylawInventory

def waterArticles : List String := [
  "1", "2", "3", "4", "5",
  "6", "7", "8", "9", "10",
  "11", "12", "13", "14", "15",
  "16", "17", "18", "19", "20",
  "21", "22", "23", "24", "24.1",
  "24.2", "25", "26", "27", "28",
  "29", "30"
]
def waterRepealedHeadings : List String := [

]
def waterReferences : List (String × String) := [
  ("3", "16"), ("9", "27"), ("11", "8"), ("11", "9"), ("20", "19"),
  ("24", "23"), ("24.1", "23"), ("27", "27")
]
/-- Article 30's enumerated instruments. The flag is true for whole-instrument repeals. -/
def waterRepeals : List (String × Bool) := [
  ("C-1.1", false), ("1031", false), ("416", true), ("2059", false), ("835", true),
  ("175", false), ("944", false), ("2084", true), ("1120", false)
]

theorem water_heading_count : waterArticles.length = 32 := by decide
theorem water_unique_headings : waterArticles.Nodup := by decide
theorem water_reference_count : waterReferences.length = 8 := by decide
theorem water_missing_targets :
    waterReferences.filter (fun e => !waterArticles.contains e.2) = [] := by decide
/-- None of the 32 printed headings carries a repeal marker in this edition. -/
theorem water_no_repealed_headings : waterRepealedHeadings = [] := by decide
/-- This follows directly from the empty repeal-marker inventory above. -/
theorem water_repealed_targets :
    waterReferences.filter (fun e => waterRepealedHeadings.contains e.2) = [] := by
  simp [water_no_repealed_headings]
theorem nine_named_instruments : waterRepeals.length = 9 := by decide
theorem three_whole_repeals : (waterRepeals.filter (fun p => p.2)).map Prod.fst =
    ["416","835","2084"] := by decide

end MontrealLaw.BylawInventory
