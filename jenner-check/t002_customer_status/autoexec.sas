/* cap input rows for the captured run */
options obs=100;

cas mySession;
libname mycas cas;

/* Mock input mirroring the CUSTOMER_ID column the repo's customers.sas7bdat
   is keyed on -- small enough to show both branches of the classification
   (CUSTOMER_ID > 8000 vs not). */
data mycas.customers_raw (caslib=casuser);
  input CUSTOMER_ID FirstName $ LastName $;
  datalines;
7001 Alice Nguyen
7502 Marco Silva
8000 Priya Rao
8001 Kevin Brooks
8420 Fiona Chan
9110 Hannah Diaz
;
run;
