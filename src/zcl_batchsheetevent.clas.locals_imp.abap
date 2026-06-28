CLASS lhe_batchshtevent DEFINITION INHERITING FROM cl_abap_behavior_event_handler.
  PRIVATE SECTION.

    METHODS Sync_PO_Method FOR ENTITY EVENT
       Sync_component FOR zrbatchsheethdr~Sync_component.

ENDCLASS.


CLASS lhe_batchshtevent IMPLEMENTATION.

METHOD Sync_PO_Method.



  LOOP AT sync_component INTO DATA(ls_event).

DATA(x) = 0.
"Root Table
     READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
     ALL FIELDS WITH VALUE #( (  %key-Productionorder = ls_event-processorder ) )
      RESULT DATA(lt_zr_batchsheet).

  LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).
    IF ls_batchsheet-BatchStatus = 'U'.
    "Read the Bill of Operation
    SELECT SINGLE FROM i_processorderoperationtp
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
   ALL FIELDS WITH VALUE #( (   %key-Productionorder = ls_batchsheet-Productionorder ) )
    RESULT DATA(result_items).
    IF result_items IS NOT INITIAL.



      "Loop Component Item
      LOOP AT result_items INTO DATA(ls_item).

************************************************  Update  "Normal line Only *******************************************************************
        IF ls_item-Type = ''.
          "Store the Batch Sheet Item Details
        IF ls_batchsheet-BatchStatus <> 'R'.

          " Fetch reservation + item
          SELECT FROM i_reservationdocumenttp AS r
             INNER JOIN I_ReservationDocumentItemtp AS ri
                ON r~Reservation = ri~Reservation
             FIELDS r~Reservation, ri~ReservationItem, ri~Product, ri~Batch, ri~ResvnItmRequiredQtyInBaseUnit
             WHERE r~OrderID = @ls_item-Productionorder "AND ri~Product = @ls_item-Itemcode
             AND ri~ReservationItem = @ls_item-ReserveItmno
             INTO TABLE @DATA(lt_resv).
          "Normal Line - Create
          IF lt_resv IS NOT INITIAL.



            "Normal Line - Update            " Take the first record only

            CLEAR ls_update_bt.

            ls_update_bt = VALUE #(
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
            ).

            IF ls_item-Batch IS NOT INITIAL.
              ls_update_bt-%data-Batch = ls_item-Batch.
              APPEND ls_update_bt TO lt_update_with_batch.
            ELSE.
              APPEND ls_update_bt TO lt_update_without_batch.
            ENDIF.

          ENDIF.
          ENDIF.
          ENDIF.
          ENDLOOP.

          ENDIF.
********************************* Carrier Qty and Batch number ***************************************************************
    DATA: batchno TYPE charg_d.
    batchno = ls_batchsheet-Carrierbatchno.
    "Read the Carry over is already available or not
    SELECT SINGLE FROM I_ProcessOrderComponentTP FIELDS ReservationItem,RequiredQuantity,Batch,Reservation,ReservationRecordType
    WHERE Material = @ls_batchsheet-Epgrade AND ProcessOrder = @ls_batchsheet-Productionorder INTO @DATA(ls_carryover).
    IF ls_batchsheet-Carrierqty IS NOT INITIAL AND  ls_batchsheet-BatchStatus <> 'R' .

      "Create new Carry Over Batch details
      IF ls_carryover IS NOT INITIAL.
             "Update the existing carry over batch
        IF ls_batchsheet-Carrierbatchno IS NOT INITIAL.
          APPEND VALUE #(
             %key-Reservation           = ls_carryover-Reservation
             %key-ReservationItem       = ls_carryover-ReservationItem
             %key-ReservationRecordType = ''

             %data-Material             = ls_batchsheet-Epgrade
             %data-RequiredQuantity     = ls_batchsheet-Carrierqty
             %data-Batch = ls_batchsheet-Carrierbatchno
            %data-StorageLocation = 'EP01'
          ) TO lt_update_with_batch.
        ELSE.
          APPEND VALUE #(
            %key-Reservation           = ls_carryover-Reservation
            %key-ReservationItem       = ls_carryover-ReservationItem
            %key-ReservationRecordType = ''

            %data-Material             = ls_batchsheet-Epgrade
            %data-RequiredQuantity     = ls_batchsheet-Carrierqty
             %data-StorageLocation = 'EP01'
         ) TO lt_update_without_batch.
        ENDIF.
      ENDIF.
    ENDIF.
   IF lt_update_with_batch IS NOT INITIAL.
      MODIFY ENTITY i_processordercomponenttp

        UPDATE FIELDS ( Material RequiredQuantity Batch StorageLocation )
        WITH lt_update_with_batch
        MAPPED   DATA(mapped_upd)
        FAILED   DATA(failed_upd)
        REPORTED DATA(reported_upd).
    ENDIF.

    IF lt_update_without_batch IS NOT INITIAL.
      MODIFY ENTITY i_processordercomponenttp
        UPDATE FIELDS ( Material RequiredQuantity StorageLocation )
        WITH lt_update_without_batch
        MAPPED   mapped_upd
        FAILED   failed_upd
        REPORTED reported_upd.
    ENDIF.
 MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                       ENTITY ZrBatchSheetHdr
                UPDATE FIELDS ( BatchStatus )
                   WITH VALUE #(
                     (
                       %tky       = ls_batchsheet-%tky
                       BatchStatus = 'P'

                     )
                   )
                     MAPPED FINAL(mapped_up)
                   FAILED   FINAL(failed_up)
                   REPORTED FINAL(reported_up).



           ENDIF.
      ENDLOOP.

      ENDLOOP.
  ENDMETHOD.

ENDCLASS.
