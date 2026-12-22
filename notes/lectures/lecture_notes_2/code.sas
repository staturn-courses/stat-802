PROC IMPORT OUT= WORK.stat802 
            DATAFILE= "C:\Users\howardr\Documents\Stat802\Rekas_files\le
cture_notes_2\doughnut_data.csv" 
            DBMS=CSV REPLACE;
     GETNAMES=YES;
     DATAROW=2; 
RUN;
