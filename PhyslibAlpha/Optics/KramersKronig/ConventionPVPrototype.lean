/-
Copyright (c) 2026 Earth ICT, SPC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Earth ICT, SPC
-/

import Mathlib.Analysis.Distribution.SchwartzSpace.Fourier

/-!
# EIS Kramers–Kronig: convention and principal-value prototype

This is a deliberately small G1.1 interface prototype, not a Kramers–Kronig theorem.

The EIS angular-frequency convention is f̂(ω) = ∫ f(t) exp(i ω t) dt.
Mathlib's real Fourier transform uses exp(-2π i ξ t). The adapter evaluates
Mathlib's transform at ξ = -ω / (2π), keeping the conversion explicit.

The symmetric principal-value interface uses a punctured, symmetric truncation
around zero. The cutoff radius is fixed to one here only to keep the prototype
minimal; a production definition must separately handle tails and arbitrary
pole locations.

No existence theorem for a nonzero singular integrand is claimed here.
-/

noncomputable section

open MeasureTheory
open scoped FourierTransform SchwartzMap

namespace EIS.KramersKronig

/-- EIS angular-frequency Fourier transform, expressed through Mathlib's
    2π-normalized, negative-sign Fourier convention. -/
def angularFourier (f : 𝓢(ℝ, ℂ)) (ω : ℝ) : ℂ :=
  𝓕 f (-ω / (2 * Real.pi))

/-- Symmetric punctured truncation on (-1, 1) around the singularity at zero.
    The two sides are kept as separate integrals so the symmetric limiting
    operation is explicit. -/
def symmetricTruncation (f : ℝ → ℂ) (ε : ℝ) : ℂ :=
  (∫ x in Set.Ioc (-1) (-ε), f x) +
    (∫ x in Set.Ioc ε 1, f x)

/-- The symmetric Cauchy principal value exists with value L when the
    symmetric truncations converge to L as positive ε tends to zero. -/
def HasSymmetricPV (f : ℝ → ℂ) (L : ℂ) : Prop :=
  Filter.Tendsto (symmetricTruncation f)
    (nhdsWithin 0 (Set.Ioi 0)) (nhds L)

/-- The zero integrand has symmetric principal value zero. This checks the
    basic interface without making any claim about singular kernels. -/
theorem zero_hasSymmetricPV : HasSymmetricPV (fun _ : ℝ => 0) 0 := by
  unfold HasSymmetricPV symmetricTruncation
  simp

end EIS.KramersKronig
