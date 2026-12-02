/- 
Copyright (c) 2026 Earth ICT, SPC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Earth ICT, SPC
-/
module
public import Mathlib.Analysis.InnerProductSpace.Basic
public import Mathlib.Analysis.Complex.Norm
public import Mathlib.Basic.Complex.Basic

/-!
# Optics.Interference
Basic identities for the interference of two complex optical field amplitudes.

## i. Overview

This module formalizes identities for complex field amplitudes. It is independent
of any particular waveguide, coupler, modulator, detector, or fabrication process.

## ii. Key results

* The squared norm of a sum of two complex fields separates into the two
  individual squared norms and their real interference cross-term.
* The cross-term is symmetric in its field arguments.
* The magnitude of the cross-term is bounded by the product of the field norms.

## iii. Table of contents

- A. The optical cross-term
- B. Interference identities

## iv. References

* None. The results are elementary identities over the complex numbers.
-/

@[expose] public section

namespace PhyslibAlpha.Optics

/-!
## A. The optical cross-term
-/

/-- The real cross-term between two complex field amplitudes, given by the
real part of the first field multiplied by the conjugate of the second. -/
noncomputable def opticalCrossTerm (a b : ℂ) : ℝ :=
  (a * star b).re

/-!
## B. Interference identities
-/

/-- The squared norm of a superposition of two complex fields is the sum of
their individual squared norms and twice their real interference cross-term. -/
lemma normSq_add_eq_normSq_add_normSq_add_two_mul_crossTerm
    (a b : ℂ) :
    Complex.normSq (a + b) =
      Complex.normSq a + Complex.normSq b +
        2 * opticalCrossTerm a b := by
  rw [Complex.normSq_add]
  rfl

/-- The optical cross-term is symmetric in its two field amplitudes. -/
lemma opticalCrossTerm_comm (a b : ℂ) :
    opticalCrossTerm a b = opticalCrossTerm b a := by
  simp [opticalCrossTerm, Complex.mul_re]
  ring

/-- The magnitude of the optical cross-term is bounded by the product
of the norms of its field amplitudes. -/
lemma abs_opticalCrossTerm_le_norm_mul_norm (a b : ℂ) :
    |opticalCrossTerm a b| ≤ ‖a‖ * ‖b‖ := by
  calc
    |opticalCrossTerm a b| = |(a * star b).re| := rfl
    _ ≤ ‖a * star b‖ := Complex.abs_re_le_norm _
    _ = ‖a‖ * ‖b‖ := by simp

end PhyslibAlpha.Optics
