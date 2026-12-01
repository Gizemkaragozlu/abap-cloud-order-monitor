CLASS zcl_order_alert_job DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    "! Application job main class. Public attributes are selection parameters.
    INTERFACES if_apj_rt_run.
    INTERFACES if_apj_dt_defaults.
    INTERFACES if_oo_adt_classrun.

    DATA check_date TYPE d.
    DATA sales_org  TYPE c LENGTH 4.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_run_result,
        evaluated  TYPE i,
        new        TYPE i,
        duplicates TYPE i,
      END OF ty_run_result.

    METHODS run
      RETURNING
        VALUE(result) TYPE ty_run_result.

    METHODS to_text
      IMPORTING
        result        TYPE ty_run_result
      RETURNING
        VALUE(text)   TYPE string.

    METHODS write_log
      IMPORTING
        result        TYPE ty_run_result
      RAISING
        cx_bali_runtime.
ENDCLASS.


CLASS zcl_order_alert_job IMPLEMENTATION.
  METHOD if_apj_dt_defaults~fill_attribute_defaults.
    IF check_date IS INITIAL.
      check_date = sy-datum.
    ENDIF.
  ENDMETHOD.


  METHOD if_apj_rt_run~execute.
    DATA(result) = run( ).

    TRY.
        write_log( result ).
      CATCH cx_bali_runtime INTO DATA(log_error).
        RAISE EXCEPTION TYPE cx_apj_rt_content
          EXPORTING
            previous = log_error.
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    out->write( to_text( run( ) ) ).
  ENDMETHOD.


  METHOD run.
    "! TODO Faz 1b: read processes from ZC_ORDER_FLOW instead of the sample
    "! provider, and apply sales_org as a filter.
    DATA(store) = NEW zcl_order_alert_store_memory( ).

    result = zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = check_date
      store     = store ).
  ENDMETHOD.


  METHOD write_log.
    DATA(log) = cl_bali_log=>create_with_header(
      header = cl_bali_header_setter=>create(
        object    = 'ZORDER_MONITOR'
        subobject = 'ALERT_JOB' ) ).

    log->add_item( cl_bali_free_text_setter=>create(
      severity = if_bali_constants=>c_severity_status
      text     = CONV cl_bali_free_text_setter=>ty_text( to_text( result ) ) ) ).

    cl_bali_log_db=>get_instance( )->save_log(
      log                        = log
      assign_to_current_appl_job = abap_true ).
  ENDMETHOD.


  METHOD to_text.
    text = |Order alert job: evaluated { result-evaluated }, new { result-new }, duplicates { result-duplicates }|.
  ENDMETHOD.
ENDCLASS.
