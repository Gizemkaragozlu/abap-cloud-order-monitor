CLASS zcl_order_monitor_console DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_order_monitor_console IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(processes) = zcl_order_flow_sample=>processes( ).
    DATA(rules)     = zcl_order_alert_rules=>rule_catalog( ).

    DATA(store) = NEW zcl_order_alert_store_memory( ).
    DATA(report) = zcl_order_alert_job_runner=>run(
      processes = processes
      rules     = rules
      today     = `20261126`
      store     = store ).

    out->write( |Rules: { lines( rules ) }, evaluated: { report-evaluated }, new: { report-new }, duplicates: { report-duplicates }| ).

    LOOP AT zcl_order_alert_store_memory=>all( ) INTO DATA(alert).
      out->write( |[{ alert-severity }] { alert-rule_type } / { alert-object_key }: { alert-message }| ).
      out->write( |  dedup: { zcl_order_alert_rules=>dedup_key( alert ) }| ).
      out->write( |  snapshot: { alert-snapshot }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
