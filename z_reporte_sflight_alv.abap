REPORT z_reporte_sflight_alv.

*----------------------------------------------------------------------
* 1. Declaración de tablas y tipos
*----------------------------------------------------------------------
TABLES: sflight.

TYPES: BEGIN OF ty_sflight,
         carrid    TYPE sflight-carrid,
         connid    TYPE sflight-connid,
         fldate    TYPE sflight-fldate,
         price     TYPE sflight-price,
         currency  TYPE sflight-currency,
         seatsmax  TYPE sflight-seatsmax,
         seatsocc  TYPE sflight-seatsocc,
       END OF ty_sflight.

DATA: gt_sflight TYPE TABLE OF ty_sflight,
      gs_sflight TYPE ty_sflight.

*----------------------------------------------------------------------
* 2. Parámetros de selección
*----------------------------------------------------------------------
PARAMETERS: p_carrid TYPE sflight-carrid OBLIGATORY.

*----------------------------------------------------------------------
* 3. Objetos ALV
*----------------------------------------------------------------------
DATA: go_container TYPE REF TO cl_gui_custom_container,
      go_alv       TYPE REF TO cl_gui_alv_grid,
      gt_fieldcat  TYPE lvc_t_fcat,
      gs_fieldcat  TYPE lvc_s_fcat.

*----------------------------------------------------------------------
* 4. Construcción de ALV – Fieldcatalog
*----------------------------------------------------------------------
FORM build_fieldcat .

  PERFORM add_field USING 'CARRID'  'Aerolínea'.
  PERFORM add_field USING 'CONNID'  'Vuelo'.
  PERFORM add_field USING 'FLDATE'  'Fecha'.
  PERFORM add_field USING 'PRICE'   'Precio'.
  PERFORM add_field USING 'CURRENCY' 'Moneda'.
  PERFORM add_field USING 'SEATSMAX' 'Asientos Máx'.
  PERFORM add_field USING 'SEATSOCC' 'Ocupados'.

ENDFORM.

*----------------------------------------------------------------------
* 5. Subrutina para crear campos
*----------------------------------------------------------------------
FORM add_field USING p_field p_text.

  CLEAR gs_fieldcat.
  gs_fieldcat-fieldname = p_field.
  gs_fieldcat-coltext   = p_text.
  APPEND gs_fieldcat TO gt_fieldcat.

ENDFORM.

*----------------------------------------------------------------------
* MAIN - START OF SELECTION
*----------------------------------------------------------------------
START-OF-SELECTION.

  SELECT carrid
         connid
         fldate
         price
         currency
         seatsmax
         seatsocc
    FROM sflight
    INTO TABLE gt_sflight
    WHERE carrid = p_carrid.

  IF sy-subrc <> 0.
    MESSAGE 'No se encontraron datos para la aerolínea' TYPE 'I'.
    EXIT.
  ENDIF.

*----------------------------------------------------------------------
* 6. Generar ALV GRID
*----------------------------------------------------------------------
END-OF-SELECTION.

  CALL SCREEN 100.

*----------------------------------------------------------------------
* 7. Pantalla para ALV
*----------------------------------------------------------------------
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'SCREEN_100'.
  SET TITLEBAR 'TIT1'.

  IF go_container IS INITIAL.

    CREATE OBJECT go_container
      EXPORTING
        container_name = 'ALV_CONT'.

    CREATE OBJECT go_alv
      EXPORTING
        i_parent = go_container.

    PERFORM build_fieldcat.

    CALL METHOD go_alv->set_table_for_first_display
      EXPORTING
        i_structure_name = 'SFLIGHT'
      CHANGING
        it_fieldcatalog = gt_fieldcat
        it_outtab       = gt_sflight.

  ENDIF.

ENDMODULE.

MODULE user_command_0100 INPUT.
  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      LEAVE PROGRAM.
  ENDCASE.
ENDMODULE.
