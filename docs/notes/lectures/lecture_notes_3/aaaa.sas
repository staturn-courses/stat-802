PROC IMPORT OUT= WORK.aaaa 
            DATAFILE= "C:\Users\Reka\Documents\Teaching\Stat850\Fall_201
7\SAS\Part1\gpa.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
