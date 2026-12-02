# Independent comparator check of the Hilbert-space invariant subspace theorem

[![Verify Hilbert space theorem](https://github.com/CoolRmal/isp-hilbert-comparator/actions/workflows/verify.yml/badge.svg)](https://github.com/CoolRmal/isp-hilbert-comparator/actions/workflows/verify.yml)

Theorem 1.1 asserts that there is a bounded complex-linear operator on ℓ²(ℕ, ℂ) whose only closed invariant subspaces are {0} and the whole space. The next sentence asserts that the constructed operator has norm at most one. Both claims have separate targets in this repository.

**Verified December 2, 2026.** Lean's default kernel and nanoda accepted all three published targets, then accepted the two independent targets in a separate build. The log records `PASS published (comparator.json)` and `PASS paper (comparator-paper.json)`. [Verified project commit](https://github.com/CoolRmal/isp-hilbert-comparator/tree/d37952eeae47c6fb294c8fb85124645b728ca092) · [GitHub Actions transcript](https://github.com/CoolRmal/isp-hilbert-comparator/actions/runs/46953463789/job/143721103493)

| What gets checked | Where to look |
| --- | --- |
| The theorem and the norm bound as written in the paper | [Paper, §1.1](https://github.com/anthropics/formal-math/blob/6bb031d7ecd6f25331359cd20e5d4333f389da9b/isp-hilbert-spaces/paper.pdf) |
| The original Lean proof | [`IspMinimal.exists_no_invariant_subspace`](https://github.com/anthropics/formal-math/blob/6bb031d7ecd6f25331359cd20e5d4333f389da9b/isp-hilbert-spaces/Minimal/Main.lean#L29-L36) |
| Three targets supplied by the authors, including the negation of the invariant subspace problem | [Published statements](https://github.com/anthropics/formal-math/blob/6bb031d7ecd6f25331359cd20e5d4333f389da9b/isp-hilbert-spaces/Statement.lean) and [comparator configuration](https://github.com/anthropics/formal-math/blob/6bb031d7ecd6f25331359cd20e5d4333f389da9b/isp-hilbert-spaces/comparator.json) |
| Independent formulations of Theorem 1.1 and the contraction claim | [AuditChallenge.lean](audit/AuditChallenge.lean) and [AuditSolution.lean](audit/AuditSolution.lean) |

The independent challenge imports only Mathlib. It uses the space of square-summable complex sequences indexed by ℕ. For a complex submodule `V`, `Set.MapsTo A V V` says that `A` takes every member of `V` back into `V`. The contraction target requires **one and the same operator** to satisfy the norm bound and the invariant-subspace conclusion.

The solution imports the pinned proof and supplies the witnesses. Its contraction proof extracts the norm estimate from the construction itself. Comparator checks the resulting proof exports against the trusted challenge declarations. The challenge files have placeholder proofs by design. The solutions may use only `propext`, `Classical.choice`, and `Quot.sound`. The verifier also requires acceptance by the independent nanoda kernel. This checks the formal conclusions. The paper describes differences between its displayed construction and the formal proof in §6.

## Reproduce the run

On Linux with Landlock support, install elan, Git, Go, Cargo, jq and standard shell tools. From a checkout of this repository, run

```bash
git init upstream
git -C upstream fetch --depth 1 https://github.com/anthropics/formal-math.git \
  6bb031d7ecd6f25331359cd20e5d4333f389da9b
git -C upstream checkout --detach FETCH_HEAD
bash scripts/verify.sh upstream
```

The verifier pins the proof, the checker tools, Lean 4.34.1 and the project's Mathlib revision. GitHub Actions runs it in this repository on a fresh Linux runner. The run page displays both comparator verdicts and provides the logs as a downloadable artifact.
