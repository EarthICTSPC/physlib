# EIS-PHYS-KKR-FOUNDATION-001 — G1 Mathlib 4.36.0 Capability Audit

**Status:** Bounded source/API audit completed; not a Lean implementation and not a typecheck result.
**Audited pin:** Lean `leanprover/lean4:v4.36.0`; Mathlib `v4.36.0`.
**Target branch:** `research/eis-phys-kkr-foundation-001`.
**Scope:** Relevant Fourier, complex-analysis, improper-integral, and distribution modules inspected at the exact Mathlib tag. Repository search was used as a discovery aid; absence claims below are deliberately limited to the inspected/searchable scope.

## 1. Executive result

Mathlib v4.36.0 supplies substantial reusable foundations for:

1. Fourier transforms of Schwartz functions, including inversion and Plancherel;
2. the Fourier transform on (L^2);
3. Fourier transforms of tempered distributions and Fourier multipliers;
4. complex differentiability/analyticity and Cauchy contour-integral theorems;
5. ordinary improper-integral convergence arguments.

The bounded audit did **not** locate a ready-to-use real-line Hilbert-transform operator, a Cauchy-principal-value integral API for the KKR singular kernel, or a general Sokhotski–Plemelj boundary-value theorem in the inspected Mathlib v4.36.0 paths/search results. The undergrad topic index lists “Cauchy principal values” with an empty declaration entry; this is supporting evidence of a documented gap, not proof that no indirect construction is possible.

**G1 disposition:** PARTIAL PASS for reusable Fourier and complex-analysis prerequisites; BLOCKED for directly reusing a Hilbert-transform/PV/boundary-value KKR theorem. EIS should not write the KKR theorem as if those analytic steps were already supplied.

## 2. Exact pinned modules inspected

| Mathlib v4.36.0 path | Blob SHA | Relevant capability | G1 assessment |
|---|---|---|---|
| `Mathlib/Analysis/Distribution/SchwartzSpace/Fourier.lean` | `0f6a2d48712d42fe715df32aa67c32748f919777` | Fourier transform on Schwartz functions as continuous linear map/equivalence; inversion pair; derivative identities; Plancherel-related declarations | Reuse |
| `Mathlib/Analysis/Fourier/LpSpace.lean` | `3cc1b124a807f1b295579f57c6379a697c995504` | (L^2) Fourier transform as linear isometry equivalence; agreement results between Schwartz, (L^2), and tempered-distribution transforms | Reuse |
| `Mathlib/Analysis/Distribution/FourierMultiplier.lean` | `7afdd1c2b0348aa306e4f50d4c48e05b4b5ee5e6` (discovery result; verify tag blob before importing) | Fourier multiplier continuous linear map on tempered distributions | Reuse for distributional multiplier work; not a Hilbert-transform theorem |
| `Mathlib/Analysis/Complex/CauchyIntegral.lean` | `744f5b83b0cc14903679db6666df1e3e9d9d631a` | Cauchy–Goursat contour-integral results, Cauchy integral formula, analyticity consequences | Reuse as contour foundation |
| `Mathlib/Analysis/Complex/UpperHalfPlane/Manifold.lean` | `6a5c38eb9f54fe48eaff4b92b1cabb2efc7cd350` | Analytic manifold structure and analyticity facts on the upper half-plane | Reuse for domain/analyticity setup; not boundary-value convergence |
| `Mathlib/MeasureTheory/Integral/IntegralEqImproper.lean` | `a40e25ccf08b49ed3742cc2766b51cbe5f51f124` | Converts between integrals and limits of ordinary improper integrals under integrability hypotheses | Reuse for tails/truncations; does not itself define symmetric Cauchy PV at an interior pole |
| `Mathlib/Analysis/Distribution/TemperedDistribution.lean` | pinned file inspected through Mathlib import/search; exact blob not recorded in this audit | Tempered distributions and distributional Fourier transform | Reuse; distributional PV kernel still needs explicit construction/proof |

The repository's existing `PhyslibAlpha/Mathematics/Fourier/Integral.lean` imports Fourier transform derivative/calculus results and works with Fourier integrals. Existing PhyslibAlpha distributional Fourier-multiplier work also demonstrates that the library already uses Mathlib's tempered-distribution machinery. These are useful prerequisites, not evidence of KKR itself.

## 3. API map

### A. Fourier transform

Confirmed Mathlib interfaces include:

- `SchwartzMap.fourierTransformCLM` and the `FourierTransform` / `FourierTransformInv` instances on Schwartz maps;
- `SchwartzMap.fourier_coe` and `SchwartzMap.fourierInv_coe`;
- `MeasureTheory.Lp.fourierTransformₗᵢ` for (L^2);
- `SchwartzMap.toLp_fourier_eq`;
- `MeasureTheory.Lp.fourier_toTemperedDistribution_eq`;
- `fourierMultiplierCLM` on tempered distributions.

**Convention warning:** Mathlib's standard Fourier transform uses the (2\pi)-normalized Fourier character with the negative sign in the forward transform. The EIS proposal uses `χ̂(ω) = ∫ χ(t) exp(iωt) dt`. These are related by a sign and frequency rescaling (the proposed transform corresponds to the standard forward transform evaluated at (-ω/(2π)), under the usual real one-dimensional pairing). The formalization must define this conversion explicitly. Do not identify the two transforms by notation alone.

### B. Complex analyticity and Cauchy contour arguments

The pinned `Mathlib/Analysis/Complex/CauchyIntegral.lean` contains the Cauchy–Goursat contour theorem and Cauchy integral formula. It is a viable foundation for a contour proof, provided EIS supplies the contour geometry, decay on the large semicircle, treatment of the real-axis boundary, and the limiting argument around the pole.

The upper-half-plane manifold module supplies analyticity infrastructure on `UpperHalfPlane`. It does not by itself establish that a boundary value exists almost everywhere or that the boundary real and imaginary parts are Hilbert transforms.

### C. Improper integrals versus Cauchy principal value

The pinned `IntegralEqImproper.lean` provides limit theorems for ordinary improper integrals and integrability. KKR requires a *symmetric principal value* at the singular point, typically a limit of integrals excluding ((ω-ε,ω+ε)), with separate control of the two tails.

The bounded search did not find a dedicated `principalValue`, `pv`, or Hilbert-transform API for this use. The Mathlib undergraduate topic index lists “Cauchy principal values” but has no declaration attached. This supports treating PV as a formalization gap in this bounded audit.

**Recommendation:** EIS should define a small, explicit PV abstraction using a symmetric punctured-domain/filter limit (or construct the corresponding distribution `pv (1/x)`) and prove the required existence only for a clearly stated function class. Avoid defining PV as an unqualified ordinary integral.

### D. Distributional boundary values

Tempered distributions and their Fourier transforms are available, as are multiplier constructions. The inspected v4.36.0 surface did not yield a ready-made theorem identifying the boundary values of a holomorphic upper-half-plane function with a Hilbert transform, nor a general Sokhotski–Plemelj theorem for the KKR kernel.

A distributional route remains possible, but it is a distinct proof plan: construct the boundary-value distribution, establish the relevant convergence, identify the principal-value and delta contributions with the chosen sign convention, and only then derive the real/imaginary-part relation. This is not supplied merely by having `TemperedDistribution` and Fourier multipliers.

## 4. Minimal formalization route after G1

Recommended order:

1. **Convention module:** define the EIS angular-frequency transform as an explicit rescaling/sign wrapper around Mathlib's Fourier convention. Prove the conversion lemmas first.
2. **PV kernel:** define symmetric Cauchy principal value with explicit truncation and existence hypotheses; separately consider the tempered distribution `pv (1/x)`.
3. **Hilbert transform:** define it only on a class for which existence is proved (initially a deliberately narrow Schwartz/decay-and-regularity class, if sufficient).
4. **Analytic contour lemma:** prove a half-plane contour identity with explicit finite-radius and indentation hypotheses, then prove the limiting estimates.
5. **Boundary-value theorem:** derive the Hilbert-transform relation with the sign fixed by the EIS Fourier convention.
6. **KKR theorem:** state the unsubtracted relation only with the required decay and PV hypotheses; otherwise formulate a subtracted relation.
7. **Physical instantiation:** only after the abstract theorem, connect the response function to permittivity/refractive index and Tian's EAM model with constitutive, branch, and propagation conventions.

Do not begin with a universal EAM amplitude-to-phase function. The frequency-domain response and spectral assumptions remain part of the input.

## 5. Minimal target theorem shape (specification, not Lean code)

The first reusable theorem should be a boundary-value/Hilbert-transform result, not a Tian-specific theorem. Its contract should expose at least:

- the analytic domain (upper or lower half-plane);
- the chosen Fourier/time convention and its sign;
- boundary-value existence (pointwise, almost everywhere, (L^p), or distributional—choose one, do not conflate them);
- growth/decay assumptions sufficient for the contour limit;
- existence and exact symmetric definition of the principal value;
- any additive constant/subtraction term;
- real-response symmetry only when the time-domain kernel is real.

Only then should a KKR corollary be stated. The exact theorem statement remains OPEN pending selection of the function/distribution class and proof route.

## 6. Audit limitations and evidence discipline

- This is a bounded inspection of the exact v4.36.0 tag and named modules, supplemented by repository code search. It is not a proof that no relevant result exists anywhere in Mathlib or in a dependency.
- Search results from Mathlib's moving default branch were used only to discover candidate paths. The cited source files above were fetched from the exact `v4.36.0` tag where a tag-specific SHA is shown.
- The Fourier-transform convention conversion has not been typechecked.
- No Hilbert-transform or KKR theorem has been implemented.
- No Lean build, CI run, axiom audit, or numerical validation was executed for this G1 document.
- No source-specific Tian EAM equation was re-derived in this gate.

## 7. G1 decision

**PARTIAL PASS / NEXT GATE BLOCKED ON PROOF-ROUTE CHOICE.**

Mathlib provides enough Fourier, distribution, analyticity, and contour infrastructure to justify proceeding with a narrow EIS formalization. It does not provide a directly reusable KKR/Hilbert/PV/boundary-value theorem in the inspected surface. The next engineering task is to prototype and typecheck the convention wrapper and PV definition in an isolated scratch module against the pinned project—not to state the final KKR theorem prematurely.

**No theorem is claimed proved. No axiom or `sorry` was introduced.**
