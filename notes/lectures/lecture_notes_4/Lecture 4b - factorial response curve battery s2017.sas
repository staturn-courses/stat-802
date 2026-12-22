options ls=64 ps=40;
data battery;
	do material=1 to 3;
		do temp=15, 70, 125;
			do i=1 to 4;
				input life @;
				output;
				end;
			end;
		end;
	datalines;
	130 155 74 180
	34 40 80 75
	20 70 82 58
	150 188 159 126
	136 122 106 115
	25 70 58 45
	138 110 168 160
	174 120 150 139
	96 104 82 60
	;
	proc print data=battery;
	run;
proc glimmix;
class material;
model life=material temp temp*temp material*temp material*temp*temp/htype=1 s;
run;

data battery2;
set battery;
t2=temp*temp;

proc glimmix data=battery2;
class material;
model life=material temp(material) t2(material)/noint htype=1 solution;
*random _residual_/group=material;
*covtest homogeneity;
run;


proc sort data=battery;
by material;
	
proc glimmix data=battery;
by material;
model life=temp temp*temp/htype=1 solution;
run;
*ods trace on;
proc glimmix data=battery;
by material;
model life=temp temp*temp/htype=1 solution;
ods output parameterestimates=solf;
run;
*ods trace off;
proc print data=solf;
run;
proc transpose data=solf (keep=material effect estimate) out=solpl;
by material;
id effect;
var estimate;
run;
proc print data=solpl;
run;
data ploteq;
set solpl;
by material;
do x=15 to 125 by 10;
life=intercept+temp*x+temp_temp*x*x;
output;
end;
run;
proc print data=ploteq;
run;
goptions colors=(black) i=join;
symbol1 v=star;
symbol2 v=circle;
symbol3 v=none;
proc gplot data=ploteq;
plot life*x=material;
run; 

