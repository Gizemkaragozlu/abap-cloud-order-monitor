CLASS zcl_order_alert_job_runner DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_report,
        evaluated  TYPE i,
        new        TYPE i,
        duplicates TYPE i,
      END OF ty_report.

    CLASS-METHODS run
      IMPORTING
        processes       TYPE zcl_order_alert_rules=>ty_processes
        rules           TYPE zcl_order_alert_rules=>ty_rules
        today           TYPE d OPTIONAL
        store           TYPE REF TO zif_order_alert_store
      RETURNING
        VALUE(report)   TYPE ty_report.
ENDCLASS.


CLASS zcl_order_alert_job_runner IMPLEMENTATION.
  METHOD run.
    DATA(evaluated) = zcl_order_alert_rules=>evaluate_all(
      processes = processes
      rules     = rules
      today     = today ).

    report-evaluated = lines( evaluated ).

    DATA(existing) = store->open_keys( ).
    DATA fresh TYPE zcl_order_alert_rules=>ty_results.

    LOOP AT evaluated INTO DATA(result).
      DATA(key) = zcl_order_alert_rules=>dedup_key( result ).

      IF line_exists( existing[ table_line = key ] ).
        report-duplicates += 1.
        CONTINUE.
      ENDIF.

      APPEND result TO fresh.
      INSERT key INTO TABLE existing.
    ENDLOOP.

    report-new = store->save_new_alerts( fresh ).
  ENDMETHOD.
ENDCLASS.
