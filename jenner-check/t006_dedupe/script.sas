/* Adapted from Codes/Code-DeDupe.txt.
   Original used SAS Data Studio template placeholders {{_dp_outputTable}},
   {{_dp_outputCaslib}}, {{_dp_inputTable}}, {{_dp_inputCaslib}} -- substituted
   below with a live caslib and a mock contacts table carrying duplicate
   FullName/Address rows at different UpdatedDate values, presorted the way
   this transform's BY statement requires. */
data mycas.contacts_deduped (caslib=casuser);
 set mycas.contacts_updates (caslib=casuser);
	by FullName Address UpdatedDate;
	if last.Address then output;
run;

proc print data=mycas.contacts_deduped (caslib=casuser); run;
