# EIS-PHYS-KKR-FOUNDATION-001 — Kramers–Kronig Physics Foundation

**Status:** Research/formalization gate proposal only. No Lean theorem is claimed as formalized or typechecked.
**Target home:** PhyslibAlpha/Optics/KramersKronig/ (future modules; not created by this gate).
**Repository revision inspected:** 9b3ba298d858c3d65053fbd8ce5ed0a5e31e4f72 (master; 2026-12-02). Lean 4.36.0 / Mathlib v4.36.0.

## 1. Purpose

Establish a reusable, assumption-explicit mathematical and physical foundation for Kramers–Kronig relations (KKR), then instantiate it for the electro-absorption modulator (EAM) model used in Tian et al.'s 2023 Kramers–Kronig activation (KKA) paper.

This is a physics-lifting task: lift established causal-response physics into reusable mathematics and Lean, then instantiate it for a specific optical material/device model. It is not a claim that Tian discovered a new fundamental physical law.

## 2. Source-grounded scientific distinction

Tian et al., “Photonic Neural Networks with Kramers–Kronig Activation,” Advanced Photonics Research 4 (2023), article 2300062, DOI https://doi.org/10.1002/adpr.202300062.

The paper's EAM model gives the modulated complex field (paper Eq. 1):

~~~math
E(ω,V) = |E_Laser| exp(-2π L ΔIm n(ω,V)/λ)
          exp(j 2π L ΔRe n(ω,V)/λ).
~~~

The paper relates the frequency-dependent real and imaginary parts of the refractive-index change using a principal-value integral (paper Eq. 2):

~~~math
ΔRe n(ω,V) = (c/π) PV ∫₀∞ ΔIm n(Ω,V)/(Ω² - ω²) dΩ.
~~~

The paper's Eq. 3 then expresses phase response through a frequency integral involving the logarithm of the EAM field-amplitude response. Its exact transcription, sign, units, baseline and spectral assumptions must be checked against the primary source before a Lean theorem is stated.

**Critical interpretation:** KKR is a frequency-domain consequence of causality for an appropriate response function. It relates real and imaginary response components across the spectrum. It is not a pointwise rule saying that amplitude at one frequency uniquely determines phase at that same frequency. A single-frequency amplitude-to-phase map requires a specified device/material response over frequency, fixed operating conditions, and any further assumptions needed for the selected transfer-function representation.

The EAM example is not automatically a universal model for MZMs, microring resonators, SOAs or every modulator. Each device embodiment needs its own physical transfer model and evidence.

## 3. Physics and mathematics boundary

### 3.1 Reusable foundation — PhyslibAlpha

Begin with a causal linear response, not with the KKA neural-network activation.

For a real time-domain response kernel χ(t) satisfying causality (χ(t)=0 for t<0), choose and document one Fourier convention. Proposed initial convention: time dependence exp(-iωt), with frequency transform χ̂(ω)=∫ χ(t) exp(iωt) dt. Under this convention, causal response functions have the corresponding upper-half-plane analyticity, subject to precise function/distribution hypotheses.

A target unsubtracted boundary-value relation, when its hypotheses justify it, is:

~~~math
Re χ̂(ω) = (1/π) PV ∫_{-∞}^{∞} Im χ̂(Ω)/(Ω-ω) dΩ.
~~~

This is a target statement only. The theorem must state exact hypotheses for analyticity, boundary values, growth/decay, integrability or distributional interpretation, and existence of the principal value. If high-frequency decay is insufficient, use a correctly stated subtracted dispersion relation rather than silently assuming convergence.

The positive-frequency form additionally depends on real-response symmetry χ̂(-ω)=conj(χ̂(ω)). Do not assume this symmetry for arbitrary complex-valued response kernels.

### 3.2 Optical material/device instantiation

For a nonmagnetic material model, relate complex refractive index and complex permittivity only under explicit constitutive assumptions and a declared square-root branch. Propagation convention and extinction-coefficient sign must be consistent with the selected exp(-iωt) time convention.

Keep these objects distinct:
- susceptibility / dielectric response;
- complex refractive index n(ω)=n'(ω)+iκ(ω);
- absorption coefficient and intensity attenuation;
- complex field transfer function of a finite-length device;
- measured voltage-to-field transfer data.

KKR applies to an appropriate causal response function. A source's refractive-index formula is a derived material-level statement with its own hypotheses; it is not a free-standing theorem without those hypotheses.

### 3.3 Tian-specific EAM instantiation — PhysTian

The EAM bridge must make explicit:
- wavelength/frequency and angular-frequency conventions;
- device length L, baseline/reference state and voltage/bias dependence;
- frequency-dependent ΔRe n and ΔIm n;
- propagation sign convention and attenuation;
- full spectral domain needed by the principal-value integral;
- measurement/calibration provenance where a response curve is empirical;
- phase wrapping/unwrapping and branch choices;
- whether the input is a field amplitude, normalized field magnitude, intensity, or logarithmic amplitude.

Do not collapse the EAM transfer relation into an unconstrained function φ=f(|E|) without retaining the spectral response and device assumptions that justify it.

## 4. Repository reconnaissance — initial, not exhaustive

At the inspected revision, PhyslibAlpha already contains useful mathematical prerequisites:
- PhyslibAlpha/Mathematics/Fourier/Integral.lean
- PhyslibAlpha/Mathematics/Fourier/Inversion.lean
- PhyslibAlpha/Mathematics/Distribution/FourierMultiplier.lean
- PhyslibAlpha/Mathematics/Distribution/TimeSliceFourier.lean
- PhyslibAlpha/ClassicalFieldTheory/WaveEquation/Basic.lean
- electromagnetic foundations under PhyslibAlpha/Electromagnetism/.

The initial path scan found no dedicated optical-dispersion/Kramers–Kronig module under PhyslibAlpha. This is a repository path scan, not proof that no relevant upstream Mathlib theorem or indirect prerequisite exists. The next task must inspect Mathlib v4.36.0 for complex analyticity, Fourier boundary values, Hilbert transforms and principal-value integrals before designing new foundations.

## 5. Proposed module decomposition — not yet created

1. PhyslibAlpha/Optics/KramersKronig/CausalResponse.lean — causal kernels, Fourier convention, real-response symmetry, analytic extension and boundary-value interface.
2. PhyslibAlpha/Optics/KramersKronig/HilbertTransform.lean — principal-value integral definition with explicit existence conditions; Hilbert-transform identities if not already available in Mathlib.
3. PhyslibAlpha/Optics/KramersKronig/DispersionRelation.lean — unsubtracted and, where needed, subtracted KKR statements with exact assumptions and proof dependencies.
4. PhyslibAlpha/Optics/KramersKronig/RefractiveIndex.lean — constitutive relation between susceptibility/permittivity and refractive index, including branch, sign and attenuation conventions.
5. PhyslibAlpha/Optics/KramersKronig/EAM.lean — Tian's EAM field transfer equation and source-specific amplitude/phase construction, downstream of the reusable foundation.

Module names are proposals and must be adjusted after the Mathlib capability audit and PhyslibAlpha naming review.

## 6. Formalization gates and acceptance criteria

### G0 — Source and convention lock
- Obtain and archive Tian 2023 primary paper and supporting information with stable URLs and SHA-256 hashes in EIS evidence custody.
- Verify Eqs. (1)–(4), symbols, sign convention, units and source context.
- Record underlying cited KKR reference(s), not only Tian's secondary statement.
- Distinguish SOURCE_REPORTED, DERIVED, ASSUMED and MEASURED.

### G1 — Mathlib capability audit
- Identify exact Mathlib v4.36.0 APIs for complex differentiability/analyticity, Fourier transform, Hilbert transform, principal-value integrals and distributional boundary values.
- Reuse existing results; do not duplicate foundations.
- Produce a dependency map and a minimal theorem statement with all assumptions exposed.

### G2 — Abstract causal-response theorem
- Define causal response class and Fourier convention.
- Prove or import analytic extension and boundary-value result.
- State KKR with exact decay/growth and integrability/distribution hypotheses.
- Include a subtracted relation if the unsubtracted integral is not justified.
- No unproved physical assumption hidden in a theorem parameter or axiom.

### G3 — Material/refractive-index bridge
- Relate causal susceptibility/dielectric response to n'+iκ under explicit nonmagnetic/material and branch assumptions.
- Check units, signs, high-frequency limit and attenuation convention.
- Prove the source-specific positive-frequency relation only under its actual hypotheses.

### G4 — Tian EAM source instantiation
- Reproduce the paper's complex-field transfer equation.
- Derive phase/amplitude relation from frequency-dependent material response.
- Preserve spectral dependence and operating-condition assumptions.
- Compare symbolic derivation with paper equations and published/available EAM response data.

### G5 — Independent review and reproducibility
- A second reviewer independently checks source transcription and mathematical assumptions.
- Lean CI typechecks every submitted theorem.
- A separate numerical check evaluates a causal test response (for example, a damped Lorentz oscillator) and compares both sides of the dispersion relation over a declared frequency grid and tolerance.
- Numerical agreement is validation evidence, not a substitute for theorem proof.

### Acceptance
- Every theorem has documented physical meaning, units/conventions and cited sources.
- All principal-value and boundary-value conditions are explicit.
- No sorry, no silent axioms, and no theorem asserting pointwise amplitude determines phase without a source-specific spectral/device model.
- Lean version and Mathlib revision are pinned.
- CI result is tied to exact commit SHA.
- Independent reviewer limitations and human acceptance are preserved.

## 7. Explicit non-goals

This gate does not claim KKR physics is new; claim Tian's KKA is a universal amplitude-only activation; prove all optical modulators share one voltage/amplitude/phase response; formalize full 2025 KKA attention or RFF approximation; claim measured EIS device performance or energy savings; authorize PDK mapping, layout, GDS/OASIS, fabrication or tape-out; or provide a patent novelty, validity, infringement or freedom-to-operate opinion.

## 8. Primary source

Tian, Y., Han, Y., Zhao, S., Guo, X., Zhang, Y. and Xiang, S., “Photonic Neural Networks with Kramers–Kronig Activation,” Advanced Photonics Research 4 (2023), 2300062. DOI: https://doi.org/10.1002/adpr.202300062.

The paper attributes EAM amplitude/phase coupling to KKR, presents the EAM complex-field equation and a frequency-domain principal-value relation, and constructs KKA from that device model. Source-specific equations must be independently checked against the archived primary source before normative Lean formalization.

---

**Current disposition:** Gate opened as a research specification only. G0–G5 are NOT STARTED. No Lean source file or theorem has been added by this PR.
