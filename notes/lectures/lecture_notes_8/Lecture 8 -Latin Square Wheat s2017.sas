options ps=70 ls=70;
data wheat;
input row @@;
do col=1 to 4;
input variety $ yield @@;
OUTPUT;
end;

datalines;
1 C 10.5 D 7.7 B 12.0 A 13.2
2 B 11.1 A 12.0 C 10.3 D 7.5
3 D 5.8 C 12.2 A 11.2 B 13.7
4 A 11.6 B 12.3 D 5.9 C 10.2
;
RUN;
*random rows and columns;
proc glimmix;
class row col variety;
model yield=variety;
random row col;
lsmeans variety/diff;
run;
*fixed rows and columns;
proc glimmix;
class row col variety;
model yield=row col variety;
lsmeans variety/diff;
run;

