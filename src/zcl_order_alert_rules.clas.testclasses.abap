CLASS ltcl_rules DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    METHODS empty_rules_no_alerts FOR TESTING.
    METHODS delivery_overdue FOR TESTING.
    METHODS delivered_no_alert FOR TESTING.
    METHODS payment_due_window FOR TESTING.
    METHODS blocked_order FOR TESTING.
    METHODS inactive_and_validity FOR TESTING.
    METHODS dedup_key_stable FOR TESTING.
    METHODS evaluate_all FOR TESTING.

    METHODS sample_process RETURNING VALUE(result) TYPE zcl_order_alert_rules=>ty_process.
    METHODS one_rule IMPORTING rule_type TYPE string
                      RETURNING VALUE(result) TYPE zcl_order_alert_rules=>ty_rule.
ENDCLASS.


CLASS ltcl_rules IMPLEMENTATION.
  METHOD empty_rules_no_alerts.
    DATA(process) = sample_process( ).
    DATA rules TYPE zcl_order_alert_rules=>ty_rules.

    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_initial( act = results ).
  ENDMETHOD.


  METHOD delivery_overdue.
    DATA(process) = sample_process( ).
    process-delivery_due_date = '20261120'.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_delivery_overdue ) TO rules.

    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_equals( act = lines( results ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals(
      act = results[ 1 ]-rule_type
      exp = zcl_order_alert_rules=>rule_delivery_overdue ).
    cl_abap_unit_assert=>assert_equals( act = results[ 1 ]-days_delta exp = 6 ).
    cl_abap_unit_assert=>assert_equals(
      act = zcl_order_alert_rules=>dedup_key( results[ 1 ] )
      exp = `SALES_ORDER#SO-1000#DELIVERY_OVERDUE#20261126` ).
  ENDMETHOD.


  METHOD delivered_no_alert.
    DATA(process) = sample_process( ).
    process-delivery_due_date    = '20261120'.
    process-delivery_actual_date = '20261125'.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_delivery_overdue ) TO rules.

    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_initial( act = results ).
  ENDMETHOD.


  METHOD payment_due_window.
    DATA(process) = sample_process( ).
    process-billing_doc      = `BILL-1`.
    process-payment_due_date = '20261128'.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_payment_due ) TO rules.

    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_equals( act = lines( results ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = results[ 1 ]-days_delta exp = 2 ).

    process-payment_due_date = '20261210'.
    results = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    cl_abap_unit_assert=>assert_initial( act = results ).

    process-payment_due_date = '20261128'.
    process-payment_date     = '20261125'.
    results = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    cl_abap_unit_assert=>assert_initial( act = results ).
  ENDMETHOD.


  METHOD blocked_order.
    DATA(process) = sample_process( ).
    process-blocked        = abap_true.
    process-blocked_reason = `Credit blocked`.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_order_blocked ) TO rules.

    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_equals( act = lines( results ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = results[ 1 ]-days_delta exp = 10 ).
    cl_abap_unit_assert=>assert_equals(
      act = results[ 1 ]-severity
      exp = zcl_order_alert_rules=>severity_high ).
  ENDMETHOD.


  METHOD inactive_and_validity.
    DATA(process) = sample_process( ).
    process-delivery_due_date = '20261120'.

    DATA rule TYPE zcl_order_alert_rules=>ty_rule.
    rule = one_rule( zcl_order_alert_rules=>rule_delivery_overdue ).
    DATA rules TYPE zcl_order_alert_rules=>ty_rules.

    rule-active = abap_false.
    APPEND rule TO rules.
    DATA(results) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    cl_abap_unit_assert=>assert_initial( act = results ).

    CLEAR rules.
    rule-active    = abap_true.
    rule-valid_from = '20261127'.
    APPEND rule TO rules.
    results = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    cl_abap_unit_assert=>assert_initial( act = results ).

    CLEAR rules.
    rule-valid_from = '00000000'.
    rule-valid_to   = '20261125'.
    APPEND rule TO rules.
    results = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    cl_abap_unit_assert=>assert_initial( act = results ).
  ENDMETHOD.


  METHOD dedup_key_stable.
    DATA(process) = sample_process( ).
    process-delivery_due_date = '20261120'.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_delivery_overdue ) TO rules.

    DATA(first) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).
    DATA(second) = zcl_order_alert_rules=>evaluate(
      process = process
      rules   = rules
      today   = '20261126' ).

    cl_abap_unit_assert=>assert_equals(
      act = zcl_order_alert_rules=>dedup_key( first[ 1 ] )
      exp = zcl_order_alert_rules=>dedup_key( second[ 1 ] ) ).
  ENDMETHOD.


  METHOD evaluate_all.
    DATA(first) = sample_process( ).
    first-delivery_due_date = '20261120'.

    DATA(second) = sample_process( ).
    second-sales_order      = `SO-1001`.
    second-delivery_due_date = '20261220'.

    DATA processes TYPE zcl_order_alert_rules=>ty_processes.
    APPEND first TO processes.
    APPEND second TO processes.

    DATA rules TYPE zcl_order_alert_rules=>ty_rules.
    APPEND one_rule( zcl_order_alert_rules=>rule_delivery_overdue ) TO rules.

    DATA(results) = zcl_order_alert_rules=>evaluate_all(
      processes = processes
      rules     = rules
      today     = '20261126' ).

    cl_abap_unit_assert=>assert_equals( act = lines( results ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = results[ 1 ]-object_key exp = `SO-1000` ).
  ENDMETHOD.


  METHOD sample_process.
    result-sales_order     = `SO-1000`.
    result-sales_org       = `1000`.
    result-sold_to         = `C-100`.
    result-order_date      = '20261116'.
    result-order_status    = `OPEN`.
    result-delivery_doc    = `DEL-1000`.
    result-delivery_status = `OPEN`.
    result-billing_status  = `OPEN`.
    result-payment_status  = `OPEN`.
    result-currency        = `EUR`.
    result-amount          = `1250.00`.
  ENDMETHOD.


  METHOD one_rule.
    result-rule_type      = rule_type.
    result-object_type    = zcl_order_alert_rules=>object_sales_order.
    result-status_filter  = `OPEN`.
    result-threshold_days = 3.
    result-severity       = zcl_order_alert_rules=>severity_high.
    result-recipient_role = `SALES_MANAGER`.
    result-active         = abap_true.
  ENDMETHOD.
ENDCLASS.
