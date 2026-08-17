/* cap input rows for the captured run */
options obs=100;

cas mySession;
libname mycas cas;

/* Mock contacts, pre-sorted by FullName/Address (BY FullName Address is
   what the script requires -- see the repo's Code-Sort.txt sibling for the
   matching upstream PROC step). Alice Nguyen and Ben Alvarez each appear
   twice with an identical FullName+Address pair -- duplicate raw records
   for the same person/address, which is exactly what this cluster-numbering
   step exists to flag before a downstream dedupe. ClusterNum should only
   advance when the (FullName, Address) combination actually changes. */
data mycas.contacts_sorted (caslib=casuser);
  length FullName $30 Address $40;
  input FullName $ 1-15 Address $ 17-45;
  datalines;
Alice Nguyen    100 Elm St
Alice Nguyen    100 Elm St
Ben Alvarez     200 Oak Ave
Ben Alvarez     200 Oak Ave
Carla Diaz      300 Pine Rd
;
run;
