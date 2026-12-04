#!/usr/bin/env bash

# Estimate past, present, and future lightning using GCM-calculated CAPE and the WGLC lightning climatology.
# Jed O. Kaplan (jed.kaplan@arve-research.com) 2026

module load CDO

# ----------------------------------------------------------------------------------------------------------
# path to the WGLC climatological mean and standard deviation files

wglc_mean=/home/remote/terraces/datasets/WGLC/WGLC-v2026.0.0/wglc_climatology_30m_monthly.nc
wglc_stdev=/home/remote/terraces/datasets/WGLC/WGLC-v2026.0.0/wglc_timeseries_30m_monthly-stdev.nc

# remap the WGLC climatology and standard deviation to the GCM target grid (only need to do this once per GCM)

model=EC-Earth3-ESM-1-1

targetgrid=esm-hist/cape_EC-Earth3-ESM-1-1_esm-piControl_r1i1p1f1_201001-201912.nc

# cdo remapmean,$targetgrid -selname,density $wglc_mean wglc-mean.nc
 
# cdo remapmean,$targetgrid -selname,density $wglc_stdev wglc-stdev.nc

# ----------------
# historical simulation

hist=/home/remote/terraces/datasets/ISIMIP/EC-Earth3/esm-hist

# concatenate decadal files into one (only need to do this once)

# cdo mergetime $hist/cape_EC-Earth3-ESM-1-1_esm-hist_r1i1p1f1_*.nc esm-hist_concat.nc

# calculate climatological mean and standard deviation over 1992-2021 (last 30 yrs)
# NB this only partly overlaps with the period covered by WGLC (2012-2025) but in order to
# calculate a reasonable climatological mean and standard deviation a period of 30 years is selected

cdo -L -b F32 ymonmean -selyear,1992/2021 esm-hist_concat.nc ymonmean_hist.nc

cdo -L -b F32 ymonstd  -selyear,1992/2021 esm-hist_concat.nc ymonstdv_hist.nc

# calculate CAPE anomaly timeseries relative to climatological mean

cdo -b F32 ymonsub esm-hist_concat.nc ymonmean_hist.nc anom_hist.nc

# divide CAPE anomaly timeseries by climatological standard deviation to calculate a z-score
# clamp z-score to 5 standard deviations (in places with very low stdev z-score can be very large)

cdo -L -b F32 selname,CAPE -setmisstoc,0 -setvrange,-5,5 -ymondiv anom_hist.nc ymonstdv_hist.nc zscore_hist.nc

# estimate lightning anomaly by multiplying CAPE z-score with WGLC standard deviation

cdo ymonmul zscore_hist.nc wglc-stdev.nc lght-anom_hist.nc

# add estimated lightning anomaly to climatological mean

cdo ymonadd lght-anom_hist.nc wglc-mean.nc tmp.nc 

# clamp final calculated lightning to positive values and add metadata

cdo -L setattribute,title="lightning strokes estimated from WGLC and $model CAPE" -setpartabn,partab_lght.namelist \
  -mul tmp.nc -expr,'mask=CAPE > 0' tmp.nc EC-Earth3_esm-hist_lght.nc

# clean up

rm tmp.nc

# ----------------
# piControl simulation
# because the WGLC represents early 21st century lightning and the piControl is (PI), calculate a CAPE anomaly
# z-score timeseries for piControl relative to the climatological mean and standard deviation from the
# last 30 years of the historical simulation

control=/home/remote/terraces/datasets/ISIMIP/EC-Earth3/piControl

# concatenate decadal files into one (only need to do this once)

# cdo mergetime $control/cape_EC-Earth3-ESM-1-1_esm-piControl_r1i1p1f1_*.nc esm-piControl_concat.nc

# timeseries anomaly relative to historical climatological mean calculated above

cdo -b F32 ymonsub esm-piControl_concat.nc ymonmean_hist.nc anom_piControl.nc

# divide CAPE anomaly timeseries by historical climatological standard deviation to calculate a z-score
# clamp z-score to 5 standard deviations (in places with very low stdev z-score can be very large)

cdo -L -b F32 selname,CAPE -setmisstoc,0 -setvrange,-5,5 -ymondiv anom_piControl.nc ymonstdv_hist.nc zscore_piControl.nc

# estimate lightning anomaly by multiplying CAPE z-score with WGLC standard deviation

cdo ymonmul zscore_piControl.nc wglc-stdev.nc lght-anom_piControl.nc

# add estimated lightning anomaly to climatological mean

cdo ymonadd lght-anom_piControl.nc wglc-mean.nc tmp.nc 

# clamp final calculated lightning to positive values and add metadata

cdo -L setattribute,title="lightning strokes estimated from WGLC and $model CAPE" -setpartabn,partab_lght.namelist \
  -mul tmp.nc -expr,'mask=CAPE > 0' tmp.nc EC-Earth3_esm-piControl_lght.nc

# clean up

rm tmp.nc

# ----------------
# future scenario 1

scenario=esm-scen7-h

# concatenate decadal files into one (only need to do this once)

# cdo mergetime $scenario/cape_EC-Earth3-ESM-1-1_esm-scen7-h_r1i1p1f1_*.nc $scenario"_"concat.nc

# timeseries anomaly relative to historical climatological mean calculated above

cdo -b F32 ymonsub $scenario"_"concat.nc ymonmean_hist.nc anom_$scenario.nc

# divide CAPE anomaly timeseries by historical climatological standard deviation to calculate a z-score
# clamp z-score to 5 standard deviations (in places with very low stdev z-score can be very large)

cdo -L -b F32 selname,CAPE -setmisstoc,0 -setvrange,-5,5 -ymondiv anom_$scenario.nc ymonstdv_hist.nc zscore_$scenario.nc

# estimate lightning anomaly by multiplying CAPE z-score with WGLC standard deviation

cdo ymonmul zscore_$scenario.nc wglc-stdev.nc lght-anom_$scenario.nc

# add estimated lightning anomaly to climatological mean

cdo ymonadd lght-anom_$scenario.nc wglc-mean.nc tmp.nc 

# clamp final calculated lightning to positive values and add metadata

cdo -L setattribute,title="lightning strokes estimated from WGLC and $model CAPE" -setpartabn,partab_lght.namelist \
  -mul tmp.nc -expr,'mask=CAPE > 0' tmp.nc EC-Earth3_esm-$scenario"_"lght.nc

# clean up

rm tmp.nc

# ----------------
# future scenario 2

scenario=esm-scen7-vl

# concatenate decadal files into one (only need to do this once)

# cdo mergetime $scenario/cape_EC-Earth3-ESM-1-1_esm-scen7-h_r1i1p1f1_*.nc $scenario"_"concat.nc

# timeseries anomaly relative to historical climatological mean calculated above

cdo -b F32 ymonsub $scenario"_"concat.nc ymonmean_hist.nc anom_$scenario.nc

# divide CAPE anomaly timeseries by historical climatological standard deviation to calculate a z-score
# clamp z-score to 5 standard deviations (in places with very low stdev z-score can be very large)

cdo -L -b F32 selname,CAPE -setmisstoc,0 -setvrange,-5,5 -ymondiv anom_$scenario.nc ymonstdv_hist.nc zscore_$scenario.nc

# estimate lightning anomaly by multiplying CAPE z-score with WGLC standard deviation

cdo ymonmul zscore_$scenario.nc wglc-stdev.nc lght-anom_$scenario.nc

# add estimated lightning anomaly to climatological mean

cdo ymonadd lght-anom_$scenario.nc wglc-mean.nc tmp.nc 

# clamp final calculated lightning to positive values and add metadata

cdo -L setattribute,title="lightning strokes estimated from WGLC and $model CAPE" -setpartabn,partab_lght.namelist \
  -mul tmp.nc -expr,'mask=CAPE > 0' tmp.nc EC-Earth3_esm-$scenario"_"lght.nc

# clean up

rm tmp.nc
