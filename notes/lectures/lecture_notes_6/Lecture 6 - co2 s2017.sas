options ls=76 ps=80;

data co2;
input block treat $ yield;
datalines;
1 a 6.21
1 b 6.41
2 a 6.25
2 b 6.42
3 a 6.10
3 b 6.26
4 a 6.14
4 b 6.30
;
*analyze experiment as RCBD;
*random blocks;
proc glimmix data=co2;
class block treat;
model yield=treat;
random block;
lsmeans treat;
run;
*fixed blocks;
proc glimmix data=co2;
class block treat;
model yield=block treat/s;
lsmeans treat;
run;



*analyze experiment as RCBD;
*random blocks;
proc glimmix data=co2;
class block treat;
model yield=treat/s;
random block;
*lsmeans treat;
run;

*analyze experiment as CRD;
*asked for solutions in order to get residual out to more significant digits;
proc glimmix data=co2;
class treat;
model yield =treat/s;
run;






*analyze experiment as paired ttest;
*first need to calculate paired differences;
proc sort data=co2;
by block treat;
data diff;
set co2;
retain y1;
by block;
if first.block then y1=yield;
else do;
diff=y1-yield;
output;
y1=.;
end;
run;

proc print data=diff;
run;

*get means and sd;
proc means data=diff;
var diff;
run;

*run ttest as check;
proc ttest;
var diff;
run;



goptions colors=(black);
symbol1 i=join value=circle;
symbol2 i=join line=2 value=square;
symbol3 i=join line=10 value=diamond;
symbol4 i=join line=15 value=dot;
proc gplot data=co2;
plot yield*treat=block;
run; 
