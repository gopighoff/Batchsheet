CLASS lhe_batchshteventRel DEFINITION INHERITING FROM cl_abap_behavior_event_handler.
  PRIVATE SECTION.

    METHODS Sync_PORelease_Method FOR ENTITY EVENT
       Sync_release FOR zrbatchsheethdr~Sync_release.

ENDCLASS.

CLASS lhe_batchshteventRel IMPLEMENTATION.

METHOD Sync_PORelease_Method.
 LOOP AT Sync_release INTO DATA(ls_event).

"Root Table
     READ ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
      ENTITY ZrBatchSheetHdr
     ALL FIELDS WITH VALUE #( (  %key-Productionorder = ls_event-processorder ) )
      RESULT DATA(lt_zr_batchsheet).
       LOOP AT lt_zr_batchsheet INTO DATA(ls_batchsheet).
    IF ls_batchsheet-BatchStatus = 'P'.
***************************************************************************************************************************

   MODIFY ENTITY i_processordertp
             EXECUTE release
             FROM VALUE #( ( %key-processorder                = ls_batchsheet-Productionorder
                             %param-OrdRelIsPmtdDsptMisgParts = abap_true      ) )
             RESULT  DATA(result_rel)
             FAILED   DATA(failed_rel)
             REPORTED DATA(reported_rel).
            IF result_rel IS NOT INITIAL.

********************************* Update batch Status Released ********************************************************************
  DATA: lv_username TYPE string.

    TRY.
        lv_username = cl_abap_context_info=>get_user_formatted_name( ).
      CATCH cx_abap_context_info_error.

        RETURN.
    ENDTRY.
              MODIFY ENTITIES OF zr_batch_sheet_hdr IN LOCAL MODE
                       ENTITY ZrBatchSheetHdr
                UPDATE FIELDS ( BatchStatus ReleasedBy )
                   WITH VALUE #(
                     (
                       %tky       = ls_batchsheet-%tky
                       BatchStatus = 'R'
                        ReleasedBy = lv_username
                     )
                   )
                     MAPPED FINAL(mapped_up)
                   FAILED   FINAL(failed_up)
                   REPORTED FINAL(reported_up).



            ENDIF.

    ENDIF.
    ENDLOOP.
      ENDLOOP.
ENDMETHOD.
ENDCLASS.
