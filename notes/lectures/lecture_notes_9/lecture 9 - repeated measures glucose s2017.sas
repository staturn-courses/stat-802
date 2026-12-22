data glucose;
do diet= 1 to 3;
do rep=1 to 4;
input subject @@;
do time=15,30,45;
input glucose @@;
thr=time/60;
th2=thr*thr;
output;
end;
end;
end;
datalines;
1 28 34 32
2 15 29 27
3 12 33 28
4 21 44 39
5 22 18 12
6 23 22 10
7 18 16 9
8 25 24 15
9 31 30 39
10 28 27 36
11 24 26 36
12 21 26 32
;
proc print;
run;

title 'Compound Symmetry with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr;
random _residual_/subject=subject type=cs;
run;

title 'Unstructured with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr;
random _residual_/subject=subject type=un;
run;

title 'AR(1) with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr;
random _residual_/subject=subject type=ar(1);
run;

title 'Toeplitz with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr;
random _residual_/subject=subject type=toep;
run;
title 'Ante-dependence with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr;
random _residual_/subject=subject type=ante(1);
run;

title 'Compound Symmetry with full model';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr diet*thr th2 diet*th2/htype=1 ddfm=kr solution;
random _residual_/subject=subject type=cs;
run;

title 'Compound Symmetry with separate estimates for slope and quadratic by treatment';
run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr(diet) th2(diet)/htype=1 ddfm=kr solution noint;
random _residual_/subject=subject type=cs;
ods output parameterestimates=solf;
run;
data solf;
drop diet;
set solf;
dieta=diet;
run;
proc print data=solf;
run;
proc sort data=solf;
by dieta;
run;
proc transpose data=solf (keep=dieta effect estimate) out=solpl;
by dieta;
id effect;
var estimate;
run;
proc print data=solpl;
run;
data ploteq;
set solpl;
by dieta;
do x=.25 to .75 by .25;
glucose=diet+thr_diet_*x+th2_diet_*x*x;
output;
end;
run;
proc print data=ploteq;
run;
title 'Glucose by diet over time';
run;
goptions colors=(black) i=join;
symbol1 v=star;
symbol2 v=circle;
symbol3 v=none;
proc gplot data=ploteq;
plot glucose*x=dieta;
run; 

proc glimmix data=glucose;
class diet subject;
model glucose=diet thr(diet) th2(diet)/htype=1 e1 noint solution;* ddfm=kr solution noint;
random _residual_/subject=subject type=cs;
run;

proc glimmix data=glucose;
class diet subject;
model glucose=diet thr(diet) th2(diet)/htype=1 e1 noint solution;* ddfm=kr solution noint;
random _residual_/subject=subject type=cs;
contrast 'diet 1 vs 2 linear' thr(diet) 1 -1 0  th2(diet) 1 -1 0;
contrast 'diet 1 vs 3 linear' thr(diet) 1  0 -1 th2(diet) 1  0 -1;
contrast 'diet 2 vs 3 linear' thr(diet) 0  1  -1 th2(diet) 0  1  -1;
contrast 'diet 1 vs 2 quadratic' th2(diet) 1 -1 0;
contrast 'diet 1 vs 3 quadratic' th2(diet) 1  0 -1;
contrast 'diet 2 vs 3 quadratic' th2(diet) 0  1  -1;
estimate 'diet 1 vs 2 linear' thr(diet) 1 -1 0  th2(diet) 1 -1 0;
estimate 'diet 1 vs 3 linear' thr(diet) 1  0 -1 th2(diet) 1  0 -1;
estimate 'diet 2 vs 3 linear' thr(diet) 0  1  -1 th2(diet) 0  1  -1;
estimate 'diet 1 vs 2 quadratic' th2(diet) 1 -1 0;
estimate 'diet 1 vs 3 quadratic' th2(diet) 1  0 -1;
estimate 'diet 2 vs 3 quadratic' th2(diet) 0  1  -1;


run;

proc glimmix data=glucose;
class diet subject;
model glucose=diet thr(diet) th2(diet)/htype=1 e1 solution;* ddfm=kr solution noint;
random _residual_/subject=subject type=cs;
contrast '2 df test for intercept' diet 1 -1 0 thr(diet) .5 -.5 0 th2(diet) 0.2917 -0.2917 0,
diet 1 0 -1  thr(diet) .5 0 -.5 th2(diet) 0.2917 0 -0.2917 ;
contrast 'diet 1 vs 2 intercept' diet 1 -1.5 .5 thr(diet).5 -.75 .25 th2(diet) 0.2917 -0.4374 .2917;
contrast 'diet 1 vs 3 intercept' diet 1  -0.5 -0.5  thr(diet) .5 -.25 -.25 th2(diet) 0.2917 -.1457 -0.1457 ;
contrast 'diet 2 vs 3 intercept' diet 0  1  -1  thr(diet) 0 .5 -.5 th2(diet) 0 0.2917 -0.2917 ;
contrast 'diet 1 vs 2 quadratic' th2(diet) 1 -1 0;
contrast 'diet 1 vs 3 quadratic' th2(diet) 1  0 -1;
contrast 'diet 2 vs 3 quadratic' th2(diet) 0  1  -1;
estimate '1 vs 2 intercept' diet 1 -1 0 thr(diet) .5 -.5 0 th2(diet) 0.2917 -0.2917 0,
'1 vs 3 intercept' diet 1 0 -1  thr(diet) .5 0 -.5 th2(diet) 0.2917 0 -0.2917 ;
estimate 'diet 1 vs 2 linear' thr(diet) 1 -1 0  th2(diet) 1 -1 0;
estimate 'diet 1 vs 3 linear' thr(diet) 1  0 -1 th2(diet) 1  0 -1;
estimate 'diet 2 vs 3 linear' thr(diet) 0  1  -1 th2(diet) 0  1  -1;
estimate 'diet 1 vs 2 quadratic' th2(diet) 1 -1 0;
estimate 'diet 1 vs 3 quadratic' th2(diet) 1  0 -1;
estimate 'diet 2 vs 3 quadratic' th2(diet) 0  1  -1;


run;





















proc glimmix data=glucose;
class diet subject time;
model glucose=diet|time/ddfm=kr;
random _residual_/subject=subject type=cs;
lsmeans diet*time/slicediff=diet slicediff=time;
contrast 'overall diet' diet 1 0 -1, diet 1 -1 0;
contrast 'overall diet by time' diet*time  -1 0 1 1 0 -1 0 0 0,
                                  diet*time  -1 0 1 0 0 0 1 0 -1, 
                                   diet*time  -1 2 -1 1 -2 1 0 0 0,
									diet*time -1 2 -1 0 0 0 1 -2 1;
contrast 'diet 1 vs 2 linear' diet*time -1 0 1 1 0 -1 0 0 0; 
contrast 'diet 1 vs 3 linear' diet*time -1 0 1 0 0 0 1 0 -1; 
contrast 'diet 2 vs 3 linear' diet*time 0 0 0 -1 0 1 1 0 -1; 

run;
proc glimmix data=glucose;
class diet subject;
model glucose=diet thr(diet) th2(diet)/htype=1 e1  solution;* ddfm=kr solution noint;
random _residual_/subject=subject type=cs;
contrast '2 df test for intercept' diet 1 -1 0 thr(diet) .5 -.5 0 th2(diet) 0.2917 -0.2917 0,
diet 1 0 -1  thr(diet) .5 0 -.5 th2(diet) 0.2917 0 -0.2917 ;
contrast 'diet 1 vs 2 intercept' diet 1 -1.5 .5 thr(diet).5 -.75 .25 th2(diet) 0.2917 -0.4374 .2917;
contrast 'diet 1 vs 3 intercept' diet 1  -0.5 -0.5  thr(diet) .5 -.25 -.25 th2(diet) 0.2917 -.1457 -0.1457 ;
contrast 'diet 2 vs 3 intercept' diet 0  1  -1  thr(diet) 0 .5 -.5 th2(diet) 0 0.2917 -0.2917 ;
contrast 'diet 1 vs 2 linear' thr(diet) 1 -1 0  th2(diet) 1 -1 0;
contrast 'diet 1 vs 3 linear' thr(diet) 1  0 -1 th2(diet) 1  0 -1;
contrast 'diet 2 vs 3 linear' thr(diet) 0  1  -1 th2(diet) 0  1  -1;
contrast 'diet 1 vs 2 quadratic' th2(diet) 1 -1 0;
contrast 'diet 1 vs 3 quadratic' th2(diet) 1  0 -1;
contrast 'diet 2 vs 3 quadratic' th2(diet) 0  1  -1;

run;
