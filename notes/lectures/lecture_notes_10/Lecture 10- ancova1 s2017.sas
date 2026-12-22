options ls=64 ps=40;

data ancov;
 input trt $ x y;
datalines;
C 385 1.91
C 413 2.55
C 435 2.03
C 403 1.88
C 432 2.33
C 439 2.11
C 407 2.54
C 399 1.86
1 330 1.55
1 340 1.92
1 353 2.31
1 384 2.26
1 325 1.48
1 374 2.54
1 323 1.3
1 345 2.21
2 421 2.64
2 379 1.81
2 391 2.09
2 371 2.36
2 355 1.62
2 364 2.08
2 389 2.44
2 373 1.69
3 345 1.46
3 380 1.26
3 337 1.4
3 414 2.31
3 368 2.08
3 345 1.56
3 372 1.77
3 410 1.77
;
proc means;
var x;
output out=ancovc mean=xbar;
run;
proc sort data=ancov;
by trt;
proc means data=ancov;
by trt;
var y x;
run;
proc print;
run;
data ancov2;
if _n_=1 then set ancovc;
set ancov;
drop _type_ _freq_;
center=x-xbar;
run;
proc print data=ancov2;
 var trt y x center xbar;
run;

*run without covariate;
proc glimmix data=ancov2;
 class trt;
 model y=trt/solution;
 lsmeans trt/diff;
run;

*run with covariate;
proc glimmix data=ancov2;
 class trt;
 model y=trt center/solution;
run;

*run with covariate to get lsmeans;
proc glimmix data=ancov2;
 class trt;
 model y=trt center/solution;
lsmeans trt/diff;
run;

*code needed to calculate sums of squares for efficiency;
proc sort data=ancov2;
by trt;

proc means data=ancov2;
by trt;
var x;
output out=ancovd mean=xbari;
run;
data ancov3;
merge ancovd (keep=trt xbari) ancov2;
by trt;
centi=x-xbari;
centi2=(x-xbari)**2;
centt=xbari-xbar;
centt2=centt*centt;
run;
proc means sum data=ancov3;
var centt2 centi2;
run;

*much easier way to get sums of squares for efficiency ;
proc mixed data=ancov2 method=type3;
class trt;
model center=trt;
lsmeans trt;
run;

proc glimmix data=ancov2;
 class trt;
 model center=trt;
run;
*testing assumptions for ancova;

proc glimmix data=ancov2;
 class trt;
 model y=trt center center*trt/solution;
 run;

