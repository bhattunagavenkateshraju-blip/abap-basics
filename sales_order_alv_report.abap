*&---------------------------------------------------------------------*
*& Report Z_SALES_ORDER_ALV_REPORT
*&---------------------------------------------------------------------*
*& SAP SD mini-project: Sales Order Summary Report using Open SQL
*& INNER JOIN on VBAK/VBAP and CL_SALV_TABLE for ALV Grid display.
*&---------------------------------------------------------------------*
REPORT z_sales_order_alv_report.

TABLES: vbak.

TYPES: BEGIN OF ty_sales_order,
         vbeln TYPE vbak-vbeln,
         erdat TYPE vbak-erdat,
         vkorg TYPE vbak-vkorg,
         kunnr TYPE vbak-kunnr,
         posnr TYPE vbap-posnr,
         matnr TYPE vbap-matnr,
         kwmeng TYPE vbap-kwmeng,
         vrkme TYPE vbap-vrkme,
         netwr TYPE vbap-netwr,
         waerk TYPE vbak-waerk,
       END OF ty_sales_order.

DATA: lt_orders TYPE STANDARD TABLE OF ty_sales_order,
      lv_total  TYPE vbap-netwr.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS: s_vbeln FOR vbak-vbeln,
                  s_erdat FOR vbak-erdat,
                  s_vkorg FOR vbak-vkorg.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.
  SELECT a~vbeln,
         a~erdat,
         a~vkorg,
         a~kunnr,
         b~posnr,
         b~matnr,
         b~kwmeng,
         b~vrkme,
         b~netwr,
         a~waerk
    FROM vbak AS a
    INNER JOIN vbap AS b
      ON a~vbeln = b~vbeln
    INTO TABLE @lt_orders
    WHERE a~vbeln IN @s_vbeln
      AND a~erdat IN @s_erdat
      AND a~vkorg IN @s_vkorg
    ORDER BY a~vbeln, b~posnr.

  IF lt_orders IS INITIAL.
    MESSAGE 'No sales orders found for the given selection criteria.' TYPE 'I'.
    RETURN.
  ENDIF.

  LOOP AT lt_orders INTO DATA(ls_order).
    lv_total = lv_total + ls_order-netwr.
  ENDLOOP.

  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = DATA(lo_alv)
        CHANGING
          t_table      = lt_orders ).

      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->get_columns( )->set_optimize( abap_true ).
      lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).
      lo_alv->get_display_settings( )->set_list_header(
        |Sales Orders ({ lines( lt_orders ) } items) - Total Net Value: { lv_total }| ).

      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_msg).
      MESSAGE lx_msg->get_text( ) TYPE 'E'.
  ENDTRY.
