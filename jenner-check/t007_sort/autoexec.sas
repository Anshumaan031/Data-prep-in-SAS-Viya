/* cap input rows for the captured run */
options obs=100;

cas mySession;
libname mycas cas;

/* Pre-sorted by PostalCode/LastName. In real SAS Viya CAS, a BY statement
   on a plain SET (no PROC SORT) triggers CAS's on-the-fly by-group
   partitioning, so this script's author didn't need to sort first; Jenner's
   CAS DATA step currently requires the input already sorted the way a
   client-side SAS DATA step would, so the input is pre-ordered here to
   exercise the same BY-group logic the script expresses. */
data mycas.contacts_unsorted (caslib=casuser);
  length LastName $20 PostalCode $10;
  input PostalCode $ LastName $;
  datalines;
10001 Alvarez
10001 Wu
53703 Petrov
94110 Diaz
94110 Nguyen
;
run;
