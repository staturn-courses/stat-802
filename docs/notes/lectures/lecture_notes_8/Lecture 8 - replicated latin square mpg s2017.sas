
options ls=80 ps=80;
data mpga;
LENGTH MODEL $3.;
input square driver model $ blend $ mpg @@;
datalines;
1 1 I D 15.5 1 2 I B 16.3 1 3 I C 10.8 1 4 I A 14.7
2 5 I B 16.6 2 6 I A 15.1 2 7 I D 15.4 2 8 I C 10.0
1 1 II B 33.9 1 2 II C 26.6 1 3 II A 31.1 1 4 II D 34.0
2 5 II C 27.0 2 6 II D 34.6 2 7 II B 33.8 2 8 II A 30.5
1 1 III C 13.2 1 2 III A 19.4 1 3 III D 17.1 1 4 III B 19.7
2 5 III A 19.8 2 6 III B 21.0 2 7 III C 13.0 2 8 III D 16.4
1 1 IV A 29.1 1 2 IV D 22.8 1 3 IV B 30.3 1 4 IV C 21.6 
2 5 IV D 23.1 2 6 IV C 22.4 2 7 IV A 28.9 2 8 IV B 29.8
;
*treating driver(square) and model(square) as random;
*note that we are assuming that there is some reason to;
*think the squares might be different. The example I used in;
*class is that square 1 is Omaha and square 2 is Lincoln, where;
*differences in traffic would lead to different results;

proc glimmix;
class square driver model blend;
model mpg= square blend square*blend;
random driver(square) model(square);
run;

*dropping out nonsignificant square*blend interaction term;

proc glimmix;
class square driver model blend;
model mpg= square blend;
random driver(square) model(square);
lsmeans blend/diff adjust=tukey;
run;
*treating driver and model as fixed;
proc glimmix;
class square driver model blend;
model mpg= square driver(square) model(square) blend square*blend;
*random driver(square) model(square);
run;
