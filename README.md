# CAPE2lightning

Helper scripts for taking ISIMIP GCM output and making an estimation of lightning strokes using the [WGLC](https://doi.org/10.5281/zenodo.4774528) as a baseline.

This script uses [CDO](https://code.mpimet.mpg.de/projects/cdo) to do the data manipulation.

## Methods

1. Take EC-Earth CAPE and create an absolute anomaly by subtracting the 1992-2021 climatological mean
2. Convert the anomaly timeseries to z-scores by dividing the absolute anomaly by the 1992-2021 climatological standard deviation
3. Clamp these z-scores to +/- 5 standard deviations because in places where CAPE is rare the calculated z-score can be very large
4. Multiply the CAPE z-score by the climatological standard deviation in observed lightning stroke density from the WGLC lightning dataset
5. Add the value above to the WGLC climatological mean; this results in a monthly lighting timeseries that is modulated by the EC-Earth CAPE z-score.
