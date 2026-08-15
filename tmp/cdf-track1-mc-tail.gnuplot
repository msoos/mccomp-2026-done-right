set terminal pdfcairo size 45cm,32cm background "#d0d0d0"
set output "tmp/cdf-track1-mc-tail.pdf"
set title "MC2026 track1-mc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",22"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track1-mc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (68)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "mccomp-ganak-appmc-2026/approx (68)",\
"tmp/track1-mc-d4.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "d4 (63)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "mccomp-ganak-appmc-2026/exact (62)",\
"tmp/track1-mc-CaraModelCountingCompetition2026_run_3690.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "CaraModelCountingCompetition2026/run#3690 (59)",\
"tmp/track1-mc-gpmc_run_3694.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "gpmc/run#3694 (57)",\
"tmp/track1-mc-tididi-mcc-2026_3600s.cdf" u 2:1 with linespoints lc rgb "#9a6324" lw 2 pt 7 ps 0.5 title "tididi-mcc-2026/3600s (56)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_fast-128.cdf" u 2:1 with linespoints lc rgb "#800000" lw 2 pt 8 ps 0.5 title "mccomp-ganak-appmc-2026/fast-128 (50)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_fast.cdf" u 2:1 with linespoints lc rgb "#808000" lw 2 pt 9 ps 0.5 title "mccomp-ganak-appmc-2026/fast (50)",\
"tmp/track1-mc-tididi-mcc-2026_120s.cdf" u 2:1 with linespoints lc rgb "#000075" lw 2 pt 10 ps 0.5 title "tididi-mcc-2026/120s (50)",\
"tmp/track1-mc-cocoa_run_3691.cdf" u 2:1 with linespoints lc rgb "#f032e6" lw 2 pt 11 ps 0.5 title "cocoa/run#3691 (44)",\
"tmp/track1-mc-d4-phase2.cdf" u 2:1 with linespoints lc rgb "#46f0f0" lw 2 pt 12 ps 0.5 title "d4-phase2 (44)",\
"tmp/track1-mc-gpmc_run_3717.cdf" u 2:1 with linespoints lc rgb "#bcf60c" lw 2 pt 1 ps 0.5 title "gpmc/run#3717 (42)",\
"tmp/track1-mc-CaraModelCountingCompetition2026_run_3713.cdf" u 2:1 with linespoints lc rgb "#fabebe" lw 2 pt 2 ps 0.5 title "CaraModelCountingCompetition2026/run#3713 (40)",\
"tmp/track1-mc-cocoa_run_3714.cdf" u 2:1 with linespoints lc rgb "#a9a9a9" lw 2 pt 3 ps 0.5 title "cocoa/run#3714 (33)"

set terminal pngcairo size 1000,750 background "#d0d0d0"
set output "tmp/cdf-track1-mc-tail.png"
set title "MC2026 track1-mc -- CDF of solved instances (from 1000s, linear time)"
set key bottom right box opaque noenhanced spacing 1.1 font ",9"
unset logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [1000.0:3600.0][*:*]\
"tmp/track1-mc-mccomp-ganak-appmc-2026_approx-128.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "mccomp-ganak-appmc-2026/approx-128 (68)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_approx.cdf" u 2:1 with linespoints lc rgb "#3cb44b" lw 2 pt 2 ps 0.5 title "mccomp-ganak-appmc-2026/approx (68)",\
"tmp/track1-mc-d4.cdf" u 2:1 with linespoints lc rgb "#4363d8" lw 2 pt 3 ps 0.5 title "d4 (63)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_exact.cdf" u 2:1 with linespoints lc rgb "#f58231" lw 2 pt 4 ps 0.5 title "mccomp-ganak-appmc-2026/exact (62)",\
"tmp/track1-mc-CaraModelCountingCompetition2026_run_3690.cdf" u 2:1 with linespoints lc rgb "#911eb4" lw 2 pt 5 ps 0.5 title "CaraModelCountingCompetition2026/run#3690 (59)",\
"tmp/track1-mc-gpmc_run_3694.cdf" u 2:1 with linespoints lc rgb "#008080" lw 2 pt 6 ps 0.5 title "gpmc/run#3694 (57)",\
"tmp/track1-mc-tididi-mcc-2026_3600s.cdf" u 2:1 with linespoints lc rgb "#9a6324" lw 2 pt 7 ps 0.5 title "tididi-mcc-2026/3600s (56)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_fast-128.cdf" u 2:1 with linespoints lc rgb "#800000" lw 2 pt 8 ps 0.5 title "mccomp-ganak-appmc-2026/fast-128 (50)",\
"tmp/track1-mc-mccomp-ganak-appmc-2026_fast.cdf" u 2:1 with linespoints lc rgb "#808000" lw 2 pt 9 ps 0.5 title "mccomp-ganak-appmc-2026/fast (50)",\
"tmp/track1-mc-tididi-mcc-2026_120s.cdf" u 2:1 with linespoints lc rgb "#000075" lw 2 pt 10 ps 0.5 title "tididi-mcc-2026/120s (50)",\
"tmp/track1-mc-cocoa_run_3691.cdf" u 2:1 with linespoints lc rgb "#f032e6" lw 2 pt 11 ps 0.5 title "cocoa/run#3691 (44)",\
"tmp/track1-mc-d4-phase2.cdf" u 2:1 with linespoints lc rgb "#46f0f0" lw 2 pt 12 ps 0.5 title "d4-phase2 (44)",\
"tmp/track1-mc-gpmc_run_3717.cdf" u 2:1 with linespoints lc rgb "#bcf60c" lw 2 pt 1 ps 0.5 title "gpmc/run#3717 (42)",\
"tmp/track1-mc-CaraModelCountingCompetition2026_run_3713.cdf" u 2:1 with linespoints lc rgb "#fabebe" lw 2 pt 2 ps 0.5 title "CaraModelCountingCompetition2026/run#3713 (40)",\
"tmp/track1-mc-cocoa_run_3714.cdf" u 2:1 with linespoints lc rgb "#a9a9a9" lw 2 pt 3 ps 0.5 title "cocoa/run#3714 (33)"

