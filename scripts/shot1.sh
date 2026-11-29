#!/bin/zsh
# shot1.sh <out.png> <TARGET> [open|mid|result] [VAR=VAL ...]: ONE Forward+ screenshot of one job on the RTX 4090 in one short
# window (fresh throwaway data dir, never the owner's save; the shared GPU lock). Run one per command, under `timeout 90`.
# open = the opening view; mid = some blocks into the run; result = the report over the scene. SIZE=1920x1080, OPEN_AT=8.
OUT=${1:?out png}; OUT=${OUT:A}; LV=${2:?target}; MODE=${3:-open}; shift 3 2>/dev/null || shift $#
G=${0:A:h:h}/godot
A=${OPEN_AT:-8}; N=${OUT:t:r}; mkdir -p ${OUT:h}
case $MODE in
  open)   seq="$A:@$N;$((A+1)):quit" ;;
  mid)    seq="$A:ff=${FF:-8};$((A+4)):@$N;$((A+5)):quit" ;;
  result) seq="$A:ff=${FF:-8};$((A+4)):ff=60|paper=report;$((A+10)):@$N;$((A+11)):quit" ;;
  *) echo "mode: open|mid|result"; exit 2 ;;
esac
case $LV in
  TITLE)  env=() ;;
  CAREER) env=(CB_CAREER=new:7) ;;
  *)      env=(CB_LEVEL=$LV CB_NOWORKORDER=1) ;;
esac
D=$(mktemp -d ${TMPDIR:-/tmp}/grid-shot1-XXXX)
(
  exec 9>/tmp/cb-gpu-display.lock; flock -w 60 9 || { echo "$LV: GPU lock busy"; exit 3; }
  cd $G && env DISPLAY=:0.0 VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json __NV_PRIME_RENDER_OFFLOAD=1 __VK_LAYER_NV_optimus=NVIDIA_only \
    XDG_DATA_HOME=$D CB_NOAUTOSAVE=1 CB_SHOT_DIR=${OUT:h} CB_SEQ="$seq" $env $@ \
    timeout ${GPU_TIMEOUT:-40} godot --path . --rendering-method forward_plus --resolution ${SIZE:-1920x1080} --position 0,0 --max-fps 60 > $D/log.txt 2>&1
  grep -q "Forward+ - Using Device.*NVIDIA" $D/log.txt || echo "$LV: NOT Forward+ on NVIDIA"
  echo "$LV $MODE: $(grep -c 'CB_SEQ shot' $D/log.txt) shot; $(grep -cE 'SCRIPT ERROR|^ERROR' $D/log.txt) errors"
  grep -m3 -E 'SCRIPT ERROR|^ERROR' $D/log.txt
)
rm -rf $D
