# We wish you a mathematical Christmas

Jeromie Beasley · 24 December 2026

*AI-assisted. The ideas and research direction are the author's; AI tools were used for computation, coding and drafting.*

![The 144 lights of the tree closing the 24, 143, 145 triangle](christmas-tree.jpg)

A 3D Christmas scene in which every object is drawn from an equation in one of the papers. Open
[`index.html`](index.html) in a browser, press **Play the miracle**, or add a song and the rows of
the tree follow it.

## The tree in the shell step

The shell step across wall n, from *VOTKP*, is (2n − 1) / (n² + (n − 1)²), and steps combine like
velocities: a ⊕ b = (a + b) / (1 + ab).

- The top numbers are 1, 3, 5, …, 23: twelve rows of a tree, 144 lights.
- The steps from wall 2 to wall 12 combine to 143/145.
- 24² + 143² = 145².
- At n = 1 the formula gives 1, and 1 ⊕ b = 1. That is the star.
- The step at wall n is tanh(ln(n/(n − 1))), so each row is a musical interval: octave, fifth, fourth, …

This holds for any number of rows N: N² lights, the combined step (N² − 1)/(N² + 1), and the
triangle 2N, N² − 1, N² + 1. Twelve rows is the choice that gives 24. The odd-number sum and that
family of triangles are classical. The shell step is only the shell part of a peel, not the whole
step of a real atom, and its theorem in `votkp-lean` starts at wall 2, so the star is the formula
carried up one more row.

## The other objects

| Object | Equation | Proofs |
|---|---|---|
| Ribbon | figure-eight knot, equal to its mirror image | [count-me-as-one-lean](https://github.com/dicipler-pixel/count-me-as-one-lean) |
| Ornaments | shape sphere, Gram spectrum {cos² ϑ, 1} | [three-body-lean](https://github.com/dicipler-pixel/three-body-lean) |
| Candles | 4(1 − cos x) + 4(1 + cos x) = 8 | [nonnormality-connection-energy-lean](https://github.com/dicipler-pixel/nonnormality-connection-energy-lean) (general budget; the cosine form is the paper's ring) |
| Presents | h₁(12) = 12/3 = 4 | [coboundary-k3-lean](https://github.com/dicipler-pixel/coboundary-k3-lean), `h1_eq_all` |
| Snow | I₂(6), the dihedral group of order 12 | [coxeter-rank2-lean](https://github.com/dicipler-pixel/coxeter-rank2-lean) |
| Aurora | \|Ω\| ≤ 2√det g | [iqgt-grassmannian-lean](https://github.com/dicipler-pixel/iqgt-grassmannian-lean), `metric_control` |

## Check it

```
python3 christmas_checks.py
lean ChristmasTree.lean
```

`christmas_checks.py` needs only Python 3. It checks the tree for every size up to 300 rows, and
computes the Alexander polynomial of the ribbon curve used on the page (values 5, 1, 1 at −1, 2, 3,
as for the figure-eight knot). `ChristmasTree.lean` was checked with Lean 4.34.1, core only, no
`sorry`; the general statements are proved for every number of rows.
