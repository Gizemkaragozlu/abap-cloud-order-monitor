CLASS zcl_order_monitor_console DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.


CLASS zcl_order_monitor_console IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(processes) = VALUE zcl_order_alert_rules=>ty_processes(
      ( sales_order          = `SO-1000`
        sales_org            = `1000`
        sold_to              = `C-100`
        order_date           = `20261116`
        order_status         = `OPEN`
        blocked              = abap_false
        delivery_doc         = `DEL-1000`
        delivery_due_date    = `20261120`
        delivery_status      = `OPEN`
        billing_doc          = `BILL-1000`
        billing_date         = `20261122`
        billing_status       = `OPEN`
        payment_due_date     = `20261210`
        payment_status       = `OPEN`
        amount               = `1250.00`
        currency             = `EUR` )
      ( sales_order          = `SO-1001`
        sales_org            = `1000`
        sold_to              = `C-200`
        order_date           = `20261110`
        order_status         = `BLOCKED`
        blocked              = abap_true
        blocked_reason       = `Credit limit exceeded`
        delivery_doc         = `DEL-1001`
        delivery_due_date    = `20261125`
        delivery_status      = `OPEN`
        payment_status       = `OPEN`
        amount               = `980.50`
        currency             = `EUR` )
      ( sales_order          = `SO-1002`
        sales_org            = `2000`
        sold_to              = `C-300`
        order_date           = `20261101`
        order_status         = `OPEN`
        delivery_doc         = `DEL-1002`
        delivery_due_date    = `20261124`
        delivery_actual_date = `20261125`
        delivery_status      = `DONE`
        billing_doc          = `BILL-1002`
        billing_date         = `20261125`
        billing_status       = `OPEN`
        payment_due_date     = `20261205`
        payment_status       = `OPEN`
        amount               = `450.00`
        currency             = `EUR` ) ).

    DATA(rules) = zcl_order_alert_rules=>rule_catalog( ).
    DATA(results) = zcl_order_alert_rules=>evaluate_all(
      processes = processes
      rules     = rules
      today     = `20261126` ).

    out->write( |Rules: { lines( rules ) }, alerts: { lines( results ) }| ).

    LOOP AT results INTO DATA(result).
      out->write( |[{ result-severity }] { result-rule_type } / { result-object_key }: { result-message }| ).
      out->write( |  dedup: { zcl_order_alert_rules=>dedup_key( result ) }| ).
      out->write( |  snapshot: { result-snapshot }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
