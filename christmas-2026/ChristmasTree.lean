/-
The Christmas tree in the shell step

Jeromie Beasley

*AI-assisted.*

The shell step at wall n, s(n) = (2n-1)/(n^2+(n-1)^2), and the velocity-style
composition a ⊕ b = (a+b)/(1+ab) are from Jeromie Beasley's votkp-lean
repository (VOTKP/Smith.lean). The fact that the first n odd numbers add to n^2,
and the triples (2n, n^2-1, n^2+1), are classical.

Core Lean 4 only (no Mathlib). Everything stated "for all n" below is proved for
all n. The statements about the number 12 (rows, fold, the triple 24, 143, 145)
are single cases.
-/

namespace ChristmasTree

/-- Shell step at wall `n`. -/
def s (n : Nat) : Rat := (2 * (n : Rat) - 1) / ((n : Rat)^2 + ((n : Rat) - 1)^2)

/-- Composition of two steps. -/
def comp (a b : Rat) : Rat := (a + b) / (1 + a * b)

/-- `1 + 3 + ... + (2n-1)`: the first `n` rows of the tree. -/
def rowSum : Nat → Nat
  | 0 => 0
  | n + 1 => rowSum n + (2 * (n + 1) - 1)

/-- The steps `s 2, ..., s n` composed in order, starting from 0. -/
def peel : Nat → Rat
  | 0 => 0
  | 1 => 0
  | n + 2 => comp (peel (n + 1)) (s (n + 2))

/-! ## 1. Rows -/

theorem rows_sum (n : Nat) : rowSum n = n^2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    have h : (k + 1)^2 = k^2 + (2 * (k + 1) - 1) := by
      have e : 2 * (k + 1) - 1 = 2 * k + 1 := by omega
      rw [e, Nat.pow_two, Nat.pow_two, Nat.add_mul, Nat.mul_add]
      omega
    rw [rowSum, ih, h]

theorem rows_twelve : rowSum 12 = 144 := by decide

/-! ## 2. The star -/

theorem star_step : s 1 = 1 := by
  unfold s
  grind

theorem star_absorbs (b : Rat) (h : 1 + b ≠ 0) : comp 1 b = 1 := by
  unfold comp
  grind

/-! ## 3. The telescoping step -/

/-- A square of a rational, plus one, is never zero. -/
theorem sq_add_one_ne_zero (x : Rat) : x^2 + 1 ≠ 0 := by
  have h : 0 ≤ x^2 := by
    rw [Rat.pow_succ, Rat.pow_succ, Rat.pow_zero, Rat.one_mul]
    rcases Rat.le_total (a := 0) (b := x) with hx | hx
    · exact Rat.mul_nonneg hx hx
    · have hn : 0 ≤ -x := by grind
      have := Rat.mul_nonneg hn hn
      grind
  grind

/-- Composition of two fractions, cleared into one fraction. -/
theorem comp_div (p q r t : Rat) (hq : q ≠ 0) (ht : t ≠ 0) (h : q * t + p * r ≠ 0) :
    comp (p / q) (r / t) = (p * t + r * q) / (q * t + p * r) := by
  have hqt : q * t ≠ 0 := by
    intro e
    rcases Rat.mul_eq_zero.mp e with e | e
    · exact hq e
    · exact ht e
  have ea : p / q + r / t = (p * t + r * q) / (q * t) := by grind
  have eb : 1 + p / q * (r / t) = (q * t + p * r) / (q * t) := by grind
  unfold comp
  rw [ea, eb]
  grind

/-- Two fractions with nonzero denominators agree when the cross products do. -/
theorem div_eq_of_cross (a b c d : Rat) (hb : b ≠ 0) (hd : d ≠ 0) (h : a * d = c * b) :
    a / b = c / d := by
  grind

/-- The same step with a rational variable `x` for the wall. `x = 1` is left out
because there `1 + a*b = 0`. -/
theorem telescope_rat (x : Rat) (hx : x - 1 ≠ 0) :
    comp (((x - 1)^2 - 1) / ((x - 1)^2 + 1)) ((2 * x - 1) / (x^2 + (x - 1)^2))
      = (x^2 - 1) / (x^2 + 1) := by
  have h1 : (x - 1)^2 + 1 ≠ 0 := sq_add_one_ne_zero (x - 1)
  have h2 : x^2 + 1 ≠ 0 := sq_add_one_ne_zero x
  have h3 : x^2 + (x - 1)^2 ≠ 0 := by
    have := sq_add_one_ne_zero (2 * x - 1)
    grind
  have den : ((x - 1)^2 + 1) * (x^2 + (x - 1)^2) + ((x - 1)^2 - 1) * (2 * x - 1)
      = (2 * (x - 1)^2) * (x^2 + 1) := by grind
  have num : ((x - 1)^2 - 1) * (x^2 + (x - 1)^2) + (2 * x - 1) * ((x - 1)^2 + 1)
      = (2 * (x - 1)^2) * (x^2 - 1) := by grind
  have hk : 2 * (x - 1)^2 ≠ 0 := by
    intro h
    have e : (x - 1) * (x - 1) = 0 := by grind
    rcases Rat.mul_eq_zero.mp e with e | e <;> exact hx e
  have hN : (2 * (x - 1)^2) * (x^2 + 1) ≠ 0 := by
    intro h
    rcases Rat.mul_eq_zero.mp h with h | h
    · exact hk h
    · exact h2 h
  rw [comp_div _ _ _ _ h1 h3 (by rw [den]; exact hN), num, den]
  apply div_eq_of_cross _ _ _ _ hN h2
  grind

/-- The telescoping step at every wall `n ≥ 2`. -/
theorem telescope (n : Nat) (hn : 2 ≤ n) :
    comp ((((n : Rat) - 1)^2 - 1) / (((n : Rat) - 1)^2 + 1)) (s n)
      = ((n : Rat)^2 - 1) / ((n : Rat)^2 + 1) := by
  have hx : (n : Rat) - 1 ≠ 0 := by
    intro h
    have : (n : Rat) = ((1 : Nat) : Rat) := by grind
    have : n = 1 := Rat.natCast_inj.mp this
    omega
  exact telescope_rat (n : Rat) hx

/-- The whole peel in closed form, for every `n ≥ 1`. -/
theorem peel_closed (n : Nat) (hn : 1 ≤ n) :
    peel n = ((n : Rat)^2 - 1) / ((n : Rat)^2 + 1) := by
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      show (0 : Rat) = _
      grind
    | succ j =>
      have ht := telescope (j + 2) (by omega)
      have e : ((j + 2 : Nat) : Rat) - 1 = ((j + 1 : Nat) : Rat) := by
        rw [Rat.natCast_add, Rat.natCast_add]
        grind
      rw [e, ← ih (by omega)] at ht
      exact ht

/-! ## 4. The fold -/

/-- The steps `s 2` through `s 12`, composed in order, give `143/145`. -/
theorem fold_twelve :
    [3, 4, 5, 6, 7, 8, 9, 10, 11, 12].foldl (fun a n => comp a (s n)) (s 2) = 143 / 145 := by
  decide +kernel

/-- The same number read off the closed form. -/
theorem peel_twelve : peel 12 = 143 / 145 := by
  rw [peel_closed 12 (by omega)]
  grind

/-! ## 5. The triple -/

theorem triple (n : Int) : (2 * n)^2 + (n^2 - 1)^2 = (n^2 + 1)^2 := by
  grind

theorem triple_twelve : (24 : Int)^2 + 143^2 = 145^2 := by decide

/-! ## 6. A false control -/

theorem false_control : (24 : Int)^2 + 143^2 ≠ 144^2 := by decide

end ChristmasTree

#print axioms ChristmasTree.rows_sum
#print axioms ChristmasTree.rows_twelve
#print axioms ChristmasTree.star_step
#print axioms ChristmasTree.star_absorbs
#print axioms ChristmasTree.sq_add_one_ne_zero
#print axioms ChristmasTree.comp_div
#print axioms ChristmasTree.div_eq_of_cross
#print axioms ChristmasTree.telescope_rat
#print axioms ChristmasTree.telescope
#print axioms ChristmasTree.peel_closed
#print axioms ChristmasTree.fold_twelve
#print axioms ChristmasTree.peel_twelve
#print axioms ChristmasTree.triple
#print axioms ChristmasTree.triple_twelve
#print axioms ChristmasTree.false_control
