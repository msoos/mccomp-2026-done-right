set terminal pdfcairo size 45cm,32cm background "#d0d0d0"
set output "tmp/cdf-track2B-wmc-tail.pdf"
set title "MC2026 track2B-wmc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",22"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track2B-wmc-d4_run_3709.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "d4/run#3709 (60)",\
"tmp/track2B-wmc-d4-phase2.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "d4-phase2 (60)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (60)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "mccomp-ganak-appmc-2026/approx (60)",\
"tmp/track2B-wmc-d4_run_3693.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "d4/run#3693 (59)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "mccomp-ganak-appmc-2026/exact (59)",\
"tmp/track2B-wmc-tididi-mcc-2026.cdf" u 2:1 with linespoints lc rgb "#9a6324" lw 2 pt 7 ps 0.5 title "tididi-mcc-2026 (57)",\
"tmp/track2B-wmc-gpmc.cdf" u 2:1 with linespoints lc rgb "#800000" lw 2 pt 8 ps 0.5 title "gpmc (55)"

set terminal pngcairo size 1000,750 background "#d0d0d0"
set output "tmp/cdf-track2B-wmc-tail.png"
set title "MC2026 track2B-wmc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",9"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track2B-wmc-d4_run_3709.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "d4/run#3709 (60)",\
"tmp/track2B-wmc-d4-phase2.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "d4-phase2 (60)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (60)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "mccomp-ganak-appmc-2026/approx (60)",\
"tmp/track2B-wmc-d4_run_3693.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "d4/run#3693 (59)",\
"tmp/track2B-wmc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "mccomp-ganak-appmc-2026/exact (59)",\
"tmp/track2B-wmc-tididi-mcc-2026.cdf" u 2:1 with linespoints lc rgb "#9a6324" lw 2 pt 7 ps 0.5 title "tididi-mcc-2026 (57)",\
"tmp/track2B-wmc-gpmc.cdf" u 2:1 with linespoints lc rgb "#800000" lw 2 pt 8 ps 0.5 title "gpmc (55)"

