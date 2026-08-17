/* Adapted from Codes/Code-Cluster.txt.
   Original used SAS Data Studio template placeholders {{_dp_outputTable}},
   {{_dp_outputCaslib}}, {{_dp_inputTable}}, {{_dp_inputCaslib}} -- substituted
   below with a live caslib and a mock FullName/Address contacts table,
   presorted the way a real Cluster transform's upstream Sort step would
   deliver it (see Code-Sort.txt / t007 in this same bundle set). */
data mycas.contacts_clustered (caslib=casuser);
 set mycas.contacts_sorted (caslib=casuser);
	retain "ClusterNum"n 0;
	by FullName Address;
	if first.Address then
	     "ClusterNum"n = "ClusterNum"n + 1;
run;

proc print data=mycas.contacts_clustered (caslib=casuser); run;
