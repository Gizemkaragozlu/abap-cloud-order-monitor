INTERFACE zif_order_alert_store PUBLIC.

  TYPES:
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
    ty_results TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY,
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
