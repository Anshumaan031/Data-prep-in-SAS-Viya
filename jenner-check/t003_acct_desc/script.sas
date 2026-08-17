/* Adapted from Codes/data_step_ACCT_DESC.txt.
   Original used SAS Data Studio template placeholders {{_dp_outputTable}},
   {{_dp_outputCaslib}}, {{_dp_inputTable}}, {{_dp_inputCaslib}} -- substituted
   with a live caslib and a mock ACCT_TYPE input table below. */
data mycas.acct_desc (caslib=casuser);
 set mycas.accounts_raw (caslib=casuser);
 length ACCT_DESC $20;
 if ACCT_TYPE="" then ACCT_DESC="Unknown";
 if ACCT_TYPE="SAV" then ACCT_DESC="Savings";
 if ACCT_TYPE= "MM" then ACCT_DESC="Money Market";
 if ACCT_TYPE="CHK" then ACCT_DESC="Checking";
 run;

proc print data=mycas.acct_desc (caslib=casuser); run;
