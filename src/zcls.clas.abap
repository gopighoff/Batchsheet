CLASS zcls DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
     CLASS-METHODS get_year_code
      IMPORTING iv_year  TYPE i
      RETURNING VALUE(rv_code) TYPE string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCLS IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.


*  READ ENTITY I_ProcessOrderComponentTP
*
* ALL FIELDS
*  WITH VALUE #( ( %key-Reservation           = '0000000635'
*                          %key-ReservationItem       = '0003'
*                  %key-ReservationRecordType = space        ) )
* RESULT FINAL(result)
* FAILED FINAL(failed)
* REPORTED FINAL(reported_info).
* READ ENTITY I_ProcessOrderOperationTP
* BY \_Component
* ALL FIELDS
*  WITH VALUE #( ( %key-OrderInternalID          = '0000000441'
*                  %key-OrderOperationInternalID = '00000001' ) )
* RESULT FINAL(result1)
* FAILED FINAL(failed1).
*  READ ENTITY I_ProcessOrderOperationTP
* BY \_Component
* ALL FIELDS
*  WITH VALUE #( ( %key-OrderInternalID          = '0000000441'
*   %key-OrderOperationInternalID = '00000000'
*                ) )
* RESULT FINAL(result2)
* FAILED FINAL(failed2).
*IF result IS INITIAL.
*
* LOOP AT reported_info-processordercomponent INTO DATA(ls_prdorder).
*      IF ls_prdorder-%msg IS NOT INITIAL.
*        DATA(msg_obj) = ls_prdorder-%msg.
*        DATA(msg) = msg_obj->if_message~get_text( ).
*
*        out->write( msg ).
*      ENDIF.
*    ENDLOOP.
*
*ENDIF.


*DELETE FROM zbatch_sheet_hdr WHERE productionorder = '000000100346'.
"Sol : 1
*SELECT
*    soitem~SalesOrder,
*    soitem~SalesOrderItem,
*    MAX( soitem~SDProcessStatus )            AS SDProcessStatus,
*    MAX( soitem~SalesDocumentRjcnReason )    AS SalesDocumentRjcnReason,
*    COALESCE( SUM( matdoc~QuantityInBaseUnit ), 0 ) AS MatDocQty
*FROM I_SalesOrderItem AS soitem
*INNER JOIN I_Customer AS customer
*    ON soitem~SoldToParty = customer~Customer
*LEFT OUTER JOIN I_MaterialDocumentItem_2 AS matdoc
*    ON  matdoc~SalesOrder     = soitem~SalesOrder
*    AND matdoc~SalesOrderItem = soitem~SalesOrderItem
*    AND matdoc~Material       = soitem~Product
*WHERE
*    soitem~SDProcessStatus IN ( 'A', 'B', 'C' )
*    AND (
*            soitem~SalesDocumentRjcnReason IS INITIAL
*         OR soitem~SalesDocumentRjcnReason = ' '
*        )
*    AND soitem~Product = 'EP-07777'
*GROUP BY
*    soitem~SalesOrder,
*    soitem~SalesOrderItem
*INTO TABLE @DATA(lt_salesorderitems).

"Sol: 2
*SELECT
*    soitem~SalesOrder,
*    soitem~SalesOrderItem,
*    MAX( soitem~SDProcessStatus )         AS SDProcessStatus,
*    MAX( soitem~SalesDocumentRjcnReason ) AS SalesDocumentRjcnReason,
*    COALESCE( SUM( matdoc~QuantityInBaseUnit ), 0 ) AS MatDocQty
*FROM I_SalesOrderItem AS soitem
*INNER JOIN I_Customer AS customer
*    ON soitem~SoldToParty = customer~Customer
*LEFT OUTER JOIN I_MaterialDocumentItem_2 AS matdoc
*    ON  matdoc~SalesOrder     = soitem~SalesOrder
*    AND matdoc~SalesOrderItem = soitem~SalesOrderItem
*    AND matdoc~Material       = soitem~Product
*WHERE
*    soitem~SDProcessStatus IN ( 'A', 'B', 'C' )
*    AND (
*            soitem~SalesDocumentRjcnReason IS INITIAL
*         OR soitem~SalesDocumentRjcnReason = ' '
*        )
*    AND soitem~Product = 'EP-07777'
*GROUP BY
*    soitem~SalesOrder,
*    soitem~SalesOrderItem
*HAVING
*    NOT (
*        MAX( soitem~SDProcessStatus ) = 'C'
*        AND COALESCE( SUM( matdoc~QuantityInBaseUnit ), 0 ) = 0
*    )
*INTO TABLE @DATA(lt_salesorderitems).
*
*out->write( lt_salesorderitems ).








*  MODIFY ENTITY i_processordertp
* UPDATE
*  FIELDS ( orderplannedtotalqty
*           OrderPlannedScrapQty       )
*  WITH VALUE #( ( %key-processorder          = '000000100156'
*                  %data-orderplannedtotalqty = 13
*                  %data-OrderPlannedScrapQty       = 11      ) )
*UPDATE FIELDS (  OrderPlannedScrapQty OrderPlannedTotalQty ) WITH VALUE #(
*                                                    (
*                                                        %key-processorder                = '000000100156'
*
*                                                         OrderPlannedScrapQty                            = 10
*                                                          OrderPlannedTotalQty                            = 12
*
*                                                           %control-OrderPlannedScrapQty    = if_abap_behv=>mk-on
*                                                           %control-OrderPlannedTotalQty   = if_abap_behv=>mk-on
*
*                                                    )
*                                                 )
* FAILED   FINAL(failed)
* REPORTED FINAL(reported).
*
*IF failed IS INITIAL.
*  COMMIT ENTITIES
*   RESPONSES
*    FAILED   FINAL(failed_commit)
*    REPORTED FINAL(reported_commit).
*ELSE.
*  ROLLBACK ENTITIES.
*ENDIF.
*
* LOOP AT reported-processorder INTO DATA(ls_prdorderup).
*          IF ls_prdorderup-%msg IS NOT INITIAL.
*            DATA(msg_obj_up) = ls_prdorderup-%msg.
*
*           out->write( msg_obj_up->if_message~get_text( ) ).
*          ENDIF.
*        ENDLOOP.






*  GET TIME STAMP FIELD DATA(lv_timestamp).
*        DATA: lv_timestamp_text TYPE string,
*              lv_batch          TYPE charg_d.
*        lv_timestamp_text = lv_timestamp.
*        DATA(year) = lv_timestamp_text(4).
*        DATA(lv_year) = CONV i( year ).
*  data(iv_year) = '2045'.
*   DATA rv_code TYPE string.
*   IF iv_year = 2025.
*      rv_code = 'Z'.
*      RETURN.
*    ENDIF.
*IF iv_year = 2026.
*    rv_code = 'AA'.
*RETURN.
*ENDIF.
*    " Base year for AA logic
*    DATA(lv_offset) = iv_year - 2026.
*
*    IF lv_offset IS NOT INITIAL.
*
*      " Base-26 digits
*      DATA(lv_first) = lv_offset DIV 26.
*      DATA(lv_second) = lv_offset MOD 26.
*
*      rv_code =
*        |{ substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_first len = 1 ) }{
*           substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_second len = 1 ) }|.
*DATA(x) = 0.
*    ENDIF.



************************************FOR FEASIBILITY & CODE ANALYSIS**********************************************************************
*    DATA(i) = 2026.
*    WHILE i <= 2100.
*      CONSTANTS c_object    TYPE cl_numberrange_objects=>nr_attributes-object   VALUE 'Z_NR_BATCH'.
*      TRY.
*          cl_numberrange_intervals=>create(
*          EXPORTING interval  = VALUE #( ( toyear = i nrrangenr = '01' fromnumber = '1' tonumber = '99999' procind = 'I' ) )
*                    object    = c_object
*          IMPORTING error     = DATA(ld_error)
*                    error_inf = DATA(ls_error)
*                    error_iv  = DATA(lt_error_iv)
*                    warning   = DATA(ld_warning) ).
*        CATCH cx_number_ranges INTO DATA(lo_error).
*      ENDTRY.
*      i = i + 1.
*    ENDWHILE.

*READ ENTITY I_ProcessOrderOperationTP
* BY \_Component

* ALL FIELDS
*  WITH VALUE #( ( %key-OrderInternalID          = '0000000127'
*                  %key-OrderOperationInternalID = '00000001' ) )
* RESULT FINAL(result)
* FAILED FINAL(failed).

********************************************* Delete Component *******************************************************
*MODIFY ENTITY i_processordercomponenttp
* EXECUTE delete
* FROM VALUE #( ( %key-Reservation           = '0000000220'
*                 %key-ReservationItem       = '0014'
*                 %key-ReservationRecordType = space        ) )
* RESULT  DATA(result)
* FAILED   DATA(failed)
* REPORTED DATA(reported).
*
*IF failed IS INITIAL.
*  COMMIT ENTITIES
*   RESPONSES
*    FAILED   FINAL(failed_commit)
*    REPORTED FINAL(reported_commit).
*ELSE.
*  ROLLBACK ENTITIES.
*ENDIF.


* MODIFY ENTITY i_processorderoperationtp
* UPDATE
*  FIELDS ( productionresource )
*  WITH VALUE #( ( %key-orderinternalid          = '0000000068'
*                  %key-orderoperationinternalid = '00000001'
*                  %data-ProductionResource      = 'ZSE_2' ) )
*  FAILED   FINAL(failed_update)
*  REPORTED FINAL(reported).
*
*IF failed_update IS INITIAL.
*  COMMIT ENTITIES
*   RESPONSES
*    FAILED   FINAL(failed_commit)
*    REPORTED FINAL(reported_commit).
*ELSE.
*  ROLLBACK ENTITIES.
*ENDIF.
***************************************** Available Qty *******************************************************
* READ ENTITIES OF zr_batch_sheet_hdr
*    ENTITY ZrBatchSheetHdr BY \_item
*    ALL FIELDS
*    WITH VALUE #( ( %key-Productionorder = '000000100052' ) )
*    RESULT DATA(result_items).
*
*LOOP AT result_items INTO DATA(ls_itm).
*
*  "1. Unrestricted stock
*  SELECT SINGLE
*      SUM( MatlWrhsStkQtyInMatlBaseUnit ) AS unrestrictedqty
*    FROM I_MaterialStock_2
*    WHERE material        = 'RMRES' "@ls_itm-Itemcode
*      AND plant           = '1101' "@ls_itm-Plant
*      AND storagelocation = 'SH01' "@ls_itm-Storageloc
*    INTO @DATA(unrestricted).
*
*  "2. Reserved Qty
*  SELECT SINGLE
*      SUM( ConfdQtyForATPInBaseUoM ) AS reservedqty
*    FROM i_reservationdocumentitem
*    WHERE product = 'RMRES' "@ls_itm-Itemcode
*      AND plant   = '1101' "@ls_itm-Plant
*      AND StorageLocation = 'SH01'
*    INTO @DATA(reserved).
*
*
*
*  "3. Sum from batch sheet
*  SELECT
*      stdqty,
*      requirementqty
*    FROM zbatchsheet_item
*    WHERE itemcode     = 'RMRES' "@ls_itm-Itemcode
*      AND plant        = '1101' "@ls_itm-Plant
*      AND storageloc   = 'SH01' "@ls_itm-Storageloc
*    INTO TABLE @DATA(batch_data).
*
*  "4. Calculate stk_qty using REDUCE
*  DATA(stk_qty) = REDUCE decfloat34(
*                    INIT q = 0
*                    FOR row IN batch_data
*                    NEXT q = q + row-requirementqty ).
*stk_qty = reserved - stk_qty .
*                    DATA(stockedqty) = REDUCE decfloat34(
*                    INIT p = stk_qty
*                    FOR row IN batch_data
*                    NEXT p = p + row-stdqty ).
*
*  "5. Available Qty
*  DATA(avail_qty) = unrestricted - stockedqty.
* "6. Compare with user input
*
*
*  DATA(avail_ind) =
*    COND abap_bool( WHEN avail_qty >= ls_itm-Stdqty
*                     THEN abap_true
*                     ELSE abap_false ).
* DATA(y) = 0.
*
*ENDLOOP.

********************************************** Components Create ****************************************************************
*MODIFY ENTITY i_processordercomponenttp
* UPDATE
* FIELDS ( material RequiredQuantity )
* WITH VALUE #( ( %key-Reservation           = '0000000006'
*                 %key-ReservationItem       = '0009'
*                 %key-ReservationRecordType = space
*                 %data-Material = 'RM001'
*                 %data-RequiredQuantity             = '43'      ) )
* FAILED   FINAL(failed_update)
* REPORTED FINAL(reported).
*
*IF failed_update IS INITIAL.
*  COMMIT ENTITIES
*   RESPONSES
*    FAILED   FINAL(failed_commit)
*    REPORTED FINAL(reported_commit).
*ELSE.
*  ROLLBACK ENTITIES.
*ENDIF.
*
*
*                       IF reported-processordercomponent IS NOT INITIAL.
*
*                          LOOP AT reported-processordercomponent INTO DATA(ls_prdorder).
*                            IF ls_prdorder-%msg IS NOT INITIAL.
*                              DATA(ls_get_msg) = ls_prdorder-%msg.
*                              DATA(lv_msg) = ls_get_msg->if_message~get_text( ).
*                              endif.
*                              endloop.
*                              endif.


*CALL FUNCTION 'BAPI_MATERIAL_GETBATCHES'
*
*EXPORTING
*
*material = 'RM001'
*
*BATCHNUMBER = '00000000002'
*
*plant = '1101'
*
*expirydatefrom = 20251127
*
*EXPIRYDATETO = 99991231
*
*AVAILABLEDATEFROM = 20251124
*
*AVAILABLEDATETO = 99991231
*.
 "1. Read batches with expiry date


*    SELECT Batch,
*           Material,
*           Plant, ShelfLifeExpirationDate
*
*      FROM I_Batch
*     WHERE Material = 'RMTEST'
*       AND Plant    = '1101'
*       AND ShelfLifeExpirationDate IS NOT NULL
*      INTO TABLE @data(lt_batches).
*
*    IF lt_batches IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    "2. Read stock per batch
*
*
*    SELECT material,
*           Plant,
*           Batch,
*           MatlWrhsStkQtyInMatlBaseUnit AS Unrestricted
*      FROM i_materialstock_2
*     WHERE Material = 'RMTEST'
*       AND Plant    = '1101'
*       AND Batch   <> ''
*      INTO TABLE @data(lt_stock).
*  " Define FEFO structure
*TYPES: BEGIN OF ty_fefo,
*         batch      TYPE charg_d,
*         expirydate TYPE dats,
*         stock      TYPE p LENGTH 13 DECIMALS 3,
*       END OF ty_fefo.
*
*DATA lt_fefo TYPE STANDARD TABLE OF ty_fefo.
*
*
*"3. Merge batches + stock
*LOOP AT lt_batches INTO DATA(ls_bat).
*  READ TABLE lt_stock INTO DATA(ls_stk)
*    WITH KEY Batch = ls_bat-Batch.
*  IF sy-subrc = 0 AND ls_stk-Unrestricted > 0.
*    APPEND VALUE ty_fefo(
*      batch      = ls_bat-Batch
*      expirydate = ls_bat-ShelfLifeExpirationDate
*      stock      = ls_stk-Unrestricted
*    ) TO lt_fefo.
*  ENDIF.
*ENDLOOP.
*"4. FEFO: pick earliest expiry date
*SORT lt_fefo BY expirydate ASCENDING.
*
*IF lt_fefo IS NOT INITIAL.
*  DATA(rv_batch) = lt_fefo[ 1 ]-batch.  " FEFO result
*ENDIF.
******************************************************* Batch determination ****************************************************************
*SELECT
*    Material,
*    Plant,
*    Batch,
*    ShelfLifeExpirationDate,
*    MatlWrhsStkQtyInMatlBaseUnit
*  FROM ZD_BATCHSTOCK
*  WHERE Material = 'RMTEST'
*    AND Plant    = '1101'
*  ORDER BY ShelfLifeExpirationDate
*  INTO TABLE @DATA(lt_fefo).
*
*
*
*
*
*
*" FEFO Allocation structure
*TYPES: BEGIN OF ty_fefo_alloc,
*         batch        TYPE charg_d,
*         expirydate   TYPE dats,
*         availableqty TYPE p LENGTH 13 DECIMALS 3,
*         allocatedqty TYPE p LENGTH 13 DECIMALS 3,
*       END OF ty_fefo_alloc.
*
*DATA lt_allocation TYPE STANDARD TABLE OF ty_fefo_alloc.
*DATA ls_alloc TYPE ty_fefo_alloc.
*
*DATA lv_required TYPE p LENGTH 15 DECIMALS 3 VALUE 10000.
*
*LOOP AT lt_fefo INTO DATA(ls_fefo_row).
*
*  IF lv_required <= 0.
*    EXIT.
*  ENDIF.
*
*  CLEAR ls_alloc.
*  ls_alloc-batch        = ls_fefo_row-batch.
*  ls_alloc-expirydate   = ls_fefo_row-ShelfLifeExpirationDate.
*  ls_alloc-availableqty = ls_fefo_row-MatlWrhsStkQtyInMatlBaseUnit.
*
*  IF ls_fefo_row-MatlWrhsStkQtyInMatlBaseUnit >= lv_required.
*    ls_alloc-allocatedqty = lv_required.
*    APPEND ls_alloc TO lt_allocation.
*    lv_required = 0.
*  ELSE.
*    ls_alloc-allocatedqty = ls_fefo_row-MatlWrhsStkQtyInMatlBaseUnit.
*    APPEND ls_alloc TO lt_allocation.
*    lv_required = lv_required - ls_fefo_row-MatlWrhsStkQtyInMatlBaseUnit.
*  ENDIF.
*
*ENDLOOP.
*
*IF lv_required > 0.
*  " Not enough stock
*ENDIF.


************************************************ working components create ********************************************************
*MODIFY ENTITY i_processorderoperationtp
* CREATE BY \_component
* AUTO FILL CID
* FIELDS ( material
*          billofmaterialitemcategory
*          baseunit
*          requiredquantity )
* WITH VALUE #( ( %key-orderinternalid          = '0000000045'
*                 %key-orderoperationinternalid = '00000001'
*                 %target = VALUE #( ( %data-material                   = 'RMZINCSTP0'
*                                      %data-billofmaterialitemcategory = 'L'
*                                      %data-baseunit                   = 'KG'
*                                      %data-requiredquantity           = 10       ) ) ) )
* FAILED   FINAL(failed_create)
* REPORTED FINAL(reported)
* MAPPED   FINAL(mapped).
*IF mapped IS NOT INITIAL AND failed_create IS INITIAL.
*  COMMIT ENTITIES
*   RESPONSES
*    FAILED   FINAL(failed_commit)
*    REPORTED FINAL(reported_commit).
*ELSE.
*  ROLLBACK ENTITIES.
*ENDIF.



*************************************************** reservastion doc (not working) ****************************************
* MODIFY ENTITIES OF i_reservationdocumenttp
*
* ENTITY reservationdocument
* CREATE BY \_ReservationDocumentItemTP
* FROM VALUE #( (
* "%cid_ref = 'CID_001'
* Reservation = '0000000129'
* %target = VALUE #( ( %cid = 'CID_ITM_001'
* %key-Reservation = '0000000129'
* plant = '1101'
* product = 'RM002'
* storagelocation = 'SH01'
* ResvnItmRequiredQtyInEntryUnit = 2
*entryunit = 'ST'
* %control-plant = cl_abap_behv=>flag_changed
* %control-product = cl_abap_behv=>flag_changed
* %control-storagelocation = cl_abap_behv=>flag_changed
* %control-ResvnItmRequiredQtyInEntryUnit = cl_abap_behv=>flag_changed
* %control-entryunit = cl_abap_behv=>flag_changed
* ) )
*
*
* ) )
* MAPPED DATA(ls_create_mapped)
* FAILED DATA(ls_create_failed)
* REPORTED DATA(ls_create_reported).
*
*  DATA(x) = 0.
******************************************* Working material availability *************************************************************************
*MODIFY ENTITY i_processordertp
* EXECUTE checkmaterialavailability
* FROM VALUE #( ( %key-ProcessOrder = '000000100041' ) )
* REQUEST VALUE #( )
* RESULT DATA(result)
* FAILED DATA(failed)
* REPORTED DATA(reported).
*LOOP AT reported-processorder INTO DATA(ls_msgref).
*"out->write( reported-processorder ).
*" The message object
* " DATA(msg_ref) = ls_msgref-%msg.
*
*  " Text of the message
*  DATA(msg_text) = ls_msgref-%msg->if_message~get_longtext( ).
*
*  out->write( msg_text ).
*
*  DATA(msg_text1) = ls_msgref-%msg->if_message~get_text( ).
*
*  out->write( msg_text1 ).
*ENDLOOP.
* IF failed IS INITIAL.
* COMMIT ENTITIES
* RESPONSES
* FAILED DATA(failed_commit)
* REPORTED DATA(reported_commit).
* ELSE.
* ROLLBACK ENTITIES.
* ENDIF.
***********************************************************************************************************
*DATA: lo_http_client TYPE REF TO if_web_http_client,
*
*      lv_csrf       TYPE string,
*      lv_json       TYPE string.
*
*TRY.
*
*  " STEP 1 - Create HTTP client from comm arrangement
*  DATA(lo_dest) =
*      cl_http_destination_provider=>create_by_comm_arrangement(
*          comm_scenario = 'ZCS_MATERIALAVAIL' ).
*
*  lo_http_client =
*      cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
*
*  " STEP 2 - Fetch CSRF token
*  lo_http_client->get_http_request( )->set_header_field(
*        i_name  = 'X-CSRF-Token'
*        i_value = 'Fetch' ).
*
*  lo_http_client->execute( if_web_http_client=>GET ).
*
*   DATA(lo_web_http_response) = lo_http_client->execute(
*if_web_http_client=>get ).
*
*   DATA(lt_header_responce) = lo_web_http_response->get_header_fields( ).
*
*    LOOP AT lt_header_responce INTO DATA(lwa_headers).
*      IF lwa_headers-name = 'x-csrf-token'.
*        lv_csrf = lwa_headers-value.
*      ENDIF.
*    ENDLOOP.
*
*    out->write( lv_csrf ).
*
* DATA(lo_web_http_request) = lo_http_client->get_http_request( ).
*  " STEP 3 - Build JSON body
*  lv_json =
*  '{' &&
*      '"ATPCheckingRule": "A", ' &&
*      '"_DocumentAttributes": {' &&
*          '"ATPRelevantDocumentPurpose": "SLS",' &&
*          '"_Characteristics": []' &&
*      '}}'.
*
*   lo_web_http_request->set_text( lv_json ).
*  " STEP 4 - Prepare POST request
*   lo_web_http_request = lo_http_client->get_http_request( ).
*
*
*  lo_web_http_request->set_header_field( i_name  = 'Content-Type'
*                            i_value = 'application/json' ).
*
*  lo_web_http_request->set_header_field( i_name  = 'x-csrf-token'
*                            i_value = lv_csrf ).
*
*  " Set exact relative URI for your action
*  lo_web_http_request->set_uri_path(
*      `/sap/opu/odata4/sap/api_product_availy_info/srvd_a2x/` &&
*      `sap/apiproductavailyinfo/0001/` &&
*      `ProductMRPArea(Product='RM002',MRPArea='1101')/SAP__self.DetmAvailabilityTimeSeries`
*  ).
*
*  " Set body
*  lo_web_http_request->set_text( lv_json ).
*
*   lo_web_http_response = lo_http_client->execute(
*if_web_http_client=>post ).
*        DATA(lv_response) = lo_web_http_response->get_text( ).
*
*out->write( |Post response:  { lv_response }| ).
*
*CATCH cx_root INTO DATA(lx).
*  DATA(lv_err) = lx->get_text( ).
*ENDTRY.
***********************************************************************************************************
*DATA:
*  ls_business_data TYPE zsm_materialavail=>tys_atprlvt_product_mrparea_ba,
*  lo_http_client   TYPE REF TO if_web_http_client,
*  lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
*  lo_request       TYPE REF TO /iwbep/if_cp_request_create,
*  lo_response      TYPE REF TO /iwbep/if_cp_response_create.
*
*
*TRY.
*" Create http client
*DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
*                                             comm_scenario  = 'ZCS_MATERIALAVAIL'
*                                             ).
*lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
*lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v4_remote_proxy(
*  EXPORTING
*     is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
*                                         proxy_model_id      = 'ZSM_MATERIALAVAIL'
*                                         proxy_model_version = '0001' )
*    io_http_client             = lo_http_client
*    iv_relative_service_root   = 'SAP__self.DetmAvailabilityTimeSeries' ).
*lo_http_client->get_http_request( )->set_header_field(
*    i_name  = 'X-CSRF-Token'
*    i_value = 'fetch'
*).
*  DATA(lo_web_http_response) = lo_http_client->execute(
*if_web_http_client=>get ).
* DATA(lt_header_responce) = lo_web_http_response->get_header_fields( ).
*   DATA lv_csrf TYPE string.
*
*    LOOP AT lt_header_responce INTO DATA(lwa_headers).
*      IF lwa_headers-name = 'x-csrf-token'.
*        lv_csrf = lwa_headers-value.
*      ENDIF.
*    ENDLOOP.
*
*    out->write( lv_csrf ).
*lo_http_client->get_http_request( )->set_header_field(
*    i_name  = 'x-csrf-token'
*    i_value = lv_csrf
*).
*ASSERT lo_http_client IS BOUND.
*
*
** Prepare business data
*ls_business_data = VALUE #(
*          product  = 'RM002'
*          mrparea  = '1101'
*          batch    = '0000000002' ).
*
*" Navigate to the resource and create a request for the create operation
*lo_request = lo_client_proxy->create_resource_for_entity_set( 'PRODUCT_MRPAREA_BATCH' )->create_request_for_create( ).
*
*" Set the business data for the created entity
*lo_request->set_business_data( ls_business_data ).
*
*" Execute the request
*lo_response = lo_request->execute( ).
*
*" Get the after image
*lo_response->get_business_data( IMPORTING es_business_data = ls_business_data ).
*
*CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
*" Handle remote Exception
*" It contains details about the problems of your http(s) connection
*
*
*CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
*" Handle Exception
*
*CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
*" Handle Exception
*RAISE SHORTDUMP lx_web_http_client_error.
*
*ENDTRY.


*MODIFY ENTITIES OF zr_batch_sheet_hdr
*Entity zr_batch_sheet_hdr
*UPDATE SET FIELDS WITH value #( ( %key-Productionorder = '000000100485' BatchStatus = 'H' ) )
*MAPPED DATA(lt_mapped)
*FAILED DATA(lt_failed)
*REPORTED DATA(Lt_reported).

*UPDATE zbatch_sheet_hdr SET BatchStatus = 'H' WHERE Productionorder = '000000100485'.



*   MODIFY ENTITIES OF zr_batch_sheet_hdr
*ENTITY ZrBatchSheetHdr
*   CREATE BY \_item FROM VALUE #(
*
*    ( Productionorder = '000001000002'
*      %target = VALUE #(
*        ( %cid         = '100'
*       itemno = '0090'
*       Type = '01'      "Additional Material Type
*          %control = VALUE #(
*
*itemno = if_abap_behv=>mk-on
*Type = if_abap_behv=>mk-on
*           )
*        )
*      )
*    )
*  )
*
*
*MAPPED DATA(lt_mapped)
*FAILED DATA(lt_failed)
*REPORTED DATA(Lt_reported).

************************************FOR FEASIBILITY & CODE ANALYSIS**********************************************************************
*    DATA(i) = 2025.
*    WHILE i <= 2027.
*      CONSTANTS c_object    TYPE cl_numberrange_objects=>nr_attributes-object   VALUE 'Z_NR_BATCH'.
*      TRY.
*          cl_numberrange_intervals=>create(
*          EXPORTING interval  = VALUE #( ( toyear = i nrrangenr = '01' fromnumber = '1' tonumber = '99999' procind = 'I' ) )
*                    object    = c_object
*          IMPORTING error     = DATA(ld_error)
*                    error_inf = DATA(ls_error)
*                    error_iv  = DATA(lt_error_iv)
*                    warning   = DATA(ld_warning) ).
*        CATCH cx_number_ranges INTO DATA(lo_error).
*      ENDTRY.
*      i = i + 1.
*    ENDWHILE.

*    CONSTANTS c_object    TYPE cl_numberrange_objects=>nr_attributes-object   VALUE 'Z_NR_BATCH'.
*    GET TIME STAMP FIELD DATA(lv_timestamp).
*    DATA lv_timestamp_text TYPE string.
*    lv_timestamp_text = lv_timestamp.
*    DATA(lv_year) = lv_timestamp_text+2(2).
*   DATA(lv_month) = lv_timestamp_text+4(2).
*    TRY.
*        cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '01'
*                                                      object      = c_object
*                                            IMPORTING number      = DATA(ld_number)
*                                                      returncode  = DATA(ld_rcode) ).
*        DATA(lv_number) = | { lv_year }{ lv_month }{ ld_number+14(6) } |.
*        DATA(x) = 0.
*      ##NO_HANDLER    CATCH  cx_root INTO DATA(lo_error).
*        DATA(lv_catch) = 10.
*    ENDTRY.
*CONSTANTS c_object    TYPE cl_numberrange_objects=>nr_attributes-object   VALUE 'Z_NR_BATCH'.
*
*GET TIME STAMP FIELD DATA(lv_timestamp).
*  DATA lv_timestamp_text TYPE string.
*  lv_timestamp_text = lv_timestamp.
* DATA(lv_year) = CONV i( '2702' ).
* DATA(lv_month) = lv_timestamp_text+4(2).
*DATA(lv_code) = zcls=>get_year_code( iv_year = lv_year ).
*    TRY.
*        cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '01'
*                                                      object      = c_object
*                                            IMPORTING number      = DATA(ld_number)
*                                                      returncode  = DATA(ld_rcode) ).
*       DATA(lv_batch) = |{ lv_code }{ lv_month }{ ld_number+14(6) }|.
*
*        DATA(x) = 0.
*      ##NO_HANDLER    CATCH  cx_root INTO DATA(lo_error).
*        DATA(lv_catch) = 10.
*    ENDTRY.
*DELETE FROM zbtch_shet_hdr_d.
*MODIFY ENTITIES OF I_BatchTP_2
* ENTITY Batch
* CREATE FROM VALUE #( ( Material = 'EP-61890'
* Batch = '0000000048'
* %control-Material = cl_abap_behv=>flag_changed
* %control-Batch = cl_abap_behv=>flag_changed
* %cid = 'C1'
* ) )
* CREATE BY \_BatchPlantTP
* FROM VALUE #( ( %cid_ref = 'C1'
* Material = 'EP-61890'
* Batch = '0000000048'
* %target = VALUE #( ( %cid = 'C2'
* Material = 'EP-61890'
* Batch = '0000000048'
* Plant = '1101'
* %control-Material = cl_abap_behv=>flag_changed
* %control-Plant = cl_abap_behv=>flag_changed
* %control-Batch = cl_abap_behv=>flag_changed
* ) )
* ) )
* MAPPED DATA(mapped)
* FAILED DATA(failed)
* REPORTED DATA(reported).
*COMMIT ENTITIES.
*
*DATA(x) = 0.
  ENDMETHOD.


  METHOD GET_YEAR_CODE.

*    " Special case: 2025 = Z
*    IF iv_year = 2025.
*      rv_code = 'Z'.
*      RETURN.
*    ENDIF.
*
*    " Base year for AA logic
*    DATA(lv_offset) = iv_year - 2026.
*
*    IF lv_offset < 0.
*
*    ENDIF.
*
*    " Base-26 digits
*    DATA(lv_first) = lv_offset DIV 26.
*    DATA(lv_second) = lv_offset MOD 26.
*
*    rv_code =
*      |{ substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_first len = 1 ) }{
*         substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_second len = 1 ) }|.

  ENDMETHOD.
ENDCLASS.
