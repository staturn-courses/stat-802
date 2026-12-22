options ps=80 ls=80;
data wheat;
input strain $ @;
do block=1 to 5;
input yield @;
output;
end;
datalines;
A 32.3 35.0 34.8 35.0 36.4
B 31.8 33.0 . 36.8 34.4
C 30.3 33.3 35.8 32.3 35.7
D . 26.0 29.8 28.0 28.8
;
data wheat;
set wheat;
if yield=. then delete;
run;
proc glimmix data=wheat;
class strain block;
model yield=strain block;
lsmeans strain/bylevel;
lsmeans strain;
run;

proc sort data=wheat;
by strain;
proc means data=wheat;
by strain;
var yield;
run;


proc glimmix data=wheat;
class strain block;
model yield=strain block/htype=1,3 solution;
lsmeans strain/bylevel E;
lsmeans strain/e;
run;



proc glimmix data=wheat;
class strain block;
model yield=strain/solution;
random block;
lsmeans strain;
run;

