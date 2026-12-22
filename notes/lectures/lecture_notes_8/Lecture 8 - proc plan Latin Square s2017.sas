options ps=64 ls=64;
title 'Randomization of a Latin Square Design'; 
*ordered - keep factors in numeric order;
*cyclic - cycle through the treatment levels 1-4 in that order;
*random in the output statement - randomly assigns the cvals to the numbers;
   proc plan seed=37430; 
      factors rows=4 ordered cols=4 ordered / noprint; 
      treatments tmts=4 cyclic; 
      output out=g 
             rows cvals=('Row 1' 'Row 2' 'Row 3' 'Row 4') random 
             cols cvals=('Col 1' 'Col 2' 'Col 3' 'Col 4') random 
             tmts cvals=('Type 1' 'Type 2' 'Type 3' 'Type 4') random; 
   quit;
   proc print data=g;
   run;
proc sort data=g;
by rows cols; 
proc print data=g;
run;
