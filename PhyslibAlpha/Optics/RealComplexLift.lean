/-
Copyright (c) 2026 Earth ICT, SPC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Earth ICT, SPC
-/


module



public import Mathlib.Analysis.SpecialFunctions.Sqrt
public import Mathlib.Basic.Complex.Basic
public import Mathlib.Data.Matrix.Mul
public import Mathlib.LinearAlgebra.Matrix.ConjTranspose
public import Mathlib.LinearAlgebra.Matrix.Defs

/-!
# Optics.RealComplexLift
Core algebra for a diagonal real-to-complex unitary lift.

## i. Overview

This module formalizes the diagonal part of a real-to-complex unitary
construction. It keeps the singular-value decomposition as future explicit
input data; it does not assert that an SVD exists or that a physical optical
network realizes the resulting unitary matrix.

## ii. Key results

* A normalized real/imaginary pair defines a unit-modulus complex entry.
* The diagonal matrix formed from such entries is unitary.
* Acting on a real vector, the real part of the diagonal lift is the
  componentwise normalized real action.
* The nonnegative square-root choice supplies the required imaginary part
  whenever the normalized real component lies in the interval [0, 1].

## iii. Table of contents

- A. Scalar unitary completion
- B. Diagonal unitary lift
- C. Real-part recovery
- D. Explicit SVD witness

## iv. References

* EIS-PHOTONIC-LINEAGE-001
* EIS-REAL-COMPLEX-LIFT-001
-/

@[expose] public section

open scoped Matrix

namespace PhyslibAlpha.Optics



/-!
## A. Scalar unitary completion
-/

/-- The complex number with real part r and imaginary part s. -/
def unitaryLiftEntry (r s : ℝ) : ℂ :=
  ⟨r, s⟩

/-- A real/imaginary pair on the unit circle gives a unit-modulus complex
number. The hypothesis is kept explicit so the algebraic core is independent
of the chosen square-root parameterization. -/
lemma unitaryLiftEntry_star_mul_self (r s : ℝ)
    (h : r ^ 2 + s ^ 2 = 1) :
    star (unitaryLiftEntry r s) * unitaryLiftEntry r s = 1 := by
  apply Complex.ext
  · simp [unitaryLiftEntry, Complex.mul_re]
    nlinarith [h]
  · simp [unitaryLiftEntry, Complex.mul_im]
    ring

/-- The squared complex norm of a unitary-lift entry is one. -/
lemma unitaryLiftEntry_normSq (r s : ℝ)
    (h : r ^ 2 + s ^ 2 = 1) :
    Complex.normSq (unitaryLiftEntry r s) = 1 := by
  simp [unitaryLiftEntry, Complex.normSq]
  nlinarith [h]

/-- The nonnegative imaginary component completing r to the unit circle. -/
noncomputable def unitaryLiftImaginaryPart (r : ℝ) : ℝ :=
  Real.sqrt (1 - r ^ 2)

/-- If r is between zero and one, its selected imaginary component completes
it to a unit-modulus complex entry. -/
lemma unitaryLiftImaginaryPart_spec (r : ℝ)
    (hr0 : 0 ≤ r) (hr1 : r ≤ 1) :
    r ^ 2 + unitaryLiftImaginaryPart r ^ 2 = 1 := by
  have hrad : 0 ≤ 1 - r ^ 2 := by nlinarith
  rw [unitaryLiftImaginaryPart, Real.sq_sqrt hrad]
  ring

/-!
## B. Diagonal unitary lift
-/

/-- The diagonal complex matrix whose entries are the specified unit-circle
completions. -/
def diagonalUnitaryLift {ι : Type*} [DecidableEq ι]
    (r s : ι → ℝ) : Matrix ι ι ℂ :=
  Matrix.diagonal (fun i => unitaryLiftEntry (r i) (s i))

/-- A diagonal lift with unit-modulus entries is unitary, in the
conjugate-transpose-times-matrix convention. -/
lemma diagonalUnitaryLift_isUnitary {ι : Type*} [Fintype ι]
    [DecidableEq ι] (r s : ι → ℝ)
    (h : ∀ i, r i ^ 2 + s i ^ 2 = 1) :
    (diagonalUnitaryLift r s)ᴴ * diagonalUnitaryLift r s = 1 := by
  rw [diagonalUnitaryLift, Matrix.diagonal_conjTranspose,
    Matrix.diagonal_mul_diagonal, ← Matrix.diagonal_one]
  ext i j
  by_cases hij : i = j
  · subst j
    rw [Matrix.diagonal_apply_eq, Matrix.diagonal_apply_eq]
    exact unitaryLiftEntry_star_mul_self (r i) (s i) (h i)
  · rw [Matrix.diagonal_apply_ne _ hij, Matrix.diagonal_apply_ne _ hij]

/-- The square-root construction produces a diagonal unitary matrix whenever
each normalized real component lies in [0, 1]. -/
lemma diagonalUnitaryLift_sqrt_isUnitary {ι : Type*} [Fintype ι]
    [DecidableEq ι] (r : ι → ℝ)
    (hr0 : ∀ i, 0 ≤ r i) (hr1 : ∀ i, r i ≤ 1) :
    (diagonalUnitaryLift r (unitaryLiftImaginaryPart ∘ r))ᴴ *
      diagonalUnitaryLift r (unitaryLiftImaginaryPart ∘ r) = 1 := by
  apply diagonalUnitaryLift_isUnitary
  intro i
  exact unitaryLiftImaginaryPart_spec (r i) (hr0 i) (hr1 i)

/-!
## C. Real-part recovery
-/

/-- Multiplication of a diagonal lift by the complex embedding of a real
vector acts componentwise. -/
lemma diagonalUnitaryLift_mulVec_apply {ι : Type*} [Fintype ι]
    [DecidableEq ι] (r s x : ι → ℝ) (i : ι) :
    (diagonalUnitaryLift r s *ᵥ (fun j => (x j : ℂ))) i =
      unitaryLiftEntry (r i) (s i) * (x i : ℂ) := by
  rw [diagonalUnitaryLift, Matrix.mulVec_diagonal]

/-- The real part of the diagonal lift acting on a real vector is the
componentwise action of its real diagonal. -/
lemma diagonalUnitaryLift_mulVec_re {ι : Type*} [Fintype ι]
    [DecidableEq ι] (r s x : ι → ℝ) (i : ι) :
    ((diagonalUnitaryLift r s *ᵥ (fun j => (x j : ℂ))) i).re =
      r i * x i := by
  rw [diagonalUnitaryLift_mulVec_apply]
  simp [unitaryLiftEntry, Complex.mul_re]

/-- Restoring the positive scale recovers the original diagonal real action.
This is the diagonal singular-value case of the real-part recovery identity. -/
lemma scaled_diagonalUnitaryLift_mulVec_re {ι : Type*} [Fintype ι]
    [DecidableEq ι] (σ x : ι → ℝ) (α : ℝ) (hα : α ≠ 0)
    (r s : ι → ℝ) (hr : ∀ i, r i = σ i / α)
    (i : ι) :
    α * ((diagonalUnitaryLift r s *ᵥ
      (fun j => (x j : ℂ))) i).re = σ i * x i := by
  rw [diagonalUnitaryLift_mulVec_re, hr i]
  field_simp

/-!
## D. Explicit SVD witness
-/

/-- Explicit real singular-value-decomposition data for a square matrix.
This structure records an SVD witness supplied by the caller; it does not
assert existence of such a witness. -/
structure RealSVDWitness {ι : Type*} [Fintype ι] [DecidableEq ι]
    (M : Matrix ι ι ℝ) where
  /-- Left orthogonal factor in the real SVD witness. -/
  left : Matrix ι ι ℝ
  /-- Nonnegative diagonal singular-value data. -/
  singularValues : ι → ℝ
  /-- Right orthogonal factor in the real SVD witness. -/
  right : Matrix ι ι ℝ
  left_transpose_mul_left : leftᵀ * left = 1
  left_mul_left_transpose : left * leftᵀ = 1
  right_transpose_mul_right : rightᵀ * right = 1
  right_mul_right_transpose : right * rightᵀ = 1
  singularValues_nonneg : ∀ i, 0 ≤ singularValues i
  reconstruction :
    M = left * Matrix.diagonal singularValues * rightᵀ

end PhyslibAlpha.Optics
