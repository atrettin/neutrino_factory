#!/usr/bin/env bash
# Compute GENIE 2.12.8 cross-section splines for tungsten (W184) and append them
# to the staged default spline.
#
# FNAL publishes no GENIE 2.12.8 spline for any tungsten isotope (neither
# gxspl-FNALsmall.xml nor gxspl-FNALbig.xml), so gevgen aborts on W184. This
# script computes them with GENIE's gmkspl over the same generator list gevgen
# uses ("Default", no MEC), for all six neutrino flavours, 0.01-400 GeV like the
# FNAL file, but with 200 knots instead of FNAL's 500.
#
# The work is split into 6 flavours x 11 sub-lists of "Default" (which together
# hold exactly Default's 13 generators) = 66 single-core gmkspl runs, run in
# parallel. Finished pieces are kept, so a rerun resumes where it stopped.
# Before touching the staged file, the merged set is checked to hold, per
# flavour, exactly the processes the staged file has for Pb207 (the closest
# nucleus in it), and its cross sections at EMAX to scale like Pb207's. The
# W184-free file is kept as xsecs.xml.orig, and every run appends to that one,
# so a rerun replaces the W184 splines of an earlier run.
#
# Run inside the composed image (needs the GENIE 2 payload under /opt/nf), e.g.
#   apptainer exec "$NF_IMAGE_ROOT/nf-base.sif" bash setup/make_genie2_w184_splines.sh
# Wall time is set by the 12 CCRES/NCRES pieces and the DIS pieces. At 30 knots
# (gmkspl's minimum) with all 66 running on odslserv01 the RES pieces took ~45 min
# each, so expect ~5 h at 200 knots. One C12 numu CCDIS piece at 30 knots up to
# 100 GeV took 26 min alone, so expect ~3 h per DIS piece at 200 knots.
#
# Re-staging with download_genie_xsec.sh --code-version R-2_12_8 --force replaces
# xsecs.xml and drops these splines; rerun this script afterwards (it reuses the
# finished pieces). To recompute some pieces, delete them and rerun.
#
# Usage: setup/make_genie2_w184_splines.sh [--jobs N]   (default: 66, one per piece)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

JOBS=66
while (($#)); do
  case "$1" in
    --jobs) [[ $# -ge 2 ]] || fail "--jobs requires an argument"; JOBS="$2"; shift 2 ;;
    --help|-h) sed -n '2,31p' "$0"; exit 0 ;;
    *) fail "Unknown argument: $1" ;;
  esac
done

TARGET=1000741840   # W184
REF_TARGET=1000822070  # Pb207, reference for the process-set check
KNOTS=200
EMAX=400
FLAVOURS=(14 -14 12 -12 16 -16)
# RES first: the slowest pieces, so they start first when --jobs < 66.
LISTS=(CCRES NCRES CCCOH NCCOH CharmCCDIS CCDIS NCDIS CCQE NCEL CharmCCQE NuE)

nf_load_env_file
PREFIX=/opt/nf/generators/genie/R-2_12_8
[[ -x "$PREFIX/genie/bin/gmkspl" ]] || fail "No GENIE 2.12.8 payload at $PREFIX; run inside nf-base.sif"
STAGED="${NF_SOFTWARE_ROOT:?NF_SOFTWARE_ROOT not set}/genie/genie_xsec/R-2_12_8/default/xsecs.xml"
[[ -f "$STAGED" ]] || fail "No staged spline at $STAGED; run download_genie_xsec.sh --code-version R-2_12_8 first"
# Append to the W184-free file: the staged one, or the copy an earlier run kept.
if grep -q "tgt:${TARGET};" "$STAGED"; then
  BASE="$STAGED.orig"
  [[ -f "$BASE" ]] && ! grep -q "tgt:${TARGET};" "$BASE" \
    || fail "$STAGED holds W184 splines and no W184-free $BASE exists; re-stage with download_genie_xsec.sh --code-version R-2_12_8 --force"
else
  BASE="$STAGED"
fi

WORK="${NF_WORK_ROOT:?NF_WORK_ROOT not set}/genie2_w184_splines"
ensure_dir "$WORK"

# Same environment as the payload's gevgen wrapper.
py6lib="$(find "$PREFIX"/pythia6 -maxdepth 4 -name 'libPythia6.so' -exec dirname {} \; | head -1)"
export GENIE="$PREFIX/genie" ROOTSYS="$PREFIX/root"
export PATH="$GENIE/bin:$ROOTSYS/bin:$PATH"
export LD_LIBRARY_PATH="$GENIE/lib:$ROOTSYS/lib:$PREFIX/lhapdf6/lib:$PREFIX/lhapdf5/lib${py6lib:+:$py6lib}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LHAPATH="$GENIE/data/evgen/pdfs"
# Without LHAPDF 5 every DIS spline comes out as garbage (docs/generators/genie.md).
[[ -f "$PREFIX/lhapdf5/lib/libLHAPDF.so" ]] || fail "GENIE 2.12.8 payload has no LHAPDF 5; rebuild genie_R-2_12_8.sif"

complete() { [[ -s "$1" ]] && tail -n 1 "$1" | grep -q '</genie_xsec_spline_list>'; }

run_piece() {
  local nu="$1" list="$2" out="$WORK/nu${1}_${2}.xml"
  if complete "$out"; then return 0; fi
  log "start nu=$nu list=$list"
  # gmkspl writes into the current directory's tmp files; one dir per piece.
  mkdir -p "$WORK/run_nu${nu}_${list}"
  if (cd "$WORK/run_nu${nu}_${list}" && gmkspl -p "$nu" -t "$TARGET" -n "$KNOTS" -e "$EMAX" \
        --event-generator-list "$list" --message-thresholds Messenger_laconic.xml \
        -o "$out.part" > log 2>&1) && complete "$out.part"; then
    mv "$out.part" "$out"
    log "done  nu=$nu list=$list"
  else
    log "FAILED nu=$nu list=$list (see $WORK/run_nu${nu}_${list}/log)"
    return 1
  fi
}

log "Computing $(( ${#FLAVOURS[@]} * ${#LISTS[@]} )) pieces, $JOBS at a time, in $WORK"
failed=0
for list in "${LISTS[@]}"; do
  for nu in "${FLAVOURS[@]}"; do
    while (( $(jobs -rp | wc -l) >= JOBS )); do wait -n || failed=1; done
    run_piece "$nu" "$list" &
  done
done
while (( $(jobs -rp | wc -l) > 0 )); do wait -n || failed=1; done
(( failed == 0 )) || fail "Some pieces failed; fix and rerun (finished pieces are kept)"
# wait -n can miss a failure when two pieces end together; count the pieces too.
for list in "${LISTS[@]}"; do
  for nu in "${FLAVOURS[@]}"; do
    complete "$WORK/nu${nu}_${list}.xml" || fail "Piece nu=$nu list=$list missing (see $WORK/run_nu${nu}_${list}/log); rerun"
  done
done

# Keep only the <spline> blocks of every piece.
BLOCKS="$WORK/w184_splines.xml"
for f in "$WORK"/nu*_*.xml; do
  awk '/<spline /{s=1} s{print} /<\/spline>/{s=0}' "$f"
done > "$BLOCKS"

# Process-set check: per flavour, W184 must have exactly Pb207's spline names.
names() { grep -oE "<spline name=\"[^\"]*nu:$1;tgt:$2;[^\"]*\"" | sed -E 's/tgt:[0-9]+;//' | sort; }
for nu in "${FLAVOURS[@]}"; do
  if ! diff <(names "$nu" "$REF_TARGET" < "$BASE") <(names "$nu" "$TARGET" < "$BLOCKS") > "$WORK/diff_nu${nu}.txt"; then
    fail "nu=$nu: W184 processes differ from Pb207's in the staged file (see $WORK/diff_nu${nu}.txt)"
  fi
done
log "Process sets match Pb207 for all flavours ($(grep -c '<spline ' "$BLOCKS") splines)"

# Value check: per flavour, the summed cross section at the last knot (EMAX)
# must scale like the nuclei, W184/Pb207 ~ 0.89. This catches splines computed
# without a working PDF, which have the right names but zero or garbage values.
total_at_emax() {
  awk -v nu="nu:$1;" -v t="tgt:$2;" '
    /<spline name=/ { on = index($0, nu) && index($0, t) }
    on && /<xsec>/  { v = $0; sub(/.*<xsec>/, "", v); sub(/<\/xsec>.*/, "", v); last = v + 0 }
    /<\/spline>/    { if (on) s += last; on = 0 }
    END             { printf "%.6g\n", s }'
}
for nu in "${FLAVOURS[@]}"; do
  ref=$(total_at_emax "$nu" "$REF_TARGET" < "$BASE")
  new=$(total_at_emax "$nu" "$TARGET" < "$BLOCKS")
  awk -v a="$new" -v b="$ref" 'BEGIN { r = a / b; exit !(r > 0.75 && r < 1.05) }' \
    || fail "nu=$nu: W184/Pb207 total cross section at ${EMAX} GeV is $new/$ref, expected ~0.89. Pieces from a payload without LHAPDF 5 have broken DIS: delete $WORK/nu*_{CCDIS,NCDIS,CharmCCDIS}.xml and rerun"
done
log "Cross sections at ${EMAX} GeV scale like Pb207's for all flavours"

# Append before the closing tag; keep the W184-free file.
[[ "$BASE" == "$STAGED" ]] && cp -p "$STAGED" "$STAGED.orig"
{ grep -v '</genie_xsec_spline_list>' "$STAGED.orig"; cat "$BLOCKS"; echo '</genie_xsec_spline_list>'; } > "$STAGED.part"
mv "$STAGED.part" "$STAGED"
log "Appended W184 splines to $STAGED (original kept as $STAGED.orig)"
