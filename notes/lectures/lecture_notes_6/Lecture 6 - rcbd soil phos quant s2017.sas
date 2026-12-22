data soil;
input block @;
	do phos=0,50,100,150,200;
	    lof=phos;
		scalephos=phos/100;
		input calcium@; output;
	end;
datalines;
1 3.51 3.68 3.62 3.75 3.71
2 5.07 3.94 3.97 4.03 5.14
3 2.97 2.86 2.92 2.93 3.60
4 2.68 2.50 2.47 2.45 3.12
5 6.54 7.25 7.27 7.13 7.96
6 2.30 3.51 3.38 3.40 3.40
7 2.06 2.06 2.61 2.06 2.22
;
proc print;
run;
proc glimmix;
class block;
model calcium=block phos|phos|phos|phos/htype=1;
/*model calcium=block phos phos*phos 
phos*phos*phos phos*phos*phos*phos/htype=1;
*/
run; 

*LACK OF FIT note that this is not in the class notes;
*just to show the equivalence to the model above;
proc glimmix;
class block LOF;
model calcium=block phos lof/htype=1;
run; 


proc glimmix;
class block;
model calcium=block phos/htype=1 solution;
run; 

*now treat the block as random;
*start with the full model again;
*note that phos|phos*phos|phos is equivalent to phos|phos|phos|phos;
proc glimmix;
class block;
model calcium=phos|phos|phos|phos/htype=1 s;
random block;
run; 

*the equivalent model;
*expanding out the |'s;
proc glimmix;
class block;
*model calcium=phos|phos*phos|phos/htype=1;
model calcium=phos phos*phos 
phos*phos*phos phos*phos*phos*phos/htype=1 s;
random block;
run; 
*when you look at the solutions for the quartic term, there is a problem;
*with the level raised to the 4th power (200*200*200*200). If we used the;
*the scalephos value which scales it down by 100, then the 4th power;
*is 2*2*2*2, which SAS can handle. Note that the conclusions are exactly the;
*same, just the estimates of the coefficients are 100 time larger than;
*for the unscaled factor, which is what it should be;
proc glimmix;
class block;
model calcium=scalephos|scalephos*scalephos|scalephos/htype=1 s;
random block;
run; 
proc glimmix;
class block;
model calcium=scalephos/htype=1 solution;
random block;
run; 
