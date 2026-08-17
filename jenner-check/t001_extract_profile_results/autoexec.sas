/* cap input rows for the captured run */
options obs=100;

/* Mock profile_results_table: a small, hand-built stand-in for the output
   of CAS action dataDiscover.profile (SAS Data Preparation 2.2). Real
   profile runs emit hundreds of RowId-coded metric rows per column; this
   is a minimal slice covering one table-info group (ColumnId=-1) and two
   column groups (CUSTOMER_ID numeric, CUSTOMER_NAME character) so the
   script's select/when RowId dispatch and BY-group output logic all fire.
   CharValue uses the :$256. informat so a truly blank field reads as ''
   (not the literal string '.') -- format_name='' is what the script's
   get_metric_value logic checks to decide num vs char handling. */
data profile_results_table;
  length CharValue $256;
  input ColumnId RowId Count DoubleValue CharValue :$256.;
  datalines;
-1 1 25 .
-1 4 1621500000000000 .
-1 5 1621500000000000 .
-1 11 . . public
-1 12 . . customers
0 999 . .
0 1000 . . CUSTOMER_ID
0 1001 9 .
0 1003 . . DoubleValue
0 1004 5 8001
0 1006 . 8025
0 1008 . 8012.4
0 1009 . 8012
0 1010 . 8001
0 1013 0 .
0 1014 0 .
0 1021 1 .
0 1022 . 7.3
0 1024 100 .
0 1025 25 .
0 1029 0 .
0 1030 0 .
0 1031 25 .
0 1032 0 .
0 1033 0 .
0 1034 1031 .
0 1035 100 .
0 1037 8 .
0 1038 1 .
0 1040 . 0
0 1041 . 100
1 999 . .
1 1000 . . CUSTOMER_NAME
1 1001 1 .
1 1003 . . CharValue
1 1004 6 . Smith
1 1013 1 .
1 1014 0 .
1 1018 12 . Smith
1 1021 0 .
1 1024 100 .
1 1025 22 .
1 1029 0 .
1 1030 0 .
1 1031 0 .
1 1032 0 .
1 1033 25 .
1 1034 1033 .
1 1035 100 .
1 1037 40 .
1 1038 2 .
1 1040 . 4
1 1041 . 88
;
run;
