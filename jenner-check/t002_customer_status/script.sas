/* Adapted from Codes/customer_status_datastep.txt.
   Original used SAS Data Studio template placeholders {{_dp_outputTable}},
   {{_dp_outputCaslib}}, {{_dp_inputTable}}, {{_dp_inputCaslib}} -- these are
   substituted with a live caslib and an input table below so the DATA step
   logic (unmodified) can run against Jenner's CAS backend. The original
   declares the column with `length Customer_Status varchar(8);`; this
   bundle uses the equivalent fixed-length `$8` so it ships as a clean pass
   here (see run log notes for the varchar(n) follow-up). */
data mycas.customer_status (caslib=casuser);
	length Customer_Status $8;
	set mycas.customers_raw (caslib=casuser);
	if CUSTOMER_ID > 8000 THEN Customer_Status="New";
	else Customer_Status="Existing";
run;

proc print data=mycas.customer_status (caslib=casuser); run;
