#!/usr/bin/env bash
set -euo pipefail
# Usage, from anywhere:  bash scripts/eval.sh 1.0
if [ "$#" -lt 1 ] || [ -z "$1" ]; then
  echo "Usage: bash scripts/eval.sh <voxel_size>" >&2
  exit 1
fi
V="$1"
cd "$(dirname "$0")/.."
if [ -f "$HOME/venv/bin/activate" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$HOME/venv/bin/activate"
  set -u
fi
SQ="$HOME/spires/sequences/2024-03-12-keble-college-02"
GT="${GT:-$SQ/processed/trajectory/gt-tum.txt}"
EST="results/trajectories/v${V}_tum.txt"
O="results/evaluation/eval_v${V}.txt"
mkdir -p results/evaluation results/plots/APE results/plots/trajectories
if [ ! -f "$EST" ] || [ ! -f "$GT" ]; then
  echo "missing $EST or $GT" >&2
  exit 1
fi
echo "estimate: $EST" > "$O"
evo_traj tum "$EST" --ref "$GT" | sed "s#$GT#gt-tum.txt#" >> "$O"
evo_ape tum "$GT" "$EST" -a --t_max_diff 0.06 \
  --save_plot "results/plots/APE/ape_v${V}.png" --no_warnings >> "$O"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
for d in 1 2 5 10 20 50 100; do
  M="$(evo_rpe tum "$GT" "$EST" -a --t_max_diff 0.06 -r trans_part \
    --delta "$d" --delta_unit m --all_pairs --pairs_from_reference \
    | awk '$1=="mean"{print $2}')"
  if [ -n "$M" ]; then
    awk -v m="$M" -v d="$d" \
      'BEGIN{printf "%s m: mean %.4f m = %.3f %%\n", d, m, 100*m/d}' >> "$TMP"
  fi
done
cat "$TMP" >> "$O"
awk '{s+=$(NF-1); n++}
  END{
    if (n == 0) {
      print "Error: no RPE values computed" > "/dev/stderr"
      exit 1
    }
    printf "RPE average: %.3f %% over %d distances\n", s/n, n
  }' "$TMP" >> "$O"
evo_traj tum "$EST" --ref "$GT" -a --t_max_diff 0.06 --plot_mode xy \
  --save_plot "results/plots/trajectories/traj_v${V}.png" --no_warnings > /dev/null
sed -i '/^Plot saved to/d' "$O"
cat "$O"
