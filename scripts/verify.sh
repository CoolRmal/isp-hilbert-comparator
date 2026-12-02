#!/usr/bin/env bash
set -euo pipefail

die() { echo "error: $*" >&2; exit 1; }
[[ $# -eq 1 ]] || die "usage: $0 <anthropics/formal-math checkout>"
[[ $(uname -s) == Linux ]] || die "landrun requires Linux"
for tool in git tar jq elan lake lean cargo go; do
  command -v "$tool" >/dev/null || die "missing $tool"
done

root=$(cd "$(dirname "$0")/.." && pwd -P)
upstream=$(cd "$1" && pwd -P)
source_rev=6bb031d7ecd6f25331359cd20e5d4333f389da9b
mathlib_rev=d13f23b723b8a846827a245b89c10fc7d3f11612
comparator_rev=d03acab154d269c06e60e4de7e4cc85deebff94b
exporter_rev=076e8e57707e813375e8f9da8bf989799ace9680
nanoda_rev=0da9f98feadd3a0a2ef4b3dbcf52a298a6fef929
landrun_rev=811cfff51ceaf3d9843708aa6d22e9b84ccac8b4
toolchain=leanprover/lean4:v4.34.1
export GIT_NO_REPLACE_OBJECTS=1
unset ELAN_TOOLCHAIN LEAN_PATH
[[ $(git -C "$upstream" rev-parse HEAD) == "$source_rev" ]] || die "wrong upstream commit"

logs=${LOG_DIR:-"$root/logs"}
mkdir -p "$logs"
logs=$(cd "$logs" && pwd -P)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
scratch=$(cd "$scratch" && pwd -P)
project="$scratch/project"
cat >"$logs/versions.txt" <<EOF
anthropics/formal-math $source_rev
lean $toolchain
leanprover-community/mathlib4 $mathlib_rev
leanprover/comparator $comparator_rev
leanprover/lean4export $exporter_rev (built with $toolchain)
ammkrn/nanoda_lib $nanoda_rev
zouuup/landrun $landrun_rev
EOF
cat "$logs/versions.txt"

fetch_tool() {
  local repository=$1 revision=$2 directory=$3
  git init -q "$directory"
  git -C "$directory" fetch -q --depth=1 --no-tags "https://github.com/$repository.git" "$revision"
  git -C "$directory" checkout -q --detach FETCH_HEAD
  [[ $(git -C "$directory" rev-parse HEAD) == "$revision" ]] || die "wrong $repository revision"
}

fetch_tool leanprover/comparator "$comparator_rev" "$scratch/comparator"
(cd "$scratch/comparator" && lake build comparator)
comparator="$scratch/comparator/.lake/build/bin/comparator"

# The exporter release is v4.34.0. Build it with the project's v4.34.1 kernel.
fetch_tool leanprover/lean4export "$exporter_rev" "$scratch/exporter"
(cd "$scratch/exporter" && lake "+$toolchain" build lean4export)
export COMPARATOR_LEAN4EXPORT="$scratch/exporter/.lake/build/bin/lean4export"

fetch_tool ammkrn/nanoda_lib "$nanoda_rev" "$scratch/nanoda"
cargo build --locked --release --manifest-path "$scratch/nanoda/Cargo.toml" --target-dir "$scratch/rust-target"
export COMPARATOR_NANODA="$scratch/rust-target/release/nanoda_bin"

fetch_tool zouuup/landrun "$landrun_rev" "$scratch/landrun"
(cd "$scratch/landrun" && CGO_ENABLED=0 go build -o "$scratch/landrun-bin" ./cmd/landrun)
export COMPARATOR_LANDRUN="$scratch/landrun-bin"
export LEAN_ABORT_ON_PANIC=1

run_check() (
  local label=$1 config=$2
  mkdir "$project"
  # Read only committed blobs. Each check has fresh project sources, oleans, and package directories.
  git -C "$upstream" archive "$source_rev:isp-hilbert-spaces" | tar -x -C "$project"
  cd "$project"
  [[ $(cat lean-toolchain) == "$toolchain" ]] || die "wrong project toolchain"
  jq -e --arg rev "$mathlib_rev" '[.packages[] | select(.name == "mathlib") | .rev] == [$rev]' \
    lake-manifest.json >/dev/null || die "wrong Mathlib revision"

  if [[ $label == paper ]]; then
    cp "$root/audit/AuditChallenge.lean" "$root/audit/AuditSolution.lean" "$root/audit/$config" .
    cat >>lakefile.toml <<'EOF'

[[lean_lib]]
name = "AuditChallenge"

[[lean_lib]]
name = "AuditSolution"
EOF
  fi
  jq -e '
    .enable_nanoda == true and
    ((.permitted_axioms | sort) == (["propext", "Classical.choice", "Quot.sound"] | sort)) and
    (.theorem_names | length > 0)
  ' "$config" >/dev/null || die "invalid acceptance configuration in $config"
  cat "$config"

  # Use the standard Mathlib cache only for dependencies. Comparator builds the
  # challenge and the solution from source, in order, inside its own sandbox.
  lake exe cache get
  local lean_prefix
  lean_prefix=$(lean --print-prefix)
  export PATH="$lean_prefix/bin:$PATH"
  lake env "$comparator" "$config" 2>&1 | tee "$logs/$label.log"
  for verdict in 'nanoda kernel accepts the solution' 'Lean default kernel accepts the solution' 'Your solution is okay!'; do
    grep -Fxq "$verdict" "$logs/$label.log" || die "$label: missing verdict: $verdict"
  done
  echo "PASS $label ($config)"

  if [[ $label == paper ]]; then
    # Also compile all upstream default targets, after the comparator verdicts.
    lake build 2>&1 | tee "$logs/build.log"
  fi
)

run_check published comparator.json
rm -rf -- "$project"
run_check paper comparator-paper.json
