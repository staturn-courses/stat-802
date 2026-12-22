options ls=80 ps=80;
*read in the data;
data rats;
input source $ amount $ @;
do rat=1 to 10;
input weight @;
output;
end;
datalines;
beef low 90 76 90 64 86 51 72 90 95 78
beef high 73 102 118 104 81 107 100 87 117 111
cereal low 107 95 97 80 98 74 74 67 89 58
cereal high 98 74 56 111 95 88 82 77 86 92
;
run;
*get the marginal and cell means;
title 'Get the marginal and cell means with proc means';
run;
proc means data= rats mean;
class source amount;
var weight;
output out=meanwt mean=meanwt;
run;

proc print data=meanwt;
run;
*plot the cell means to see if possible interaction;
title 'Plot the cell means to see if possible interaction';
run;

proc gplot data=meanwt;
where _type_=3;
symbol1 color=black i=j line=41 v=dot;
symbol2 color=black i=j v=star;
plot meanwt*amount=source;
run;

ods graphics on;
proc glimmix data=rats;
class source amount;
model weight=source|amount;
*model weight=source amount source*amount;
run;



proc glimmix data=rats;
class source amount;
model weight=source amount source*amount;
lsmeans source amount/cl;
lsmeans source*amount/diff plot=diffplot;
run;

proc glimmix data=rats;
class source amount;
model weight=source amount source*amount;
lsmeans source*amount/diff;
estimate 'source x amount' source*amount 1 -1 -1 1/alpha=.1;
run;


proc glimmix data=rats;
class source amount;
model weight=source amount source*amount;
lsmeans source*amount/slicediff=source slicediff=amount cl;
run;

proc glimmix data=rats;
class source amount;
model weight=source amount source*amount/s;
run;

proc glimmix data=rats;
class source amount;
model weight=source amount source*amount/s;
lsmeans source amount source*amount/diff cl;
estimate 'LSMean beef source' 
intercept 2 source 2 0 amount 1 1 source*amount 1 1 0 0/divisor=2 cl;
estimate 'LSMean cereal source' 
intercept 2 source 0 2 amount 1 1 source*amount 0 0 1 1/divisor=2 cl;
estimate 'LSMean high amount' 
intercept 2 source 1 1 amount 2 0 source*amount 1 0 1 0/divisor=2 cl;
estimate 'LSMean low amount' 
intercept 2 source 1 1 amount 0 2 source*amount 0 1 0 1/divisor=2 cl;
estimate 'effect of source in high' 
source 1 -1 source*amount 1 0 -1 0/ cl;
estimate 'effect of source in low' 
source 1 -1 source*amount 0 1 0 -1 /cl;
estimate 'effect of amount in beef' 
amount 1 -1 source*amount 1 -1 0 0 /cl;
estimate 'effect of amount in cereal' 
amount 1 -1 source*amount 0 0 1 -1/ cl;
estimate 'source x amount' source*amount 1 -1 -1 1/cl;
contrast 'source in high' source 1 -1 source*amount 1 0 -1 0;
contrast 'source in low' source 1 -1 source*amount 0 1 0 -1;
contrast 'amount in beef' amount 1 -1 source*amount 1 -1 0 0;
contrast 'amount in cereal' amount 1 -1 source*amount 0 0 1 -1;
contrast 'interaction' source*amount 1 -1 -1 1;
run;
