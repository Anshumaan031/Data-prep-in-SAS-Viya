/* Adapted from Codes/Code-Sort.txt.
   Original used SAS Data Studio template placeholders {{_dp_outputTable}},
   {{_dp_outputCaslib}}, {{_dp_inputTable}}, {{_dp_inputCaslib}} -- substituted
   below with a live caslib and a mock contacts table. This transform relies
   on the DATA step's set-with-by-statement CAS optimization: a BY statement
   on a SET causes CAS to sort the rows on the BY variables, so this is
   Data Studio's "Sort" building block. */
data mycas.contacts_sorted_out (caslib=casuser);
     set mycas.contacts_unsorted (caslib=casuser);
	by PostalCode LastName;
run;

proc print data=mycas.contacts_sorted_out (caslib=casuser); run;
