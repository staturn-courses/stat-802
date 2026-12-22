title ' ';
*Power analyses, first generate/simulate a dataset with 5 experimental;
*units for each of the five treatments.  Set the delta for the difference;
*between the two averages to 5 and between 30 and 35 to 1;8
options ls=80 ps=80;
data powerdat;
input trt mu;
do eu=1 to 5;
output;
end;
datalines;
15 11
20 12
25 15
30 18
35 19
;
proc print;
run;
*proc glimmix in order to get the degrees of freedom and f values needed;
*for calculating the power;

proc glimmix data=powerdat;
class trt;
model mu=trt;
parms (9)/hold=1;
contrast '20-25 vs 30-35' trt 0 1 1 -1 -1;
contrast '30 vs 35' trt 0 0 0 1 -1;
ods output tests3=bdata;
ods output contrasts=cdata;
run;
proc print data=bdata;
proc print data=cdata;
run;

*calculate the power for alpha=.05;

data power;
set bdata cdata;
do alpha=0.10,0.05,0.01;
phi=numdf*fvalue;
fcrit=finv(1-alpha,numdf,dendf,0); *find the critical value of f;
power=1-probf(fcrit,numdf, dendf,phi);
output;
end; 
proc print;
run;

*rerun the analyses with 211 eu per treatment;

data powerdat211;
input trt mu;
do eu=1 to 211;
output;
end;
datalines;
15 11
20 12
25 15
30 18
35 19
;

proc glimmix data=powerdat211;
class trt;
model mu=trt;
parms (9)/hold=1;
contrast '20-25 vs 30-35' trt 0 1 1 -1 -1;
contrast '30 vs 35' trt 0 0 0 1 -1;
ods output tests3=b;
ods output contrasts=c;
run;
proc print data=b;
proc print data=c;
run;

*calculate the power for alpha=.05;
data power;
set b c;
do alpha=0.10,0.05,0.01;
phi=numdf*fvalue;
fcrit=finv(1-alpha,numdf,dendf,0); *find the critical value of f;
power=1-probf(fcrit,numdf, dendf,phi);
output;
end; 
proc print;
run;

proc power;
      onewayanova
         groupmeans = 0 | 1 | 4 | 7 | 8
         stddev = 3
         alpha = 0.05 0.01
         ntotal = .
         power = 0.8
		 contrast = (0 1 1 -1 -1) (0 0 1 -1 0)(0  0  0  1 -1)
        ;
		 plot x=power min=.70 max=.95;
   run;
*this is the program I used to determine the power to confirm the values in the plot;
proc power;
      onewayanova
         groupmeans = 0 | 1 | 4 | 7 | 8
         stddev = 3
         alpha = 0.05 0.01
         ntotal = 5 10 15 20 25 30
         power = .
		 contrast = (0 1 1 -1 -1) (0 0 1 -1 0)(0  0  0  1 -1)
        ;
*		 plot x=power min=.70 max=.95;
   run;
