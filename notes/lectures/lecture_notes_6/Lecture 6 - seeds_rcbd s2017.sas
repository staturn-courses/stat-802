OPTIONS LINESIZE=56;
DATA seeds;
    length Chem $ 20;
DO TREAT    =1 TO 5;
DO REP=1 TO 5;
 INPUT FAIL @@;
 IF TREAT = 1 THEN Chem="Check";
 IF TREAT = 2 THEN Chem="Arasan";
 IF TREAT = 3 THEN Chem="Spergon";
 IF TREAT = 4 THEN Chem="Semesan";
 IF TREAT = 5 THEN Chem="Fermate"; 
 Emerge=100-FAIL;
 OUTPUT;
END;END;
 datalines;
 8 10 12 13 11
 2  6  7 11  5
 4 10  9  8 10
 3  5  9 10  6
 9  7  5  5  3
 ;
 run;
*Alternative way to read in data;
DATA seeds;
    length Chem $ 20;
DO CHEM    ="Check","Arasan","Spergon","Semesan","Fermate";
DO REP=1 TO 5;
 INPUT FAIL @@;
 Emerge=100-FAIL;
 OUTPUT;
END;END;
 datalines;
 8 10 12 13 11
 2  6  7 11  5
 4 10  9  8 10
 3  5  9 10  6
 9  7  5  5  3
 ;
 run;
 proc print;
 run;
Proc glimmix data=seeds;
Class Chem Rep;
MODEL Emerge = Chem rep;
run;

*fixed blocks;
Proc glimmix data=seeds;
Class Chem Rep;
MODEL Emerge = Chem rep;
LSMEANS Chem /diff=control ('Check') adjust=dunnett;
run;

*random blocks;
Proc glimmix data=seeds;
Class Chem Rep;
MODEL Emerge = Chem;
random rep;
LSMEANS Chem /diff=control ('Check') adjust=dunnett;
run;

