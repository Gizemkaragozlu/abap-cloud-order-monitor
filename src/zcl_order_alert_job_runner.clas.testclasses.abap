CLASS ltcl_runner DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS first_run_saves_alerts FOR TESTING.
    METHODS second_run_is_idempotent FOR TESTING.
    METHODS new_day_creates_new_alerts FOR TESTING.
ENDCLASS.


CLASS ltcl_runner IMPLEMENTATION.
  METHOD first_run_saves_alerts.
    zcl_order_alert_store_memory=>reset( ).
    DATA(store) = NEW zcl_order_alert_store_memory( ).

    DATA(report) = zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = '20261126'
      store     = store ).

    cl_abap_unit_assert=>assert_equals( act = report-evaluated exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = report-new exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = report-duplicates exp = 0 ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( zcl_order_alert_store_memory=>all( ) )
      exp = 2 ).
  ENDMETHOD.


  METHOD second_run_is_idempotent.
    zcl_order_alert_store_memory=>reset( ).
    DATA(store) = NEW zcl_order_alert_store_memory( ).

    zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = '20261126'
      store     = store ).

    DATA(report) = zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = '20261126'
      store     = store ).

    cl_abap_unit_assert=>assert_equals( act = report-evaluated exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = report-new exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = report-duplicates exp = 2 ).
  ENDMETHOD.


  METHOD new_day_creates_new_alerts.
    zcl_order_alert_store_memory=>reset( ).
    DATA(store) = NEW zcl_order_alert_store_memory( ).

    zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = '20261126'
      store     = store ).

    DATA(report) = zcl_order_alert_job_runner=>run(
      processes = zcl_order_flow_sample=>processes( )
      rules     = zcl_order_alert_rules=>rule_catalog( )
      today     = '20261127'
      store     = store ).

    cl_abap_unit_assert=>assert_equals( act = report-new exp = 2 ).
    cl_abap_unit_assert=>assert_equals(
      act = lines( zcl_order_alert_store_memory=>all( ) )
      exp = 4 ).
  ENDMETHOD.
ENDCLASS.
