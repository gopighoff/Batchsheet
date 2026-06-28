CLASS lcl_lab_helper DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS is_lab_allowed
      RETURNING VALUE(r_result) TYPE abap_bool.
    CLASS-METHODS is_prd_allowed
      RETURNING VALUE(r_result) TYPE abap_bool.
    CLASS-METHODS is_reset_allowed
      RETURNING VALUE(r_result) TYPE abap_bool.
    CLASS-METHODS is_release_po
      IMPORTING processorder    TYPE aufnr
      RETURNING VALUE(r_result) TYPE abap_bool.
ENDCLASS.

CLASS lcl_lab_helper IMPLEMENTATION.
  METHOD is_lab_allowed.
    DATA: lv_user TYPE string.

    TRY.
        lv_user = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        r_result = abap_false.
        RETURN.
    ENDTRY.

    lv_user = |CB{ lv_user }|.

    SELECT FROM I_IAMBusinessUserBusinessRole WITH PRIVILEGED ACCESS
      FIELDS UserID
      WHERE BusinessRole = 'ZR_LABTEAM'
        AND UserID       = @lv_user
      INTO TABLE @DATA(lt_users).

    r_result = xsdbool( lt_users IS NOT INITIAL ).

  ENDMETHOD.
  METHOD is_release_po.
    SELECT SINGLE FROM I_MfgOrderWithStatus FIELDS OrderIsReleased,OrderIsTechnicallyCompleted WHERE ManufacturingOrder = @processorder
           INTO @DATA(lv_sts).
    IF lv_sts IS NOT INITIAL.
      r_result = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD is_prd_allowed.
    DATA: lv_user TYPE string.

    TRY.
        lv_user = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        r_result = abap_false.
        RETURN.
    ENDTRY.

    lv_user = |CB{ lv_user }|.

    SELECT FROM I_IAMBusinessUserBusinessRole WITH PRIVILEGED ACCESS
      FIELDS UserID
      WHERE BusinessRole = 'ZR_PRODUCTIONTEAM'
        AND UserID       = @lv_user
      INTO TABLE @DATA(lt_users).

    r_result = xsdbool( lt_users IS NOT INITIAL ).
  ENDMETHOD.

  METHOD is_reset_allowed.
    DATA: lv_user TYPE string.

    TRY.
        lv_user = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        r_result = abap_false.
        RETURN.
    ENDTRY.

    lv_user = |CB{ lv_user }|.

    SELECT FROM I_IAMBusinessUserBusinessRole WITH PRIVILEGED ACCESS
      FIELDS UserID
      WHERE BusinessRole = 'ZR_RESETTEAM'
        AND UserID       = @lv_user
      INTO TABLE @DATA(lt_users).

    r_result = xsdbool( lt_users IS NOT INITIAL ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.


    METHODS validateItem FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateItem.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Item RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR item RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR item RESULT result.

    METHODS copydetails FOR MODIFY
      IMPORTING keys FOR ACTION item~copydetails.
    METHODS onitmdelete FOR DETERMINE ON SAVE
      IMPORTING keys FOR item~onitmdelete.
    METHODS onitemsave FOR DETERMINE ON SAVE
      IMPORTING keys FOR item~onitemsave.
    METHODS delete_itm FOR MODIFY
      IMPORTING keys FOR ACTION item~delete_itm RESULT result.
    METHODS onvalidatedel FOR VALIDATE ON SAVE
      IMPORTING keys FOR item~onvalidatedel.
    METHODS additionalline FOR MODIFY
      IMPORTING keys FOR ACTION item~additionalline.
    METHODS onmodify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR item~onmodify.
    METHODS prtselect FOR MODIFY
      IMPORTING keys FOR ACTION item~prtselect.
    METHODS prtunselect FOR MODIFY
      IMPORTING keys FOR ACTION item~prtunselect.


ENDCLASS.

CLASS lhc_item IMPLEMENTATION.





  METHOD validateItem.
*    "1: Read all item instances requested
    DATA(lv_is_prd_team) = lcl_lab_helper=>is_prd_allowed( ).

*    LOOP AT keys INTO DATA(ls_key).


    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY ZrBatchSheetHdr
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_batchsheet_hdr).
    LOOP AT lt_batchsheet_hdr INTO DATA(ls_batchsheet).
      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY Item
          FIELDS ( Productionorder Itemno Itemcode Type )
          WITH CORRESPONDING #( keys )
        RESULT DATA(lt_items)
        FAILED DATA(read_failed).

      DATA(orderid) = keys[ 1 ]-Productionorder.
      DATA(error) = abap_false.
******************************************* Validate Components ***********************************************************************
      IF zbp_r_batch_sheet_hdr=>lt_messages IS NOT INITIAL.
        error = abap_true.
      ENDIF.
      IF error = abap_true.
        APPEND VALUE #( %tky = ls_batchsheet-%tky

                    ) TO failed-zrbatchsheethdr.
        APPEND VALUE #(

                 %msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text = |Error Occured| )
                             ) TO reported-zrbatchsheethdr.
      ENDIF.

      IF lt_items IS NOT INITIAL.

        LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<fs_item>).


******************************************* Qty Validation ****************************************************************************
          IF <fs_item>-Type = '' AND <fs_item>-Stdqty IS INITIAL.
            APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

            reported-zrbatchsheethdr = VALUE #(

    ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |Item No { <fs_item>-ItemNoInt } - Please maintain the Quantity| ) )
     ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
  ).

          ENDIF.
******************************************** Additional & New Material Type With Qty Validation ************************************************************************
          IF <fs_item>-Type = '01'.
            "2: Check if item exists in DB
            SELECT *
              FROM zbatchsheet_item
              WHERE productionorder = @<fs_item>-Productionorder
                AND itemcode         = @<fs_item>-Itemcode
                AND itemno <> @<fs_item>-Itemno

              INTO TABLE @DATA(lt_db_items).


            "3: Error handling (RAP message)
            IF lt_db_items IS INITIAL.

              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

      ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Please select a valid material from the Item list' ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).



              EXIT.
            ENDIF.
            IF <fs_item>-Batch = ''.
              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

      ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Please select the Batch' ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).
            ENDIF.
            IF <fs_item>-AdditionalQty IS INITIAL.
              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

     ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |Item No { <fs_item>-ItemNoInt } - Please maintain the Quantity| ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).
            ENDIF.
          ELSEIF <fs_item>-Type = '02'.
            "2: Check if item exists in DB
            SELECT *
              FROM zbatchsheet_item
              WHERE productionorder = @<fs_item>-Productionorder
                AND itemcode         = @<fs_item>-Itemcode
                AND itemno <> @<fs_item>-Itemno

              INTO TABLE @lt_db_items.


            "3: Error handling (RAP message)
            IF lt_db_items IS NOT INITIAL.

              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

      ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Please select a valid material' ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).



              EXIT.
            ENDIF.
            IF <fs_item>-Batch = ''  AND  lv_is_prd_team = abap_true.
              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

      ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Please select the Batch' ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).
            ENDIF.
            IF <fs_item>-NewQty IS INITIAL AND lv_is_prd_team = abap_true.
              APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.

              reported-zrbatchsheethdr = VALUE #(

    ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |Item No { <fs_item>-ItemNoInt } - Please maintain the Quantity| ) )
       ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Error Occured' ) )
    ).
            ENDIF.
          ENDIF.

        ENDLOOP.


      ENDIF.

    ENDLOOP.

*    ENDLOOP.

  ENDMETHOD.



  METHOD get_instance_features.
********************************* Item table - Get Instance Features *************************************************************************

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY Item
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_batchitmins).

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
ENTITY ZrBatchSheetHdr
ALL FIELDS WITH CORRESPONDING #( keys )
RESULT DATA(lt_batchsht).

    DATA(lv_is_lab_team) = lcl_lab_helper=>is_lab_allowed( ).
    DATA(lv_is_prd_team) = lcl_lab_helper=>is_prd_allowed( ).
    DATA(lv_is_release) = lt_batchsht[ 1 ]-BatchStatus.

    DATA(lv_is_release_po) = lcl_lab_helper=>is_release_po( processorder = lt_batchsht[ 1 ]-Productionorder ).
    IF lt_batchitmins IS NOT INITIAL.
      result = VALUE #( FOR ls IN lt_batchitmins
      LET


        " Itemcode logic (unchanged)
lv_state = COND #(
                  WHEN ls-Type = '02' AND lv_is_lab_team = abap_true
                    THEN if_abap_behv=>fc-f-unrestricted   " LAB team edits Itemcode for Type 02
                  WHEN ls-Type <> ''
                    THEN if_abap_behv=>fc-f-unrestricted
                  ELSE
                    if_abap_behv=>fc-f-read_only )


        " StdQty (LAB team ONLY when Type = '')
        lv_std_state = COND #(
                        WHEN lv_is_lab_team = abap_true AND ls-Type = '' AND lv_is_release <> 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        ELSE
                          if_abap_behv=>fc-f-read_only )

        " AdditionalQty (PRD team only, Type = '01')
        lv_prdtype_state = COND #(
                        WHEN lv_is_prd_team = abap_true AND ls-Type = '01' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        ELSE
                          if_abap_behv=>fc-f-read_only )

        " NewQty (PRD team Type = '02', LAB team never edits)
     lv_newline_state = COND #(
                  WHEN ls-Type = '02' AND lv_is_prd_team = abap_true AND lv_is_release = 'R'
                    THEN if_abap_behv=>fc-f-unrestricted   " PRD edits qty for Type 02
                  ELSE
                    if_abap_behv=>fc-f-read_only )


        "========================================================
        " FIXED LOGIC FOR Batch / StorageLoc / Comments
        " LAB TEAM: editable when Type = ''
        " PRD TEAM: editable when Type = '01'
        "========================================================
        lv_common_fields_state = COND #(
                        WHEN lv_is_lab_team = abap_true  AND ls-Type = '' AND lv_is_release <> 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        WHEN lv_is_prd_team = abap_true AND ls-Type = '01' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                           WHEN lv_is_prd_team = abap_true AND ls-Type = '02' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        ELSE
                          if_abap_behv=>fc-f-read_only )
          "========================================================
        " FIXED LOGIC FOR Item Code

        "========================================================
        lv_itmcode_state = COND #(
                        WHEN lv_is_lab_team = abap_true  AND ls-Type = '' AND lv_is_release <> 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        WHEN lv_is_prd_team = abap_true AND ls-Type = '01' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                           WHEN lv_is_lab_team = abap_true AND ls-Type = '02' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-f-unrestricted
                        ELSE
                          if_abap_behv=>fc-f-read_only )

            lv_delaction_state = COND #(
*                        WHEN lv_is_release <> 'R' AND lv_is_release_po <> abap_true
*                          THEN if_abap_behv=>fc-o-enabled
                            WHEN lv_is_lab_team = abap_true  AND ls-Type = '' AND lv_is_release <> 'R' AND lv_is_release_po <> abap_true
                            THEN if_abap_behv=>fc-o-enabled
                         WHEN ls-Type = '01' AND lv_is_release = 'R'
                            THEN if_abap_behv=>fc-o-enabled
                           WHEN  ls-Type = '02' AND lv_is_release = 'R'
                          THEN if_abap_behv=>fc-o-enabled
                           ELSE
                          if_abap_behv=>fc-o-disabled )
            lv_action_state = COND #(
                        WHEN lv_is_release <> 'R'
                          THEN if_abap_behv=>fc-o-enabled
                           ELSE
                          if_abap_behv=>fc-o-disabled )

lv_additional_state = COND #(

                    "Production team only, not released
                    WHEN lv_is_prd_team = abap_true
                         AND   lv_is_release = 'R'
                          AND keys[ 1 ]-%is_draft = '01'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )
      IN
      (
        %tky                = ls-%tky

        %field-Itemcode     = lv_itmcode_state
        %field-Stdqty       = lv_std_state
        %field-AdditionalQty = lv_prdtype_state
        %field-NewQty        = lv_newline_state

        " The three fields controlled by the new rule:
        %field-Batch         = lv_common_fields_state
        %field-Storageloc    = lv_common_fields_state
        %field-Comments      = lv_common_fields_state

       " %action-copydetails = lv_action_state
      %delete = lv_delaction_state
      %action-additionalline = lv_additional_state

      )
  ).
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD copydetails.
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
           ENTITY Item
           ALL FIELDS WITH CORRESPONDING #( keys )
           RESULT DATA(lt_old_items).

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_item
   ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = lt_old_items[ 1 ]-Productionorder ) )
    RESULT DATA(result_items).


*    DATA(lv_max_itemno) = REDUCE i(
*       INIT max = '0000'
*       FOR row IN result_items
*       NEXT max = COND #( WHEN row-Itemno > max THEN row-Itemno ELSE max )
*   ).

    DATA(lv_max_itemno) = REDUCE i(
     INIT max = 0
     FOR row IN result_items
     NEXT max = COND i(
       WHEN CONV i( row-Itemno ) > max
       THEN CONV i( row-Itemno )
       ELSE max
     )
   ).



    DATA lt_items TYPE STANDARD TABLE OF zr_batchsheet_item.
    DATA ls_item  TYPE zr_batchsheet_item.
    lv_max_itemno = lv_max_itemno + 1.

    ls_item-Itemno = |{ lv_max_itemno }|.
    "ls_item-ReserveItmno          = lv_max_itemno.




    LOOP AT lt_old_items ASSIGNING FIELD-SYMBOL(<old>).


      ls_item-Productionorder       = <old>-Productionorder.
      ls_item-Itemcode              = <old>-Itemcode.
      ls_item-ItemDesc = <old>-ItemDesc.
      ls_item-Batch                = <old>-Batch.
      ls_item-Stdqty                = <old>-Stdqty.
      ls_item-Totbatchsize          = <old>-Totbatchsize.
      ls_item-Batchsize             = <old>-Batchsize.
      ls_item-Storageloc            = <old>-Storageloc.
      ls_item-ConsumedQty           = <old>-ConsumedQty.
      ls_item-BatchReservationitm   = <old>-BatchReservationitm.
      ls_item-Plant                 = <old>-Plant.
      ls_item-RequireQty            = <old>-RequireQty.
      ls_item-Unitcode              = <old>-Unitcode.
      APPEND ls_item TO lt_items.

    ENDLOOP.
    MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
         CREATE BY \_item FROM VALUE #(
                (
                  Productionorder = <old>-Productionorder
    %is_draft = '01'
                   %target = VALUE #(
              FOR i = 1 UNTIL i > lines( lt_items )
              LET li = lt_items[ i ] IN
              (
                %cid = |CID_{ <old>-Productionorder }_{ lv_max_itemno }|
    %is_draft = '01'

                       Itemcode        = li-Itemcode
                       Itemno          = li-Itemno
                       Stdqty          = li-Stdqty
                       Totbatchsize    = li-Totbatchsize
                       Batchsize       = li-Batchsize
                       Batch           = li-Batch
                       Storageloc      = li-Storageloc
                      " SupplierBatchNo = li-SupplierBatchNo
                       ConsumedQty     = li-ConsumedQty
                        "ReserveItmno = li-ReserveItmno
                        BatchReservationitm = li-BatchReservationitm
                        Plant = li-Plant
                        RequireQty = li-RequireQty
                        Unitcode = li-Unitcode
                       %control = VALUE #(
                         Itemcode        = if_abap_behv=>mk-on
                         Itemno          = if_abap_behv=>mk-on
                         Stdqty          = if_abap_behv=>mk-on
                         Totbatchsize    = if_abap_behv=>mk-on
                         Batchsize       = if_abap_behv=>mk-on
                        Batch           = if_abap_behv=>mk-on
                         Storageloc      = if_abap_behv=>mk-on
                       "  SupplierBatchNo = if_abap_behv=>mk-on
                         ConsumedQty     = if_abap_behv=>mk-on
                        " ReserveItmno    = if_abap_behv=>mk-on
                         Plant           = if_abap_behv=>mk-on
                         RequireQty      = if_abap_behv=>mk-on
                         Unitcode       = if_abap_behv=>mk-on
                         BatchReservationitm = if_abap_behv=>mk-on

                       )
                    )
                  )
                )
              )
          MAPPED DATA(mapped_create)
          FAILED DATA(failed_info)
          REPORTED DATA(reported_info).

    LOOP AT reported_info-item INTO DATA(ls_prdorder).
      IF ls_prdorder-%msg IS NOT INITIAL.
        DATA(msg_obj) = ls_prdorder-%msg.
        DATA(msg) = msg_obj->if_message~get_text( ).

        INSERT VALUE #( %msg = msg_obj )
            INTO TABLE reported-zrbatchsheethdr.
      ENDIF.
    ENDLOOP.
    DATA(x) = 0.

  ENDMETHOD.




  METHOD onItmDelete.
*    LOOP AT keys INTO DATA(ls_key).
*      "Read - Batch Sheet Item table
*
*      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*      ENTITY ZrBatchSheetHdr BY \_item
*     ALL FIELDS WITH VALUE #( (  %is_draft = ls_key-%is_draft  %key-Productionorder = ls_key-Productionorder ) )
*      RESULT DATA(lt_items).
*
*      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*     ENTITY ZrBatchSheetHdr
*    ALL FIELDS WITH VALUE #( (  %is_draft = ls_key-%is_draft  %key-Productionorder = ls_key-Productionorder ) )
*     RESULT DATA(lt_root).
*
*      IF lt_items IS NOT INITIAL AND lt_root IS NOT INITIAL.
*
*        DATA: lt_batch_resv TYPE SORTED TABLE OF i_reservationdocumentitem-ReservationItem WITH UNIQUE KEY table_line.
*
*        IF lt_root[ 1 ]-BatchStatus = 'R'.
*          lt_batch_resv = VALUE #( FOR ls_itm IN lt_items WHERE ( ReserveItmno IS NOT INITIAL AND Type <> '' ) ( ls_itm-ReserveItmno )  ).
*        ELSEIF lt_root[ 1 ]-BatchStatus <> 'G' OR lt_root[ 1 ]-BatchStatus = '' OR lt_root[ 1 ]-BatchStatus = 'H'.
*          lt_batch_resv = VALUE #( FOR ls_itm IN lt_items WHERE ( ReserveItmno IS NOT INITIAL AND Type = '' ) ( ls_itm-ReserveItmno ) ).
*        ENDIF.
*
*
*        "Read the Process order component details
*        READ ENTITY FORWARDING PRIVILEGED I_ProcessOrderTP
*         BY \_Component
*         ALL FIELDS
*          WITH VALUE #( ( %key-ProcessOrder          = ls_key-Productionorder
*                         ) )
*         RESULT FINAL(result)
*         FAILED FINAL(failed).
*        LOOP AT result INTO DATA(ls_res) WHERE BatchSplitType = '' AND MatlCompIsMarkedForDeletion <> 'X'.
*
**          "1. Skip protected material
**          IF ls_res-Material = lt_root[ 1 ]-Epgrade.
**            CONTINUE.
**          ENDIF.
*
*
*
*          READ TABLE lt_batch_resv WITH TABLE KEY table_line = ls_res-ReservationItem TRANSPORTING NO FIELDS.
*
*          IF sy-subrc <> 0.
*            "Not found in batch sheet AND not protected material → delete
*            MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp
*              EXECUTE delete
*              FROM VALUE #(
*                ( %key-Reservation           = ls_res-Reservation
*                  %key-ReservationItem       = ls_res-ReservationItem
*                  %key-ReservationRecordType = ls_res-ReservationRecordType )
*              )
*              FAILED   DATA(failed_po)
*              REPORTED DATA(reported_po).
*
*            IF failed_po IS NOT INITIAL OR reported_po IS NOT INITIAL.
*              zbp_r_batch_sheet_hdr=>isdelete = abap_true.
*            ENDIF.
*
*          ENDIF.
*
*        ENDLOOP.
*
*
*      ENDIF.
*
*    ENDLOOP.

  ENDMETHOD.

  METHOD onItemSave.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
ENTITY ZrBatchSheetHdr
ALL FIELDS WITH CORRESPONDING #( keys )
RESULT DATA(lt_zr_batchsheet).
    DATA lt_update TYPE TABLE FOR UPDATE zr_batch_sheet_hdr.

    LOOP AT lt_zr_batchsheet INTO DATA(ls_hdr).


      IF zbp_r_batch_sheet_hdr=>gv_root_marked = abap_true.
        RETURN.
      ENDIF.

      zbp_r_batch_sheet_hdr=>gv_root_marked = abap_false.

      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY ZrBatchSheetHdr
          UPDATE FIELDS ( LastChangedAt )
          WITH VALUE #( (
            %key = ls_hdr-%key
            LastChangedAt = cl_abap_context_info=>get_system_time( )
          ) ).

    ENDLOOP.
  ENDMETHOD.

  METHOD delete_itm.
*  DATA:  lt_updateitms TYPE TABLE FOR UPDATE zr_batchsheet_item,
*          ls_updateitm  LIKE LINE OF lt_updateitms.
*  LOOP AT keys INTO DATA(ls_key).
*
*  "Read process order components once per key
*  READ ENTITY i_processordertp
*    BY \_Component
*    ALL FIELDS
*    WITH VALUE #(
*      ( %key-ProcessOrder = ls_key-Productionorder )
*    )
*    RESULT DATA(lt_components).
*
*  LOOP AT lt_components INTO DATA(ls_comp)
*       WHERE ReservationItem = ls_key-Itemno.
*
*    "Delete Process Order Component
*    MODIFY ENTITY i_processordercomponenttp
*      EXECUTE delete
*      FROM VALUE #(
*        ( %key-Reservation           = ls_comp-Reservation
*          %key-ReservationItem       = ls_comp-ReservationItem
*          %key-ReservationRecordType = space )
*      )
*      FAILED   DATA(lt_failed_po)
*      REPORTED DATA(lt_reported_po).
*
*    IF lt_failed_po IS INITIAL AND lt_reported_po IS INITIAL.
*
*      "Prepare Batch Sheet Item update
*      CLEAR ls_updateitm.
*      ls_updateitm-%key-Productionorder = ls_key-Productionorder.
*      ls_updateitm-%key-Itemno          = ls_key-Itemno.
*      ls_updateitm-%is_draft            = ls_key-%is_draft.
*      ls_updateitm-isdelete             = abap_true.
*      ls_updateitm-%control-isdelete    = if_abap_behv=>mk-on.
*
*      APPEND ls_updateitm TO lt_updateitms.
*
*    ELSE.
*      "Error handling
*      APPEND VALUE #(
*        %cid = ls_key-%cid_ref
*      ) TO failed-zrbatchsheethdr.
*
*      APPEND VALUE #(
*        %msg = new_message_with_text(
*                 severity = if_abap_behv_message=>severity-error
*                 text     = |Failed to delete Process Order component for Item { ls_key-Itemno }| )
*      ) TO reported-zrbatchsheethdr.
*    ENDIF.
*
*  ENDLOOP.
*
*ENDLOOP.
*  IF lt_updateitms IS NOT INITIAL.
*  MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*    ENTITY Item
*      UPDATE FROM lt_updateitms
*    REPORTED DATA(lt_reporteditm)
*    FAILED   DATA(lt_failed_itm)
*    MAPPED  DATA(lt_mapped_itm).
*ENDIF.


  ENDMETHOD.

  METHOD onValidateDel.



    IF zbp_r_batch_sheet_hdr=>isdelete = abap_true.

      LOOP AT keys INTO DATA(ls_key).
        READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_batchsheet_hdr).
        LOOP AT lt_batchsheet_hdr INTO DATA(ls_batchsheet).


          APPEND VALUE #( %tky = ls_batchsheet-%tky ) TO failed-zrbatchsheethdr.
          reported-zrbatchsheethdr = VALUE #(

  ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = |Failed to delete Process Order component | ) )
   ( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = 'Action not allowed' ) )
).
          " Item was marked deleted in this request

        ENDLOOP.
      ENDLOOP.
    ENDIF.


  ENDMETHOD.





  METHOD additionalline.
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY Item
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_old_items).

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_item
   ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = lt_old_items[ 1 ]-Productionorder ) )
    RESULT DATA(result_items).

    "Read Root Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr
   ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = lt_old_items[ 1 ]-Productionorder ) )
    RESULT DATA(res_header).


    IF res_header[ 1 ]-BatchStatus = 'R'.
      DATA(lv_max_itemno) = REDUCE i(
       INIT max = 0
       FOR row IN result_items
       NEXT max = COND i(
         WHEN CONV i( row-Itemno ) > max
         THEN CONV i( row-Itemno )
         ELSE max
       )
     ).



      DATA lt_items TYPE STANDARD TABLE OF zr_batchsheet_item.
      DATA ls_item  TYPE zr_batchsheet_item.
      lv_max_itemno = lv_max_itemno + 1.

      ls_item-Itemno = |{ lv_max_itemno }|.
      "ls_item-ReserveItmno          = lv_max_itemno.




      LOOP AT lt_old_items ASSIGNING FIELD-SYMBOL(<old>).

        IF ls_item-Itemno IS INITIAL.
          lv_max_itemno = lv_max_itemno + 1.
          ls_item-Itemno = |{ lv_max_itemno }|.
        ENDIF.
        ls_item-Productionorder       = <old>-Productionorder.
        ls_item-Itemcode              = <old>-Itemcode.
        ls_item-ItemDesc = <old>-ItemDesc.
        ls_item-Batch                = <old>-Batch.

        ls_item-Storageloc            = <old>-Storageloc.

        ls_item-BatchReservationitm   = <old>-BatchReservationitm.
        ls_item-Plant                 = <old>-Plant.
        ls_item-AdditionalQty = <old>-AdditionalQty.
        APPEND ls_item TO lt_items.
        CLEAR: ls_item.
      ENDLOOP.
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY ZrBatchSheetHdr
           CREATE BY \_item FROM VALUE #(
                  (
                    Productionorder = <old>-Productionorder
      %is_draft = '01'
                     %target = VALUE #(
                FOR i = 1 UNTIL i > lines( lt_items )
                LET li = lt_items[ i ] IN

                (
                  %cid = |CID_{ i }| "|CID_{ <old>-Productionorder }_{ lv_max_itemno }|
      %is_draft = '01'

                         Itemcode        = li-Itemcode
                         Itemno          = li-Itemno
                         ItemNoInt = li-Itemno
                         Type = '01'
                         Batch           = li-Batch
                         Storageloc      = li-Storageloc
                          AdditionalQty = li-AdditionalQty
                          BatchReservationitm = li-BatchReservationitm
                          Plant = li-Plant

                         %control = VALUE #(
                           Itemcode        = if_abap_behv=>mk-on
                           Itemno          = if_abap_behv=>mk-on
                           ItemNoInt  = if_abap_behv=>mk-on
                          Type  = if_abap_behv=>mk-on
                          Batch           = if_abap_behv=>mk-on
                           Storageloc      = if_abap_behv=>mk-on
                          AdditionalQty = if_abap_behv=>mk-on
                           Plant           = if_abap_behv=>mk-on

                           BatchReservationitm = if_abap_behv=>mk-on

                         )
                      )
                    )
                  )
                )
            MAPPED DATA(mapped_create)
            FAILED DATA(failed_info)
            REPORTED DATA(reported_info).

      LOOP AT reported_info-item INTO DATA(ls_prdorder).
        IF ls_prdorder-%msg IS NOT INITIAL.
          DATA(msg_obj) = ls_prdorder-%msg.
          DATA(msg) = msg_obj->if_message~get_text( ).

          INSERT VALUE #( %msg = msg_obj )
              INTO TABLE reported-zrbatchsheethdr.
        ENDIF.
      ENDLOOP.
****************************************************  Check the Additional and new material type     **********************************************************************************
*    IF mapped_create-item IS NOT INITIAL.
*      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*                      ENTITY ZrBatchSheetHdr
*
*                    UPDATE FIELDS ( BatchStatus )
*                     WITH VALUE
*               #( (
*
*               %tky = res_header[ 1 ]-%tky
*          BatchStatus = 'S'
*
*               ) )
*                MAPPED DATA(lt_mapped)
*                      FAILED DATA(lt_failed)
*                        REPORTED DATA(lt_reported).
*     EXIT.
*    ENDIF.
      DATA(x) = 0.
    ENDIF.
  ENDMETHOD.



  METHOD OnModify.

    DATA: lt_update TYPE TABLE FOR UPDATE zr_batch_sheet_hdr\\Item,
          ls_update LIKE LINE OF lt_update.

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY Item
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_entities).



    IF lt_entities IS NOT INITIAL.
      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
       ENTITY ZrBatchSheetHdr
       ALL FIELDS WITH CORRESPONDING #( keys )
       RESULT DATA(lt_root).


      LOOP AT lt_entities INTO DATA(ls_entities).
        CLEAR: ls_update.

        "Calculate Total Batch Size
        DATA: lv_totbatchsize TYPE p DECIMALS 3,
              lv_batchsz      TYPE p DECIMALS 3.

        CLEAR: lv_totbatchsize.

        IF ls_entities-Stdqty > 0.
          lv_totbatchsize = ( ls_entities-Stdqty * lt_root[ 1 ]-Qtytoproduce ) / 100.
        ENDIF.
        IF lv_totbatchsize <> ls_entities-Totbatchsize.
          ls_update-%key = ls_entities-%key.
          ls_update-%is_draft = ls_entities-%is_draft.
          ls_update-Totbatchsize = lv_totbatchsize.
          ls_update-%control-Totbatchsize = if_abap_behv=>mk-on.

        ENDIF.


        CLEAR: lv_batchsz.
        DATA(noofbatch) = lt_root[ 1 ]-Noofbatches.
        IF lv_totbatchsize > 0 AND noofbatch IS NOT INITIAL.
          lv_batchsz =  lv_totbatchsize / noofbatch.
        ENDIF.
        IF lv_batchsz <> ls_entities-Batchsize.
          ls_update-%key = ls_entities-%key.
          ls_update-%is_draft = ls_entities-%is_draft.
          ls_update-Batchsize = lv_batchsz.
          ls_update-%control-Batchsize = if_abap_behv=>mk-on.

        ENDIF.




        CLEAR: lv_totbatchsize,noofbatch,lv_batchsz.

        IF ls_update IS NOT INITIAL.
          APPEND ls_update TO lt_update.
        ENDIF.

      ENDLOOP.

    ENDIF.
    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE

      ENTITY Item
      UPDATE FROM lt_update
      REPORTED DATA(lt_reported)
      FAILED DATA(lt_failed)
      MAPPED DATA(lt_mapped).
    ENDIF.
  ENDMETHOD.


  METHOD prtselect.
    IF keys IS NOT INITIAL.
      zbp_r_batch_sheet_hdr=>lt_prtselect = VALUE #(
                                                      FOR key IN keys
                                                      (
                                                          Productionorder = key-Productionorder
                                                          Itemno = key-Itemno
                                                      )
                                                   ).
    ENDIF.
  ENDMETHOD.

  METHOD prtunselect.
    IF keys IS NOT INITIAL.
      zbp_r_batch_sheet_hdr=>lt_prtunselect = VALUE #(
                                                      FOR key IN keys
                                                      (
                                                          Productionorder = key-Productionorder
                                                          Itemno = key-Itemno
                                                      )
                                                   ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.


CLASS lhc_salesorder DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.

    CLASS-METHODS get_year_code
      IMPORTING iv_year        TYPE i
      RETURNING VALUE(rv_code) TYPE string.

    CLASS-METHODS create_batch
      IMPORTING material           TYPE matnr
                batch              TYPE charg_d
                plant              TYPE werks_d
                processorder       TYPE aufnr
                batchsht_date      TYPE d
                expdate            TYPE d OPTIONAL
      RETURNING VALUE(rv_response) TYPE abap_bool.
    TYPES: ty_msg_tab TYPE STANDARD TABLE OF string WITH EMPTY KEY.




  PRIVATE SECTION.



    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR SalesOrder RESULT result.

    METHODS confirm_so FOR MODIFY
      IMPORTING keys FOR ACTION SalesOrder~confirm_so RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR SalesOrder RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR salesorder RESULT result.
    METHODS validatesoitm FOR VALIDATE ON SAVE
      IMPORTING keys FOR salesorder~validatesoitm.

ENDCLASS.

CLASS lhc_salesorder IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD confirm_so.

    DATA(lv_prodorder) = keys[ 1 ]-Productionorder.

    "1) Read all SO items under header
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr BY \_sodetails
      ALL FIELDS
      WITH VALUE #( ( Productionorder = lv_prodorder ) )
      RESULT DATA(lt_all_items).

    "1A) Read all header
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      ALL FIELDS
      WITH VALUE #( ( Productionorder = lv_prodorder ) )
      RESULT DATA(lt_batch).

    "2) Read UI-selected SO items
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY SalesOrder
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_selected_items).
************************************* Valdiate Non Productive Relevant *****************************************************
LOOP AT lt_selected_items INTO DATA(ls_itm).



SELECT SINGLE SalesOrder, SalesOrderItem, YY1_NonProductionRelev_SDI
  FROM I_SalesOrderItem
  WHERE SalesOrder     = @ls_itm-Smpno
    AND SalesOrderItem = @ls_itm-Soitmid
    AND YY1_NonProductionRelev_SDI = 'X'
  INTO @DATA(lt_valid_item).


    IF lt_valid_item IS NOT INITIAL.

      APPEND VALUE #( %tky = ls_itm-%tky ) TO failed-salesorder.

      APPEND VALUE #(
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Sales order item contain non-productive entries.| )
      ) TO reported-salesorder.
    EXIT.
    ENDIF.
ENDLOOP.
*************************************** Validate Sales order Items ****************************************************************
    DATA(lv_total_alloc_qty) = REDUCE decfloat34(
      INIT sum = CONV decfloat34( 0 )
      FOR ls_item IN lt_selected_items
      NEXT sum = sum + CONV decfloat34( ls_item-AllocateQty )
    ).


    IF lv_total_alloc_qty GT lt_batch[ 1 ]-Orderqty.
      "Error
      APPEND VALUE #( %tky = keys[ 1 ]-%tky

               ) TO failed-salesorder.
      APPEND VALUE #(

                        %msg = new_message_with_text(
                                    severity = if_abap_behv_message=>severity-error
                                    text = |Allocated quantity { lv_total_alloc_qty } exceeds order quantity| )
                                    ) TO reported-salesorder.
      EXIT.
    ELSE.



********************************************* Delete the unselected lines in sales order ****************************************************


      "3) Build lookup table for selected items (SO + Item)
      TYPES: BEGIN OF ty_key,
               smpno TYPE zsalesorder_tbl-salesorder,
               soitm TYPE zsalesorder_tbl-soitemno,
             END OF ty_key.

      DATA lt_selected_keys TYPE HASHED TABLE OF ty_key
           WITH UNIQUE KEY smpno soitm.

      LOOP AT lt_selected_items INTO DATA(ls_sel).
        INSERT VALUE ty_key(
          smpno = ls_sel-Smpno
          soitm = ls_sel-Soitmid
        ) INTO TABLE lt_selected_keys.
      ENDLOOP.


      "4) Determine items to delete

      DATA lt_delete_items LIKE lt_all_items.


      LOOP AT lt_all_items INTO DATA(ls_all).


        IF NOT line_exists(
             lt_selected_keys[
               smpno = ls_all-Smpno
               soitm = ls_all-Soitmid
             ]
           ).
          APPEND ls_all TO lt_delete_items.
        ENDIF.




      ENDLOOP.


      "5) Update selected items & Delete unselected items
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY SalesOrder
        UPDATE FIELDS ( Status )
        WITH VALUE #(
          FOR ls IN lt_selected_items
          ( %tky   = ls-%tky
            Status = '02' )

        )
         DELETE FROM VALUE #(
        FOR ls IN lt_delete_items
        ( %tky = ls-%tky ) ).

    ENDIF.


  ENDMETHOD.




  METHOD get_year_code.
*    " Special case: 2025 = Z
    IF iv_year = 2025.
      rv_code = 'Z'.
      RETURN.
    ENDIF.
    IF iv_year = 2026.
      rv_code = 'AA'.
      RETURN.
    ENDIF.
    " Base year for AA logic
    DATA(lv_offset) = iv_year - 2026.

    IF lv_offset IS NOT INITIAL.

      " Base-26 digits
      DATA(lv_first) = lv_offset DIV 26.
      DATA(lv_second) = lv_offset MOD 26.

      rv_code =
        |{ substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_first len = 1 ) }{
           substring( val = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' off = lv_second len = 1 ) }|.

    ENDIF.

  ENDMETHOD.

  METHOD create_batch.
    IF material IS NOT INITIAL AND batch IS NOT INITIAL.
      MODIFY ENTITIES OF I_BatchTP_2
     ENTITY Batch
     CREATE FROM VALUE #( ( Material = material
     Batch = batch
     ManufactureDate                = batchsht_date
     ShelfLifeExpirationDate = expdate
     %control-Material = cl_abap_behv=>flag_changed
     %control-Batch = cl_abap_behv=>flag_changed
     %control-ManufactureDate = cl_abap_behv=>flag_changed
      %control-ShelfLifeExpirationDate = cl_abap_behv=>flag_changed
     %cid = 'C1'
     ) )
     CREATE BY \_BatchPlantTP
     FROM VALUE #( ( %cid_ref = 'C1'
     Material = material
     Batch = batch
     %target = VALUE #( ( %cid = 'C2'
     Material = material
     Batch = batch
     Plant = plant
     %control-Material = cl_abap_behv=>flag_changed
     %control-Plant = cl_abap_behv=>flag_changed
     %control-Batch = cl_abap_behv=>flag_changed
     ) )
     ) )
     MAPPED DATA(batch_mapped)
     FAILED DATA(batch_failed)
     REPORTED DATA(batch_reported).
      IF batch_mapped IS NOT INITIAL.
        rv_response = abap_true.

      ELSE.
        rv_response = abap_false.
      ENDIF.
    ENDIF.
  ENDMETHOD.



  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD get_instance_features.

    "Sales Order Items - Get Instance Features
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY SalesOrder
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_batchsheetins).

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_batchsht).

    CHECK lt_batchsheetins IS NOT INITIAL.

    DATA(lv_is_release) = lt_batchsht[ 1 ]-BatchStatus.



    "----------------------------------------
    " Single business rule
    "----------------------------------------
    IF lv_is_release = 'H'
    OR lv_is_release = 'R'
    OR lv_is_release = 'G'
    OR lv_is_release = 'C'.

      DATA(lv_delete_state) = if_abap_behv=>fc-o-disabled.
      DATA(lv_action_state) = if_abap_behv=>fc-o-disabled.
      DATA(lv_field_state)  = if_abap_behv=>fc-f-read_only.

    ELSE.

      lv_delete_state = if_abap_behv=>fc-o-enabled.
      lv_action_state = if_abap_behv=>fc-o-enabled.
      lv_field_state  = if_abap_behv=>fc-f-unrestricted.

    ENDIF.

    "----------------------------------------
    " Additional rule: Draft → action disabled
    "----------------------------------------
    IF keys[ 1 ]-%is_draft = '01'.
      lv_action_state = if_abap_behv=>fc-o-disabled.
    ENDIF.

    "----------------------------------------
    " Build result
    "----------------------------------------
    result =
      VALUE #(
        FOR ls IN lt_batchsheetins
        (
          %tky                = ls-%tky
          %delete             = lv_delete_state
          %action-confirm_so  = lv_action_state
          %field-AllocateQty  =  COND #(
          WHEN ls-Status = '02'
          THEN if_abap_behv=>fc-f-read_only
          ELSE lv_field_state
        )
        )
      ).

  ENDMETHOD.




  METHOD validatesoitm.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY SalesOrder
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    LOOP AT lt_items INTO DATA(ls_item).

      " Get already allocated quantity (status = 02)
      SELECT SINGLE  FROM zsalesorder_tbl FIELDS SUM( allocateqty ) AS AllocateQty

   WHERE status = '02'  AND salesorder = @ls_item-Smpno
AND soitemno   = @ls_item-Soitmid
  GROUP BY salesorder,soitemno
    INTO @DATA(lv_allocated_qty).

      IF lv_allocated_qty IS INITIAL.
        DATA(all_qty) = 0.
      ELSE.
        all_qty = lv_allocated_qty.
      ENDIF.

      DATA: lv_remaining_qty TYPE p LENGTH 13 DECIMALS 3.
      IF ls_item-Orderqty IS NOT INITIAL.
        lv_remaining_qty =  ls_item-Orderqty - all_qty.
      ENDIF.

      IF ls_item-AllocateQty > lv_remaining_qty.

        " Block save
        APPEND VALUE #( %tky = ls_item-%tky )
          TO failed-salesorder.

        " Field-level error
        APPEND VALUE #(
          %tky = ls_item-%tky
          %element-AllocateQty = if_abap_behv=>mk-on
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text = |SMP { ls_item-Smpno }: Allocated Qty exceeds Order Qty.|
                 )
        ) TO reported-salesorder.


      ENDIF.
      CLEAR: all_qty,lv_allocated_qty.
    ENDLOOP.

  ENDMETHOD.




ENDCLASS.


CLASS lsc_zr_batch_sheet_hdr DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zr_batch_sheet_hdr IMPLEMENTATION.

  METHOD save_modified.




    IF zbp_r_batch_sheet_hdr=>lt_prtselect IS NOT INITIAL.

      LOOP AT zbp_r_batch_sheet_hdr=>lt_prtselect INTO DATA(ls_prt).

        UPDATE zbatchsheet_item SET prt_select = @abap_true
        WHERE productionorder = @ls_prt-Productionorder AND itemno = @ls_prt-Itemno.

      ENDLOOP.

    ENDIF.

    IF zbp_r_batch_sheet_hdr=>lt_prtunselect IS NOT INITIAL.

      LOOP AT zbp_r_batch_sheet_hdr=>lt_prtunselect INTO DATA(ls_unprt).

        UPDATE zbatchsheet_item SET prt_select = @abap_false
        WHERE productionorder = @ls_unprt-Productionorder AND itemno = @ls_unprt-Itemno.

      ENDLOOP.

    ENDIF.


    DATA(lv_debugger2) = 10.

    IF create-zrbatchsheethdr IS NOT INITIAL.

    ENDIF.
    IF update-zrbatchsheethdr IS NOT INITIAL.
*    RAISE ENTITY EVENT zr_batch_sheet_hdr~Sync_component
*    FROM VALUE #(
*    FOR ls_batchsht IN update-zrbatchsheethdr
*     WHERE ( batchstatus = 'P' )
*    (
*        %key = ls_batchsht-%key
*        processorder = ls_batchsht-Productionorder
*     )
*     ).




      RAISE ENTITY EVENT zr_batch_sheet_hdr~Sync_component
        FROM VALUE #(
          FOR ls_batchsht IN update-zrbatchsheethdr
          WHERE ( batchstatus = 'U' )       "update header
          (
            %key = ls_batchsht-%key
            processorder = ls_batchsht-Productionorder
          )
        ).



      RAISE ENTITY EVENT zr_batch_sheet_hdr~Sync_release
 FROM VALUE #(
   FOR ls_batchsht IN update-zrbatchsheethdr
   WHERE ( batchstatus = 'P' )       "Pre-Release
   (
     %key = ls_batchsht-%key
     processorder = ls_batchsht-Productionorder
   )
 ).

      RAISE ENTITY EVENT zr_batch_sheet_hdr~Syn1
      FROM VALUE #(
        FOR ls IN update-zrbatchsheethdr
        (
          %key = ls-%key

        )
      ).


    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zr_batch_sheet_hdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS is_update_allowed
      RETURNING VALUE(r_result) TYPE abap_bool.

    TYPES ty_msg_ref TYPE REF TO if_abap_behv_message.
    TYPES ty_msg_tab TYPE STANDARD TABLE OF ty_msg_ref WITH EMPTY KEY.

    CLASS-METHODS create_process_component
      IMPORTING
        iv_orderinternalid          TYPE I_ProcessOrderOperationTP-orderinternalid
        iv_orderoperationinternalid TYPE I_ProcessOrderOperationTP-orderoperationinternalid
        iv_material                 TYPE matnr
        iv_quantity                 TYPE any
        iv_batch                    TYPE charg_d OPTIONAL
        iv_storagelocation          TYPE lgort_d OPTIONAL
      CHANGING
        et_messages                 TYPE ty_msg_tab
      RETURNING
        VALUE(rv_reservationitem)   TYPE rspos.


    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR ZrBatchSheetHdr
        RESULT result,
      hold FOR MODIFY
        IMPORTING keys FOR ACTION ZrBatchSheetHdr~hold RESULT result.

    METHODS release FOR MODIFY
      IMPORTING keys FOR ACTION ZrBatchSheetHdr~release RESULT result.

    METHODS save FOR MODIFY
      IMPORTING keys FOR ACTION ZrBatchSheetHdr~save RESULT result.

    METHODS calculate_qty FOR MODIFY
      IMPORTING keys FOR ACTION ZrBatchSheetHdr~calculate_qty RESULT result.
    METHODS fetch_so FOR MODIFY
      IMPORTING keys FOR ACTION ZrBatchSheetHdr~fetch_so RESULT result.
    METHODS Additional_line FOR MODIFY
      IMPORTING keys FOR ACTION ZrBatchSheetHdr~Additional_line RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR ZrBatchSheetHdr RESULT result.
    METHODS new_line FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~new_line RESULT result.

    METHODS batch FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~batch RESULT result.

    METHODS CreateBatchSheet FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~CreateBatchSheet.
    METHODS onSave FOR DETERMINE ON SAVE
      IMPORTING keys FOR ZrBatchSheetHdr~onSave.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ZrBatchSheetHdr RESULT result.
    METHODS get_global_features FOR GLOBAL FEATURES
      IMPORTING REQUEST requested_features FOR zrbatchsheethdr RESULT result.
    METHODS checkavail FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~checkavail RESULT result.

    METHODS ondelete FOR DETERMINE ON SAVE
      IMPORTING keys FOR zrbatchsheethdr~ondelete.
    METHODS navigate FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~navigate RESULT result.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~print RESULT result.
    METHODS picklistprint FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~picklistprint RESULT result.
    METHODS onmodifyroot FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zrbatchsheethdr~onmodifyroot.
    METHODS additem FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~additem.
    METHODS reset FOR MODIFY
      IMPORTING keys FOR ACTION zrbatchsheethdr~reset RESULT result.


ENDCLASS.

CLASS lhc_zr_batch_sheet_hdr IMPLEMENTATION.
  METHOD get_global_authorizations.

*     Check method IS_UPDATE_ALLOWED (Authorization simulation Check method)
    IF is_update_allowed( ) = abap_true.

*       update result with Create Allowed - Production Team
      result-%action-CreateBatchSheet = if_abap_behv=>auth-allowed.


    ELSE.

*       update result with Create Not Allowed - Lab Team
      result-%action-CreateBatchSheet = if_abap_behv=>auth-unauthorized.

    ENDIF.



  ENDMETHOD.
  METHOD hold.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY ZrBatchSheetHdr
       ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_zr_batchsheet).
    IF lt_zr_batchsheet IS NOT INITIAL.

      LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).

        "Read Sales Order Item Details
        SELECT FROM zsalesorder_tbl FIELDS salesorder

           WHERE status = '02' AND productionorder = @ls_batchsheet-Productionorder

            INTO TABLE @DATA(result_soitm).

        IF lines( result_soitm ) >= 1.
          DATA: lv_username TYPE string.

          TRY.
              lv_username = cl_abap_context_info=>get_user_formatted_name( ).
            CATCH cx_abap_context_info_error.

              RETURN.
          ENDTRY.

          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                         ENTITY ZrBatchSheetHdr
                  UPDATE FIELDS ( BatchStatus PreparedBy )
                     WITH VALUE #(
                       (
                         %tky       = ls_batchsheet-%tky
                         BatchStatus = 'H'
                         PreparedBy = lv_username
                       )
                     )
                       MAPPED FINAL(mapped_up)
                     FAILED   FINAL(failed_up)
                     REPORTED FINAL(reported_up).
        ELSE.
          "Error
          APPEND VALUE #( %tky = keys[ 1 ]-%tky

                     ) TO failed-zrbatchsheethdr.
          APPEND VALUE #(

                            %msg = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text = |No Sales Order items linked to this Process Order.| )
                                        ) TO reported-zrbatchsheethdr.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD release.


    "Root Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr
      ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_zr_batchsheet).
    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_item
   ALL FIELDS WITH VALUE #( ( %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = keys[ 1 ]-Productionorder ) )
    RESULT DATA(result_items).

    DATA: r_totstdqty    TYPE p LENGTH 16 DECIMALS 3.
    TYPES: tt_type_range TYPE RANGE OF string.

    DATA lr_exclude TYPE tt_type_range.

    lr_exclude = VALUE #(
        ( sign = 'I' option = 'EQ' low = |01| )
        ( sign = 'I' option = 'EQ' low = |02| )
    ).


    r_totstdqty =
      REDUCE decfloat34(
        INIT total = CONV decfloat34( 0 )
        FOR row_stdqty IN result_items
        NEXT total =
          total +
          COND decfloat34(
            WHEN row_stdqty-Stdqty IS NOT INITIAL
             AND row_stdqty-type NOT IN lr_exclude
            THEN CONV decfloat34( row_stdqty-Stdqty )
            ELSE CONV decfloat34( 0 )
          )
      ).

    LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).

**********************************************  Total Std Qty    ***********************************************************************************
      "Total Std Qty not equal to 100
      IF r_totstdqty <> 100.
        APPEND VALUE #( %tky = keys[ 1 ]-%tky

                 ) TO failed-zrbatchsheethdr.
        APPEND VALUE #(

                          %msg = new_message_with_text(
                                      severity = if_abap_behv_message=>severity-error
                                      text = |The Total Standard Quantity is not equal 100.| )
                                      ) TO reported-zrbatchsheethdr.
      ELSEIF r_totstdqty = 100.

****************************** Validate Components *******************************************************************

        IF result_items IS NOT INITIAL.
          DATA(orderid) = keys[ 1 ]-Productionorder.
          "Loop Component Item

          LOOP AT result_items INTO DATA(ls_item).
            DATA(placeholder) = ls_item-Itemcode.
            "Read Components - Process Order
            SELECT SINGLE FROM I_ProcessOrderComponentTP WITH PRIVILEGED ACCESS
      FIELDS Batch,StorageLocation,Material,RequiredQuantity
      WHERE ProcessOrder = @orderid AND ReservationItem = @ls_item-ReserveItmno
      INTO @DATA(lt_processcomp).




            IF lt_processcomp IS NOT INITIAL.
              IF ls_item-Itemcode <> lt_processcomp-Material.
                APPEND VALUE #( %tky = keys[ 1 ]-%tky

                 ) TO failed-zrbatchsheethdr.
                INSERT new_message( id       = 'ZMC_BATCHSHEET'
                              number   = '001'
                              severity = if_abap_behv_message=>severity-error
                              v1       = placeholder

                              )
                 INTO TABLE reported-%other.

                "Error
              ENDIF.
              IF ls_item-Storageloc <> lt_processcomp-StorageLocation.
                APPEND VALUE #( %tky = keys[ 1 ]-%tky

                   ) TO failed-zrbatchsheethdr.
                INSERT new_message( id       = 'ZMC_BATCHSHEET'
                          number   = '002'
                          severity = if_abap_behv_message=>severity-error
                          v1       = placeholder

                          )
             INTO TABLE reported-%other.
                .
                .
                "Error
              ENDIF.
              IF ls_item-Batch <> lt_processcomp-Batch.
                APPEND VALUE #( %tky = keys[ 1 ]-%tky

                   ) TO failed-zrbatchsheethdr.
                INSERT new_message( id       = 'ZMC_BATCHSHEET'
                           number   = '003'
                           severity = if_abap_behv_message=>severity-error
                           v1       = placeholder

                           )
              INTO TABLE reported-%other.

                "Error
              ENDIF.
              IF ls_item-Totbatchsize <> lt_processcomp-RequiredQuantity.
                APPEND VALUE #( %tky = keys[ 1 ]-%tky

                   ) TO failed-zrbatchsheethdr.
                INSERT new_message( id       = 'ZMC_BATCHSHEET'
                               number   = '004'
                               severity = if_abap_behv_message=>severity-error
                               v1       = placeholder

                               )
                  INTO TABLE reported-%other.

                "Error
              ENDIF.
            ELSE.
              APPEND VALUE #( %tky = keys[ 1 ]-%tky

                     ) TO failed-zrbatchsheethdr.
              APPEND VALUE #(

                                %msg = new_message_with_text(
                                            severity = if_abap_behv_message=>severity-error
                                            text = |No component found in standard order| )
                                            ) TO reported-zrbatchsheethdr.
              "Error
            ENDIF.
            CLEAR: placeholder.
          ENDLOOP.
        ENDIF.
********************************** Check Material available *********************************************************************
*        MODIFY ENTITY i_processordertp
*                EXECUTE checkmaterialavailability
*                FROM VALUE #( ( %key-ProcessOrder = ls_batchsheet-Productionorder ) )
*                REQUEST VALUE #( )
*                RESULT DATA(result_po)
*                FAILED DATA(failed_po)
*                REPORTED DATA(reported_po).
*        DATA lv_has_error TYPE abap_bool.
*
*        LOOP AT reported_po-processorder INTO DATA(ls_msgref).
*
*
*          " Cast %msg to IF_MESSAGE interface
*          DATA(lo_msg) = CAST if_message( ls_msgref-%msg ).
*
*          " Get full formatted message text
*          DATA(full_text) = lo_msg->get_text( ).
*          " Check for the phrase "has missing"
*          IF full_text CS 'has missing'.
*            " --> Stop processing immediately
*            DATA(has_error) = abap_true.
*          ENDIF.
*
*
*          INSERT VALUE #( %msg = ls_msgref-%msg )
*            INTO TABLE reported-zrbatchsheethdr.
*          DATA(x) = 0.
*        ENDLOOP.
*
*        IF has_error EQ abap_true.
*          APPEND VALUE #( %tky = keys[ 1 ]-%tky
*
*                     ) TO failed-zrbatchsheethdr.
*          APPEND VALUE #(
*
*                            %msg = new_message_with_text(
*                                        severity = if_abap_behv_message=>severity-error
*                                        text = |Process Order  {  ls_batchsheet-Productionorder  ALPHA = OUT } release rejected. | )
*                                        ) TO reported-zrbatchsheethdr.
*
*
*        ELSE.
************************************ Release the Standard Process Order *********************************************************
        "Read the Process Order Status
        SELECT SINGLE FROM I_MfgOrderWithStatus FIELDS OrderIsReleased WHERE ManufacturingOrder = @ls_batchsheet-Productionorder
        INTO @DATA(lv_sts).
        "If the order is not released, perform the standard release action
        "At the time of additional and new material releasing the lines again to the process order, they cannot perform the same release action again
        IF lv_sts IS INITIAL.
******************************** Update the Process Order Header Fields **********************************************************
          IF ls_batchsheet-BatchStatus = 'H' OR ls_batchsheet-BatchStatus = 'U'.      "Hold OR Update Header
            IF ls_batchsheet-FGBatchNo IS NOT INITIAL.

              DATA: Totqty TYPE p LENGTH 16 DECIMALS 3.
              Totqty = ls_batchsheet-Qtytoproduce + ls_batchsheet-Carrierqty.


              MODIFY ENTITY FORWARDING PRIVILEGED i_processordertp
              UPDATE FIELDS ( Batch OrderPlannedScrapQty OrderPlannedTotalQty ) WITH VALUE #(
                   (
                          %key-processorder                = ls_batchsheet-Productionorder
                            batch                            = ls_batchsheet-FGBatchNo
               OrderPlannedScrapQty                            = ls_batchsheet-Totalloss
*                        OrderPlannedTotalQty                            = ls_batchsheet-Balanceqty
*                   OrderPlannedTotalQty = ls_batchsheet-Orderqty
                    OrderPlannedTotalQty = Totqty
                      %control-batch                   = if_abap_behv=>mk-on
                     %control-OrderPlannedScrapQty    = if_abap_behv=>mk-on
                     %control-OrderPlannedTotalQty   = if_abap_behv=>mk-on

                                                                  )
                                                               )


                           FAILED   DATA(failed_rel)
                           REPORTED DATA(reported_rel).
            ENDIF.

            READ ENTITIES OF i_processordertp FORWARDING PRIVILEGED
              ENTITY processorder
              FROM VALUE #( (
                              %key-processorder = ls_batchsheet-Productionorder
                          ) )
              RESULT   FINAL(result_bt)

              FAILED   FINAL(failed_bt)
              REPORTED FINAL(reported_bt).
            IF result_bt[ 1 ]-Batch = ls_batchsheet-FGBatchNo.

              MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                                  ENTITY ZrBatchSheetHdr
                           UPDATE FIELDS ( BatchStatus )
                              WITH VALUE #(
                                (
                                  %tky       = ls_batchsheet-%tky
                                  BatchStatus = 'U'
                                )
                              )
                                MAPPED FINAL(mapped_up)
                              FAILED   FINAL(failed_up)
                              REPORTED FINAL(reported_up).
            ENDIF.
          ELSEIF ls_batchsheet-BatchStatus = 'P'.
            MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                ENTITY ZrBatchSheetHdr
         UPDATE FIELDS ( BatchStatus )
            WITH VALUE #(
              (
                %tky       = ls_batchsheet-%tky
                BatchStatus = 'P'
              )
            )
              MAPPED FINAL(mapped_upd)
            FAILED   FINAL(failed_upd)
            REPORTED FINAL(reported_upd).
          ENDIF.
        ENDIF.
*        ENDIF.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD save.
  ENDMETHOD.



  METHOD calculate_qty.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
  ENTITY ZrBatchSheetHdr
  ALL FIELDS WITH CORRESPONDING #( keys )
  RESULT DATA(lt_zr_batchsheet).
    LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).


      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr BY \_item
     ALL FIELDS WITH VALUE #( (  %key-Productionorder = ls_batchsheet-Productionorder ) )
      RESULT DATA(result_items).



      DATA: ls_batchdet TYPE werks_d.
      SELECT SINGLE FROM I_ManufacturingOrder
      FIELDS PlanningPlant WHERE ManufacturingOrder = @ls_batchsheet-Productionorder INTO @ls_batchdet.

      SELECT FROM I_MfgOrderOperationComponent AS MfgOrder
        INNER JOIN I_BillOfMaterialItemBasic AS bom
         ON  MfgOrder~BillOfMaterialCategory     = bom~BillOfMaterialCategory
        AND  MfgOrder~BillOfMaterial             = bom~BillOfMaterial
       AND  MfgOrder~BOMItem                    = bom~BillOfMaterialItemNodeNumber
        AND  MfgOrder~BOMItemInternalChangeCount = bom~BOMItemInternalChangeCount
          FIELDS Material,RequiredQuantity,Batch,
          StorageLocation,ReservationItem,BatchMasterReservationItem,BillOfMaterialItemNumber_2,
         Plant,BaseUnit,bom~BillOfMaterialItemQuantity
         WHERE ManufacturingOrder = @ls_batchsheet-ProductionOrder AND BatchMasterReservationItem = '0000'
          AND ( BatchSplitType = '1' OR BatchSplitType = '' )

          INTO TABLE @DATA(lt_MfgOrderComponents).

      DATA:
        lv_itemno_num TYPE i,
        lv_itemno_str TYPE string.
      DATA(lv_counter) = 0. " restart for each order
      lv_counter += 1.
      lv_itemno_num = lv_counter * 10. "
      lv_itemno_str = |{ lv_itemno_num WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.

      DATA lt_items TYPE STANDARD TABLE OF zr_batchsheet_item.
      DATA ls_item  TYPE zr_batchsheet_item.

      DATA idx TYPE i VALUE 0.

      LOOP AT lt_MfgOrderComponents INTO DATA(ls_comp).
        idx += 1.



        CLEAR ls_item.
        ls_item-ReserveItmno = ls_comp-ReservationItem.
        ls_item-BatchReservationitm = ls_comp-BillOfMaterialItemNumber_2.
        ls_item-Itemcode        = ls_comp-Material.
        ls_item-Itemno          = idx.
        ls_item-Stdqty          = ls_comp-BillOfMaterialItemQuantity.


        ls_item-Unitcode = ls_comp-BaseUnit.
        ls_item-Storageloc      = ls_comp-StorageLocation.

        ls_item-Plant = ls_comp-Plant.
        ls_item-RequireQty =  ls_comp-BillOfMaterialItemQuantity.

        APPEND ls_item TO lt_items.
      ENDLOOP.
      IF lt_items IS NOT INITIAL AND result_items IS NOT INITIAL.
        "Delete Old record
        "   DELETE FROM zbatchsheet_item WHERE productionorder = @ls_batchsheet-Productionorder.
        MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY Item
        DELETE FROM VALUE #(  FOR ls_items IN result_items
          (  %tky = ls_items-%tky ) ).
      ENDIF.
********************************************** Total Std Qty and Batch Size *********************************************************************
      IF lt_items IS NOT INITIAL.


        MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr

          CREATE BY \_item FROM VALUE #(
            (
              Productionorder = ls_batchsheet-Productionorder
            %is_draft = ls_batchsheet-%is_draft
               %target = VALUE #(
          FOR i = 1 UNTIL i > lines( lt_items )
          LET li = lt_items[ i ] IN
          (
            %cid = |CID_{ ls_batchsheet-Productionorder }_{ i }|
            %is_draft = ls_batchsheet-%is_draft

                   Itemcode        = li-Itemcode
                   Itemno          = li-Itemno
                     ItemNoInt = li-Itemno
                   Stdqty          = li-Stdqty

                Batch           = li-Batch
                   Storageloc      = li-Storageloc

                    ReserveItmno = li-ReserveItmno
                    BatchReservationitm = li-BatchReservationitm
                    Plant = li-Plant
                    RequireQty = li-RequireQty
                    Unitcode = li-Unitcode
                   %control = VALUE #(
                     Itemcode        = if_abap_behv=>mk-on
                     Itemno          = if_abap_behv=>mk-on
                       ItemNoInt = if_abap_behv=>mk-on
                     Stdqty          = if_abap_behv=>mk-on

                   Batch           = if_abap_behv=>mk-on
                     Storageloc      = if_abap_behv=>mk-on

                     ReserveItmno    = if_abap_behv=>mk-on
                     Plant           = if_abap_behv=>mk-on
                     RequireQty      = if_abap_behv=>mk-on
                     Unitcode       = if_abap_behv=>mk-on
                     BatchReservationitm = if_abap_behv=>mk-on


                   )
                )
              )
            )
          )
          MAPPED DATA(mapped_create)
           FAILED DATA(failed_info)
             REPORTED DATA(reported_info).

        "Material Availability Check
        IF mapped_create IS NOT INITIAL.



          MODIFY ENTITY FORWARDING PRIVILEGED i_processordertp
         EXECUTE checkmaterialavailability
         FROM VALUE #( ( %key-ProcessOrder = ls_batchsheet-Productionorder ) )
         REQUEST VALUE #( )
         RESULT DATA(result_po)
         FAILED DATA(failed_po)
         REPORTED DATA(reported_po).


          LOOP AT reported_po-processorder INTO DATA(ls_msgref).
            INSERT VALUE #( %msg = ls_msgref-%msg )
              INTO TABLE reported-zrbatchsheethdr.
          ENDLOOP.




        ENDIF.
      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD fetch_so.
*    IF keys[ 1 ]-%is_draft = if_abap_behv=>mk-on.
    "Read Batch Sheet header records based on the incoming keys
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_zr_batchsheet).

    LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).

      "Read Sales Order item with open status
      SELECT FROM I_SalesOrderItem AS SOItem
      INNER JOIN I_Customer AS Customer
      ON soitem~SoldToParty = Customer~Customer
      FIELDS SOItem~SDProcessStatus,SOItem~SalesOrderItem,SOItem~SalesOrder,SOItem~OrderQuantity,SOItem~SoldToParty,
      Customer~BPCustomerFullName,SOItem~OrderQuantityUnit,SOItem~YY1_LabelAs_SDI,SOItem~YY1_PrintInstructions_SDI
      WHERE ( SOItem~SDProcessStatus = 'A' OR
      SOItem~SDProcessStatus = 'B' OR SOItem~SDProcessStatus = 'C' )
      AND soitem~YY1_NonProductionRelev_SDI <> 'X'


      "OR
      "( SOItem~SDProcessStatus = 'C' ) )
        AND SOItem~Product = @ls_batchsheet-Epgrade "Open Status
      INTO TABLE @DATA(lt_salesorderitems).

      DATA: lt_socreate TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_sodetails,
            lt_create   TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_sodetails,
            ls_create   LIKE LINE OF lt_socreate.
      DATA(lv_cid) = 0.

      LOOP AT lt_salesorderitems INTO DATA(ls_soitms).
        "Read already confirmed sales order item in the custom table
        SELECT SINGLE FROM zsalesorder_tbl FIELDS SUM( allocateqty ) AS AllocateQty

         WHERE status = '02' AND salesorder = @ls_soitms-SalesOrder
        AND soitemno = @ls_soitms-SalesOrderItem
        GROUP BY salesorder,soitemno
          INTO  @DATA(ls_soset).
        "Without Draft mode


        DATA: calc_qty TYPE p LENGTH 13 DECIMALS 3.

        IF ls_soset IS INITIAL.
          DATA(all_qty) = 0.
        ELSE.
          all_qty = ls_soset.
        ENDIF.

        DATA:
             lv_base_qty TYPE p LENGTH 16 DECIMALS 3.

        IF ls_soitms-OrderQuantity IS INITIAL.
          RETURN.
        ENDIF.

        "Fetch UoM conversion
        SELECT SINGLE
               quantitynumerator,
               quantitydenominator
          FROM i_productunitofmeasuretp_2
          WHERE product         = @ls_batchsheet-Epgrade
            AND alternativeunit = @ls_soitms-OrderQuantityUnit
            AND baseunit        = @ls_batchsheet-ProductionUnit
          INTO @DATA(lv_numeratordata).

        IF sy-subrc = 0 AND lv_numeratordata-QuantityDenominator <> 0.
          lv_base_qty =
            ls_soitms-OrderQuantity * lv_numeratordata-QuantityNumerator / lv_numeratordata-QuantityDenominator.
        ELSE.
          "Same unit or no conversion maintained
          lv_base_qty = ls_soitms-OrderQuantity.
        ENDIF.

        "Final calculated quantity
        calc_qty = lv_base_qty - all_qty.


        IF calc_qty > 0.
          lv_cid = lv_cid + 1.
          APPEND VALUE #(
            Productionorder = ls_batchsheet-ProductionOrder
            %is_draft = ls_batchsheet-%is_draft
            %target = VALUE #(
              (
                %cid       = |CID{ lv_cid }|   " <-- unique per loop
                 %is_draft = ls_batchsheet-%is_draft
                Soitmid    = ls_soitms-SalesOrderItem
                Smpno      = ls_soitms-SalesOrder
                Orderqty   = lv_base_qty
                AllocateQty = calc_qty
                Customer   = ls_soitms-BPCustomerFullName
                Zlabel     =  ls_soitms-YY1_LabelAs_SDI
                printinstruct = ls_soitms-YY1_PrintInstructions_SDI
                status = '01'         "To be Confirmed
                %control = VALUE #(
                  Soitmid   = if_abap_behv=>mk-on
                  Smpno     = if_abap_behv=>mk-on
                  Orderqty  = if_abap_behv=>mk-on
                  AllocateQty = if_abap_behv=>mk-on
                  Customer  = if_abap_behv=>mk-on
                  Zlabel    = if_abap_behv=>mk-on
                  printinstruct = if_abap_behv=>mk-on
                  status = if_abap_behv=>mk-on
                   )
              )
            )
          ) TO lt_create.

        ENDIF.
        CLEAR: calc_qty,all_qty,ls_soset.
      ENDLOOP.

      IF lt_create IS NOT INITIAL.
        MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr
          CREATE BY \_sodetails FROM lt_create
          REPORTED DATA(reported_info)
          FAILED DATA(failed_info).
      ENDIF.


    ENDLOOP.
*    ENDIF.
  ENDMETHOD.



  METHOD Additional_line.

    DATA(key) = keys[ 1 ]-Productionorder.

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_item
   ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = key ) )
    RESULT DATA(result_items).


    DATA(lv_max_itemno) = REDUCE i(
     INIT max = 0
     FOR row IN result_items
     NEXT max = COND i(
       WHEN CONV i( row-Itemno ) > max
       THEN CONV i( row-Itemno )
       ELSE max
     )
   ).
    lv_max_itemno = lv_max_itemno + 1.

*    DATA(lv_itemnum) = cid *  10.
*    DATA: lv_itemno_str TYPE string.
*    lv_itemno_str = |{ lv_itemnum WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.

    DATA: lt_create TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_item,
          ls_create LIKE LINE OF lt_create.

    ls_create = VALUE #(

      %is_draft = keys[ 1 ]-%is_draft        "header is draft
      Productionorder = keys[ 1 ]-Productionorder   "parent key - required!

      %target = VALUE #(
        (
          %cid   = |CID_{ keys[ 1 ]-Productionorder }_{ lv_max_itemno }|
          %is_draft = keys[ 1 ]-%is_draft
          itemno = lv_max_itemno
          Type   = '01'

          %control = VALUE #(
            itemno = if_abap_behv=>mk-on
            Type   = if_abap_behv=>mk-on
          )
        )
      )
    ).

    APPEND ls_create TO lt_create.

    MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      CREATE BY \_item
        FROM lt_create
        MAPPED   DATA(lt_mapped)
        REPORTED DATA(lt_reported)
        FAILED   DATA(lt_failed).


    DATA(x) = 0.
***************************************************  Check the Additional and new material type     **********************************************************************************
    IF lt_mapped-item IS NOT INITIAL.
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                      ENTITY ZrBatchSheetHdr

                    UPDATE FIELDS ( BatchStatus )
                     WITH VALUE
               #( (

               %tky = keys[ 1 ]-%tky
          BatchStatus = 'S'

               ) )
                MAPPED lt_mapped
                      FAILED lt_failed
                        REPORTED lt_reported.
      EXIT.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.
    "Root - Get Instance Features
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_batchsheetins).



    " DATA(lv_is_lab_team) = is_lab_allowed( ).   "true = lab, false = production
    DATA(lv_is_lab_team) = lcl_lab_helper=>is_lab_allowed( ).
    DATA(lv_is_prd_team) = lcl_lab_helper=>is_prd_allowed( ).
    DATA(lv_is_reset_team) = lcl_lab_helper=>is_reset_allowed( ).

    result = VALUE #(
      FOR ls IN lt_batchsheetins

        LET

            lv_is_hold     = xsdbool( ls-BatchStatus = 'H' )
            lv_is_release  = xsdbool( ls-BatchStatus = 'R' )
             lv_is_gmps  = xsdbool( ls-BatchStatus = 'G' )
             lv_is_teco  = xsdbool( ls-BatchStatus = 'C' )
            lv_is_prerelease  = xsdbool( ls-BatchStatus = 'P' )
              lv_is_upheader  = xsdbool( ls-BatchStatus = 'U' )


                lv_newline_state = COND #(

                    "Lab team only, not released
                    WHEN lv_is_lab_team = abap_true
                         AND   lv_is_release = abap_true
                         AND keys[ 1 ]-%is_draft = '01'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )

           "======================================================
            " EDIT LOGIC (FINAL & CORRECT)
            "======================================================
                lv_edit_state =
  COND #(

    " PRODUCTION TEAM: HOLD is NOT allowed (MUST BE FIRST)
    WHEN lv_is_prd_team = abap_true
     AND lv_is_hold = abap_true
      THEN if_abap_behv=>fc-o-disabled

    " LAB TEAM: can edit in HOLD or RELEASE
    WHEN lv_is_lab_team = abap_true
     AND ( lv_is_hold = abap_true OR lv_is_release = abap_true )
      THEN if_abap_behv=>fc-o-enabled

    " PRODUCTION TEAM: can edit ONLY when NOT GMPS
    WHEN lv_is_prd_team = abap_true
     AND lv_is_gmps = abap_false
     AND lv_is_teco = abap_false
      THEN if_abap_behv=>fc-o-enabled

    " EVERYTHING ELSE → DISABLE
    ELSE if_abap_behv=>fc-o-disabled
  )






           "======================================================
            " RELEASE ACTION LOGIC (FINAL)
            "======================================================
                lv_release_state = COND #(

                     "Lab team can release when status = HOLD or SAVE
                     WHEN lv_is_lab_team = abap_true
                          AND ( lv_is_hold = abap_true OR lv_is_prerelease = abap_true OR lv_is_upheader = abap_true ) " OR lv_is_save = abap_true )
                            AND keys[ 1 ]-%is_draft = '00'
                     THEN if_abap_behv=>fc-o-enabled

                     "Everything else → disabled
                     ELSE if_abap_behv=>fc-o-disabled
                )

                "======================================================
                " CALCULATE_QTY (LAB ONLY)
                "======================================================
                lv_calc_qty_state = COND #(

                    WHEN lv_is_lab_team = abap_true
   AND keys[ 1 ]-%is_draft = '00'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )

                "======================================================
                " FETCH_SO (PRODUCTION ONLY)
                "======================================================
                lv_fetch_state = COND #(

                    "Prod team: allowed before HOLD, after HOLD, after SAVE
                    WHEN lv_is_prd_team = abap_true
                         AND lv_is_release = abap_false
                         AND lv_is_hold = abap_false

                          AND keys[ 1 ]-%is_draft = '00'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )

                "======================================================
                " HOLD (PRODUCTION ONLY, BEFORE HOLD ONLY)
                "======================================================
                lv_hold_state = COND #(

                    WHEN lv_is_prd_team = abap_true
                         AND lv_is_hold = abap_false

                         AND lv_is_release = abap_false
                         AND lv_is_gmps = abap_false
                         AND lv_is_teco = abap_false
                              AND lv_is_prerelease = abap_false
     AND lv_is_upheader = abap_false
                          AND keys[ 1 ]-%is_draft = '00'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )
                 "======================================================
                " App Test, Comments, Special Instruction (LAB TEAM ONLY)
                "======================================================
                lv_labfields = COND #(

                    WHEN lv_is_lab_team = abap_true

                    THEN if_abap_behv=>fc-f-unrestricted

                    ELSE if_abap_behv=>fc-f-read_only
                )

                lv_release = COND #(

                    WHEN lv_is_release = abap_true
                    THEN if_abap_behv=>fc-f-read_only

                    ELSE if_abap_behv=>fc-f-unrestricted
                )
            lv_create = COND #(

                    WHEN keys[ 1 ]-%is_draft = '01'
                    THEN if_abap_behv=>fc-o-disabled

                    ELSE if_abap_behv=>fc-o-enabled
                )
                lv_additem = COND #(

                    WHEN lv_is_lab_team = abap_true AND lv_is_hold = abap_true
                    AND lv_is_release = abap_false AND keys[ 1 ]-%is_draft = '01'
                    THEN if_abap_behv=>fc-o-enabled

                    ELSE if_abap_behv=>fc-o-disabled
                )
            lv_checkavail = COND #(
              WHEN lv_is_gmps = abap_true OR lv_is_teco = abap_true
                    THEN if_abap_behv=>fc-o-disabled

            )


        IN
          (
            %tky                     = ls-%tky
          " %action-Additional_line  = lv_additional_state
            %action-new_line         = lv_newline_state
             %action-Edit             = lv_edit_state
           " %action-calculate_qty    = lv_calc_qty_state
         "   %action-fetch_so         = lv_fetch_state
           %action-release          = lv_release_state
           %action-hold             = lv_hold_state
            %action-AddItem = lv_additem
            %action-CheckAvail = lv_checkavail
            %delete = lv_checkavail

            %action-Reset = COND #( WHEN lv_is_reset_team = abap_true AND ls-BatchStatus = 'P' THEN if_abap_behv=>fc-o-enabled ELSE if_abap_behv=>fc-o-disabled  )

            %field-AppTest       = COND #( WHEN lv_is_release = abap_true THEN if_abap_behv=>fc-f-read_only ELSE lv_labfields )
            %field-Comments      = COND #( WHEN lv_is_release = abap_true THEN if_abap_behv=>fc-f-read_only ELSE lv_labfields )
            %field-SplInstruct   = COND #( WHEN lv_is_release = abap_true THEN if_abap_behv=>fc-f-read_only ELSE lv_labfields )

            %field-Losspercent   = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
            WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
            ELSE lv_release )

            %field-Machine       = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
             WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
            ELSE lv_release )

            %field-Noofbatches   = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
             WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
            ELSE lv_release )

            %features-%assoc-_sodetails = lv_create

             %features-%assoc-_item = lv_create

         %field-Carrierbatchno = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
          WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
         ELSE lv_release )

         %field-Carrierqty     = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
          WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
         ELSE lv_release )

         %field-BatchSize = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
          WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
         ELSE lv_release )


          %field-FGBatchNo = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
           WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
          ELSE lv_release )

*                %field-FGBatchNo = COND #( WHEN ls-Productionorder IS NOT INITIAL THEN if_abap_behv=>fc-f-read_only
*
*          )

          %field-CalculateType = COND #( WHEN lv_is_prerelease = abap_true THEN if_abap_behv=>fc-f-read_only
           WHEN lv_is_upheader = abap_true THEN if_abap_behv=>fc-f-read_only
          ELSE lv_release )

          )
    ).



  ENDMETHOD.

  METHOD new_line.



    DATA(key) = keys[ 1 ]-Productionorder.

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_item
   ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = key ) )
    RESULT DATA(result_items).

    IF result_items IS NOT INITIAL.
      "Read Header  Table
      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
     ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = key ) )
      RESULT DATA(result_hdr).
      IF result_hdr[ 1 ]-BatchStatus = 'R'.
        DATA(lv_max_itemno) = REDUCE i(
         INIT max = 0
         FOR row IN result_items
         NEXT max = COND i(
           WHEN CONV i( row-Itemno ) > max
           THEN CONV i( row-Itemno )
           ELSE max
         )
       ).
        lv_max_itemno = lv_max_itemno + 1.

*    DATA(lv_itemnum) = cid *  10.
*    DATA: lv_itemno_str TYPE string.
*    lv_itemno_str = |{ lv_itemnum WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.

        DATA: lt_create TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_item,
              ls_create LIKE LINE OF lt_create.

        ls_create = VALUE #(

          %is_draft = keys[ 1 ]-%is_draft        "header is draft
          Productionorder = keys[ 1 ]-Productionorder   "parent key - required!

          %target = VALUE #(
            (
              %cid   = |CID_{ keys[ 1 ]-Productionorder }_{ lv_max_itemno }|
              %is_draft = keys[ 1 ]-%is_draft
              itemno = lv_max_itemno
              ItemNoInt = lv_max_itemno
              Type   = '02'

              %control = VALUE #(
                itemno = if_abap_behv=>mk-on
                ItemNoInt = if_abap_behv=>mk-on
                Type   = if_abap_behv=>mk-on
              )
            )
          )
        ).
        APPEND ls_create TO lt_create.

        MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr
          CREATE BY \_item
            FROM lt_create
            MAPPED   DATA(lt_mapped)
            REPORTED DATA(lt_reported)
            FAILED   DATA(lt_failed).

***************************************************  Check the Additional and new material type     **********************************************************************************
*    IF lt_mapped-item IS NOT INITIAL.
*      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*                      ENTITY ZrBatchSheetHdr
*
*                    UPDATE FIELDS ( BatchStatus )
*                     WITH VALUE
*               #( (
*
*               %tky = keys[ 1 ]-%tky
*          BatchStatus = 'S'
*
*               ) )
*                MAPPED lt_mapped
*                      FAILED lt_failed
*                        REPORTED lt_reported.
*      EXIT.
*    ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.



  METHOD batch.
*    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*      ENTITY ZrBatchSheetHdr
*      ALL FIELDS WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_batchsheet_hdr).
*    IF lt_batchsheet_hdr IS NOT INITIAL.
*      LOOP AT lt_batchsheet_hdr INTO DATA(ls_batchsheet).
*        DATA: ls_batchdet TYPE werks_d.
*        SELECT SINGLE FROM I_ManufacturingOrder
*        FIELDS PlanningPlant WHERE ManufacturingOrder = @ls_batchsheet-Productionorder INTO @ls_batchdet.
*
*
*        "Material Total Shelf Life
*SELECT SINGLE FROM I_ProductStorage_2 FIELDS TotalShelfLife
*WHERE Product = @ls_batchsheet-Epgrade
*INTO @DATA(shelflife).
*IF shelflife IS NOT INITIAL.
*
*        DATA: createdon  TYPE d,
*              lv_char_ts TYPE string,
*" Expiration Date
* lv_new_date TYPE d.
*
*lv_new_date = createdon + shelflife.
*
*
*        lv_char_ts = |{ ls_batchsheet-Createdat }|.
*        createdon  = lv_char_ts(8).
*        DATA(r_result) = lhc_salesorder=>create_batch(
*     material = ls_batchsheet-Epgrade
*     batch = ls_batchsheet-FGBatchNo
*     plant = ls_batchdet
*     processorder = ls_batchsheet-Productionorder
*     batchsht_date = createdon
*     expdate = lv_new_date
*
*   ).
*   ENDIF.
*        IF r_result IS NOT INITIAL .
*          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*                 ENTITY ZrBatchSheetHdr
*                 UPDATE
*                 SET FIELDS WITH VALUE
*                 #(
*                     (
*                         Productionorder = ls_batchsheet-Productionorder
*
*                         BatchCreate = r_result
*                     )
*                  )
*            FAILED DATA(failed_info)
*              REPORTED DATA(reported_info).
*        ENDIF.
*      ENDLOOP.
*    ENDIF.

  ENDMETHOD.



  METHOD CreateBatchSheet.

    DATA(orderid) = keys[ 1 ]-%param-orderid.

    DATA(copyfrom) = keys[ 1 ]-%param-copyfrom.
    IF copyfrom IS NOT INITIAL.        "Copy From
      CHECK keys IS NOT INITIAL.
      DATA : batchsheethdr TYPE  TABLE FOR CREATE zr_batch_sheet_hdr\\ZrBatchSheetHdr,
             lt_itm_create TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_item,
             ls_create     LIKE LINE OF lt_itm_create.
      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr
         ALL FIELDS WITH VALUE #(  FOR key IN keys (  %key-Productionorder = key-%param-copyfrom ) )
          RESULT DATA(batchsheet_hdr).

      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr BY \_item
         ALL FIELDS WITH VALUE #(  FOR key IN keys (  %key-Productionorder = key-%param-copyfrom ) )
          RESULT DATA(batchsheet_itm).

      LOOP AT batchsheet_hdr ASSIGNING FIELD-SYMBOL(<fs_head>).

        APPEND VALUE #( %cid = keys[ 1 ]-%cid
                        %is_draft = '01'
                        %data = CORRESPONDING #( <fs_head> EXCEPT productionorder ) )
                        TO batchsheethdr ASSIGNING FIELD-SYMBOL(<fs_new_req>).

        <fs_new_req>-Productionorder = orderid.
        <fs_new_req>-Epgrade = <fs_head>-Epgrade.
        <fs_new_req>-Orderqty = <fs_head>-Orderqty.
        <fs_new_req>-ProductionUnit = <fs_head>-ProductionUnit.
        <fs_new_req>-Bagweight = <fs_head>-Bagweight.
        <fs_new_req>-Color = <fs_head>-Color.
        <fs_new_req>-Losspercent = <fs_head>-Losspercent.
        <fs_new_req>-Totalloss = <fs_head>-Totalloss.
        <fs_new_req>-Machine = <fs_head>-Machine.
        <fs_new_req>-Balanceqty = <fs_head>-Balanceqty.
        <fs_new_req>-Qtytoproduce = <fs_head>-Qtytoproduce.
        <fs_new_req>-BatchSize = <fs_head>-BatchSize.
        <fs_new_req>-Noofbatches = <fs_head>-Noofbatches.
        <fs_new_req>-Carrierqty = <fs_head>-Carrierqty.
        <fs_new_req>-Carrierbatchno = <fs_head>-Carrierbatchno.
        <fs_new_req>-AppTest = <fs_head>-AppTest.
        <fs_new_req>-SplInstruct = <fs_head>-SplInstruct.
        <fs_new_req>-Comments = <fs_head>-Comments.
        <fs_new_req>-CMNno = <fs_head>-CMNno.
        <fs_new_req>-Orderdate = <fs_head>-Orderdate.
        <fs_new_req>-CalculateType = <fs_head>-CalculateType.
        <fs_new_req>-Copieddata = abap_true.
        DATA(cid) =  1.
        LOOP AT batchsheet_itm ASSIGNING FIELD-SYMBOL(<itm_old>)
               WHERE Productionorder = <fs_head>-Productionorder.

          ls_create = VALUE #(
      %cid_ref = keys[ 1 ]-%cid
            %is_draft = '01'
            Productionorder = orderid

            %target = VALUE #(
              (
                %cid   = |CID_{ orderid }_{ cid }|
                %is_draft = '01'
              Itemcode = <itm_old>-Itemcode
             Itemno          = <itm_old>-Itemno
             ItemNoInt = <itm_old>-ItemNoInt
                 Stdqty          = <itm_old>-Stdqty
                 Totbatchsize    = <itm_old>-Totbatchsize
                 Batchsize       = <itm_old>-Batchsize
                Batch           = <itm_old>-Batch
                Comments = <itm_old>-Comments
                 Storageloc      = <itm_old>-Storageloc
                 SupplierBatchNo = <itm_old>-SupplierBatchNo
                 ConsumedQty     = <itm_old>-ConsumedQty
                 ReserveItmno = <itm_old>-ReserveItmno
                 BatchReservationitm = <itm_old>-BatchReservationitm
                 Plant = <itm_old>-Plant
                 RequireQty = <itm_old>-RequireQty
                 Unitcode = <itm_old>-Unitcode
                 AdditionalQty = <itm_old>-AdditionalQty
                 NewQty = <itm_old>-NewQty
                 Type  = <itm_old>-Type
                %control = VALUE #(
                  Itemcode        = if_abap_behv=>mk-on
                   Itemno          = if_abap_behv=>mk-on
                   ItemNoInt  = if_abap_behv=>mk-on
                   Stdqty          = if_abap_behv=>mk-on
                   Totbatchsize    = if_abap_behv=>mk-on
                   Batchsize       = if_abap_behv=>mk-on
                  Batch           = if_abap_behv=>mk-on
                  Comments = if_abap_behv=>mk-on
                   Storageloc      = if_abap_behv=>mk-on
                   SupplierBatchNo = if_abap_behv=>mk-on
                   ConsumedQty     = if_abap_behv=>mk-on
                   ReserveItmno     = if_abap_behv=>mk-on
                   BatchReservationitm = if_abap_behv=>mk-on
                   Plant            = if_abap_behv=>mk-on
                   RequireQty       = if_abap_behv=>mk-on
                   Unitcode  = if_abap_behv=>mk-on
                   Type = if_abap_behv=>mk-on
                   AdditionalQty = if_abap_behv=>mk-on
                   NewQty = if_abap_behv=>mk-on
                )
              )
            )
          ).

          APPEND ls_create TO lt_itm_create.
          cid = cid + 1.
        ENDLOOP.

      ENDLOOP.


    ELSE.               "Create without copy order

      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY ZrBatchSheetHdr
    ALL FIELDS WITH VALUE #(  FOR key IN keys (  %key-Productionorder = key-%param-orderid ) )
     RESULT DATA(batchexist).
      IF batchexist IS NOT INITIAL.
        APPEND VALUE #( %cid = keys[ 1 ]-%cid

               ) TO failed-zrbatchsheethdr.
        APPEND VALUE #(
%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = 'Selected process order already exists.' ) )
TO reported-zrbatchsheethdr.


      ELSE.

        SELECT SINGLE FROM I_MfgOrderWithStatus FIELDS OrderIsCreated WHERE ManufacturingOrder = @orderid
            INTO @DATA(lv_sts).
        IF lv_sts IS  INITIAL.
          APPEND VALUE #( %cid = keys[ 1 ]-%cid

        ) TO failed-zrbatchsheethdr.
          APPEND VALUE #(
  %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = 'Process Order Status is not valid.' ) )
  TO reported-zrbatchsheethdr.
        ELSE.
          SELECT SINGLE FROM I_ManufacturingOrder AS MfgOrder
                INNER JOIN i_producttext AS ProductText
                  ON MfgOrder~Product = ProductText~Product
                   INNER JOIN I_Product AS Product
            ON MfgOrder~Product = Product~Product
             INNER JOIN I_ProductSupplyPlanning AS ProductPlanning
            ON MfgOrder~Product = ProductPlanning~Product
                FIELDS MfgOrder~Product,
                ProductText~ProductName,
                Product~SizeOrDimensionText,
                ProductPlanning~AssemblyScrapPercent,
                Product~IndustryStandardName,
                MfgOrder~MfgOrderPlannedTotalQty,
                MfgOrder~ProductionUnit,
                MfgOrder~MfgOrderPlannedScrapQty
                WHERE MfgOrder~ManufacturingOrder = @orderid  AND producttext~Language = 'E'
                INTO @DATA(lt_MfgOrder).

          SELECT SINGLE FROM I_ManufacturingOrderOperation AS MfgOrderOperation
      INNER JOIN I_WorkCenter AS Workcenter
        ON MfgOrderOperation~WorkCenterInternalID = Workcenter~WorkCenterInternalID

      FIELDS Workcenter~WorkCenter
      WHERE MfgOrderOperation~ManufacturingOrder = @orderid
      INTO @DATA(lt_MfgOrderOperation).

          IF lt_MfgOrder IS NOT INITIAL.
            " DATA(TotLoss) = 0.
            DATA: Balanceqty    TYPE p LENGTH 16 DECIMALS 3,
                  qtytoprod     TYPE p LENGTH 16 DECIMALS 3,
                  AssemblyScrap TYPE p LENGTH 16 DECIMALS 3.
            "TotLoss       TYPE decfloat34.

*            DATA(Orderqty) = 0.
            DATA Orderqty TYPE p LENGTH 16 DECIMALS 3.



            IF lt_MfgOrder-MfgOrderPlannedTotalQty IS NOT INITIAL AND lt_MfgOrder-AssemblyScrapPercent IS NOT INITIAL.
              Orderqty = lt_MfgOrder-MfgOrderPlannedTotalQty - lt_MfgOrder-MfgOrderPlannedScrapQty.
*              AssemblyScrap = CONV decfloat34( lt_MfgOrder-AssemblyScrapPercent ) / 100.
              AssemblyScrap = lt_MfgOrder-AssemblyScrapPercent  / 100.
*              IF AssemblyScrap IS NOT INITIAL.
*                TotLoss       = Orderqty * AssemblyScrap.
*              ENDIF.
            ENDIF.
          ENDIF.


          APPEND VALUE #(
              %cid = keys[ 1 ]-%cid
              %is_draft = '01'
              %data = VALUE #(
                  Productionorder = orderid
                  Epgrade         = lt_MfgOrder-Product
                  Orderqty        = Orderqty
                  ProductionUnit  = lt_MfgOrder-ProductionUnit
                  Bagweight       = lt_MfgOrder-SizeOrDimensionText
                  Color           = lt_MfgOrder-ProductName
                  Losspercent     = lt_MfgOrder-AssemblyScrapPercent
                  "Totalloss       = TotLoss
                  Machine         = lt_MfgOrderOperation
                  CMNno = lt_MfgOrder-IndustryStandardName
                  CalculateType = 'N'
              )
          ) TO batchsheethdr ASSIGNING FIELD-SYMBOL(<fs_new_bs>).


        ENDIF.
      ENDIF.

    ENDIF.
    MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY ZrBatchSheetHdr
     CREATE FIELDS ( ProductionOrder Epgrade Orderqty ProductionUnit Bagweight Color Losspercent  Machine      "Totalloss
     Balanceqty Qtytoproduce BatchSize Carrierbatchno Noofbatches Carrierqty AppTest SplInstruct Comments CMNno Orderdate
     CalculateType Copieddata )
     WITH batchsheethdr
       CREATE BY \_item FROM lt_itm_create



     MAPPED DATA(mapped_create)
     FAILED DATA(failed_create)
     REPORTED DATA(reported_create).
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
          ENTITY ZrBatchSheetHdr
          ALL FIELDS WITH CORRESPONDING #( mapped_create-ZrBatchSheetHdr )
          RESULT DATA(read_created_result).

    mapped-ZrBatchSheetHdr = mapped_create-ZrBatchSheetHdr.
  ENDMETHOD.

  METHOD onSave.


    DATA: lt_update TYPE TABLE FOR UPDATE zr_batch_sheet_hdr,
          ls_update LIKE LINE OF lt_update.
    "Read Batch Sheet Header
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
  ENTITY ZrBatchSheetHdr
  ALL FIELDS WITH CORRESPONDING #( keys )
  RESULT DATA(lt_zr_batchsheet).
    IF zbp_r_batch_sheet_hdr=>gv_root_marked = abap_false.
      LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet). " where Comments = 'true1'.
        CLEAR: ls_update.
        DATA: ls_batchdet TYPE werks_d.
        DATA(lv_changed) = abap_false.

        DATA: Balanceqty    TYPE p LENGTH 16 DECIMALS 3,
              qtytoproduce  TYPE p LENGTH 16 DECIMALS 3,
              AssemblyScrap TYPE p LENGTH 16 DECIMALS 3,
              TotLoss       TYPE p LENGTH 16 DECIMALS 3.
        " DATA(TotLoss) = 0.



*      IF ls_batchsheet-Orderqty IS NOT INITIAL.
********************************* Calculation - Total Loss, Balance Qty, Qty to produce ************************************
*
*        AssemblyScrap = CONV decfloat34( ls_batchsheet-Losspercent ) / 100.
*
*        Balanceqty = ls_batchsheet-Orderqty - ls_batchsheet-Carrierqty.
*        ls_update-Balanceqty  = Balanceqty.
*        ls_update-%control-Balanceqty = if_abap_behv=>mk-on.
*        lv_changed = abap_true.
*        IF AssemblyScrap IS NOT INITIAL.
*          TotLoss       = Balanceqty * AssemblyScrap.
*          ls_update-Totalloss  = TotLoss.
*          ls_update-%control-Totalloss = if_abap_behv=>mk-on.
*          lv_changed = abap_true.
*        ENDIF.
*      ENDIF.
*      IF Balanceqty IS NOT INITIAL AND TotLoss IS NOT INITIAL.
*        qtytoproduce = Balanceqty + TotLoss.
*        ls_update-qtytoproduce  = qtytoproduce.
*        ls_update-%control-qtytoproduce = if_abap_behv=>mk-on.
*        lv_changed = abap_true.
*      ENDIF.
**      IF ls_batchsheet-Noofbatches <> 0.
**
**        ls_update-BatchSize  = qtytoproduce / ls_batchsheet-Noofbatches.
**        ls_update-%control-BatchSize = if_abap_behv=>mk-on.
**        lv_changed = abap_true.
**      ENDIF.

****************************************** Create FG Batch No *****************************************************************
        " enabled - Start
        IF ls_batchsheet-FGBatchNo IS INITIAL.

          "Query Process order - Order Date
          SELECT SINGLE MfgOrderPlannedStartDate FROM I_ManufacturingOrder WITH PRIVILEGED ACCESS
          WHERE ManufacturingOrder = @ls_batchsheet-Productionorder
          INTO @DATA(ls_orderdate).

          CONSTANTS c_object    TYPE cl_numberrange_objects=>nr_attributes-object   VALUE 'Z_NR_BATCH'.

          DATA: lv_timestamp_text TYPE string,
                lv_batch          TYPE charg_d.

          IF ls_orderdate IS NOT INITIAL.
            lv_timestamp_text = ls_orderdate.
            DATA(year) = lv_timestamp_text(4).
            DATA(lv_year) = CONV i( year ).
            DATA(lv_month) = lv_timestamp_text+4(2).
            DATA(lv_code) = lhc_salesorder=>get_year_code( iv_year = lv_year ).
            IF lv_code IS NOT INITIAL.

              TRY.
                  DATA Fiscal TYPE n LENGTH 4.
                  Fiscal = CONV i( lv_timestamp_text+0(4) ).


                  cl_numberrange_runtime=>number_get( EXPORTING nr_range_nr = '01'
                                                                toyear      = Fiscal
                                                                object      = c_object
                                                      IMPORTING number      = DATA(ld_number)
                                                                returncode  = DATA(ld_rcode) ).
                  lv_batch = |{ lv_code }{ lv_month }{ ld_number+14(6) }|.


                ##NO_HANDLER    CATCH  cx_root INTO DATA(lo_error).
                  DATA(lv_catch) = lo_error->get_text( ).
              ENDTRY.
            ENDIF.
          ENDIF.
          " enabled - End

*      IF ls_batchsheet-FGBatchNo IS NOT INITIAL AND ( ls_batchsheet-BatchStatus IS INITIAL OR ls_batchsheet-BatchStatus = 'H' ). "Added - Start
*        DATA: lv_batch          TYPE charg_d.
*        lv_batch = ls_batchsheet-FGBatchNo.


          "Added-End
          IF lv_batch IS NOT INITIAL.
            "Call Create Batch
            DATA: createdon  TYPE d,
                  lv_char_ts TYPE string.

            lv_char_ts = |{ ls_batchsheet-Createdat }|.  " P → string
            createdon  = lv_char_ts(8).                   " YYYYMMDD

            "Material Total Shelf Life
            SELECT SINGLE FROM I_ProductStorage_2 WITH PRIVILEGED ACCESS
             FIELDS TotalShelfLife
            WHERE Product = @ls_batchsheet-Epgrade
            INTO @DATA(shelflife).



            " Expiration Date
            DATA: lv_new_date TYPE d.
            IF shelflife IS NOT INITIAL.
              lv_new_date = createdon + shelflife.
            ENDIF.

            SELECT SINGLE FROM I_ManufacturingOrder WITH PRIVILEGED ACCESS
                   FIELDS PlanningPlant WHERE ManufacturingOrder = @ls_batchsheet-Productionorder INTO @ls_batchdet.
            "Added - Start
            SELECT SINGLE FROM I_Batch WITH PRIVILEGED ACCESS
            FIELDS Batch WHERE
            batch = @lv_batch AND Material = @ls_batchsheet-Epgrade
            AND Plant = @ls_batchdet INTO @DATA(ls_batchdetail).
            IF ls_batchdetail IS INITIAL.
              DATA(r_result) = lhc_salesorder=>create_batch(
           material = ls_batchsheet-Epgrade
           batch = lv_batch

           plant = ls_batchdet
           processorder = ls_batchsheet-Productionorder
           batchsht_date = createdon
           expdate = lv_new_date

         ).

            ENDIF.  "Added-End

            "FG Batch No. Update
            IF r_result IS NOT INITIAL.
              ls_update-FGBatchNo  = lv_batch.
              ls_update-Batchcreated  = r_result.
              ls_update-%control-FGBatchNo = if_abap_behv=>mk-on.
              ls_update-%control-Batchcreated = if_abap_behv=>mk-on.
              ls_update-%key = ls_batchsheet-%key.
              ls_update-%is_draft = ls_batchsheet-%is_draft.
              lv_changed = abap_true.
            ENDIF.
          ENDIF.



          "Append To Table
          IF ls_update IS NOT INITIAL AND lv_changed = abap_true.
            APPEND ls_update TO lt_update.
          ENDIF.
        ENDIF.

        IF lt_update IS NOT INITIAL.

          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
            ENTITY ZrBatchSheetHdr
              UPDATE FROM lt_update
            REPORTED DATA(lt_reported)
            FAILED   DATA(lt_failed)
            MAPPED  DATA(lt_mapped).
        ENDIF.
        "-----------------------------------------------------------
        " Only execute fetch_so if STATUS ≠ 'HOLD'
        "-----------------------------------------------------------
        READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr BY \_sodetails
    ALL FIELDS WITH VALUE #( (  %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = keys[ 1 ]-Productionorder ) )
    RESULT DATA(lt_soitms).

        IF ls_batchsheet-BatchStatus = '' AND lt_soitms IS INITIAL.
          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
            ENTITY ZrBatchSheetHdr
              EXECUTE fetch_so
                FROM VALUE #( ( %tky = ls_batchsheet-%tky ) )
            REPORTED DATA(lt_exec_reported)
            FAILED   DATA(lt_exec_failed)
            MAPPED   DATA(lt_exec_mapped).
        ENDIF.
        "-----------------------------------------------------------
        " Only execute calculate_qty if STATUS ≠ 'HOLD'
        "-----------------------------------------------------------
        READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY ZrBatchSheetHdr BY \_item
        ALL FIELDS WITH VALUE #( (  %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = keys[ 1 ]-Productionorder ) )
        RESULT DATA(lt_items).
        IF ls_batchsheet-BatchStatus = '' AND lt_items IS INITIAL AND ls_batchsheet-Copieddata = abap_false.        "Copieddata - Copy from other process order
          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
            ENTITY ZrBatchSheetHdr
              EXECUTE calculate_qty
                FROM VALUE #( ( %tky = ls_batchsheet-%tky ) )
            REPORTED DATA(lt_exc_qty)
            FAILED   DATA(lt_exc_qty_failed)
            MAPPED   DATA(lt_exc_qty_mapped).
          zbp_r_batch_sheet_hdr=>gv_root_marked = abap_true.
        ENDIF.




******************************************** Update Machine (Resource) - Until Release *******************************************************************
        "1. Read Process order Operation
        SELECT SINGLE FROM i_processorderoperationtp WITH PRIVILEGED ACCESS
        FIELDS ProductionResource,OrderInternalID,OrderOperationInternalID WHERE ProcessOrder = @ls_batchsheet-Productionorder
         INTO @DATA(lv_resource).

        IF lv_resource IS NOT INITIAL AND lv_resource-ProductionResource <> ls_batchsheet-Machine AND ls_batchsheet-BatchStatus <> 'R'.

          MODIFY ENTITY FORWARDING PRIVILEGED i_processorderoperationtp
          UPDATE
           FIELDS ( productionresource )
           WITH VALUE #( ( %key-orderinternalid          = lv_resource-OrderInternalID
                           %key-orderoperationinternalid = lv_resource-OrderOperationInternalID
                           %data-ProductionResource      = ls_batchsheet-Machine ) )
           FAILED   FINAL(failed_update)
           REPORTED FINAL(reported_update).



        ENDIF.


*************************************************** Update Component List **************************************************
        "Read the Bill of Operation
        SELECT SINGLE FROM i_processorderoperationtp WITH PRIVILEGED ACCESS
             FIELDS OrderInternalID, OrderOperationInternalID
             WHERE ProcessOrder = @ls_batchsheet-Productionorder
             INTO @DATA(ls_processoperation).

        " Build update table for MODIFY
        DATA: lt_updatecomp           TYPE TABLE FOR UPDATE i_processordercomponenttp,

              lt_update_with_batch    TYPE TABLE FOR UPDATE i_processordercomponenttp,
              lt_update_without_batch TYPE TABLE FOR UPDATE i_processordercomponenttp,
              ls_update_bt            LIKE LINE OF lt_update_with_batch,



              lt_updatecompbt         TYPE TABLE FOR UPDATE i_processordercomponenttp,
              lt_components           TYPE TABLE FOR CREATE i_processorderoperationtp\_Component,
              ls_component            LIKE LINE OF lt_components,
              lt_updateitms           TYPE TABLE FOR UPDATE zr_batchsheet_item,
              ls_updateitm            LIKE LINE OF lt_updateitms,
              lt_updateresitms        TYPE TABLE FOR UPDATE zr_batchsheet_item,
              ls_updateresitm         LIKE LINE OF lt_updateresitms,
              lv_changeditm           TYPE abap_bool.


        READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY ZrBatchSheetHdr BY \_item
       ALL FIELDS WITH VALUE #( (  %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = ls_batchsheet-Productionorder ) )
        RESULT DATA(result_items).
        IF result_items IS NOT INITIAL.

          "Loop Component Item
          LOOP AT result_items INTO DATA(ls_item).

************************************************   Create/Update  "Normal line *******************************************************************
            IF ls_item-Type = '' AND ls_item-Stdqty IS NOT INITIAL.
              "Store the Batch Sheet Item Details
              IF ls_batchsheet-BatchStatus <> 'R'.

                " Fetch reservation + item
                SELECT FROM i_reservationdocumenttp WITH PRIVILEGED ACCESS AS r
                   INNER JOIN I_ReservationDocumentItemtp WITH PRIVILEGED ACCESS AS ri
                      ON r~Reservation = ri~Reservation
                   FIELDS r~Reservation, ri~ReservationItem, ri~Product, ri~Batch, ri~ResvnItmRequiredQtyInBaseUnit
                   WHERE r~OrderID = @ls_item-Productionorder "AND ri~Product = @ls_item-Itemcode
                   AND ri~ReservationItem = @ls_item-ReserveItmno
                   INTO TABLE @DATA(lt_resv).
                "Normal Line - Create
                IF lt_resv IS INITIAL.

                  DATA: lv_resitem  TYPE rspos,
                        lt_messages TYPE ty_msg_tab.

                  CALL METHOD create_process_component
                    EXPORTING
                      iv_orderinternalid          = ls_processoperation-OrderInternalID
                      iv_orderoperationinternalid = ls_processoperation-OrderOperationInternalID
                      iv_material                 = ls_item-Itemcode
                      iv_quantity                 = ls_item-Totbatchsize
                      iv_batch                    = ls_item-Batch
                      iv_storagelocation          = COND #(
                                                      WHEN ls_item-Storageloc IS INITIAL
                                                      THEN 'EP01'
                                                      ELSE ls_item-Storageloc
                                                    )
                    CHANGING
                      et_messages                 = lt_messages
                    RECEIVING
                      rv_reservationitem          = lv_resitem.

                  "Write Log Messages
                  IF lt_messages IS NOT INITIAL.
                    LOOP AT lt_messages INTO DATA(ls_comp_msg1).

                      IF ls_comp_msg1 IS BOUND.
                        INSERT VALUE #(
                          %msg = ls_comp_msg1
                        ) INTO TABLE reported-zrbatchsheethdr.

                      ENDIF.

                    ENDLOOP.

                  ENDIF.
                  "Store the Batch Sheet Item no for update the reservationitem

                  IF lv_resitem IS NOT INITIAL.

                    lv_changeditm = abap_true.
                    ls_updateresitm-ReserveItmno = lv_resitem.
                    ls_updateresitm-%control-ReserveItmno = if_abap_behv=>mk-on.
                    ls_updateresitm-%key-Productionorder = ls_item-Productionorder.
                    ls_updateresitm-%key-Itemno          = ls_item-Itemno.
                    IF ls_item-Storageloc IS INITIAL.
                      ls_updateresitm-Storageloc          = 'EP01'.       "IF the storage loc is empty, save the EP01 in batch sheet
                      ls_updateresitm-%control-Storageloc = if_abap_behv=>mk-on.
                    ENDIF.
                    ls_updateresitm-%is_draft            = ls_item-%is_draft.
                    IF lv_changeditm = abap_true
                   AND ls_updateresitm-%control IS NOT INITIAL.
                      APPEND ls_updateresitm TO lt_updateresitms.
                    ENDIF.
                  ENDIF.


                ELSE.
                  "Normal Line - Update            " Take the first record only

                  APPEND VALUE #(
             %key-Reservation           = lt_resv[ 1 ]-Reservation
                %key-ReservationItem       = lt_resv[ 1 ]-ReservationItem
                %key-ReservationRecordType = ''

            %data-Material         = ls_item-Itemcode
                %data-RequiredQuantity = ls_item-Totbatchsize
                %data-StorageLocation  = COND #(
                                WHEN ls_item-Storageloc IS INITIAL
                                THEN 'EP01'
                                ELSE ls_item-Storageloc
                              )
             %data-Batch = COND #(
                                WHEN ls_item-Batch IS INITIAL
                                THEN ''
                                ELSE ls_item-Batch
                              )


          ) TO lt_update_with_batch.


********************************** IF the storage loc is empty, save the EP01 in batch sheet ***********************************************
                  IF ls_item-Storageloc IS  INITIAL.

                    lv_changeditm = abap_true.


                    ls_updateresitm-%key-Productionorder = ls_item-Productionorder.
                    ls_updateresitm-%key-Itemno          = ls_item-Itemno.

                    ls_updateresitm-Storageloc          = 'EP01'.       "IF the storage loc is empty, save the EP01 in batch sheet
                    ls_updateresitm-%control-Storageloc = if_abap_behv=>mk-on.

                    ls_updateresitm-%is_draft            = ls_item-%is_draft.
                    IF lv_changeditm = abap_true
                   AND ls_updateresitm-%control IS NOT INITIAL.
                      APPEND ls_updateresitm TO lt_updateresitms.
                    ENDIF.
                  ENDIF.
                ENDIF.
              ENDIF.
*********************************************** "Create/Update Additional and new line TYPE *****************************************************************
            ELSE.
              CLEAR: lt_resv,lv_resitem,ls_comp_msg1,lt_messages.

              SELECT FROM i_reservationdocumenttp WITH PRIVILEGED ACCESS AS r
          INNER JOIN i_reservationdocumentitemtp WITH PRIVILEGED ACCESS AS ri
             ON r~Reservation = ri~Reservation
          FIELDS r~Reservation, ri~ReservationItem
          WHERE r~OrderID = @ls_item-Productionorder "AND ri~Product = @ls_item-Itemcode
          AND ri~ReservationItem = @ls_item-ReserveItmno
          INTO TABLE @lt_resv.

              DATA(lv_qty) =
                         COND #( WHEN ls_item-Type = '01'      " Additional material
                                 THEN ls_item-AdditionalQty
                                 ELSE ls_item-NewQty ).        " New material
              IF lv_qty IS NOT INITIAL.
                "Update the additional and new material qty
                IF lt_resv IS NOT INITIAL.
                  APPEND VALUE #(
                     %key-Reservation           = lt_resv[ 1 ]-Reservation
                     %key-ReservationItem       = lt_resv[ 1 ]-ReservationItem
                     %key-ReservationRecordType = ''

                     %data-Material             = ls_item-Itemcode
                     %data-RequiredQuantity     = lv_qty
                     %data-Batch = ls_item-Batch
                     %data-StorageLocation = COND #(
                                    WHEN ls_item-Storageloc IS INITIAL
                                    THEN 'EP01'
                                    ELSE ls_item-Storageloc
                                  )

                  ) TO lt_update_with_batch.
********************************** IF the storage loc is empty, save the EP01 in batch sheet ***********************************************
                  IF ls_item-Storageloc IS  INITIAL.

                    lv_changeditm = abap_true.


                    ls_updateresitm-%key-Productionorder = ls_item-Productionorder.
                    ls_updateresitm-%key-Itemno          = ls_item-Itemno.

                    ls_updateresitm-Storageloc          = 'EP01'.       "IF the storage loc is empty, save the EP01 in batch sheet
                    ls_updateresitm-%control-Storageloc = if_abap_behv=>mk-on.

                    ls_updateresitm-%is_draft            = ls_item-%is_draft.
                    IF lv_changeditm = abap_true
                   AND ls_updateresitm-%control IS NOT INITIAL.
                      APPEND ls_updateresitm TO lt_updateresitms.
                    ENDIF.
                  ENDIF.


                  "Create the additional and new material qty

                ELSE.
                  IF ls_item-Batch IS NOT INITIAL.

                    CALL METHOD create_process_component
                      EXPORTING
                        iv_orderinternalid          = ls_processoperation-OrderInternalID
                        iv_orderoperationinternalid = ls_processoperation-OrderOperationInternalID
                        iv_material                 = ls_item-Itemcode
                        iv_quantity                 = lv_qty
                        iv_batch                    = ls_item-Batch
                        iv_storagelocation          = COND #(
                                                        WHEN ls_item-Storageloc IS INITIAL
                                                        THEN 'EP01'
                                                        ELSE ls_item-Storageloc
                                                      )
                      CHANGING
                        et_messages                 = lt_messages
                      RECEIVING
                        rv_reservationitem          = lv_resitem.

                    "Write Log Messages
                    IF lt_messages IS NOT INITIAL.
                      LOOP AT lt_messages INTO ls_comp_msg1.

                        IF ls_comp_msg1 IS BOUND.
                          INSERT VALUE #(
                            %msg = ls_comp_msg1
                          ) INTO TABLE reported-zrbatchsheethdr.
                        ENDIF.

                      ENDLOOP.

                    ENDIF.

                    "Store the Batch Sheet Item no for update the reservationitem

                    IF lv_resitem IS NOT INITIAL.

                      lv_changeditm = abap_true.
                      ls_updateresitm-ReserveItmno = lv_resitem.
                      ls_updateresitm-%control-ReserveItmno = if_abap_behv=>mk-on.
                      ls_updateresitm-%key-Productionorder = ls_item-Productionorder.
                      ls_updateresitm-%key-Itemno          = ls_item-Itemno.
                      IF ls_item-Storageloc IS INITIAL.
                        ls_updateresitm-Storageloc          = 'EP01'.           "IF the storage loc is empty, save the EP01 in batch sheet
                        ls_updateresitm-%control-Storageloc = if_abap_behv=>mk-on.

                      ENDIF.
                      ls_updateresitm-%is_draft            = ls_item-%is_draft.
                      IF lv_changeditm = abap_true
                     AND ls_updateresitm-%control IS NOT INITIAL.
                        APPEND ls_updateresitm TO lt_updateresitms.
                      ENDIF.
                    ENDIF.
                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDLOOP.
        ENDIF.

******************************** Carrier Qty and Batch number ***************************************************************
        DATA: batchno      TYPE charg_d,
              lt_update_cv TYPE TABLE FOR UPDATE zr_batch_sheet_hdr,
              ls_update_cv LIKE LINE OF lt_update.


        batchno = ls_batchsheet-Carrierbatchno.
        CLEAR: lt_resv,lv_resitem,ls_comp_msg1,lt_messages.


        "Read the Carry over is already available or not
        SELECT SINGLE FROM I_ProcessOrderComponentTP WITH PRIVILEGED ACCESS
          FIELDS ReservationItem,RequiredQuantity,Batch,Reservation,ReservationRecordType,
          OrderInternalID,OrderOperationInternalID
         WHERE Material = @ls_batchsheet-Epgrade AND ProcessOrder = @ls_batchsheet-Productionorder
         AND ReservationItem = @ls_batchsheet-CarryReserveItm
          INTO @DATA(ls_carryover).



        IF ls_batchsheet-Carrierqty IS NOT INITIAL AND  ls_batchsheet-BatchStatus <> 'R' .

          "Create new Carry Over Batch details
          IF ls_carryover IS INITIAL.


            CALL METHOD create_process_component
              EXPORTING
                iv_orderinternalid          = ls_processoperation-OrderInternalID
                iv_orderoperationinternalid = ls_processoperation-OrderOperationInternalID
                iv_material                 = ls_batchsheet-Epgrade
                iv_quantity                 = ls_batchsheet-Carrierqty
                iv_batch                    = COND #(
                                         WHEN ls_batchsheet-Carrierbatchno IS INITIAL
                                         THEN ''
                                         ELSE CONV charg_d( ls_batchsheet-Carrierbatchno )
                                       )  "CONV charg_d( ls_batchsheet-Carrierbatchno )
                iv_storagelocation          = 'EP01'
              CHANGING
                et_messages                 = lt_messages
              RECEIVING
                rv_reservationitem          = lv_resitem.

            "Store Reservation Item in Header
            IF lv_resitem IS NOT INITIAL.
              ls_update_cv-CarryReserveItm  = lv_resitem.
              ls_update_cv-%control-CarryReserveItm = if_abap_behv=>mk-on.

              ls_update_cv-%key = ls_batchsheet-%key.
              ls_update_cv-%is_draft = ls_batchsheet-%is_draft.
              DATA(lv_changed_cv) = abap_true.
            ENDIF.
            IF ls_update_cv-%control IS NOT INITIAL.
              APPEND ls_update_cv TO lt_update_cv.
            ENDIF.


            IF lt_update_cv IS NOT INITIAL.
              MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                ENTITY ZrBatchSheetHdr
                UPDATE FROM lt_update_cv
                REPORTED DATA(lt_reported_rt)
                FAILED   DATA(lt_failed_rt)
                MAPPED   DATA(lt_mapped_rt).
            ENDIF.


            "Write Log Messages
            IF lt_messages IS NOT INITIAL.
              LOOP AT lt_messages INTO ls_comp_msg1.

                IF ls_comp_msg1 IS BOUND.
                  INSERT VALUE #(
                    %msg = ls_comp_msg1
                  ) INTO TABLE reported-zrbatchsheethdr.
                ENDIF.

              ENDLOOP.

            ENDIF.


          ELSE.             "Update the existing carry over batch
            APPEND VALUE #(
                 %key-Reservation           = ls_carryover-Reservation
                 %key-ReservationItem       = ls_carryover-ReservationItem
                 %key-ReservationRecordType = ls_carryover-ReservationRecordType


                 %data-Material             = ls_batchsheet-Epgrade
                 %data-RequiredQuantity     = ls_batchsheet-Carrierqty
                 %data-Batch =  COND #(
                                          WHEN ls_batchsheet-Carrierbatchno IS INITIAL
                                          THEN ''
                                          ELSE ls_batchsheet-Carrierbatchno
                                        )

                %data-StorageLocation = 'EP01'
              ) TO lt_update_with_batch.



          ENDIF.
        ENDIF.
        "If the Carry Over Qty is Empty or Zero and the process order should be removed
        IF ls_carryover IS NOT INITIAL AND ( ls_batchsheet-Carrierqty IS INITIAL OR ls_batchsheet-Carrierqty = 0 ).
          "Delete the Process order Component item
          MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp

               EXECUTE delete
               FROM VALUE #(
                 ( %key-Reservation           = ls_carryover-Reservation
                   %key-ReservationItem       = ls_carryover-ReservationItem
                   %key-ReservationRecordType = ls_carryover-ReservationRecordType )
               )
               FAILED   DATA(failed_po)
               REPORTED DATA(reported_po).
        ENDIF.
********************************** Update Components ******************************************************************************
        CLEAR: lt_messages.
        IF lt_update_with_batch IS NOT INITIAL.
          MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp

            UPDATE FIELDS ( Material RequiredQuantity Batch StorageLocation )
            WITH lt_update_with_batch
            MAPPED   DATA(mapped_upd)
            FAILED   DATA(failed_upd)
            REPORTED DATA(reported_upd).
          zbp_r_batch_sheet_hdr=>gv_root_marked = abap_true.

        ENDIF.

*      IF lt_update_without_batch IS NOT INITIAL.
*        MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp
*          UPDATE FIELDS ( Material RequiredQuantity Batch StorageLocation )
*          WITH lt_update_without_batch
*          MAPPED   DATA(mapped_updbt)
*          FAILED   DATA(failed_updbt)
*          REPORTED DATA(reported_updbt).
*          ZBP_R_BATCH_SHEET_HDR=>gv_root_marked = abap_true.
*
*      ENDIF.

        IF reported_upd IS NOT INITIAL.


          DATA(withbat) = reported_upd.

*      ELSE.
*        withbat = reported_updbt.
        ENDIF.
        IF withbat IS NOT INITIAL.
          "---------------------------------------
          " Component-level messages
          "---------------------------------------
          LOOP AT withbat-processordercomponent INTO DATA(ls_comp_msg)
               WHERE %msg IS NOT INITIAL.



            INSERT VALUE #(
               %msg = ls_comp_msg-%msg
             ) INTO TABLE reported-zrbatchsheethdr.


            APPEND ls_comp_msg-%msg TO lt_messages.

          ENDLOOP.




          "---------------------------------------
          " Root-level messages
          "---------------------------------------
          LOOP AT withbat-processorder INTO DATA(ls_root_msg)
               WHERE %msg IS NOT INITIAL.

            INSERT VALUE #(
              %msg = ls_root_msg-%msg
            ) INTO TABLE reported-zrbatchsheethdr.
            APPEND ls_root_msg-%msg TO lt_messages.

          ENDLOOP.
          IF failed_upd IS NOT INITIAL.
            zbp_r_batch_sheet_hdr=>lt_messages = lt_messages.
          ENDIF.

        ENDIF.





************************************** update the reservation item no **********************************************

        IF lt_updateresitms IS NOT INITIAL.

          MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
            ENTITY Item
              UPDATE FROM lt_updateresitms
            REPORTED DATA(lt_reporteditm1)
            FAILED   DATA(lt_failed_itm1)
            MAPPED  DATA(lt_mapped_itm1).
          zbp_r_batch_sheet_hdr=>gv_root_marked = abap_true.
        ENDIF.
        CLEAR:lt_updateresitms.

      ENDLOOP.
****************************************** Delete Items ********************************************************************

      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
           ENTITY ZrBatchSheetHdr BY \_item
          ALL FIELDS WITH VALUE #( (  %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = keys[ 1 ]-Productionorder ) )
           RESULT DATA(lt_delitems).


      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
ENTITY ZrBatchSheetHdr
ALL FIELDS WITH VALUE #( (  %is_draft = keys[ 1 ]-%is_draft  %key-Productionorder = keys[ 1 ]-Productionorder ) )
RESULT DATA(lt_root).

      IF lt_delitems IS NOT INITIAL AND lt_root IS NOT INITIAL.

*        DATA: lt_batch_resv TYPE SORTED TABLE OF i_reservationdocumentitem-ReservationItem WITH UNIQUE KEY table_line.
*        DATA(lv_status) = lt_root[ 1 ]-BatchStatus.
*
*        CASE lv_status.
*
*
*
*          WHEN 'R' OR 'H' OR ''.
*            lt_batch_resv = VALUE #(
*              FOR ls_delitms IN lt_delitems
*              WHERE ( ReserveItmno IS NOT INITIAL AND ( Type = '' OR type <> '' )  )
*              ( ls_delitms-ReserveItmno )
*            ).
*
*        ENDCASE.

*        IF lt_root[ 1 ]-BatchStatus = 'R'.
*          lt_batch_resv = VALUE #( FOR ls_delitms IN lt_delitems WHERE ( ReserveItmno IS NOT INITIAL AND Type <> '' ) ( ls_delitms-ReserveItmno )  ).
*        ELSEIF lt_root[ 1 ]-BatchStatus <> 'G' OR lt_root[ 1 ]-BatchStatus = '' OR lt_root[ 1 ]-BatchStatus = 'H' OR lt_root[ 1 ]-BatchStatus = 'R'.
*          lt_batch_resv = VALUE #( FOR ls_delitms IN lt_delitems WHERE ( ReserveItmno IS NOT INITIAL AND Type = '' ) ( ls_delitms-ReserveItmno ) ).
*        ENDIF.

*        DATA: lt_batch_resv1 TYPE SORTED TABLE OF i_reservationdocumentitem-ReservationItem WITH UNIQUE KEY table_line.
*        lt_batch_resv1 = VALUE #( FOR ls_root IN lt_root WHERE ( CarryReserveItm IS NOT INITIAL ) ( ls_root-CarryReserveItm )  ).




*          READ TABLE lt_batch_resv
*              WITH TABLE KEY table_line = ls_res-ReservationItem
*              TRANSPORTING NO FIELDS.
*          IF sy-subrc = 0.
*            lv_found_item = abap_true.
*          ENDIF.

*          READ TABLE lt_batch_resv1
*              WITH TABLE KEY table_line = ls_res-ReservationItem
*              TRANSPORTING NO FIELDS.
*
*          IF sy-subrc = 0.
*            lv_found_hdr = abap_true.
*          ENDIF.

  "Read the Process order component details
        READ ENTITY FORWARDING PRIVILEGED I_ProcessOrderTP
         BY \_Component
         ALL FIELDS
          WITH VALUE #( ( %key-ProcessOrder          = keys[ 1 ]-Productionorder
                         ) )
         RESULT FINAL(result)
         FAILED FINAL(failed).


        LOOP AT result INTO DATA(ls_res)
             WHERE ( BatchSplitType = '' OR BatchSplitType = '1' )
             AND MatlCompIsMarkedForDeletion <> 'X'.

          DATA(lv_found_item) = abap_false.
          LOOP AT lt_delitems INTO DATA(ls_delete_check) WHERE ReserveItmno = ls_res-ReservationItem.
            lv_found_item = abap_true.
          ENDLOOP.



          LOOP AT lt_root INTO DATA(ls_root1) WHERE CarryReserveItm = ls_res-ReservationItem.
   lv_found_item = abap_true.
          ENDLOOP.

          IF lv_found_item = abap_false.


            MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp
              EXECUTE delete
              FROM VALUE #(
                ( %key-Reservation           = ls_res-Reservation
                  %key-ReservationItem       = ls_res-ReservationItem
                  %key-ReservationRecordType = ls_res-ReservationRecordType )
              )
              FAILED   DATA(failed_po1)
              REPORTED DATA(reported_po1).


            IF failed_po1 IS NOT INITIAL OR reported_po1 IS NOT INITIAL.
              zbp_r_batch_sheet_hdr=>isdelete = abap_true.
            ELSE.
              IF zbp_r_batch_sheet_hdr=>gv_root_marked = abap_false.
                zbp_r_batch_sheet_hdr=>gv_root_marked = abap_true.
              ENDIF.
            ENDIF.

          ENDIF.

        ENDLOOP.

      ENDIF.


      DATA(x) = 0.



    ENDIF.
  ENDMETHOD.


  METHOD is_update_allowed.
    DATA: lv_user TYPE string.

    TRY.
        lv_user = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        r_result = abap_false.
        RETURN.
    ENDTRY.

    lv_user = |CB{ lv_user }|.

    SELECT FROM I_IAMBusinessUserBusinessRole
    WITH PRIVILEGED ACCESS
      FIELDS UserID
      WHERE BusinessRole = 'ZR_PRODUCTIONTEAM'
        AND UserID       = @lv_user
      INTO TABLE @DATA(lt_users).

    r_result = xsdbool( lt_users IS NOT INITIAL ).

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD get_global_features.


  ENDMETHOD.

  METHOD CheckAvail.

    DATA(key) = keys[ 1 ]-Productionorder.
    MODIFY ENTITY FORWARDING PRIVILEGED i_processordertp
            EXECUTE checkmaterialavailability
            FROM VALUE #( ( %key-ProcessOrder = key ) )
            REQUEST VALUE #( )
            RESULT DATA(result_po)
            FAILED DATA(failed_po)
            REPORTED DATA(reported_po).


    LOOP AT reported_po-processorder INTO DATA(ls_msgref).


      INSERT VALUE #( %msg = ls_msgref-%msg )
        INTO TABLE reported-zrbatchsheethdr.

    ENDLOOP.
*    DATA(r_result) = lhc_salesorder=>materialavail(
* processorder = key
*  draft = keys[ 1 ]-%is_draft
*
* ).
*    IF r_result IS NOT INITIAL.
*      LOOP AT r_result INTO DATA(lv_msg).
*
*        APPEND VALUE #(
*            %msg = new_message_with_text(
*
*                      severity = if_abap_behv_message=>severity-information
*                      text     = lv_msg ) )
*          TO reported-zrbatchsheethdr.
*
*      ENDLOOP.
*    ELSE.
*      APPEND VALUE #(
*
*     %msg = new_message_with_text(
*                 severity = if_abap_behv_message=>severity-success
*                 text = 'Check Material Availability is done.' )
*    ) TO reported-zrbatchsheethdr.
*    ENDIF.
*    " Tell RAP the action executed successfully.
*    result = VALUE #(  ).
  ENDMETHOD.

*  METHOD is_lab_allowed.
*    DATA(lv_user) = cl_abap_context_info=>get_user_business_partner_id( ).
*    lv_user = |CB{ lv_user }|.
*    SELECT FROM I_IAMBusinessUserBusinessRole FIELDS UserID WHERE BusinessRole = 'ZR_LABTEAM' AND UserID = @lv_user INTO TABLE @DATA(users).
*    IF users IS NOT INITIAL.
*      r_result = abap_true.
*    ELSE.
*      r_result = abap_false.
*    ENDIF.
*  ENDMETHOD.




  METHOD ondelete.
    LOOP AT keys INTO DATA(ls_key).
      MODIFY ENTITY FORWARDING PRIVILEGED i_processordertp
    EXECUTE  SetDeletionFlag                      "SetDeletionFlag
    FROM VALUE #( ( %key-processorder = ls_key-Productionorder ) )
    RESULT  DATA(result_del)
    FAILED   DATA(failed_del)
    REPORTED DATA(reported_del).
      IF result_del IS NOT INITIAL.
        APPEND VALUE #(

                 %msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-success
                             text = 'Process Order Status SetDeletionFlag is updated' )            "SetDeletionFlag
                             ) TO reported-zrbatchsheethdr.
      ELSE.
        APPEND VALUE #(

               %msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-information
                           text = 'Process Order Status SetDeletionFlag is not updated' )          "SetDeletionFlag
                           ) TO reported-zrbatchsheethdr.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD navigate.

* READ ENTITIES OF zr_batch_sheet_hdr
*       ENTITY zrbatchsheethdr
*       ALL FIELDS WITH CORRESPONDING #( keys )
*       RESULT DATA(lt_hdr).
*
*  IF lt_hdr IS INITIAL.
*    RETURN.
*  ENDIF.
*
*  DATA(lv_order) = lt_hdr[ 1 ]-productionorder.
*
*  DATA lt_params TYPE STANDARD TABLE OF ihttpnvp.
*
*  APPEND VALUE #( name = 'ProcessOrder' value = lv_order ) TO lt_params.
*
*  cl_lsapi_manager=>navigate_to_intent(
*        object          = 'ProcessOrder'
*        action          = 'change'
*        parameters      = VALUE #( ( name = 'ProcessOrder' value = lv_order ) )
*        navigation_mode = if_lsapi=>gc_s_navigation_mode-new_external_window ).
  ENDMETHOD.

*  METHOD create_component.
*
*   DATA(lv_batch) = COND #( WHEN iv_batch IS SUPPLIED THEN iv_batch ELSE '' ).
*
*  MODIFY ENTITY i_processorderoperationtp
*    CREATE BY \_component
*    AUTO FILL CID
*    FIELDS ( material
*             billofmaterialitemcategory
*             requiredquantity
*             Batch )
*    WITH VALUE #(
*      ( %key-orderinternalid          = iv_orderinternalid
*        %key-orderoperationinternalid = iv_orderoperationinternalid
*        %target = VALUE #(
*          ( %data-material                   = iv_material
*            %data-billofmaterialitemcategory = 'L'
*            %data-requiredquantity           = iv_qty
*            %data-Batch                      = lv_batch )
*        )
*      )
*    )
*    FAILED   FINAL(failed_int)
*    REPORTED FINAL(reported_int)
*    MAPPED   FINAL(mapped_int).
*
*  LOOP AT reported_int-processordercomponent INTO DATA(ls_rep).
*    IF ls_rep-%msg IS NOT INITIAL.
*      DATA(msg_obj) = ls_rep-%msg.
*      DATA(msg) = msg_obj->if_message~get_text( ).
*      rs_msg = msg_obj.
*
*    ENDIF.
*  ENDLOOP.
*
*  ENDMETHOD.



*========================================********Print Form Start**********==============================================================

  METHOD Print.


    IF keys IS NOT INITIAL.
      IF keys[ 1 ]-%param IS NOT INITIAL.
        DATA(lv_productionorder) = keys[ 1 ]-%param-productionorder.
        DATA(lv_machine) = keys[ 1 ]-%param-machine.
        DATA(lv_epgrade) = keys[ 1 ]-%param-epgrade.

*=====================batchsheet===========================
*Header table
        SELECT * FROM zc_batch_sheet_hdr WHERE productionorder = @lv_productionorder INTO  @DATA(ls_hdr).ENDSELECT.
        SELECT * FROM zbtch_shet_hdr_d WHERE productionorder = @lv_productionorder INTO @DATA(ls_header_draft).ENDSELECT.

*  sales order table
        SELECT * FROM zc_salesorder WHERE productionorder = @lv_productionorder

        AND Status = '02'
        ORDER BY Smpno
        INTO TABLE @DATA(lt_so).

        SELECT * FROM zsalesorder_db_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_so_draft). "#EC CI_ALL_FIELDS_NEEDED

* Item table

        SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder
        ORDER BY ItemNoInt
        INTO TABLE @DATA(lt_item).            "#EItemNoIntLL_FIELDS_NEEDED
        SELECT * FROM zbatchsht_item_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_item_draft). "#EC CI_ALL_FIELDS_NEEDED


*                order date:
        SELECT FROM zr_batch_sheet_hdr
           WITH PRIVILEGED ACCESS
           FIELDS Orderdate
            WHERE Productionorder = @ls_hdr-productionorder
             INTO @DATA(lv_OrderDate).
        ENDSELECT.

        DATA(lv_orderdate_fmt) = |{ lv_orderdate+6(2) }-{ lv_orderdate+4(2) }-{ lv_orderdate(4) }|.

*                Bag Type:
        SELECT FROM I_Product
           WITH PRIVILEGED ACCESS
           FIELDS ProductionOrInspectionMemoTxt
            WHERE Product = @ls_hdr-epgrade
             INTO @DATA(lv_BagType).
        ENDSELECT.

*Current date and time
        DATA(lv_date1) = cl_abap_context_info=>get_system_date(  ).
        DATA(lv_time1) = cl_abap_context_info=>get_system_time(  ).
        DATA(lv_date_fmt1) = |{ lv_date1+6(2) }-{ lv_date1+4(2) }-{ lv_date1(4) }|.
        DATA(lv_time_fmt1) = |{ lv_time1(2) }:{ lv_time1+2(2) }:{ lv_time1+4(2) }|.


* Remove leading zeros
        DATA lv_orderno_n TYPE string.
        lv_orderno_n = |{ ls_hdr-productionorder ALPHA = OUT }|.
        CONDENSE lv_orderno_n NO-GAPS.

        DATA lv_NoOfBatch TYPE string.
        lv_noofbatch = |{ ls_hdr-Noofbatches ALPHA = OUT }|.
        CONDENSE lv_NoOfBatch NO-GAPS.

*        DATA lv_CoBatchNo TYPE string.
*        lv_CoBatchNo = |{ ls_hdr-Carrierbatchno ALPHA = OUT }|.
*        CONDENSE lv_CoBatchNo NO-GAPS.

* Total Batch Size

        SELECT SUM( Totbatchsize ) FROM zc_batchsheet_item
              WHERE productionorder = @lv_productionorder
              INTO @DATA(lv_total).

*get user name :
* DATA: lv_userid   TYPE syuname,
*      lv_username TYPE string.
*
*lv_userid = cl_abap_context_info=>get_user_formatted_name( ).

        "--------------------------------------------------
        " Items Section (Normal items first, then C/O items)
        "--------------------------------------------------

        DATA lv_last_itemno TYPE i VALUE 0.

        "--------------------------------------------------
        " 1. Get last item number from normal items
        "--------------------------------------------------
        LOOP AT lt_item INTO DATA(ls_item_tmp).
          IF ls_item_tmp-itemno > lv_last_itemno.
            lv_last_itemno = ls_item_tmp-itemno.
          ENDIF.
        ENDLOOP.

*======================================
*std batch number
*==========================
        SELECT SINGLE
            Material,
            RequiredQuantity,
            Batch,
            StorageLocation
          FROM I_ProcessOrderComponentTP
          WITH PRIVILEGED ACCESS
          WHERE ProcessOrder = @ls_hdr-productionorder
          AND Material = @ls_hdr-Epgrade
        INTO  @DATA(lt_component).

        DATA(Lv_Batch_No) = lt_component-Batch .


*--------------------------------------------------
* 2. PROCESS ORDER DATA
*--------------------------------------------------

* Process Order Header
        SELECT * FROM zc_processpara_hdr WHERE machine = @lv_machine  AND epgrade = @lv_epgrade INTO @DATA(ls_hdr_po).ENDSELECT.
        SELECT * FROM zprcsspara_hdr_d WHERE machine = @lv_machine  AND epgrade = @lv_epgrade INTO TABLE @DATA(ls_hdr_po_draft). "#EC CI_ALL_FIELDS_NEEDED

* Processing Temperature – Production
        SELECT * FROM zc_processtemp_itm WHERE machine = @lv_machine AND epgrade = @lv_epgrade INTO TABLE @DATA(lt_temp).
        SELECT * FROM zprocesstemp_d WHERE machine = @lv_machine AND epgrade = @lv_epgrade INTO TABLE @DATA(lt_temp_draft). "#EC CI_ALL_FIELDS_NEEDED

* Standard Process Parameter – Lab
        SELECT * FROM  zc_stdprocesslab WHERE machine = @lv_machine AND epgrade = @lv_epgrade INTO TABLE @DATA(lt_lab).
        SELECT * FROM  zstdprocesslab_d WHERE machine = @lv_machine AND epgrade = @lv_epgrade INTO TABLE @DATA(lt_lab_draft). "#EC CI_ALL_FIELDS_NEEDED

* Current FG Batch
*  SELECT FROM zr_batch_sheet_hdr
*    WITH PRIVILEGED ACCESS
*    FIELDS FGBatchNo, Epgrade, Createdat
*    WHERE Productionorder = @lv_productionorder
*    INTO @DATA(ls_current).
*  ENDSELECT.
*
** Previous FG Batch
        SELECT FROM zr_batch_sheet_hdr
          WITH PRIVILEGED ACCESS
          FIELDS FGBatchNo
          WHERE Epgrade = @ls_hdr-Epgrade
            AND Createdat < @ls_hdr-Createdat
          ORDER BY Createdat ASCENDING
          INTO @DATA(lv_prev_fg_batch).
        ENDSELECT.

* average calculation:
        SELECT *
        FROM ZC_ViewEntityProcessParameter( p_batch = @lv_prev_fg_batch )
        INTO TABLE @DATA(lt_avg).
*p_batch = @lv_prev_fg_batch

        DATA: lv_mfi     TYPE p DECIMALS 3,
              lv_ppg     TYPE p DECIMALS 3,
              lv_ash     TYPE p DECIMALS 3,
              lv_spgrv   TYPE p DECIMALS 3,
              lv_mfi_nor TYPE p DECIMALS 3,
              lv_pallet  TYPE string.

        LOOP AT lt_avg INTO DATA(ls_avg).

          IF ls_avg-InspectionSpecification CP 'MFI*'.
            lv_mfi =  ls_avg-MeanValueAvg.


          ELSEIF ls_avg-InspectionSpecification CP 'PPG*'.
            lv_ppg = ls_avg-MeanValueAvg.



          ELSEIF ls_avg-InspectionSpecification CP 'ASH*'.
            lv_ash = ls_avg-MeanValueAvg.



          ELSEIF ls_avg-InspectionSpecification CP 'SG*'.
            lv_spgrv = ls_avg-MeanValueAvg.

          ELSEIF ls_avg-InspectionSpecification = 'PELLET'.
            DATA(lv_inslot) = ls_avg-InspectionLot.
            DATA(lv_charoperationid) = ls_avg-InspPlanOperationInternalID.
            DATA(lv_Charid) = ls_avg-InspectionCharacteristic.

            SELECT InspectionCharacteristic,InspPlanOperationInternalID,InspectionLot,CharacteristicAttributeCode FROM I_InspectionResultValue WHERE InspectionLot = @lv_inslot AND InspectionCharacteristic = @lv_Charid AND
            InspPlanOperationInternalID = @lv_charoperationid INTO TABLE @DATA(lt_resultvalue).
            IF lt_resultvalue IS NOT INITIAL.
              IF lt_resultvalue[ 1 ]-CharacteristicAttributeCode IS NOT INITIAL.
                DATA(lv_charattributecode) = lt_resultvalue[ 1 ]-CharacteristicAttributeCode.
                SELECT CharacteristicAttributeCode,CharacteristicAttributeCodeTxt FROM I_CharcAttributeCode WHERE CharacteristicAttributeCode = @lv_charattributecode INTO TABLE @DATA(lt_charattribudecode).
                IF lt_charattribudecode IS NOT INITIAL.
                  IF lt_charattribudecode[ 1 ]-CharacteristicAttributeCodeTxt IS NOT INITIAL.
                    DATA(lv_charattrcodetext) = lt_charattribudecode[ 1 ]-CharacteristicAttributeCodeTxt.
                    lv_pallet = |{ lv_charattrcodetext }|.

                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.

          ENDIF.

        ENDLOOP.

*  =========================================================================



        "If Draft
        IF ls_header_draft IS NOT INITIAL
            OR lt_so_draft IS NOT INITIAL
            OR lt_item_draft IS NOT INITIAL
            OR ls_hdr_po_draft IS NOT INITIAL
            OR lt_temp_draft IS NOT INITIAL
            OR lt_lab_draft IS NOT INITIAL.

          result = VALUE #(
            FOR key IN keys
            (
                %cid = key-%cid
                %param = VALUE #(
                                    fileContent = ''
                                    fileExtension = ''
                                     filename = 'Please Save the Record'
                                    mimeType = ''
                                )
            )
         ).

        ELSE.

          "Preparing post request
          DATA: lo_post_destination  TYPE REF TO if_http_destination,
                lo_post_web_client   TYPE REF TO if_web_http_client,
                lo_post_web_request  TYPE REF TO if_web_http_request,
                lo_post_web_response TYPE REF TO if_web_http_response,
                lv_response          TYPE string,
                lv_reponse_code      TYPE string,
                lv_payload           TYPE string.

          TYPES :
            BEGIN OF struct,
              xdp_Template TYPE string,
              xml_Data     TYPE string,
              form_Type    TYPE string,
              form_Locale  TYPE string,
              tagged_Pdf   TYPE string,
              embed_Font   TYPE string,
            END OF struct.

          DATA lv_xml TYPE string.
          DATA lv_xstring TYPE xstring.

          TRY.
              lo_post_destination = cl_http_destination_provider=>create_by_comm_arrangement( comm_scenario = 'ZCS_ADOBE_FORMS' ).
              lo_post_web_client = cl_web_http_client_manager=>create_by_http_destination( lo_post_destination ) .
              lo_post_web_request = lo_post_web_client->get_http_request( ).
              lo_post_web_request->set_uri_path( i_uri_path = '?templateSource=storageName' ).
              lo_post_web_request->set_header_fields( VALUE #(
                                                                  ( name = 'Content-Type' value = 'application/json' )
                                                                  ( name = 'Accept' value = 'application/json' )
                                                             )
                                                     ).




*====================================xml start=====================================================

*--------------------------------------------------
* 3. BUILD MERGED XML
*--------------------------------------------------

              lv_xml = lv_xml && |<MergeForm>|.

*--------------------------------------------------
* 3.1 Batch Sheet Section
*--------------------------------------------------
              lv_xml = lv_xml && |<BatchSheet>|.
              lv_xml = lv_xml && |<Header>|.

* Batch Sheet Header
              lv_xml = lv_xml && |<OrderNo>{ lv_orderno_n }</OrderNo>|.
              lv_xml = lv_xml && |<OrderDate>{ lv_orderdate_fmt }</OrderDate>|.
              lv_xml = lv_xml && |<BatchNo>{ ls_hdr-fgbatchno }</BatchNo>|.
              lv_xml = lv_xml && |<Machine>{ ls_hdr-machine }</Machine>|.
              lv_xml = lv_xml && |<EPGrade>{ ls_hdr-epgrade }</EPGrade>|.
              lv_xml = lv_xml && |<CMNNo>{ ls_hdr-cmnno }</CMNNo>|.
              lv_xml = lv_xml && |<Color>{ ls_hdr-color }</Color>|.
              lv_xml = lv_xml && |<AppTest>{ ls_hdr-AppDesc }</AppTest>|.

              lv_xml = lv_xml && |<OrderQty>{ ls_hdr-orderqty }</OrderQty>|.
              lv_xml = lv_xml && |<OrderLoss>{ ls_hdr-totalloss }</OrderLoss>|.
              lv_xml = lv_xml && |<LossPercent>{ ls_hdr-losspercent }</LossPercent>|.
              lv_xml = lv_xml && |<NoOfBatch>{ lv_noofbatch }</NoOfBatch>|.
              lv_xml = lv_xml && |<BatchSize>{ ls_hdr-BatchSize }</BatchSize>|.

              lv_xml = lv_xml && |<BatchStatus>{ ls_hdr-BatchstsDesc }</BatchStatus>|.
              lv_xml = lv_xml && |<BagType>{ lv_bagtype }</BagType>|.
              lv_xml = lv_xml && |<BagWeight>{ ls_hdr-bagweight }</BagWeight>|.
              lv_xml = lv_xml && |<Comments>{ ls_hdr-Comments }</Comments>|.
              lv_xml = lv_xml && |<SpecialInstruction>{ ls_hdr-SplInstructDesc }</SpecialInstruction>|.
              lv_xml = lv_xml && |<CarryOver>{ ls_hdr-carrierqty }</CarryOver>|.
              lv_xml = lv_xml && |<CarryOverBatchNo>{ lv_batch_no }</CarryOverBatchNo>|.

              lv_xml = lv_xml && |<CurrentDate>{ lv_date_fmt1 }</CurrentDate>|.
              lv_xml = lv_xml && |<CurrentTime>{ lv_time_fmt1 }</CurrentTime>|.

              lv_xml = lv_xml && |<PreparedBy>{ ls_hdr-PreparedBy }</PreparedBy>|.
              lv_xml = lv_xml && |<ReleasedBy>{ ls_hdr-ReleasedBy }</ReleasedBy>|.


* Sales Orders
              lv_xml = lv_xml && |<SalesOrders>|.
              LOOP AT lt_so INTO DATA(ls_so).
                lv_xml = lv_xml && |<Order>|.           "#EC CI_NOORDER
                lv_xml = lv_xml && |<SMPNo>{ ls_so-Smpno }</SMPNo>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Customer>{ ls_so-customer }</Customer>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Quantity>{ ls_so-AllocateQty }</Quantity>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<LabelAs>{ ls_so-zlabel }</LabelAs>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<PrintInstruction>{ ls_so-printinstruct }</PrintInstruction>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |</Order>|.
              ENDLOOP.
              lv_xml = lv_xml && |</SalesOrders>|.

* Items
              lv_xml = lv_xml && |<Items>|.
              LOOP AT lt_item INTO DATA(ls_item).

                IF  ls_item-itemdesc IS NOT INITIAL.

                  lv_xml = lv_xml && |<Item>|.          "#EC CI_NOORDER
                  lv_xml = lv_xml && |<SlNo>{ ls_item-ItemNoInt }</SlNo>|. "#EC CI_NOORDER
*                  lv_xml = lv_xml && |<ItemName>{ ls_item-itemdesc }</ItemName>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<ItemName>{ ls_item-Itemcode }</ItemName>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<StdQty>{ ls_item-stdqty }</StdQty>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<TotalBatch>{ ls_item-Totbatchsize }</TotalBatch>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<T1>{ ls_item-Batchsize }</T1>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<ItemComments>{ ls_item-comments }</ItemComments>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</Item>|.

                ENDIF.

              ENDLOOP.


              lv_xml = lv_xml && |</Items>|.

              lv_xml = lv_xml && |</Header>|.
              lv_xml = lv_xml && |</BatchSheet>|.

*--------------------------------------------------
* 3.2 Process Order Section
*--------------------------------------------------
              lv_xml = lv_xml && |<ProcessOrder>|.
              lv_xml = lv_xml && |<Header>|.

* Process Order Header
              lv_xml = lv_xml && |<Machine>{ ls_hdr_po-machine }</Machine>|.
              lv_xml = lv_xml && |<EPGrade>{ ls_hdr_po-epgrade }</EPGrade>|.
              lv_xml = lv_xml && |<BatchsheetNo>{ ls_hdr-fgbatchno }</BatchsheetNo>|.

* Processing Temperature – Production
              lv_xml = lv_xml && |<ProcessingTemperatureProduction>|.
              LOOP AT lt_temp INTO DATA(ls_temp).
                lv_xml = lv_xml && |<ProcessTemp>|.
                lv_xml = lv_xml && |<Zone1>{ ls_temp-zone1 }</Zone1>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone2>{ ls_temp-zone2 }</Zone2>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone3>{ ls_temp-zone3 }</Zone3>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone4>{ ls_temp-zone4 }</Zone4>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone5>{ ls_temp-zone5 }</Zone5>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone6>{ ls_temp-zone6 }</Zone6>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone7>{ ls_temp-zone7 }</Zone7>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone8>{ ls_temp-zone8 }</Zone8>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone9>{ ls_temp-zone9 }</Zone9>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Zone10>{ ls_temp-zone10 }</Zone10>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<DH>{ ls_temp-dh }</DH>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<DIE>{ ls_temp-die }</DIE>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<ExtruderRPM>{ ls_temp-extruderrfm }</ExtruderRPM>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<ExtruderAmpere>{ ls_temp-extruderamp }</ExtruderAmpere>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MaximumAmpere>{ ls_temp-maxampere }</MaximumAmpere>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<ExtruderTorque>{ ls_temp-extrudertor }</ExtruderTorque>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<TorqueMax>{ ls_temp-tormaximum }</TorqueMax>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<FeederRPM>{ ls_temp-feeder }</FeederRPM>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<NoOfDieHoles>{ ls_temp-noofdie }</NoOfDieHoles>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<DieHolesOpen>{ ls_temp-dieopen }</DieHolesOpen>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<StdOutput>{ ls_temp-stdoutput }</StdOutput>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MeshSize>{ ls_temp-mesh }</MeshSize>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<PelletizerMake>{ ls_temp-pelletmake }</PelletizerMake>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<PelletizerRPM>{ ls_temp-pelletrpm }</PelletizerRPM>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixerBatchSize>{ ls_temp-mixbatch }</MixerBatchSize>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixingTimeSlow>{ ls_temp-timeslow }</MixingTimeSlow>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixingTimeMedium>{ ls_temp-timemedium }</MixingTimeMedium>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixingTimeFast>{ ls_temp-timefast }</MixingTimeFast>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixingTemperature>{ ls_temp-mixtemp }</MixingTemperature>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<MixingAmpere>{ ls_temp-mixampere }</MixingAmpere>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |<Comments>{ ls_temp-Comments_New }</Comments>|. "#EC CI_NOORDER
                lv_xml = lv_xml && |</ProcessTemp>|.
              ENDLOOP.
              lv_xml = lv_xml && |</ProcessingTemperatureProduction>|.

* Standard Process Parameter – Lab

              lv_xml = lv_xml && |<StandardProcessParameterLab>|.
              LOOP AT lt_lab INTO DATA(ls_lab).

                IF ls_lab-inspplancharc  CP 'MFI*'.
                  lv_xml = lv_xml && |<MFI>|.
                  lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</MFI>|.

                ELSEIF ls_lab-inspplancharc  CP 'PPG*'.
                  lv_xml = lv_xml && |<PPG>|.
                  lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</PPG>|.

                ELSEIF ls_lab-inspplancharc CP 'ASH*'.
                  lv_xml = lv_xml && |<ASH>|.
                  lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</ASH>|.

                ELSEIF ls_lab-inspplancharc CP 'SG*'.
                  lv_xml = lv_xml && |<SPGRV>|.
                  lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue }</Standard>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</SPGRV>|.

                ELSEIF ls_lab-inspplancharc CP 'Pellet*'.
                  lv_xml = lv_xml && |<PelletShape>|.
                  lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|. "#EC CI_NOORDER
                  lv_xml = lv_xml && |</PelletShape>|.

                ENDIF.
              ENDLOOP.
              lv_xml = lv_xml && |</StandardProcessParameterLab>|.

* Previous Batch
              lv_xml = lv_xml && |<PreviousBatch>|.
              lv_xml = lv_xml && |<BatchsheetNo>{ lv_prev_fg_batch }</BatchsheetNo>|.
              lv_xml = lv_xml && |<MFI>{ lv_mfi }</MFI>|.
              lv_xml = lv_xml && |<PPG>{ lv_ppg }</PPG>|.
              lv_xml = lv_xml && |<ASH>{ lv_ash }</ASH>|.
              lv_xml = lv_xml && |<SPGRV>{ lv_spgrv }</SPGRV>|.
              lv_xml = lv_xml && |<PelletShape>{ lv_pallet }</PelletShape>|.
              lv_xml = lv_xml && |</PreviousBatch>|.

              lv_xml = lv_xml && |</Header>|.
              lv_xml = lv_xml && |</ProcessOrder>|.

*--------------------------------------------------
* 4. CLOSE MERGE FORM ROOT
*--------------------------------------------------
              lv_xml = lv_xml && |</MergeForm>|.


              REPLACE ALL OCCURRENCES OF |&| IN lv_xml WITH |&amp;|.
              REPLACE ALL OCCURRENCES OF |"| IN lv_xml WITH |&quot;|.
              REPLACE ALL OCCURRENCES OF |'| IN lv_xml WITH |&apos;|.

*=================================================xml end==============================================

              lv_xstring = cl_abap_conv_codepage=>create_out( codepage = 'UTF-8' )->convert( lv_xml ).

              DATA(lv_base64_encoding) = xco_cp=>xstring( lv_xstring
              )->as_string( xco_cp_binary=>text_encoding->base64
              )->value.

              DATA(ls_body) = VALUE struct(  xdp_Template = 'BATCH_SHEET/Batch_sheet'
                                         xml_Data = lv_base64_encoding
                                         form_Type = 'print'
                                         form_Locale = 'en_US'
                                         tagged_Pdf = '0'
                                         embed_font = '0' ).
              DATA(lv_json) = /ui2/cl_json=>serialize(
                                                          data = ls_body
                                                          compress = abap_true
                                                          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                                                     ).

              lo_post_web_request->set_text( lv_json ).
              lo_post_web_response = lo_post_web_client->execute( if_web_http_client=>post ).
              lv_response = lo_post_web_response->get_text( ).
              lv_reponse_code = lo_post_web_response->get_status( )-code.

              IF ( lv_reponse_code = 200 OR lv_reponse_code = 201 OR lv_reponse_code = 204 ) AND lv_response IS NOT INITIAL.
                TYPES: BEGIN OF ty_success,
                         fileName    TYPE string,
                         fileContent TYPE string,
                       END OF ty_success.
                DATA: ls_success    TYPE ty_success.

                TRY.
                    /ui2/cl_json=>deserialize(
                      EXPORTING json = lv_response
                      CHANGING  data = ls_success
                    ).
                  CATCH cx_root ##NO_HANDLER.
                ENDTRY.

                IF ls_success IS NOT INITIAL.
                  IF ls_success-filecontent IS NOT INITIAL.

                    DATA(lv_original_xstring) = xco_cp=>string( ls_success-filecontent
                                                                 )->as_xstring( xco_cp_binary=>text_encoding->base64
                                                                 )->value.
                    result = VALUE #(
                                          FOR key IN keys
                                          (
                                              %cid = key-%cid
                                              %param = VALUE #(
                                                                  fileContent = lv_original_xstring
                                                                  fileExtension = '.pdf'
                                                                  fileName =  |BatchSheet_{ lv_productionorder }|
                                                                  mimeType = 'application/pdf'
                                                              )
                                          )
                                   ).
                  ENDIF.
                ENDIF.
              ELSEIF lv_response IS NOT INITIAL.
                TYPES: BEGIN OF ty_fail,
                         timestamp  TYPE string,
                         path       TYPE string,
                         message    TYPE string,
                         results    TYPE string,
                         trace      TYPE string,
                         errorLevel TYPE string,
                       END OF ty_fail.
                DATA: ls_fail    TYPE ty_fail.

                TRY.
                    /ui2/cl_json=>deserialize(
                      EXPORTING json = lv_response
                      CHANGING  data = ls_fail
                    ).
                  CATCH cx_root ##NO_HANDLER.
                ENDTRY.
                IF ls_fail IS NOT INITIAL.
                  result = VALUE #(
                            FOR key IN keys
                            (
                                %cid = key-%cid
                                %param = VALUE #(
                                                    fileContent = ''
                                                    fileExtension = ''
                                                    fileName = | { ls_fail-message }. { ls_fail-trace } |
                                                    mimeType = ''
                                                )
                            )
                     ).
                ENDIF.
              ELSE.
                "500 Error
                result = VALUE #(
                        FOR key IN keys
                        (
                            %cid = key-%cid
                            %param = VALUE #(
                                                fileContent = ''
                                                fileExtension = ''
                                                fileName = 'Communication Fault. Check Com.Arrangement / Com.System'
                                                mimeType = ''
                                            )
                        )
                 ).
              ENDIF.
            ##NO_HANDLER CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
              result = VALUE #(
                        FOR key IN keys
                        (
                            %cid = key-%cid
                            %param = VALUE #(
                                                fileContent = ''
                                                fileExtension = ''
                                                fileName = 'Communication Fault. Check Com.Arrangement / Com.System'
                                                mimeType = ''
                                            )
                        )
                 ).
          ENDTRY.

          CLEAR:   lo_post_destination,
          lo_post_web_client,
          lo_post_web_request,
          lo_post_web_response.

        ENDIF.
      ENDIF.
    ENDIF.



  ENDMETHOD.

*========================================*******Print Form End*************=====================================================

  METHOD create_process_component.

    DATA: lt_components TYPE TABLE FOR CREATE i_processorderoperationtp\_component,
          ls_component  LIKE LINE OF lt_components.


    CLEAR ls_component.

    ls_component-%key-orderinternalid          = iv_orderinternalid.
    ls_component-%key-orderoperationinternalid = iv_orderoperationinternalid.

    ls_component-%target = VALUE #(
      (
        %data-material                   = iv_material
        %data-billofmaterialitemcategory = 'L'
        %data-requiredquantity           = iv_quantity
        %data-batch                      = COND #( WHEN iv_batch IS INITIAL THEN space ELSE iv_batch ) "iv_batch
        %data-storagelocation            = COND #( WHEN iv_storagelocation IS INITIAL THEN space ELSE iv_storagelocation )

      )
    ).


    APPEND ls_component TO lt_components.

    MODIFY ENTITY FORWARDING PRIVILEGED i_processorderoperationtp
      CREATE BY \_component
      AUTO FILL CID
      FIELDS ( material billofmaterialitemcategory requiredquantity batch storagelocation )
      WITH lt_components
      MAPPED FINAL(mapped_create)
        FAILED   FINAL(failed_create)
REPORTED FINAL(reported_create).

    IF mapped_create-processordercomponent IS NOT INITIAL.
      rv_reservationitem =
        mapped_create-processordercomponent[ 1 ]-ReservationItem.
    ENDIF.

    DATA: lt_messages TYPE ty_msg_tab.

    IF reported_create-processordercomponent IS NOT INITIAL
       OR reported_create-processorderoperation IS NOT INITIAL OR reported_create-processorder IS NOT INITIAL.

      LOOP AT reported_create-processorder INTO DATA(ls_prdorder).
        IF ls_prdorder-%msg IS BOUND.

          APPEND ls_prdorder-%msg TO lt_messages.
        ENDIF.
      ENDLOOP.


      LOOP AT reported_create-processordercomponent INTO DATA(ls_prdordercmp).
        IF ls_prdordercmp-%msg IS BOUND.

          APPEND ls_prdordercmp-%msg TO lt_messages.
        ENDIF.
      ENDLOOP.

      LOOP AT reported_create-processorderoperation INTO DATA(ls_oprorder).
        IF ls_oprorder-%msg IS BOUND.
          APPEND ls_oprorder-%msg TO lt_messages.
        ENDIF.
      ENDLOOP.

    ENDIF.

    " pass messages back
    et_messages = lt_messages.
    IF failed_create IS NOT INITIAL.
      zbp_r_batch_sheet_hdr=>lt_messages = lt_messages.
    ENDIF.

  ENDMETHOD.


*====================================***************Pick List***************=========================
  METHOD PickListPrint.

    IF keys IS NOT INITIAL.
      IF keys[ 1 ]-%param IS NOT INITIAL.
        DATA(lv_productionorder) = keys[ 1 ]-%param-productionorder.


*=====================batchsheet===========================
* Header table
        SELECT * FROM zc_batch_sheet_hdr WHERE productionorder = @lv_productionorder INTO  @DATA(ls_hdr).ENDSELECT.
        SELECT * FROM zbtch_shet_hdr_d WHERE productionorder = @lv_productionorder INTO @DATA(ls_header_draft).ENDSELECT.

*  sales order table
        SELECT * FROM zc_salesorder WHERE productionorder = @lv_productionorder
         ORDER BY Smpno
        INTO TABLE @DATA(lt_so).              "#EC CI_ALL_FIELDS_NEEDED

        SELECT * FROM zsalesorder_db_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_so_draft). "#EC CI_ALL_FIELDS_NEEDED

* Item table

        SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder AND prt_select = @abap_true
        ORDER BY ItemNoInt
          INTO TABLE @DATA(lt_item).

        IF lt_item IS INITIAL.
          SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder
              ORDER BY ItemNoInt
                INTO TABLE @lt_item.
        ENDIF.

        SELECT * FROM zbatchsht_item_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_item_draft). "#EC CI_ALL_FIELDS_NEEDED



*                order date:
        SELECT FROM zr_batch_sheet_hdr
           WITH PRIVILEGED ACCESS
           FIELDS Orderdate
            WHERE Productionorder = @ls_hdr-productionorder
             INTO @DATA(lv_OrderDate).
        ENDSELECT.
        DATA(lv_orderdate_fmt) = |{ lv_orderdate+6(2) }-{ lv_orderdate+4(2) }-{ lv_orderdate(4) }|.




*                Bag Type:
        SELECT FROM I_Product
           WITH PRIVILEGED ACCESS
           FIELDS ProductionOrInspectionMemoTxt
            WHERE Product = @ls_hdr-epgrade
             INTO @DATA(lv_BagType).
        ENDSELECT.


*current date and time
        DATA(lv_date1) = cl_abap_context_info=>get_system_date(  ).
        DATA(lv_time1) = cl_abap_context_info=>get_system_time(  ).
*                  lv_xml = lv_xml && |        <Timestamp>{ lv_date+6(2) }-{ lv_date+4(2) }-{ lv_date(4) } { lv_time(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }</Timestamp>|.
        DATA(lv_date_fmt1) = | { lv_date1+6(2) }-{ lv_date1+4(2) }-{ lv_date1(4) }|.
        DATA(lv_time_fmt1) = | { lv_time1(2) }:{ lv_time1+2(2) }:{ lv_time1+4(2) }|.



*  ============********remove leading zeros:********===============
        DATA lv_orderno_n TYPE string.
        lv_orderno_n = |{ ls_hdr-productionorder ALPHA = OUT }|.
        CONDENSE lv_orderno_n NO-GAPS.
*                    this is for remove extra space


        DATA lv_NoOfBatch TYPE string.
        lv_noofbatch = |{ ls_hdr-Noofbatches ALPHA = OUT }|.
        CONDENSE lv_NoOfBatch NO-GAPS.

*
*        DATA lv_CoBatchNo TYPE string.
*        lv_CoBatchNo = |{ ls_hdr-Carrierbatchno ALPHA = OUT }|.
*        CONDENSE lv_CoBatchNo NO-GAPS.

* Total Batch Size

        SELECT SUM( Totbatchsize ) FROM zc_batchsheet_item
              WHERE productionorder = @lv_productionorder
              INTO @DATA(lv_total).

*======================================
*std batch number
*==========================
        SELECT SINGLE
            Material,
            RequiredQuantity,
            Batch,
            StorageLocation
          FROM I_ProcessOrderComponentTP
          WITH PRIVILEGED ACCESS
          WHERE ProcessOrder = @ls_hdr-productionorder
          AND Material = @ls_hdr-Epgrade
        INTO  @DATA(lt_component).

        DATA(Lv_Batch_No) = lt_component-Batch .



*  =========================================================================



        "If Draft
        IF ls_header_draft IS NOT INITIAL
            OR lt_so_draft IS NOT INITIAL
            OR lt_item_draft IS NOT INITIAL.


          result = VALUE #(
            FOR key IN keys
            (
                %cid = key-%cid
                %param = VALUE #(
                                    fileContent = ''
                                    fileExtension = ''
                                     filename = 'Please Save the Record'
                                    mimeType = ''
                                )
            )
         ).

        ELSE.

          "Preparing post request
          DATA: lo_post_destination  TYPE REF TO if_http_destination,
                lo_post_web_client   TYPE REF TO if_web_http_client,
                lo_post_web_request  TYPE REF TO if_web_http_request,
                lo_post_web_response TYPE REF TO if_web_http_response,
                lv_response          TYPE string,
                lv_reponse_code      TYPE string,
                lv_payload           TYPE string.

          TYPES :
            BEGIN OF struct,
              xdp_Template TYPE string,
              xml_Data     TYPE string,
              form_Type    TYPE string,
              form_Locale  TYPE string,
              tagged_Pdf   TYPE string,
              embed_Font   TYPE string,
            END OF struct.

          DATA lv_xml TYPE string.
          DATA lv_xstring TYPE xstring.

          TRY.
              lo_post_destination = cl_http_destination_provider=>create_by_comm_arrangement( comm_scenario = 'ZCS_ADOBE_FORMS' ).
              lo_post_web_client = cl_web_http_client_manager=>create_by_http_destination( lo_post_destination ) .
              lo_post_web_request = lo_post_web_client->get_http_request( ).
              lo_post_web_request->set_uri_path( i_uri_path = '?templateSource=storageName' ).
              lo_post_web_request->set_header_fields( VALUE #(
                                                                  ( name = 'Content-Type' value = 'application/json' )
                                                                  ( name = 'Accept' value = 'application/json' )
                                                             )
                                                     ).



*====================================xml start=====================================================

*--------------------------------------------------
* 3. BUILD MERGED XML
*--------------------------------------------------
              lv_xml &&= |<BatchSheet>| .
              lv_xml &&= |<Header>| .

              lv_xml &&= |<OrderNo>{ lv_orderno_n }</OrderNo>| .
              lv_xml &&= |<OrderDate>{ lv_orderdate_fmt }</OrderDate>| .
              lv_xml &&= |<BatchNo>{ ls_hdr-fgbatchno }</BatchNo>| .
              lv_xml &&= |<Machine>{ ls_hdr-machine }</Machine>| .
              lv_xml &&= |<EPGrade>{ ls_hdr-epgrade }</EPGrade>| .
              lv_xml &&= |<CMNNo>{ ls_hdr-cmnno }</CMNNo>| .
              lv_xml &&= |<Color>{ ls_hdr-color }</Color>| .
              lv_xml &&= |<AppTest>{ ls_hdr-AppDesc }</AppTest>| .

              lv_xml &&= |<OrderQty>{ ls_hdr-orderqty }</OrderQty>| .
              lv_xml &&= |<OrderLoss>{ ls_hdr-totalloss }</OrderLoss>| .
              lv_xml &&= |<LossPercent>{ ls_hdr-losspercent }</LossPercent>| .
              lv_xml &&= |<NoOfBatch>{ lv_noofbatch }</NoOfBatch>| .
              lv_xml &&= |<BatchSize>{ lv_total }</BatchSize>| .

              lv_xml &&= |<BatchStatus>{ ls_hdr-BatchstsDesc }</BatchStatus>| .
              lv_xml &&= |<BagType>{ lv_bagtype }</BagType>| .
              lv_xml &&= |<BagWeight>{ ls_hdr-bagweight }</BagWeight>| .
              lv_xml &&= |<Comments>{ ls_hdr-comments }</Comments>| .
              lv_xml &&= |<SpecialInstruction>{ ls_hdr-SplInstructDesc }</SpecialInstruction>| .
              lv_xml &&= |<CarryOver>{ ls_hdr-carrierqty }</CarryOver>| .
              lv_xml &&= |<CarryOverBatchNo>{ lv_batch_no }</CarryOverBatchNo>| .

              lv_xml &&= |<CurrentDate>{ lv_date_fmt1 }</CurrentDate>| .
              lv_xml &&= |<CurrentTime>{ lv_time_fmt1 }</CurrentTime>| .


*---------------------- Items inside Header ----------------------*
              lv_xml &&= |<Items>| .

              LOOP AT lt_item INTO DATA(ls_item).
                IF  ls_item-itemdesc IS NOT INITIAL.

                  DATA(lv_first_row) = abap_true.

                  "Fetch batches using full association keys
                  SELECT ManufacturingOrder,
                         Material,
                         Batch,
                         RequiredQuantity
                    FROM zc_mfgordercomponent
                    WITH PRIVILEGED ACCESS
                    WHERE ManufacturingOrder = @ls_item-productionorder
                      AND Material            = @ls_item-itemcode
                      AND ( BatchMasterReservationItem = @ls_item-reserveitmno
                         OR ReservationItem = @ls_item-ReserveItmno )
                      AND IsSplitBatch        = 'X'
                    INTO TABLE @DATA(lt_batch).

                  "==================== CASE 1: Batch EXISTS ====================
                  IF lt_batch IS NOT INITIAL.

                    LOOP AT lt_batch INTO DATA(ls_batch).

                      lv_xml &&= |<Item>|.
                      lv_xml &&= |<ItemCode>{ ls_item-itemcode }</ItemCode>|.
                      lv_xml &&= |<ItemName>{ ls_item-itemdesc }</ItemName>|.

                      IF lv_first_row = abap_true.

                        "First batch → full item data
*                             lv_xml &&= |<ItemName>{ ls_item-itemdesc }</ItemName>|.
                        lv_xml &&= |<StdQty>{ ls_item-stdqty }</StdQty>|.
*                             lv_xml &&= |<TotalBatchSize>{ ls_batch-requiredquantity }</TotalBatchSize>|.
                        lv_xml &&= |<BatchSize>{ ls_item-batchsize }</BatchSize>|.
                        lv_xml &&= |<S.Loc>{ ls_item-storageloc }</S.Loc>|.

                        "Additional Material:
                        IF ls_item-additionalqty IS INITIAL.
                          lv_xml &&= |<Add.Mat.Qty></Add.Mat.Qty>|.
                        ELSE.
                          lv_xml &&= |<Add.Mat.Qty>{ ls_item-additionalqty }</Add.Mat.Qty>|.
                        ENDIF.

                        "New Material:
                        IF ls_item-newqty IS INITIAL.
                          lv_xml &&= |<New.Mat.Qty></New.Mat.Qty>|.
                        ELSE.
                          lv_xml &&= |<New.Mat.Qty>{ ls_item-newqty }</New.Mat.Qty>|.
                        ENDIF.

                        lv_xml &&= |<SupplierBatchNumber>{ ls_item-supplierbatchno }</SupplierBatchNumber>|.

                      ELSE.

                        "Next batches → blank item columns
*                             lv_xml &&= |<ItemName/>|.
                        lv_xml &&= |<StdQty/>|.
*                             lv_xml &&= |<TotalBatchSize/>|.
                        lv_xml &&= |<BatchSize/>|.
                        lv_xml &&= |<S.Loc/>|.
                        lv_xml &&= |<Add.Mat.Qty/>|.
                        lv_xml &&= |<New.Mat.Qty/>|.
                        lv_xml &&= |<SupplierBatchNumber/>|.


                      ENDIF.

                      "Batch info always
                      lv_xml &&= |<Batch>{ ls_batch-batch }</Batch>|. "#EC CI_NOORDER
*                            lv_xml &&= |<TotalBatchSize>{ ls_batch-requiredquantity }</TotalBatchSize>|. "#EC CI_NOORDER

                      IF ls_item-type = '01' OR ls_item-type = '02'.
                        lv_xml &&= |<TotalBatchSize>0.000</TotalBatchSize>|. "#EC CI_NOORDER
                      ELSE.
                        lv_xml &&= |<TotalBatchSize>{ ls_batch-requiredquantity }</TotalBatchSize>|. "#EC CI_NOORDER
                      ENDIF.

                      lv_xml &&= |</Item>|.

                      lv_first_row = abap_false.

                    ENDLOOP.

                    "==================== CASE 2: NO Batch ====================
                  ELSE.

                    lv_xml &&= |<Item>|.
                    lv_xml &&= |<ItemCode>{ ls_item-itemcode }</ItemCode>|.
                    lv_xml &&= |<ItemName>{ ls_item-itemdesc }</ItemName>|.
                    lv_xml &&= |<StdQty>{ ls_item-stdqty }</StdQty>|.
                    lv_xml &&= |<TotalBatchSize>{ ls_item-Totbatchsize }</TotalBatchSize>|.
                    lv_xml &&= |<BatchSize>{ ls_item-batchsize }</BatchSize>|.
                    lv_xml &&= |<S.Loc>{ ls_item-storageloc }</S.Loc>|.

                    "Additional Material:
                    IF ls_item-additionalqty IS INITIAL.
                      lv_xml &&= |<Add.Mat.Qty></Add.Mat.Qty>|.
                    ELSE.
                      lv_xml &&= |<Add.Mat.Qty>{ ls_item-additionalqty }</Add.Mat.Qty>|.
                    ENDIF.

                    "New Material:
                    IF ls_item-newqty IS INITIAL.
                      lv_xml &&= |<New.Mat.Qty></New.Mat.Qty>|.
                    ELSE.
                      lv_xml &&= |<New.Mat.Qty>{ ls_item-newqty }</New.Mat.Qty>|.
                    ENDIF.

                    lv_xml &&= |<Batch/>|.
                    lv_xml &&= |<RequiredQty/>|.
                    lv_xml &&= |<SupplierBatchNumber>{ ls_item-supplierbatchno }</SupplierBatchNumber>|.
                    lv_xml &&= |</Item>|.

                  ENDIF.

                  CLEAR lt_batch.

                ENDIF.
              ENDLOOP.



              lv_xml &&= |</Items>| .




              lv_xml &&= |</Header>| .
              lv_xml &&= |</BatchSheet>| .



              REPLACE ALL OCCURRENCES OF |&| IN lv_xml WITH |&amp;|.
              REPLACE ALL OCCURRENCES OF |"| IN lv_xml WITH |&quot;|.
              REPLACE ALL OCCURRENCES OF |'| IN lv_xml WITH |&apos;|.

*=================================================xml end==============================================

              lv_xstring = cl_abap_conv_codepage=>create_out( codepage = 'UTF-8' )->convert( lv_xml ).

              DATA(lv_base64_encoding) = xco_cp=>xstring( lv_xstring
              )->as_string( xco_cp_binary=>text_encoding->base64
              )->value.

              DATA(ls_body) = VALUE struct(  xdp_Template = 'PickListForm/PickListForm'
                                         xml_Data = lv_base64_encoding
                                         form_Type = 'print'
                                         form_Locale = 'en_US'
                                         tagged_Pdf = '0'
                                         embed_font = '0' ).
              DATA(lv_json) = /ui2/cl_json=>serialize(
                                                          data = ls_body
                                                          compress = abap_true
                                                          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                                                     ).

              lo_post_web_request->set_text( lv_json ).
              lo_post_web_response = lo_post_web_client->execute( if_web_http_client=>post ).
              lv_response = lo_post_web_response->get_text( ).
              lv_reponse_code = lo_post_web_response->get_status( )-code.

              IF ( lv_reponse_code = 200 OR lv_reponse_code = 201 OR lv_reponse_code = 204 ) AND lv_response IS NOT INITIAL.
                TYPES: BEGIN OF ty_success,
                         fileName    TYPE string,
                         fileContent TYPE string,
                       END OF ty_success.
                DATA: ls_success    TYPE ty_success.

                TRY.
                    /ui2/cl_json=>deserialize(
                      EXPORTING json = lv_response
                      CHANGING  data = ls_success
                    ).
                  CATCH cx_root ##NO_HANDLER.
                ENDTRY.

                IF ls_success IS NOT INITIAL.
                  IF ls_success-filecontent IS NOT INITIAL.

                    DATA(lv_original_xstring) = xco_cp=>string( ls_success-filecontent
                                                                 )->as_xstring( xco_cp_binary=>text_encoding->base64
                                                                 )->value.
                    result = VALUE #(
                                          FOR key IN keys
                                          (
                                              %cid = key-%cid
                                              %param = VALUE #(
                                                                  fileContent = lv_original_xstring
                                                                  fileExtension = '.pdf'
                                                                  fileName =  |PickList_{ lv_productionorder }|
                                                                  mimeType = 'application/pdf'
                                                              )
                                          )
                                   ).
                  ENDIF.
                ENDIF.
              ELSEIF lv_response IS NOT INITIAL.
                TYPES: BEGIN OF ty_fail,
                         timestamp  TYPE string,
                         path       TYPE string,
                         message    TYPE string,
                         results    TYPE string,
                         trace      TYPE string,
                         errorLevel TYPE string,
                       END OF ty_fail.
                DATA: ls_fail    TYPE ty_fail.

                TRY.
                    /ui2/cl_json=>deserialize(
                      EXPORTING json = lv_response
                      CHANGING  data = ls_fail
                    ).
                  CATCH cx_root ##NO_HANDLER.
                ENDTRY.
                IF ls_fail IS NOT INITIAL.
                  result = VALUE #(
                            FOR key IN keys
                            (
                                %cid = key-%cid
                                %param = VALUE #(
                                                    fileContent = ''
                                                    fileExtension = ''
                                                    fileName = | { ls_fail-message }. { ls_fail-trace } |
                                                    mimeType = ''
                                                )
                            )
                     ).
                ENDIF.
              ELSE.
                "500 Error
                result = VALUE #(
                        FOR key IN keys
                        (
                            %cid = key-%cid
                            %param = VALUE #(
                                                fileContent = ''
                                                fileExtension = ''
                                                fileName = 'Communication Fault. Check Com.Arrangement / Com.System'
                                                mimeType = ''
                                            )
                        )
                 ).
              ENDIF.
            ##NO_HANDLER CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
              result = VALUE #(
                        FOR key IN keys
                        (
                            %cid = key-%cid
                            %param = VALUE #(
                                                fileContent = ''
                                                fileExtension = ''
                                                fileName = 'Communication Fault. Check Com.Arrangement / Com.System'
                                                mimeType = ''
                                            )
                        )
                 ).
          ENDTRY.

          CLEAR:   lo_post_destination,
          lo_post_web_client,
          lo_post_web_request,
          lo_post_web_response.

        ENDIF.
      ENDIF.
    ENDIF.


  ENDMETHOD.
*==============================================pick list end===============================================================

  METHOD onModifyRoot.
********************************************* Update Root field ******************************************************************
    DATA: lt_update_hdr    TYPE TABLE FOR UPDATE zr_batch_sheet_hdr,
          ls_update_hdr    LIKE LINE OF lt_update_hdr,
          lv_new_batchsize TYPE p DECIMALS 3,
          lv_new_noofbatch TYPE p DECIMALS 3.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_entities_hdr).
    DATA(lv_po) = keys[ 1 ]-Productionorder.
    DATA: Balanceqty     TYPE p LENGTH 16 DECIMALS 3,
          qtytoproduce   TYPE p LENGTH 16 DECIMALS 3,
          AssemblyScrap  TYPE p LENGTH 16 DECIMALS 3,
          TotLoss        TYPE p LENGTH 16 DECIMALS 3,
          lv_batchsize   TYPE p LENGTH 13 DECIMALS 3,
          lv_noofbatches TYPE i.

    LOOP AT lt_entities_hdr INTO DATA(ls_hdr).

      CLEAR ls_update_hdr.




      ls_update_hdr = VALUE #(
          %key      = ls_hdr-%key
          %is_draft = ls_hdr-%is_draft
        ).



      CASE ls_hdr-CalculateType.

          "-----------------------------------
          " User chose: From Noofbatches
          "-----------------------------------
        WHEN 'N'.
*          CHECK ls_hdr-Noofbatches > 0.
          IF ls_hdr-Noofbatches > 0.
            lv_batchsize =

              ls_hdr-Qtytoproduce / ls_hdr-Noofbatches.

            IF lv_batchsize <> ls_hdr-BatchSize.


              ls_update_hdr-BatchSize = lv_batchsize.
              ls_update_hdr-%control-BatchSize =  if_abap_behv=>mk-on.

            ENDIF.
          ENDIF.
          "-----------------------------------
          " User chose: From BatchSize
          "-----------------------------------
        WHEN 'B'.
*            CHECK ls_hdr-BatchSize > 0.
          IF ls_hdr-BatchSize > 0.

            lv_noofbatches =
               ls_hdr-Qtytoproduce / ls_hdr-BatchSize.

            IF lv_noofbatches <> ls_hdr-Noofbatches.
              ls_update_hdr-Noofbatches          = lv_noofbatches.
              ls_update_hdr-%control-Noofbatches = if_abap_behv=>mk-on.
            ENDIF.
          ENDIF.
      ENDCASE.

      IF ls_hdr-Orderqty IS NOT INITIAL.
******************************** Calculation - Total Loss, Balance Qty, Qty to produce ************************************

*        AssemblyScrap = CONV decfloat34( ls_hdr-Losspercent ) / 100.
        AssemblyScrap =  ls_hdr-Losspercent  / 100.

        Balanceqty = ls_hdr-Orderqty - ls_hdr-Carrierqty.
        IF Balanceqty <> ls_hdr-Balanceqty.
          ls_update_hdr-Balanceqty  = Balanceqty.
          ls_update_hdr-%control-Balanceqty = if_abap_behv=>mk-on.
        ENDIF.
        IF AssemblyScrap IS NOT INITIAL.
          TotLoss       = Balanceqty * AssemblyScrap.
          IF TotLoss <> ls_hdr-Totalloss.
            ls_update_hdr-Totalloss  = TotLoss.
            ls_update_hdr-%control-Totalloss = if_abap_behv=>mk-on.
          ENDIF.
        ELSE.
          TotLoss = 0.
          IF TotLoss <> ls_hdr-Totalloss.
            ls_update_hdr-Totalloss  = TotLoss.
            ls_update_hdr-%control-Totalloss = if_abap_behv=>mk-on.
          ENDIF.
        ENDIF.
      ENDIF.
      IF Balanceqty IS NOT INITIAL.  " AND TotLoss IS NOT INITIAL.
        qtytoproduce = Balanceqty + TotLoss.
        IF qtytoproduce <> ls_hdr-qtytoproduce.
          ls_update_hdr-qtytoproduce  = qtytoproduce.
          ls_update_hdr-%control-qtytoproduce = if_abap_behv=>mk-on.
        ENDIF.

      ENDIF.


      IF ls_update_hdr-%control IS NOT INITIAL.
        APPEND ls_update_hdr TO lt_update_hdr.
      ENDIF.
    ENDLOOP.

    IF lt_update_hdr IS NOT INITIAL.
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
        ENTITY ZrBatchSheetHdr
        UPDATE FROM lt_update_hdr
        REPORTED DATA(lt_reported_rt)
        FAILED   DATA(lt_failed_rt)
        MAPPED   DATA(lt_mapped_rt).
    ENDIF.

************************************* Update Batch size Item Field ******************************************************************
    DATA: lt_update TYPE TABLE FOR UPDATE zr_batch_sheet_hdr\\Item,
          ls_update LIKE LINE OF lt_update.

    "Read Item Table
    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
     ENTITY ZrBatchSheetHdr BY \_item
    ALL FIELDS WITH VALUE #( ( %is_draft = '01'  %key-Productionorder = keys[ 1 ]-Productionorder ) )
     RESULT DATA(lt_entities).
    IF lt_entities IS NOT INITIAL.
      READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
       ENTITY ZrBatchSheetHdr
       ALL FIELDS WITH CORRESPONDING #( keys )
       RESULT DATA(lt_root).

      LOOP AT lt_entities INTO DATA(ls_entities).
        CLEAR: ls_update.
        DATA:
               lv_batchsz      TYPE p DECIMALS 3.

        "Calculate Batch Size
        IF lt_root[ 1 ]-Noofbatches IS NOT INITIAL.

          lv_batchsz =  ls_entities-Totbatchsize
                                 / lt_root[ 1 ]-Noofbatches.
          IF lv_batchsz <> ls_entities-Batchsize.
            IF lv_batchsz <> 0.
              ls_update-%key = ls_entities-%key.
              ls_update-%is_draft = ls_entities-%is_draft.
              ls_update-Batchsize = lv_batchsz.

              ls_update-%control-Batchsize = if_abap_behv=>mk-on.
              CLEAR: lv_batchsz.
            ENDIF.
          ENDIF.
        ENDIF.


        IF lt_root[ 1 ]-Qtytoproduce IS NOT INITIAL.
          "Calculate Total Batch Size
          DATA: lv_totbatchsize TYPE p DECIMALS 3.
          CLEAR: lv_totbatchsize.

          IF ls_entities-Stdqty > 0.
            lv_totbatchsize = ( ls_entities-Stdqty * lt_root[ 1 ]-Qtytoproduce ) / 100.
          ENDIF.
          IF lv_totbatchsize <> ls_entities-Totbatchsize.
            ls_update-%key = ls_entities-%key.
            ls_update-%is_draft = ls_entities-%is_draft.
            ls_update-Totbatchsize = lv_totbatchsize.
            ls_update-%control-Totbatchsize = if_abap_behv=>mk-on.

          ENDIF.

        ENDIF.
        IF ls_update IS NOT INITIAL.
          APPEND ls_update TO lt_update.
        ENDIF.


      ENDLOOP.
    ENDIF.


    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE

      ENTITY Item
      UPDATE FROM lt_update
      REPORTED DATA(lt_reported)
      FAILED DATA(lt_failed)
      MAPPED DATA(lt_mapped).
    ENDIF.




  ENDMETHOD.

  METHOD AddItem.
    IF keys[ 1 ]-%param-NumberOfLine <> 0 AND keys[ 1 ]-%is_draft = '01'.
      DATA: lt_create  TYPE TABLE FOR CREATE zr_batch_sheet_hdr\_item,
            ls_create  LIKE LINE OF lt_create,
            lv_key     TYPE string,
            lv_key_prd TYPE aufnr.

      lv_key_prd = keys[ 1 ]-Productionorder.
      SELECT MAX( itemnoint )   "COUNT( * )
        FROM zbatchsht_item_d
        WHERE productionorder = @lv_key_prd
        "  AND draftentityoperationcode IN ( 'C', 'U' )
        INTO @DATA(lv_count).


      DATA(lv_i) = 0.

      WHILE keys[ 1 ]-%param-NumberOfLine <> lv_i.
        lv_i = lv_i + 1.
        lv_count = lv_count + 1.
        "lv_key = lv_count.
        "lv_key = |{ lv_key ALPHA = IN WIDTH = 4 }|.
        ls_create = VALUE #(

            %cid_ref = keys[ 1 ]-%cid_ref
                            %is_draft = keys[ 1 ]-%is_draft
            Productionorder = keys[ 1 ]-Productionorder   "parent key - required!

            %target = VALUE #(
              (
                 %cid = keys[ 1 ]-%cid_ref && 'Draft' && lv_i
               %is_draft = keys[ 1 ]-%is_draft
                itemno = lv_count
                ItemNoInt = lv_count
      %control-itemno = if_abap_behv=>mk-on
         %control-ItemNoInt = if_abap_behv=>mk-on
              )
            )
          ).

        APPEND ls_create TO lt_create.

      ENDWHILE.

      IF lt_create IS NOT INITIAL.
        MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
    ENTITY ZrBatchSheetHdr
    CREATE BY \_item
      FROM lt_create
      MAPPED   DATA(lt_mapped)
      REPORTED DATA(lt_reported)
      FAILED   DATA(lt_failed).

      ENDIF.
    ENDIF.
    LOOP AT lt_reported-item INTO DATA(ls_prdorder).
      IF ls_prdorder-%msg IS NOT INITIAL.
        DATA(msg_obj) = ls_prdorder-%msg.
        DATA(msg) = msg_obj->if_message~get_text( ).

        DATA(y) = 0.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



*  METHOD onModifyRoot_bs.
*
*  DATA: lt_update_hdr TYPE TABLE FOR UPDATE zr_batch_sheet_hdr.
*  DATA: ls_update_hdr LIKE LINE OF lt_update_hdr.
*
*  READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*    ENTITY ZrBatchSheetHdr
*    ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(lt_hdr).
*
*  LOOP AT lt_hdr INTO DATA(ls_hdr).
*
*    CHECK ls_hdr-Noofbatches > 0.
*
*    DATA(lv_batchsize) =
*
*         ls_hdr-Qtytoproduce / ls_hdr-BatchSize.
*
*    IF lv_batchsize <> ls_hdr-Noofbatches.
*
*      ls_update_hdr = VALUE #(
*        %key      = ls_hdr-%key
*        %is_draft = ls_hdr-%is_draft
*        Noofbatches = lv_batchsize
*        %control-Noofbatches = if_abap_behv=>mk-on
*      ).
*
*      APPEND ls_update_hdr TO lt_update_hdr.
*    ENDIF.
*
*  ENDLOOP.
*
*  IF lt_update_hdr IS NOT INITIAL.
*    MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
*      ENTITY ZrBatchSheetHdr
*      UPDATE FROM lt_update_hdr
*      REPORTED DATA(lt_reported_rt)
*        FAILED   DATA(lt_failed_rt)
*        MAPPED   DATA(lt_mapped_rt).
*        DATA(yu) = 0.
*  ENDIF.
*
*
*  ENDMETHOD.




  METHOD reset.

    READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_resbatchsheet).


    MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
      UPDATE FIELDS ( BatchStatus )
      WITH VALUE #(
        FOR ls_hdr IN lt_resbatchsheet
        WHERE (  BatchStatus = 'P' )
        (
          %tky        = ls_hdr-%tky
          BatchStatus = 'H'
        )
      )
      MAPPED   DATA(lt_mapped)
      FAILED   DATA(lt_failed)
      REPORTED DATA(lt_reported).

  ENDMETHOD.


ENDCLASS.













*        LOOP AT result INTO DATA(ls_res) WHERE BatchSplitType = '' AND MatlCompIsMarkedForDeletion <> 'X'.
*
*
*
*          READ TABLE lt_batch_resv WITH TABLE KEY table_line = ls_res-ReservationItem TRANSPORTING NO FIELDS.
*
*
*          IF sy-subrc <> 0.
*            "Not found in batch sheet AND not protected material → delete
*            MODIFY ENTITY FORWARDING PRIVILEGED i_processordercomponenttp
*              EXECUTE delete
*              FROM VALUE #(
*                ( %key-Reservation           = ls_res-Reservation
*                  %key-ReservationItem       = ls_res-ReservationItem
*                  %key-ReservationRecordType = ls_res-ReservationRecordType )
*              )
*              FAILED   DATA(failed_po1)
*              REPORTED DATA(reported_po1).
*
*            IF failed_po1 IS NOT INITIAL OR reported_po1 IS NOT INITIAL.
*              zbp_r_batch_sheet_hdr=>isdelete = abap_true.
*            ENDIF.
*
*          ENDIF.
*
*        ENDLOOP.
