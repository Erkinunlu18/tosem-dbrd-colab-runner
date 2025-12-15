#!/usr/bin/env bash
set -euo pipefail

# ---------- config ----------
WORKDIR="${WORKDIR:-/content/work}"
UPSTREAM_DIR="${UPSTREAM_DIR:-$WORKDIR/TOSEM-DBRD}"
MAMBA_ROOT="${MAMBA_ROOT:-/content/micromamba}"
ENV_NAME="${ENV_NAME:-sabd}"

# Data zip path candidates (you can override by setting DATA_ZIP)
DATA_ZIP="${DATA_ZIP:-}"
DATA_ZIP_CAND1="/content/data.zip"
DATA_ZIP_CAND2="/content/drive/MyDrive/TOSEM-DBRD-data.zip"
DATA_ZIP_CAND3="/content/drive/MyDrive/TOSEM_DBRD_data.zip"

# GloVe settings (big)
GLOVE_DIR="${GLOVE_DIR:-$UPSTREAM_DIR/SABD}"
GLOVE_ZIP="${GLOVE_ZIP:-$GLOVE_DIR/glove.42B.300d.zip}"
GLOVE_TXT="${GLOVE_TXT:-$GLOVE_DIR/glove.42B.300d.txt}"

echo "[i] WORKDIR=$WORKDIR"
echo "[i] UPSTREAM_DIR=$UPSTREAM_DIR"

mkdir -p "$WORKDIR"

# ---------- system deps ----------
echo "[i] Installing apt packages..."
apt-get update -qq
apt-get install -y -qq git wget unzip build-essential cmake libboost-all-dev curl ca-certificates

# ---------- clone upstream ----------
if [ ! -d "$UPSTREAM_DIR/.git" ]; then
  echo "[i] Cloning upstream TOSEM-DBRD..."
  git clone https://github.com/soarsmu/TOSEM-DBRD.git "$UPSTREAM_DIR"
else
  echo "[i] Upstream already exists, pulling latest..."
  (cd "$UPSTREAM_DIR" && git pull)
fi

# ---------- micromamba ----------
if [ ! -x "/usr/local/bin/micromamba" ]; then
  echo "[i] Installing micromamba..."
  curl -Ls https://micro.mamba.pm/api/micromamba/linux-64/latest | tar -xvj -C /tmp bin/micromamba >/dev/null
  mv /tmp/bin/micromamba /usr/local/bin/micromamba
  chmod +x /usr/local/bin/micromamba
fi

export MAMBA_ROOT_PREFIX="$MAMBA_ROOT"
eval "$(micromamba shell hook -s bash)"

# ---------- create/update env ----------
echo "[i] Creating/Updating conda env from SABD/environment.yml ..."
if micromamba env list | grep -qE "^\s*$ENV_NAME\s"; then
  micromamba env update -n "$ENV_NAME" -f "$UPSTREAM_DIR/SABD/environment.yml" -y
else
  micromamba env create -n "$ENV_NAME" -f "$UPSTREAM_DIR/SABD/environment.yml" -y
fi

# ---------- GloVe ----------
echo "[i] Preparing GloVe..."
mkdir -p "$GLOVE_DIR"
if [ ! -d "$GLOVE_DIR/glove/.git" ]; then
  (cd "$GLOVE_DIR" && git clone https://github.com/stanfordnlp/GloVe glove)
fi

if [ ! -f "$GLOVE_TXT" ]; then
  echo "[i] Downloading GloVe zip (very large)..."
  (cd "$GLOVE_DIR" && wget -q http://nlp.stanford.edu/data/glove.42B.300d.zip -O "$GLOVE_ZIP")
  echo "[i] Unzipping GloVe..."
  (cd "$GLOVE_DIR" && unzip -q "$GLOVE_ZIP")
else
  echo "[i] GloVe txt already exists, skipping download."
fi

# ---------- Dataset ----------
# NOTE: data link is SharePoint, so we expect you to upload a zip to Drive or /content.
# We just unzip it into upstream repo root so demo.sh can find it (you may adjust later).
if [ -z "$DATA_ZIP" ]; then
  if [ -f "$DATA_ZIP_CAND1" ]; then DATA_ZIP="$DATA_ZIP_CAND1"; fi
  if [ -z "$DATA_ZIP" ] && [ -f "$DATA_ZIP_CAND2" ]; then DATA_ZIP="$DATA_ZIP_CAND2"; fi
  if [ -z "$DATA_ZIP" ] && [ -f "$DATA_ZIP_CAND3" ]; then DATA_ZIP="$DATA_ZIP_CAND3"; fi
fi

if [ -n "$DATA_ZIP" ] && [ -f "$DATA_ZIP" ]; then
  echo "[i] Found DATA_ZIP=$DATA_ZIP"
  echo "[i] Unzipping dataset into $UPSTREAM_DIR ..."
  unzip -q "$DATA_ZIP" -d "$UPSTREAM_DIR"
else
  echo "[!] DATA_ZIP not found."
  echo "    Put your downloaded dataset zip as /content/data.zip"
  echo "    OR upload to Drive as MyDrive/TOSEM-DBRD-data.zip (and mount drive)."
  echo "    Then rerun."
fi

echo "[i] Bootstrap complete."
