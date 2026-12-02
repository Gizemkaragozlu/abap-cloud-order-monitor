CLASS zcl_order_alert_rules DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    CONSTANTS:
      object_sales_order     TYPE string VALUE `SALES_ORDER`,
      rule_delivery_overdue  TYPE string VALUE `DELIVERY_OVERDUE`,
      rule_payment_due       TYPE string VALUE `PAYMENT_DUE`,
      rule_order_blocked     TYPE string VALUE `ORDER_BLOCKED`,
      severity_high          TYPE string VALUE `HIGH`,
      severity_medium        TYPE string VALUE `MEDIUM`,
      severity_low           TYPE string VALUE `LOW`.

    TYPES:
      BEGIN OF ty_rule,
        rule_type      TYPE string,
        object_type    TYPE string,
        status_filter  TYPE string,
        threshold_days TYPE i,
        severity       TYPE string,
        recipient_role TYPE string,
        active         TYPE abap_bool,
        valid_from     TYPE d,
        valid_to       TYPE d,
      END OF ty_rule,
      ty_rules TYPE STANDARD TABLE OF ty_rule WITH EMPTY KEY,

      BEGIN OF ty_process,
        sales_order         TYPE string,
        sales_org           TYPE string,
        sold_to             TYPE string,
        order_date          TYPE d,
        order_status        TYPE string,
        blocked             TYPE abap_bool,
        blocked_reason      TYPE string,
        delivery_doc        TYPE string,
        delivery_due_date   TYPE d,
        delivery_actual_date TYPE d,
        delivery_status     TYPE string,
        billing_doc         TYPE string,
        billing_date        TYPE d,
        billing_status      TYPE string,
        payment_due_date    TYPE d,
        payment_date        TYPE d,
        payment_status      TYPE string,
        amount              TYPE decfloat16,
        currency            TYPE string,
      END OF ty_process,
      ty_processes TYPE STANDARD TABLE OF ty_process WITH EMPTY KEY,

      BEGIN OF ty_result,
        rule_type      TYPE string,
        object_type    TYPE string,
        object_key     TYPE string,
        severity       TYPE string,
        recipient_role TYPE string,
        trigger_date   TYPE d,
        days_delta     TYPE i,
        message        TYPE string,
        snapshot       TYPE string,
      END OF ty_result,
      ty_results TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY.

    CLASS-METHODS rule_catalog
      RETURNING
        VALUE(result) TYPE ty_rules.

    CLASS-METHODS evaluate
      IMPORTING
        process       TYPE ty_process
        rules         TYPE ty_rules
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(results) TYPE ty_results.

    CLASS-METHODS evaluate_all
      IMPORTING
        processes     TYPE ty_processes
        rules         TYPE ty_rules
        today         TYPE d OPTIONAL
      RETURNING
        VALUE(results) TYPE ty_results.

    CLASS-METHODS dedup_key
      IMPORTING
        item          TYPE ty_result
      RETURNING
        VALUE(key)    TYPE string.

  PRIVATE SECTION.
    CLASS-METHODS effective_date
      IMPORTING
        today         TYPE d
      RETURNING
        VALUE(result) TYPE d.

    CLASS-METHODS rule_applicable
      IMPORTING
        rule          TYPE ty_rule
        check_date    TYPE d
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS status_ok
      IMPORTING
        rule          TYPE ty_rule
        process       TYPE ty_process
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS snapshot
      IMPORTING
        process       TYPE ty_process
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS add_result
      IMPORTING
        rule          TYPE ty_rule
        process       TYPE ty_process
        check_date    TYPE d
        days_delta    TYPE i
        message       TYPE string
      CHANGING
        results       TYPE ty_results.
ENDCLASS.


CLASS zcl_order_alert_rules IMPLEMENTATION.
  METHOD rule_catalog.
    APPEND VALUE ty_rule(
      rule_type      = rule_delivery_overdue
      object_type    = object_sales_order
      status_filter  = `OPEN`
      threshold_days = 3
      severity       = severity_high
      recipient_role = `SALES_MANAGER`
      active         = abap_true ) TO result.

    APPEND VALUE ty_rule(
      rule_type      = rule_payment_due
      object_type    = object_sales_order
      status_filter  = `OPEN`
      threshold_days = 7
      severity       = severity_medium
      recipient_role = `FINANCE_CLERK`
      active         = abap_true ) TO result.

    APPEND VALUE ty_rule(
      rule_type      = rule_order_blocked
      object_type    = object_sales_order
      status_filter  = `BLOCKED`
      threshold_days = 2
      severity       = severity_high
      recipient_role = `SALES_MANAGER`
      active         = abap_true ) TO result.
  ENDMETHOD.


  METHOD evaluate.
    DATA(check_date) = effective_date( today ).
    DATA limit TYPE d.
    DATA days_delta TYPE i.
    DATA overdue_days TYPE i.
    DATA message TYPE string.

    LOOP AT rules INTO DATA(rule).
      IF rule_applicable( rule = rule check_date = check_date ) = abap_false.
        CONTINUE.
      ENDIF.

      IF status_ok( rule = rule process = process ) = abap_false.
        CONTINUE.
      ENDIF.

      CASE rule-rule_type.
        WHEN rule_delivery_overdue.
          IF process-delivery_due_date IS INITIAL
              OR process-delivery_actual_date IS NOT INITIAL.
            CONTINUE.
          ENDIF.

          limit = check_date - rule-threshold_days.
          IF process-delivery_due_date >= limit.
            CONTINUE.
          ENDIF.

          days_delta = check_date - process-delivery_due_date.
          message = |Delivery { process-delivery_doc } is { days_delta } day(s) overdue.|.
          add_result(
            EXPORTING
              rule       = rule
              process    = process
              check_date = check_date
              days_delta = days_delta
              message    = message
            CHANGING
              results    = results ).

        WHEN rule_payment_due.
          IF process-billing_doc IS INITIAL
              OR process-payment_due_date IS INITIAL
              OR process-payment_date IS NOT INITIAL.
            CONTINUE.
          ENDIF.

          limit = check_date + rule-threshold_days.
          IF process-payment_due_date > limit.
            CONTINUE.
          ENDIF.

          days_delta = process-payment_due_date - check_date.
          IF days_delta < 0.
            overdue_days = 0 - days_delta.
            message = |Invoice { process-billing_doc } is { overdue_days } day(s) overdue.|.
          ELSE.
            message = |Invoice { process-billing_doc } is due in { days_delta } day(s).|.
          ENDIF.
          add_result(
            EXPORTING
              rule       = rule
              process    = process
              check_date = check_date
              days_delta = days_delta
              message    = message
            CHANGING
              results    = results ).

        WHEN rule_order_blocked.
          IF process-blocked = abap_false
              OR process-delivery_actual_date IS NOT INITIAL.
            CONTINUE.
          ENDIF.

          limit = check_date - rule-threshold_days.
          IF process-order_date > limit.
            CONTINUE.
          ENDIF.

          days_delta = check_date - process-order_date.
          message = |Order blocked for { days_delta } day(s): { process-blocked_reason }|.
          add_result(
            EXPORTING
              rule       = rule
              process    = process
              check_date = check_date
              days_delta = days_delta
              message    = message
            CHANGING
              results    = results ).
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.


  METHOD evaluate_all.
    LOOP AT processes INTO DATA(process).
      APPEND LINES OF evaluate(
        process = process
        rules   = rules
        today   = today ) TO results.
    ENDLOOP.
  ENDMETHOD.


  METHOD dedup_key.
    key = |{ item-object_type }#{ item-object_key }#{ item-rule_type }#{ item-trigger_date }|.
  ENDMETHOD.


  METHOD effective_date.
    IF today IS INITIAL.
      result = sy-datum.
    ELSE.
      result = today.
    ENDIF.
  ENDMETHOD.


  METHOD rule_applicable.
    result = abap_false.

    IF rule-active <> abap_true.
      RETURN.
    ENDIF.

    IF rule-valid_from IS NOT INITIAL AND rule-valid_from > check_date.
      RETURN.
    ENDIF.

    IF rule-valid_to IS NOT INITIAL AND rule-valid_to < check_date.
      RETURN.
    ENDIF.

    result = abap_true.
  ENDMETHOD.


  METHOD status_ok.
    result = abap_true.
    IF rule-status_filter IS INITIAL.
      RETURN.
    ENDIF.

    CASE rule-rule_type.
      WHEN rule_delivery_overdue.
        IF process-delivery_status <> rule-status_filter.
          result = abap_false.
        ENDIF.
      WHEN rule_payment_due.
        IF process-payment_status <> rule-status_filter.
          result = abap_false.
        ENDIF.
      WHEN rule_order_blocked.
        IF process-order_status <> rule-status_filter.
          result = abap_false.
        ENDIF.
      WHEN OTHERS.
        IF process-order_status <> rule-status_filter.
          result = abap_false.
        ENDIF.
    ENDCASE.
  ENDMETHOD.


  METHOD snapshot.
    result = |SO={ process-sales_order } DEL={ process-delivery_doc } DUE={ process-delivery_due_date DATE = ISO } BILL={ process-billing_doc } PAYDUE={ process-payment_due_date DATE = ISO } AMOUNT={ process-amount } { process-currency }|.
  ENDMETHOD.


  METHOD add_result.
    APPEND VALUE ty_result(
      rule_type      = rule-rule_type
      object_type    = rule-object_type
      object_key     = process-sales_order
      severity       = rule-severity
      recipient_role = rule-recipient_role
      trigger_date   = check_date
      days_delta     = days_delta
      message        = message
      snapshot       = snapshot( process ) ) TO results.
  ENDMETHOD.
ENDCLASS.
