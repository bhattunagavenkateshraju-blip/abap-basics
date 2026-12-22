*&---------------------------------------------------------------------*
*& Report Z_MATERIAL_STOCK_MONITOR
*&---------------------------------------------------------------------*
*& SAP MM mini-project: Object-Oriented Material Stock & Reorder
*& Alert Monitor querying MARA, MAKT, and MARD.
*&---------------------------------------------------------------------*
REPORT z_material_stock_monitor.

TYPES: BEGIN OF ty_stock,
         matnr  TYPE mara-matnr,
         maktx  TYPE makt-maktx,
         werks  TYPE mard-werks,
         lgort  TYPE mard-lgort,
         labst  TYPE mard-labst,
         meins  TYPE mara-meins,
         status TYPE string,
       END OF ty_stock,
       tt_stock TYPE STANDARD TABLE OF ty_stock WITH DEFAULT KEY.

CLASS lcl_stock_monitor DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS:
      constructor
        IMPORTING
          iv_werks     TYPE mard-werks
          iv_spras     TYPE makt-spras
          iv_threshold TYPE mard-labst,
      fetch_stock_data,
      display_report.

  PRIVATE SECTION.
    DATA: mv_werks     TYPE mard-werks,
          mv_spras     TYPE makt-spras,
          mv_threshold TYPE mard-labst,
          mt_stock     TYPE tt_stock.
ENDCLASS.

CLASS lcl_stock_monitor IMPLEMENTATION.
  METHOD constructor.
    mv_werks     = iv_werks.
    mv_spras     = iv_spras.
    mv_threshold = iv_threshold.
  ENDMETHOD.

  METHOD fetch_stock_data.
    SELECT m~matnr,
           t~maktx,
           s~werks,
           s~lgort,
           s~labst,
           m~meins
      FROM mara AS m
      INNER JOIN mard AS s
        ON m~matnr = s~matnr
      LEFT OUTER JOIN makt AS t
        ON m~matnr = t~matnr
       AND t~spras = @mv_spras
      INTO CORRESPONDING FIELDS OF TABLE @mt_stock
      WHERE s~werks = @mv_werks
      ORDER BY m~matnr, s~lgort.

    LOOP AT mt_stock ASSIGNING FIELD-SYMBOL(<fs_stock>).
      <fs_stock>-status = COND string(
        WHEN <fs_stock>-labst <= 0             THEN 'CRITICAL'
        WHEN <fs_stock>-labst <= mv_threshold  THEN 'LOW'
        ELSE 'OK' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD display_report.
    DATA: lv_reorder_count TYPE i.

    IF mt_stock IS INITIAL.
      WRITE: / |No material stock records found for plant { mv_werks }.|.
      RETURN.
    ENDIF.

    FORMAT COLOR COL_HEADING INTENSIFIED ON.
    WRITE: / 'Material', 20 'Description', 55 'Plant', 62 'SLoc',
             68 'Unrestricted Qty', 88 'UoM', 94 'Status'.
    FORMAT COLOR OFF.
    ULINE.

    LOOP AT mt_stock INTO DATA(ls_stock).
      CASE ls_stock-status.
        WHEN 'CRITICAL'.
          FORMAT COLOR COL_NEGATIVE INTENSIFIED ON.
          lv_reorder_count = lv_reorder_count + 1.
        WHEN 'LOW'.
          FORMAT COLOR COL_TOTAL INTENSIFIED OFF.
          lv_reorder_count = lv_reorder_count + 1.
        WHEN OTHERS.
          FORMAT COLOR COL_POSITIVE INTENSIFIED OFF.
      ENDCASE.

      WRITE: / ls_stock-matnr, 20 ls_stock-maktx(32), 55 ls_stock-werks,
               62 ls_stock-lgort, 68 ls_stock-labst, 88 ls_stock-meins,
               94 ls_stock-status.
      FORMAT COLOR OFF.
    ENDLOOP.

    ULINE.
    WRITE: / |Total records checked: { lines( mt_stock ) }|,
           / |Materials needing reorder attention: { lv_reorder_count }|.
  ENDMETHOD.
ENDCLASS.

PARAMETERS: p_werks TYPE mard-werks OBLIGATORY DEFAULT '1000',
            p_spras TYPE makt-spras DEFAULT 'E',
            p_limit TYPE mard-labst DEFAULT 10.

START-OF-SELECTION.
  DATA(lo_monitor) = NEW lcl_stock_monitor(
    iv_werks     = p_werks
    iv_spras     = p_spras
    iv_threshold = p_limit ).

  lo_monitor->fetch_stock_data( ).
  lo_monitor->display_report( ).
