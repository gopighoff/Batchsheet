CLASS lcl_abap_behv_event_handler DEFINITION INHERITING FROM cl_abap_behavior_event_handler.

  PRIVATE SECTION.

   METHODS consume_modified FOR ENTITY EVENT modified_instances FOR ProcessOrder~Changed.

ENDCLASS.
CLASS lcl_abap_behv_event_handler IMPLEMENTATION.

   METHOD consume_modified.
   IF modified_instances IS NOT INITIAL.

      LOOP AT modified_instances INTO DATA(lwa_modified_instance).
        DATA(lt_po) = lwa_modified_instance-ProcessOrder.
        SELECT SINGLE FROM I_ManufacturingOrderStatus FIELDS StatusCode WHERE ManufacturingOrder = @lt_po
 AND StatusCode = 'I0045' AND StatusIsActive = 'X'     "Status should be active only (Reverse scenario)
           INTO @DATA(lv_sts).
 SELECT SINGLE FROM zbatch_sheet_hdr FIELDS productionorder WHERE productionorder = @lt_po

           INTO @DATA(lv_batchsheet).
           IF lv_sts IS NOT INITIAL AND lv_batchsheet IS NOT INITIAL.
  MODIFY ENTITIES OF zr_batch_sheet_hdr
                      ENTITY ZrBatchSheetHdr

                    UPDATE FIELDS ( BatchStatus )
                     WITH VALUE
               #( (

             %key-Productionorder = lt_po

          BatchStatus = 'C'

               ) )
                MAPPED DATA(lt_mapped)
                      FAILED DATA(lt_failed)
                        REPORTED DATA(lt_reported).
           ENDIF.
     DATA(x) = 0.
        ENDLOOP.
        ENDIF.
  ENDMETHOD.
  ENDCLASS.
