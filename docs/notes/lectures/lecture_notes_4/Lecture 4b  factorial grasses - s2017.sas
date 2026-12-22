options ps=80 ls=80;
data grasses;
input method $ 1 variety 2 y1-y6 trt $ 1-2;
y1=y1/10; y2=y2/10; y3=y3/10; y4=y4/10; y5=y5/10; y6=y6/10;
cards;
a1 221 241 191 221 251 181
a2 271 151 206 286 151 246
a3 223 258 228 283 213 183
a4 198 283 268 273 268 268
a5 200 170 240 225 280 225
b1 135 145 115  60 270 180
b2 169 174 104 194 119 154
b3 157 102 167 197 182 122
b4 151  65 171  76 136 211
b5 218 228 188 213 163 143
c1 190 220 200 145 190 160
c2 200 220 255 165 180 175
c3 164 144 214 199 104 214
c4 245 160 110  75 145 155
c5 118 143 213  63  78 138
;

proc print data=grasses (obs=5);
run;
data factorial;  set grasses;  drop y1-y6;
  yield=y1; output;
  yield=y2; output;
  yield=y3; output;
  yield=y4; output;
  yield=y5; output;
  yield=y6; output;
run;
proc print data=factorial (obs=12);
run;
ods graphics on;
proc glimmix data=factorial;
class variety method;
model yield=method variety variety*method;
lsmeans variety*method/plots=meanplot(sliceby=method join);
run;
ods graphics off;
run;


proc glimmix data=factorial;
class method variety;
model yield=method|variety;
lsmeans method*variety/slice=variety slice=method slicediff=(variety method);
run;


proc glimmix data=factorial;
class variety method;
model yield=method|variety;
lsmeans method*variety/slicediff=(variety method) cl adjust=tukey;
run;

proc glimmix data=factorial;
class method variety;
model yield=method|variety;
lsmeans variety*method;
run;

proc glimmix data=factorial;
class variety method;
model yield=method|variety;
lsmeans variety*method;
run;

proc glimmix data=factorial;
class method variety;
model yield=method|variety;
lsmestimate method*variety 'A vs B,C in V1 1'
1 0 0 0 0 -.5 0 0 0 0 -.5 0 0 0 0;
lsmestimate method*variety 'A vs B,C in V1 2'
2 0 0 0 0 -1 0 0 0 0 -1 0 0 0 0/divisor=2;
lsmestimate method*variety 
'A vs B,C in V1' 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0 0,
'A vs B,C in V2' 0 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0,
'A vs B,C in V3' 0 0 2 0 0 0 0 -1 0 0 0 0 -1 0 0,
'A vs B,C in V4' 0 0 0 2 0 0 0 0 -1 0 0 0 0 -1 0,
'A vs B,C in V5' 0 0 0 0 2 0 0 0 0 -1 0 0 0 0 -1 /divisor=2;
run;

proc glimmix data=factorial;
class method variety;
model yield=method|variety;
estimate 'A vs B,C in V1'  
method 2 -1 -1 method*variety 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0 0/divisor=2;
contrast 'A vs B,C in V1'  
method 1 -.5 -.5 method*variety 1 0 0 0 0 -.5 0 0 0 0 -.5 0 0 0 0;
contrast 'A vs B,C in V1'  
method 2 -1 -1 method*variety 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0 0;
run;
run;

proc glimmix data=factorial;
class method variety;
model yield=method|variety;
estimate 'A vs B,C in V1'  
method 2 -1 -1 method*variety 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0 0,
'A vs B,C in V2'  
method 2 -1 -1 method*variety 0 2 0 0 0 0 -1 0 0 0 0 -1 0 0 0,
'A vs B,C in V3'  
method 2 -1 -1 method*variety 0 0 2 0 0 0 0 -1 0 0 0 0 -1 0 0,
'A vs B,C in V4'  
method 2 -1 -1 method*variety 0 0 0 2 0 0 0 0 -1 0 0 0 0 -1 0/divisor=2;
run;

proc glimmix data=factorial;
class method variety;
model yield=method|variety;
contrast 'A vs B,C by Variety interaction'  
method*variety 1 0 0 0 -1 -.5 0 0 0 .5 -.5 0 0 0 .5,
method*variety 0 1 0 0 -1 0 -.5 0 0 .5 0 -.5 0 0 .5,
method*variety 0 0 1 0 -1 0 0 -.5 0 .5 0 0 -.5 0 .5,
method*variety 0 0 0 1 -1 0 0 0 -.5 .5 0 0 0 -.5 .5;
contrast 'A vs B,C at v1-4'  
method*variety 1 0 0 -1 0 -.5 0 0 .5 0 -.5 0 0 .5 0,
method*variety 0 1 0 -1 0 0 -.5 0 .5 0 0 -.5 0 .5 0,
method*variety 0 0 1 -1 0 0 0 -.5 .5 0 0 0 -.5 .5 0;
run;
run;
proc glimmix data=factorial;
class method variety;
model yield=method|variety;
contrast 'A vs B,C by V1 vs v5'  
method*variety 1 0 0  0 -1  -.5 0 0  0 .5  -.5 0 0 0 .5 ;
contrast 'A vs B,C by V2 vs v5'  
method*variety 0 1 0  0 -1  0 -.5 0 0 .5 0 -.5 0 0 .5;
contrast 'A vs B,C by V3 vs v5'  
method*variety 0 0 1  0 -1  0 0 -.5 0 .5 0 0 -.5  0 .5;
contrast 'A vs B,C by V4 vs v5'  
method*variety 0 0 0  1 -1  0 0 0 -.5 .5 0 0 0 -.5 .5;
run;
