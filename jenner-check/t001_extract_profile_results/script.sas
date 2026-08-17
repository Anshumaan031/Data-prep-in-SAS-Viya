/* ***************************************************************** */
/* Extract Data Profile results into separate tables                 */
/*                                                                   */
/* This SAS DATA step reads a profile results table created by       */
/* CAS action dataDiscover.profile, which is part                    */
/* SAS Data Preparation 2.2, and extracts the information into the   */
/* following tables make reporting easier:                           */
/*   - profile_results_column_metrics                                */
/*   - profile_results_tableinfo                                     */
/*   - profile_results_frequencies_high                              */
/*   - profile_results_frequencies_low                               */
/*   - profile_results_patterns_high                                 */
/*   - profile_results_patterns_low                                  */
/*   - profile_results_idanalysis                                    */
/*   - profile_results_outliers_high                                 */
/*   - profile_results_outliers_low                                  */
/*                                                                   */
/*                                                                   */
/* DEVELOPMENT/MAINTENANCE HISTORY                                   */
/* DATE        BY          NOTE                                      */
/* 21MAY2018   SNLWIH      Initial version                           */
/* ***************************************************************** */

/* ***************************************************************** */
/*  Copyright (c) 2018 by SAS Institute Inc., Cary, NC 27513 USA     */
/*  ---All Rights Reserved.                                          */
/* ***************************************************************** */


/* The program assumes the results from the dataDiscovery.profile    */
/* action are stored in a table called profile_results_table and     */
/* that this table is stored in the default library.                 */
/*                                                                   */
/* When this DATA step runs in CAS it takes advantage of the fact    */
/* that a set-statement with a by-statement sorts the rows on all    */
/* the variables listed in the by-statement.                         */
/* If this DATA step is run in the SAS client, the input data needs  */
/* to be sorted first as follows:                                    */
/*   proc sort data=profile_results_table; by ColumnId RowId; run;   */

data profile_results_column_metrics
        (keep=
            column_name datatype unique_threshold_reached
            max_num max_char max_length_char mean_num median_num
            min_num min_char min_length_char mode_num mode_char mode_count
            blanks_count nulls_count nulls_pct
            patterns_unique_count patterns_unique_pct
            pk_candidate
            stddev_num stderr_num
            unique_count unique_pct
            actual_boolean_count actual_date_count actual_integer_count
            actual_real_count actual_string_count
            actual_column_type actual_column_type_pct
            blanks_pct
            column_phys_width column_phys_position
            format_name format_num_decimals
         )
     profile_results_tableinfo
         (keep=table_source_caslib_name table_source_table_name table_creation_date table_modification_date table_nrows)
     profile_results_frequencies_high
         (keep=column_name column_type freq_value_num freq_value_char freq_count)
     profile_results_frequencies_low
         (keep=column_name column_type freq_value_num freq_value_char freq_count)
     profile_results_patterns_high
         (keep=column_name column_type pattern_char pattern_count)
     profile_results_patterns_low
         (keep=column_name column_type pattern_char pattern_count)
     profile_results_idanalysis
         (keep=column_name column_type id_type id_score)
     profile_results_outliers_high
         (keep=column_name column_type outlier_value_num outlier_value_char outlier_count)
     profile_results_outliers_low
         (keep=column_name column_type outlier_value_num outlier_value_char outlier_count)
     ;

   /* Use length statement to define column order.                 */
   /* Note that keep= only specifies which variables to output,      */
   /* but does not specify the physical order in the output table    */
    length
        table_source_caslib_name $256
        table_source_table_name $256
        table_creation_date 8
        table_modification_date 8
        table_nrows 8

        column_name $256
        column_type $8
        datatype $10
        unique_threshold_reached $1
        max_num 8
        max_char $32
        max_length_char 8
        mean_num 8
        median_num 8
        min_num 8
        min_char $256
        min_length_char 8
        mode_num 8
        mode_char $256
        mode_count 8
        blanks_count 8
        blanks_pct 8
        nulls_count 8
        nulls_pct 8
        patterns_unique_count 8
        patterns_unique_pct 8
        pk_candidate $1
        stddev_num 8
        stderr_num 8
        unique_count 8
        unique_pct 8
        actual_boolean_count 8
        actual_date_count 8
        actual_integer_count 8
        actual_real_count 8
        actual_string_count 8
        actual_column_type $32
        actual_column_type_pct 8
        column_phys_width 8
        column_phys_position 8
        format_name $32
        format_num_decimals 8

        freq_value_num 8
        freq_value_char $256
        freq_count 8

        pattern_char $256
        pattern_count 8

        id_type $256
        id_score 8

        outlier_value_num 8
        outlier_value_char $256
        outlier_count 8

        /* following variables are not output to tables */
        _metric_values_col $32
        _value_num 8
        _value_char $256
        ;
    format
        table_creation_date datetime.
        table_modification_date datetime.
        ;
    retain
        column_name column_type datatype unique_threshold_reached
        max_num max_char max_length_char mean_num median_num
        min_num min_char min_length_char mode_num mode_char mode_count
        blanks_count nulls_count nulls_pct patterns_unique_count patterns_unique_pct
        pk_candidate
        stddev_num stderr_num
        unique_count unique_pct
        actual_boolean_count actual_date_count actual_integer_count actual_real_count actual_string_count
        actual_column_type actual_column_type_pct
        blanks_pct
        column_phys_width column_phys_position
        format_num_decimals format_name
        _metric_values_col
        ;
    retain
        table_source_caslib_name table_source_table_name table_creation_date table_modification_date table_nrows
        ;

    /* Assumptions around Profile Results Table:
        + Records are grouped by ColumnId
        + Records are sorted by RowId within each group of ColumnId
            + This is needed as the algorithm needs to have specific records before it
              can process subsequent record.
            + Here are a few examples of why this is important.
                + RowId=1003 needs to be found first, otherwise the algorithm does not know
                  in which column to find the metric value.
                + RowId=999 is created if the column had a format associated. If the format was
                  associated with a numeric value, certain metrics are always found in column
                  CharValue, despite the fact that RowId=1003 points to DoubleValue.
   */
    set profile_results_table;
    by ColumnId RowId;

    if first.ColumnId then do;

        if ColumnId = -1 then do;
            /* Table related info. No special initialization work to do */
        end;
        else do;
            /* Column related info */
            call missing(column_name, column_type, datatype, unique_threshold_reached,
                         datatype, max_num, max_char, max_length_char, mean_num, median_num, min_num, min_char, min_length_char,
                         mode_num, mode_char, mode_count, blanks_count, nulls_count, nulls_pct,
                         patterns_unique_count, patterns_unique_pct,
                         pk_candidate, stddev_num, stderr_num, unique_count, unique_pct,
                         actual_boolean_count, actual_date_count, actual_integer_count, actual_real_count, actual_string_count,
                         actual_column_type, blanks_pct, column_phys_width, column_phys_position, format_num_decimals, format_name
                        );
            call missing(_metric_values_col);
            actual_column_type_pct = 100;
        end;

    end; /* if first.ColumnId then do; */

    if ColumnId = -1 then do;
        /* Table info, we only capture a subset of the info */
        select (rowid);
            when(1)  table_nrows = Count;
            when(4)  table_creation_date = Count/1e6; /* CAS datetimes are stored without decimals */
            when(5)  table_modification_date = Count/1e6; /* CAS datetimes are stored without decimals */
            when(11) table_source_caslib_name = CharValue; /* Note that this field is empty when table was not directly loaded from persisted storage */
            when(12) table_source_table_name = CharValue; /* Note that this field is empty when table was not directly loaded from persisted storage */
            otherwise; /* Other table info records are ignored */
        end;
    end; /* if ColumnId = -1 then do; */
    else do;
        /* Column related info */
        select (rowid);
            when( 999) format_name = CharValue; /* Note that format w.d for column in CAS table */
                                                /* is currently reports by CAS as Fw.d.               */
            when(1000) column_name = CharValue;
            when(1001) do;
                select(Count);
                    when(1)   datatype = "CHAR";
                    when(2)   datatype = "VARCHAR";
                    when(3)   datatype = "DATE";
                    when(4)   datatype = "DATETIME";
                    when(5)   datatype = "DECQUAD";
                    when(6)   datatype = "DECSEXT";
                    when(7)   datatype = "DOUBLE";
                    when(8)   datatype = "INT32";
                    when(9)   datatype = "INT64";
                    when(10)  datatype = "TIME";
                    otherwise datatype = "_UNKNOWN_";
                end;
                /* Only distinghuish between numeric or character for retrieving metric value */
                if Count in (1,2) then column_type="char";
                else if Count in (5,6,7,8,9) then column_type="num";
                else column_type="_other_"; /* TODO: Handle other data types once CAS supports them */
            end;
            when(1002) do;
               /* Skip this metric as it always shows the same value as the number of records in the input table,
                  which is already reported by ColumnId=-1 and RowId=1.

                  In future when CAS officially supports arrays of values in a single column, this specific metric
                  might become useful. At that time evaluate the need for this metric.
               */
            end;
            when(1003) do;
                /* Name of the column containing the profiled column metric values. */
                _metric_values_col = CharValue;
            end;
            when(1004) do;
                /* High frequency distribution */
                link get_metric_value;

                select (column_type);
                    when("num") do;
                        if format_name ='' then freq_value_num = _value_num;
                        else do;
                            freq_value_char = _value_char;
                            freq_value_num = .;
                        end;
                    end;
                    when("char") do;
                        freq_value_char = _value_char;
                    end;
                    otherwise;
                end; /* select (column_type); */

                freq_count = Count;
                output profile_results_frequencies_high;
            end;
            when(1005) do;
                /* Low frequency distribution */
                link get_metric_value;

                select (column_type);
                    when("num") do;
                        if format_name ='' then freq_value_num = _value_num;
                        else do;
                            freq_value_char = _value_char;
                            freq_value_num = .;
                        end;
                    end;
                    when("char") do;
                        freq_value_char = _value_char;
                    end;
                    otherwise;
                end; /* select (column_type); */

                freq_count = Count;
                output profile_results_frequencies_low;
            end;
            when(1006) do;
                link get_metric_value;
                if column_type="num" then max_num = _value_num;
                                     else max_char = _value_char;
                end;
            when(1007) max_length_char = Count;
            when(1008) mean_num = DoubleValue;
            when(1009) median_num = DoubleValue;
            when(1010) do;
                link get_metric_value;
                if column_type="num" then min_num = _value_num;
                                     else min_char = _value_char;
            end;
            when(1011) min_length_char = Count;
            when(1012) do;
                link get_metric_value;
                if column_type="num" then mode_num = _value_num;
                                     else mode_char = _value_char;
                mode_count = Count;
            end;
            when(1013) blanks_count = Count;
            when(1014) nulls_count = Count;
            when(1015) do;
                /* Skip this record. Deprecated in SAS Data Quality 3.4, replaced by RowId=1040. */
            end;
            when(1016) do;
                 link get_metric_value;
                 if column_type="num" then outlier_value_num = _value_num;
                                      else outlier_value_char = _value_char;
                 outlier_count = Count;
                 output profile_results_outliers_high;
            end;
            when(1017) do;
                link get_metric_value;
                if column_type="num" then outlier_value_num = _value_num;
                                     else outlier_value_char = _value_char;
                outlier_count = Count;
                output profile_results_outliers_low;
            end;
            when(1018) do;
                pattern_char = CharValue;
                pattern_count = Count;
                output profile_results_patterns_high;
            end;
            when(1019) do;
                pattern_char = CharValue;
                pattern_count = Count;
                output profile_results_patterns_low;
            end;
            when(1020) patterns_unique_count = Count;
            when(1021) do;
                if count ne 0 then pk_candidate = "Y";
                              else pk_candidate = "N";
            end;
            when(1022) stddev_num = DoubleValue;
            when(1023) stderr_num = DoubleValue;
            when(1024) do;
                if Count=100 then unique_threshold_reached = "N";
                             else unique_threshold_reached = "Y";
             end;
            when(1025) unique_count = Count;
            when(1026) do;
                /* Skip this record. Deprecated in SAS Data Quality 3.4, replaced by RowId=1041. */
            end;
            when(1027) do;
                /* Skip this record. Deprecated in SAS Data Quality 3.4, replaced by RowId=1042. */
            end;
            when(1028) do;
                id_type = CharValue;
                id_score = DoubleValue;
                output profile_results_idanalysis;
            end;
            when(1029) actual_boolean_count = Count;
            when(1030) actual_date_count = Count;
            when(1031) actual_integer_count = Count;
            when(1032) actual_real_count = Count;
            when(1033) actual_string_count = Count;
            when(1034) do;
                select(Count);
                    when(1029) actual_column_type = "BOOLEAN";
                    when(1030) actual_column_type = "DATE";
                    when(1031) actual_column_type = "INTEGER";
                    when(1032) actual_column_type = "REAL";
                    when(1033) actual_column_type = "STRING";
                    otherwise  actual_column_type = "_UNKNOWN_";
                end;
            end;
            when(1035) actual_column_type_pct = Count;
            when(1036) do;
                /* Skip this record. Deprecated in SAS Data Quality 3.4, replaced by RowId=1042. */
            end;
            when(1037) column_phys_width = Count;
            when(1038) column_phys_position = Count;
            when(1039) format_num_decimals = Count;
            when(1040) nulls_pct = DoubleValue;
            when(1041) unique_pct = DoubleValue;
            when(1042) pattern_unique_pct = DoubleValue;
            when(1043) blanks_pct = DoubleValue;

            otherwise do;
                put "WARNING: Unknown RowId found and skipped! RowId = " RowId " ColumnId = " ColumnId;
            end;
        end; /* select (rowid); */
    end; /* else do; */

    if last.ColumnId then do;
        if ColumnId = -1 then do;
            output profile_results_tableinfo;
        end;
        else do;
            output profile_results_column_metrics;
        end;
    end;

return;

get_metric_value:
    _value_char = CharValue;
    _value_num = DoubleValue;
return; /* get_metric_value: */

run;

proc print data=profile_results_tableinfo; run;
proc print data=profile_results_column_metrics; run;
proc print data=profile_results_frequencies_high; run;
