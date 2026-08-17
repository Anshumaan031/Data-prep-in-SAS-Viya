/* cap input rows for the captured run */
options obs=100;

cas mySession;
libname mycas cas;

/* Mock contact-update feed, pre-sorted by FullName/Address/UpdatedDate.
   Alice Nguyen has two updates at the same address (an older and a newer
   record) -- last.Address should keep only the most recent one and drop
   the stale duplicate. Ben Alvarez has a single record and always survives. */
data mycas.contacts_updates (caslib=casuser);
  length FullName $30 Address $40 Phone $12;
  input FullName & $30. Address & $40. UpdatedDate :date9. Phone $;
  format UpdatedDate date9.;
  datalines;
Alice Nguyen    100 Elm St    01JAN2024 555-0100
Alice Nguyen    100 Elm St    15JUN2024 555-0199
Ben Alvarez     200 Oak Ave   03MAR2024 555-0200
Carla Diaz      300 Pine Rd   10FEB2024 555-0300
;
run;
