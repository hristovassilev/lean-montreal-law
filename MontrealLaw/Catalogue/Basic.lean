/-! Exact checks over a projection of the municipal registry. Fixed-width hexadecimal
record IDs are represented without loss by natural numbers. Every source list
retains repeated link occurrences if the source contains any. -/

namespace MontrealLaw.Catalogue

abbrev Links := List (Nat × List Nat)

def strictlyAfter (prev : Nat) : List Nat → Bool
  | [] => true
  | x :: rest => decide (prev < x) && strictlyAfter x rest

def increasing : List Nat → Bool
  | [] => true
  | x :: rest => strictlyAfter x rest

structure Audit where
  validPartition : Bool
  rows : Nat
  links : Nat
  unresolved : List (Nat × Nat)
  selfLinks : List Nat
  maxIncoming : Nat
  deriving DecidableEq, Repr

/-- An unresolved pair gives the target ID and the number of references to it. -/
def audit (bucket : Nat) (ids : List Nat) (groups : Links) : Audit :=
  let targets := groups.map Prod.fst
  { validPartition := increasing ids && increasing targets &&
        ids.all (fun id => id % 256 == bucket) &&
        groups.all (fun g => g.1 % 256 == bucket && !g.2.isEmpty)
    rows := ids.length
    links := groups.foldl (fun n g => n + g.2.length) 0
    unresolved := (groups.filter (fun g => !(ids.contains g.1))).map
      (fun g => (g.1, g.2.length))
    selfLinks := groups.flatMap (fun g => g.2.filter (fun src => src == g.1))
    maxIncoming := groups.foldl (fun n g => max n g.2.length) 0 }

structure Total where
  valid : Bool
  rows : Nat
  links : Nat
  absentTargets : Nat
  unresolvedLinks : Nat
  selfLinks : Nat
  maxIncoming : Nat
  deriving DecidableEq, Repr

def total (r : Audit) : Total :=
  ⟨r.validPartition, r.rows, r.links, r.unresolved.length,
    r.unresolved.foldl (fun n p => n + p.2) 0, r.selfLinks.length, r.maxIncoming⟩

def combine (a b : Total) : Total :=
  ⟨a.valid && b.valid, a.rows + b.rows, a.links + b.links,
   a.absentTargets + b.absentTargets, a.unresolvedLinks + b.unresolvedLinks,
   a.selfLinks + b.selfLinks, max a.maxIncoming b.maxIncoming⟩

def aggregate (xs : List Total) : Total :=
  xs.foldl combine ⟨true, 0, 0, 0, 0, 0, 0⟩

end MontrealLaw.Catalogue
