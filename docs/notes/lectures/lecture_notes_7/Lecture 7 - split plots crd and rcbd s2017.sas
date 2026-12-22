options ps=64 ls=80;
data a;
do rep=1 to 3;
do i=1 to 4;
input a b y @@;
output;
end;
end;
datalines;
1 1 5.22 1 2 5.61 2 2 6.52 2 1 5.78
1 1 6.13 1 2 6.14 2 1 5.77 2 2 6.23
2 2 5.81 2 1 6.43 1 1 5.49 1 2 4.60
;
proc print;
run;
*split plot CRD;

proc mixed method=type3;
class rep a b;
model y=a b a*b;
random rep*a;
run;

*split plot RCBD;
data b;
do block=1 to 5;
do a=1 to 3;
do b=1 to 4;
input y @@;
output;
end;
end;
end;
datalines;
21.7 18.8 25.0 24.3
26.3 19.8 21.6 25.7
17.5 15.2 15.5 15.6
20.8 14.5 18.1 22.0
23.1 16.0 20.0 21.1
18.5 14.6 17.2 17.2
18.2 14.2 18.7 20.3
20.0 22.5 21.2 23.1
21.2 17.7 19.9 19.9
25.2 17.9 20.9 23.0
20.3 13.7 18.0 17.0
18.6 13.5 15.5 15.5
17.8 14.5 15.9 18.6
17.3 14.4 19.8 16.3
13.0 10.0 15.0 16.3
;
run;

*split plot analysis RCBD with fixed blocks;
proc mixed method=type3;
class block A B;
model y=block A B A*B;
random block*A;
run;
*split plot analysis RCBD with random blocks;
proc glimmix;
class block A B;
model y= A B A*B;
random block block*A;
run;

*adding lsmeans statement to fixed block;
proc glimmix;
class block A B;
model y=block A B A*B;
random  block*A;
lsmeans a b a*b/diff;
run;




*adding ddfm=satterth option to fixed block analysis;
proc glimmix;
class block A B;
model y=block A B A*B/ddfm=kr;
random block*A;
lsmeans a b a*b/pdiff;
run;







