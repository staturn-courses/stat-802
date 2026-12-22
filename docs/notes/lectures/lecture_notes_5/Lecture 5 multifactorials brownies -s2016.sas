options ls=64 ps=56;
data brownies;
input pan $ stir $ mix $ @;
do panel=1 to 8;
input scrump @;
output;
end;
datalines;
g s e 11 9 10 10 11 10 8 9
a s e 15 10 16 14 12 9 6 15
g m e 9 12 11 11 11 11 11 12
a m e 16 17 15 12 13 13 11 11
g s c 10 11 15 8 6 8 9 14
a s c 12 13 14 13 9 13 14 9
g m c 10 12 13 10 7 7 17 13 
a m c 15 12 15 13 12 12 9 14
;

proc glimmix data=brownies;
class pan stir mix;
model scrump=pan|stir|mix;
run;

proc glimmix data=brownies;
class pan stir mix;
model scrump=pan stir mix;
lsmeans pan stir mix/diff;
run;

data two;
input a b c y;
datalines;
1 1 1 228.2
1 1 1 216.9
1 1 1 220.4
1 1 2 249.7
1 1 2 232.1
1 1 2 248.7
1 2 1 239.5
1 2 1 243.9
1 2 1 235.9
1 2 2 252.0
1 2 2 241.3
1 2 2 249.9
2 1 1 264.5
2 1 1 253.7
2 1 1 246.4
2 1 2 283.4
2 1 2 263.3
2 1 2 264.5
2 2 1 227.1
2 2 1 225.6
2 2 1 243.5
2 2 2 245.6
2 2 2 236.6
2 2 2 254.8
;
*initial model;
proc glimmix data=two;
class a b c;
model y=a|b|c; *or model y=a b c a*b a*c b*c a*b*c;
run;
*add lsmeans statements;
ods graphics on;
proc glimmix data=two;
class a b c;
model y=a|b c; 
lsmeans c/diff;
lsmeans a*b/diff slicediff=a slicediff=b plot=meanplot (sliceby=b join);
ods output lsmeans=lsmn;
run;
ods graphics off;
run;
*plot the interaction lsmeans;
data ploti;
set lsmn;
if effect='a*b';
symbol1 i=j line=1 value=star;
symbol2 i=j  line=15 value=square;
proc gplot data=ploti;
plot estimate*a=b;
run;

*run the third dataset;
data three;
input a b c y;
datalines;
1 1 1 234.7
1 1 1 221.3
1 1 1 213.4
1 1 2 238.5
1 1 2 241.8
1 1 2 223.3
1 2 1 259.2
1 2 1 227.9
1 2 1 256.2
1 2 2 257.0
1 2 2 266.0
1 2 2 255.7
2 1 1 235.2
2 1 1 247.6
2 1 1 254.2
2 1 2 268.0
2 1 2 281.1
2 1 2 276.8
2 2 1 251.3
2 2 1 277.9
2 2 1 266.8
2 2 2 244.1
2 2 2 259.2
2 2 2 246.4
;
proc print; run;
*run the model with the original program;
proc glimmix data=three;
class a b c;
model y=a|b|c; *or model y=a b c a*b a*c b*c a*b*c;
run;
ods graphics on;
proc glimmix data=three;
class a b c;
model y=a|b|c; 
lsmeans a*b*c/ plot=meanplot (sliceby=a plotby=b join);
run;
ods graphics off;
*run the program with the contrast for the a*b interaction at c=1;
proc glimmix data=three;
class a b c;
model y=a|b|c; *or model y=a b c a*b a*c b*c a*b*c;
contrast 'a*b at c=1' a*b 1 -1 -1 1 a*b*c 1 0 -1 0 -1 0 1 0;
run;
*now add the slice statements for the simple effects;
*of a given c and b given c;
proc glimmix data=three;
class a b c;
model y=a|b|c;
lsmeans a*c/slicediff=c;
lsmeans b*c/slicediff=c;
run;

*run the program with the contrast for the a*b interaction at c=2;
proc glimmix data=three;
class a b c;
model y=a|b|c; 
contrast 'a*b at c=2' a*b 1 -1 -1 1 
                      a*b*c 0  1
                            0 -1
                            0 -1
                            0  1;

run;

*now add the slice statements for the simple effects;
*of a given c and b given c and the other ones we can look at;
proc glimmix data=three;
class a b c;
model y=a|b|c;
lsmeans a*b*c/slicediff=b*c slicediff=a*c slicediff=a*b;
run;
