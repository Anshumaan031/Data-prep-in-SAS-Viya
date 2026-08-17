/* cap input rows for the captured run */
options obs=100;

cas mySession;
libname mycas cas;

/* Mock accounts table covering all four ACCT_TYPE branches the script
   checks: blank/unknown, SAV, MM, CHK. The last row omits ACCT_TYPE
   entirely (via the :$3. informat) so it reads as a genuine blank rather
   than the literal string "." -- that's what the script's
   ACCT_TYPE="" branch is checking for. */
data mycas.accounts_raw (caslib=casuser);
  input ACCT_ID ACCT_TYPE :$3.;
  datalines;
101 SAV
102 MM
103 CHK
104 SAV
105
;
run;
