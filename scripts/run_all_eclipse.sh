#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${WORKDIR:-/content/work}"
UPSTREAM_DIR="${UPSTREAM_DIR:-$WORKDIR/TOSEM-DBRD}"
ENV_NAME="${ENV_NAME:-sabd}"

# 1) bootstrap (installs deps, creates env, prepares glove, unzips data if provided)
bash scripts/colab_bootstrap.sh

# 2) Run SABD preprocessing (Eclipse)
echo "[i] Running SABD demo.sh eclipse..."
chmod +x "$UPSTREAM_DIR/SABD/demo.sh" || true

# activate env via micromamba
export MAMBA_ROOT_PREFIX="${MAMBA_ROOT_PREFIX:-/content/micromamba}"
eval "$(micromamba shell hook -s bash)"
micromamba activate "$ENV_NAME"

cd "$UPSTREAM_DIR/SABD"
./demo.sh eclipse

# sanity check
test -f "$UPSTREAM_DIR/SABD/dataset/eclipse/timestamp_file.txt"
test -f "$UPSTREAM_DIR/SABD/dataset/eclipse/dbrd_test.txt"
echo "[i] SABD output OK."

# 3) Build REP
echo "[i] Building REP..."
cd "$UPSTREAM_DIR/REP"
mkdir -p build
cd build
cmake .. > /dev/null
make -j2

test -f "$UPSTREAM_DIR/REP/build/bin/fast-dbrd"
echo "[i] REP build OK."

# 4) Run REP (Eclipse example command)
echo "[i] Running REP fast-dbrd for Eclipse..."
cd "$UPSTREAM_DIR/REP/build"
./bin/fast-dbrd \
  -n rep_eclipse_no_version \
  -r ../ranknet-configs/full-textual-no-version.cfg \
  --ts "$UPSTREAM_DIR/SABD/dataset/eclipse/timestamp_file.txt" \
  --time-constraint 365 \
  --training-duplicates 922 \
  --recommend "$UPSTREAM_DIR/SABD/dataset/eclipse/dbrd_test.txt"

echo "[i] Done. Check output files under $UPSTREAM_DIR/REP/build (name: rep_eclipse_no_version*)."
