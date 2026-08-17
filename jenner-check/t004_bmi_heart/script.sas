/* Adapted from Codes/converted_BMI_using_heart.txt (the "Data Step" half --
   the file also ships a CASL wrapper of the identical logic). Original used
   SAS Data Studio template placeholders {{_dp_outputTable}}, {{_dp_outputCaslib}},
   {{_dp_inputTable}}, {{_dp_inputCaslib}}; substituted below with sashelp.heart,
   which is exactly the dataset this script's own filename says it targets --
   self-contained, no CAS session or mock table required. */
data bmi_out;
 set sashelp.heart (obs=50 keep=weight height);
 BMI=(weight/height**2)*703;
 keep weight height bmi bmi_group;
 if BMI=. then BMI_Group=.;
 if BMI<25 then BMI_Group=1;
 if BMI>=25 then BMI_Group=2;
run;

proc print data=bmi_out (obs=15); run;
proc freq data=bmi_out; tables bmi_group; run;
