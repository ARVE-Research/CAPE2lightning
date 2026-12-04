#!/usr/bin/env bash

module load GMT

gmt gmtset GMT_VERBOSE normal
gmt gmtset MAP_FRAME_TYPE plain
gmt gmtset MAP_FRAME_PEN thinnest,black
gmt gmtset MAP_TICK_PEN thinnest,black

gmt gmtset PS_MEDIA a2
gmt gmtset FONT_ANNOT_PRIMARY 8p,Helvetica,black
gmt gmtset FONT_LABEL 8p,Helvetica,black
gmt gmtset FONT_TITLE 9p,Helvetica,black
gmt gmtset FORMAT_GEO_MAP ddd:mmG

# ----

output=LGHTtimeseries.ps

hist=EC-Earth3_esm-hist_lght.nc
piControl=EC-Earth3_esm-piControl_lght.nc

scen7vl=EC-Earth3_esm-esm-scen7-vl_lght.nc
scen7h=EC-Earth3_esm-esm-scen7-h_lght.nc

ts_hist=${hist%%.*}_fldsum.txt
ts_piControl=${piControl%%.*}_fldsum.txt

ts_scen7vl=${scen7vl%%.*}_fldsum.txt
ts_scen7h=${scen7h%%.*}_fldsum.txt

# ----
# hist

cdo muldpm $hist tmp1.nc

cdo -L -mulc,1e-12 -fldint tmp1.nc tmp2.nc

cdo outputtab,date,value tmp2.nc > $ts_hist

# piControl

cdo muldpm $piControl tmp1.nc

cdo -L -mulc,1e-12 -fldint tmp1.nc tmp2.nc

cdo outputtab,date,value tmp2.nc > $ts_piControl

# scen7-vl

cdo muldpm $scen7vl tmp1.nc

cdo -L -mulc,1e-12 -fldint tmp1.nc tmp2.nc

cdo outputtab,date,value tmp2.nc > $ts_scen7vl

# scen7-h

cdo muldpm $scen7h tmp1.nc

cdo -L -mulc,1e-12 -fldint tmp1.nc tmp2.nc

cdo outputtab,date,value tmp2.nc > $ts_scen7h

# ---

rm tmp*.nc

# ----

# bounds=`gmt gmtinfo -I1 $ts_hist`

bounds=-R1850-01-01T00:00:00/2100-12-31T00:00:00/5/50

gmt psbasemap $bounds -JX20/10 -Bpxa20Yf2Y -Bpya5f1+l"monthly strokes (million)" -BnESW -P -K > $output

gmt psxy $ts_hist -R -J -Wthinnest,gray85 -h1 -O -P -K >> $output

gmt psxy $ts_piControl -R -J -Wthinnest,lightblue -h1 -O -P -K >> $output

gmt psxy $ts_scen7h -R -J -Wthinnest,lightred -h1 -O -P -K >> $output

gmt psxy $ts_scen7vl -R -J -Wthinnest,lightorange -h1 -O -P -K >> $output

gmt filter1d --TIME_UNIT=y $ts_hist -Fb5 -E -h1 | gmt psxy -R -J -Wthin,black -O -P -K >> $output

gmt filter1d --TIME_UNIT=y $ts_piControl -Fb5 -E -h1 | gmt psxy -R -J -Wthin,blue -O -P -K >> $output

gmt filter1d --TIME_UNIT=y $ts_scen7h -Fb5 -E -h1 | gmt psxy -R -J -Wthin,red -O -P -K >> $output

gmt filter1d --TIME_UNIT=y $ts_scen7vl -Fb5 -E -h1 | gmt psxy -R -J -Wthin,orange -O -P -K >> $output

gmt psbasemap -R -J -B+t"EC-Earth lightning global sum (black: historical, blue: piControl, orange: scen-7vl, red: scen-7h)" -O -P >> $output

gmt psconvert -A -Tf -Z $output
