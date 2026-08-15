set terminal pdfcairo size 45cm,32cm background "#d0d0d0"
set output "tmp/cdf-track5B-amc.pdf"
set title "MC2026 track5B-amc -- CDF of solved instances"
set key bottom right box opaque noenhanced spacing 1.1 font ",22"
set logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [0.01:3600.0][0:]\
"tmp/track5B-amc-d4.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "d4 (50)"

set terminal pngcairo size 1000,750 background "#d0d0d0"
set output "tmp/cdf-track5B-amc.png"
set title "MC2026 track5B-amc -- CDF of solved instances"
set key bottom right box opaque noenhanced spacing 1.1 font ",9"
set logscale x
unset logscale y
set ylabel "Instances solved (cumulative)"
set xlabel "CPU time (s)"
set grid
plot [0.01:3600.0][0:]\
"tmp/track5B-amc-d4.cdf" u 2:1 with linespoints lc rgb "#e6194b" lw 2 pt 1 ps 0.5 title "d4 (50)"

