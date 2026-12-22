# Compare the default GNUPLOT palette with ColorBrewer RdBu.
#
# Usage:
#   gnuplot -c palette_comparison.gp output.png
#
# Requires GNUPLOT_LIB to include the ColorBrewer repository.

reset session

set terminal pngcairo enhanced size 1400,650 font ",12"
set output ARG1

set multiplot layout 1,2 title "GNUPLOT palette comparison"

set xrange [-pi:pi]
set yrange [-pi:pi]
set cbrange [-1:1]

set xlabel "x"
set ylabel "y"
set cblabel "f(x,y)"

set samples 150
set isosamples 150

set size ratio -1
set view map
set pm3d map

unset key

f(x,y) = sin(x) * cos(y)

# Panel 1: default GNUPLOT palette.
set palette rgbformulae 7,5,15
set palette positive

set title "Default GNUPLOT palette"
splot f(x,y) with pm3d

# Panel 2: ColorBrewer diverging palette.
# Located through GNUPLOT_LIB.
load "diverging/RdBu.plt"

set title "ColorBrewer: RdBu"
splot f(x,y) with pm3d

unset multiplot
unset output

