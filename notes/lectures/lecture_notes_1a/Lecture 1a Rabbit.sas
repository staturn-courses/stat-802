options ls=80;
ods listing;
data temp;
attrib treatment format=$6.;
do treatment='X','Y','Saline';
do j=1 to 6;
input tempdiff @@;
output;
end;
end;
datalines;
0.3	0.0	0.6	0.0	-0.3	0.2
0.1	0.1	0.2	0.3	0.1	0.1
2.2	1.6	0.8	1.8	1.4	0.4
;
proc print;
run;
proc means;
var tempdiff;
run;
proc sort;
by treatment;
run;
proc print;
run;
proc means;
by treatment;
var tempdiff;
run;
proc mixed method=type3;
class treatment;
model tempdiff=treatment/s;
lsmeans treatment/diff cl;
contrast 'X vs Y' treatment 0 1 -1;
run;
