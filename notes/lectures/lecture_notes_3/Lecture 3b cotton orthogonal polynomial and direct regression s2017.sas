options ls=64 ps=32;
*read in the dataset;
data cotton;
input percent strength @@;
datalines;
15 7 15 7 15 15 15 11 15 9
20 12 20 17 20 12 20 18 20 18
25 15 25 19 25 19 25 21 25 19
30 19 30 25 30 22 30 19 30 23
35 7 35 10 35 11 35 15 35 11
;
run;
*run the glimmix program treating the factor as fixed in order to;
*get the meanplot to determine possible order of the polynomial;
proc glimmix data=cotton;
class percent;
model strength=percent;
lsmeans percent/plot=meanplot(join);
run;



*run the direct regression model with up to a quartic term;
*note that percent percent*percent percent*percent*percent percent*percent*percent*percent;
*and percent|percent|percent|percent are equivalent; 
proc glimmix data=cotton;
model strength=percent percent*percent percent*percent*percent percent*percent*percent*percent/htype=1,3;
run;
proc glimmix data=cotton;
model strength=percent|percent|percent|percent/s htype=1,3;
run;


*rerun the analyses dropping out the nonsignificant quartic term;
proc glimmix data=cotton;
model strength=percent|percent|percent/solution htype=1;
run;

*plot the response curve within the inference space of 15 to 35;
data ploty;
do percent=15 to 35 by 5;
y=59.5257-8.7257*percent+0.4757*percent*percent-0.00760*percent*percent*percent;
output;
end;
run;
proc print;
run;
symbol i=join;
proc gplot data=ploty;
plot y*percent; 
run;

*plot the response curve outside the inference space of 15 to 35;
data plotyw;
do percent=0 to 50 by 5;
y=59.5257-8.7257*percent+0.4757*percent*percent-0.00760*percent*percent*percent;
output;
end;
proc gplot data=plotyw;
plot y*percent;
run;

*run the orthogonal polynomial model with up to a cubic term;

proc glimmix data=cotton;
class percent;
model strength=percent/solutions htype=1,3;
contrast 'linear' percent -2 -1 0 1 2;
contrast 'quadratic' percent 2 -1 -2 -1 2;
contrast 'cubic' percent -1 2 0 -2 1;
contrast 'quartic' percent 1 -4 6 -4 1;
run;

*rerun the analyses dropping out the nonsignificant cubic and quartic terms;
proc glimmix;
model strength=percent percent*percent/solution htype=1;
run;

*plot the response curve within the inference space of 15 to 35;
data ploty;
do percent=15 to 35 by 1;
y=-39.3714+4.5354*percent-0.08743*percent*percent;
output;
end;
proc plot data=ploty;
plot y*percent;
run;


*plot the response curve outside the inference space of 15 to 35;
data plotyw;
do percent=0 to 50 by 1;
y=-39.3714+4.5354*percent-0.08743*percent*percent;
output;
end;
proc plot data=plotyw;
plot y*percent;
run;

*plot the response curve using the model if used alpha=.05;

proc glimmix data=cotton;
model strength=percent percent*percent percent*percent*percent percent*percent*percent*percent/htype=1 solution;
run;
*plot the response curve within the inference space of 15 to 35;
data ploty;
do percent=15 to 35 by 1;
y=-431.60+78.2767*percent-5.0977*percent*percent
+0.1457*percent**3-0.00153*percent**4;
output;
end;
proc plot data=ploty;
plot y*percent;
run;


