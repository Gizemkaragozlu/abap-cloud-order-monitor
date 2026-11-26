INTERFACE zif_order_alert_store PUBLIC.

  TYPES results TYPE zcl_order_alert_rules=>ty_results.

  METHODS save_new_alerts
    IMPORTING
      alerts        TYPE results
    RETURNING
      VALUE(saved)  TYPE i.

  METHODS open_keys
    RETURNING
      VALUE(keys)   TYPE string_table.

ENDINTERFACE.
