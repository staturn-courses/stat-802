
options ls=64 ps=35;
*read in the doughnut data;
data dough1; 
do type=1 to 4;
input  absorb @@;
output;
end;
datalines;
164 178 175 155 172 191 193 166 168 197 178 149
177 182 171 164
156 185 163 170
195 177 176 168
;
run;
*ods trace off;
ods graphics on;
proc glimmix data=dough1 plot=residualpanel;
class type;
model absorb=type;
random _residual_/group=type;
covtest homogeneity;
output out=outd pred=pred residual=resid;
run;
ods graphics off;
run;
proc print data=outd;
run;

proc univariate data=outd plot normal;
var resid;
run;
