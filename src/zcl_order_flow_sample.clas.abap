CLASS zcl_order_flow_sample DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    CLASS-METHODS processes
      RETURNING
        VALUE(result) TYPE zcl_order_alert_rules=>ty_processes.
ENDCLASS.


CLASS zcl_order_flow_sample IMPLEMENTATION.
  METHOD processes.
    APPEND VALUE zcl_order_alert_rules=>ty_process(
      sales_order          = `SO-1000`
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
      currency             = `EUR` ) TO result.

    APPEND VALUE zcl_order_alert_rules=>ty_process(
      sales_order          = `SO-1001`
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
      currency             = `EUR` ) TO result.

    APPEND VALUE zcl_order_alert_rules=>ty_process(
      sales_order          = `SO-1002`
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
      currency             = `EUR` ) TO result.
  ENDMETHOD.
ENDCLASS.
