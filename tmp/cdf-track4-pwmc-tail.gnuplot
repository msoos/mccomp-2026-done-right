set terminal pdfcairo size 45cm,32cm background "#d0d0d0"
set output "tmp/cdf-track4-pwmc-tail.pdf"
set title "MC2026 track4-pwmc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",22"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (84)",\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "mccomp-ganak-appmc-2026/approx (84)",\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "mccomp-ganak-appmc-2026/exact (69)",\
"tmp/track4-pwmc-d4.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "d4 (67)",\
"tmp/track4-pwmc-tididi-mcc-2026.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "tididi-mcc-2026 (64)",\
"tmp/track4-pwmc-gpmc.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "gpmc (57)"

set terminal pngcairo size 1000,750 background "#d0d0d0"
set output "tmp/cdf-track4-pwmc-tail.png"
set title "MC2026 track4-pwmc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",9"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (84)",\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "mccomp-ganak-appmc-2026/approx (84)",\
"tmp/track4-pwmc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "mccomp-ganak-appmc-2026/exact (69)",\
"tmp/track4-pwmc-d4.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "d4 (67)",\
"tmp/track4-pwmc-tididi-mcc-2026.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "tididi-mcc-2026 (64)",\
"tmp/track4-pwmc-gpmc.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "gpmc (57)"

