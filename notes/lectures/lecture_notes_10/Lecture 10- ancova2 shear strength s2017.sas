options ls=84 ps=80;
data shearstrength;
input alloy y x @@;
datalines;
1 37.5 12.5 2 57.5 16.5 3 38.0 15.5
1 40.5 14.0 2 69.5 17.5 3 44.5 16.0
1 49.0 16.0 2 87.0 19.0 3 53.0 19.0
1 51.0 15.0 2 92.0 19.5 3 55.0 18.0
1 61.5 18.0 2 107.0 24.0 3 58.5 19.0
1 63.0 19.5 2 119.5 22.5 3 60.0 20.5
;
*get the mean of the covariate in order to center the covariate;
proc means noprint;
var x;
output out=shearout mean=xbar;
run;
proc print;
run;
data shear2;
if _n_=1 then set shearout;
set shearstrength;
drop _type_ _freq_;
center=x-xbar;
run;
proc print data=shear2;
run;
*first check assumption about independence of treatment and covariate;
proc glimmix data=shear2;
class alloy;
model center=alloy;
run;
*two different ways to test for equal slopes. Note that the alloy*center;
*is the same as the contrast for equal slopes;
proc glimmix data=shear2;
class alloy;
model y=alloy center alloy*center;
run;
proc glimmix data=shear2;
class alloy;
model y=alloy center alloy*center/s;
run;
proc glimmix data=shear2;
class alloy;
model y=alloy x alloy*x/s;
run;

proc glimmix data=shear2;
class alloy;
model y=alloy center(alloy)/noint s;
 contrast 'equal slopes' center(alloy) 1 0 -1,
                         center(alloy) 0 1 -1;
run;

*get the means of the covariate by treatment;
proc sort data=shearstrength;
by alloy;
proc means data=shearstrength;
by alloy;
var x;
run;
*center the covariates by treatment mean rather than overall mean;
*because we rejected null hypothesis at .1 alpha of slopes different;
data shear3;
set shearstrength;
if alloy=1 then xbar=15.833;
if alloy=2 then xbar=19.833;
if alloy=3 then xbar=18.000;
center=x-xbar;
run;
proc print;
run;

*get the three different prediction equation variables;
proc glimmix data=shear3;
class alloy;
model y=alloy center(alloy)/noint solution;
run;
proc glimmix data=shear3;
class alloy;
model y=alloy center(alloy)/solution;
run;
proc glimmix data=shear3;
class alloy;
model y=alloy center center*alloy/solution;
run;

*Plot the three different prediction equations;
data graph;
do trt=1 to 3;
do x=12.5 to 24 by .5;
if trt=1 then y=50.4154+3.92*(x-15.8333);
if trt=2 then y=88.7475+7.35*(x-19.833);
if trt=3 then y=51.5+4.1892*(x-18);
output;
end;
end;
proc print;
run;
symbol i=j;
proc gplot;
plot y*x=trt;
run;
