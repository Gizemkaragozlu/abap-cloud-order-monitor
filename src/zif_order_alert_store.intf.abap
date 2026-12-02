INTERFACE zif_order_alert_store PUBLIC.

  "! Alert type is owned by ZCL_ORDER_ALERT_RULES so the class has no
  "! dependency on this interface during activation.
  TYPES:
    ty_result  TYPE zcl_order_alert_rules=>ty_result,
    ty_results TYPE zcl_order_alert_rules=>ty_results,
    results    TYPE ty_results.

  METHODS save_new_alerts
    IMPORTING
      alerts        TYPE results
    RETURNING
      VALUE(saved)  TYPE i.

  METHODS open_keys
    RETURNING
      VALUE(keys)   TYPE string_table.

ENDINTERFACE.
