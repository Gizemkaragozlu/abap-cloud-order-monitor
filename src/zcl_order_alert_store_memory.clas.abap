CLASS zcl_order_alert_store_memory DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_order_alert_store.

    CLASS-METHODS reset.
    CLASS-METHODS all
      RETURNING
        VALUE(alerts) TYPE zcl_order_alert_rules=>ty_results.

  PRIVATE SECTION.
    CLASS-DATA stored TYPE zcl_order_alert_rules=>ty_results.
ENDCLASS.


CLASS zcl_order_alert_store_memory IMPLEMENTATION.
  METHOD zif_order_alert_store~save_new_alerts.
    APPEND LINES OF alerts TO stored.
    saved = lines( alerts ).
  ENDMETHOD.


  METHOD zif_order_alert_store~open_keys.
    LOOP AT stored INTO DATA(alert).
      INSERT zcl_order_alert_rules=>dedup_key( alert ) INTO TABLE keys.
    ENDLOOP.
  ENDMETHOD.


  METHOD reset.
    CLEAR stored.
  ENDMETHOD.


  METHOD all.
    alerts = stored.
  ENDMETHOD.
ENDCLASS.
