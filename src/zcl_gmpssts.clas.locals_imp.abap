CLASS lcl_abap_behv_event_handler DEFINITION INHERITING FROM cl_abap_behavior_event_handler.

  PRIVATE SECTION.

    METHODS consume_created FOR ENTITY EVENT created_instances FOR MaterialDocument~Created.
*    METHODS consume_modified FOR ENTITY EVENT modified_instances FOR MaterialDocument~Changed.

ENDCLASS.
CLASS lcl_abap_behv_event_handler IMPLEMENTATION.

  METHOD consume_created.
    IF created_instances IS NOT INITIAL.
    "Material Document Create Instance
        LOOP AT created_instances INTO DATA(lwa_modified_instance).
        IF lwa_modified_instance-InventoryTransactionType = 'WA'.
        "Query Material Document Item - Get the Process order
        SELECT SINGLE FROM I_MaterialDocumentItemTP FIELDS ManufacturingOrder
         WHERE MaterialDocument = @lwa_modified_instance-MaterialDocument AND GoodsMovementType = '261'
INTO @DATA(lv_materialdoc).
IF lv_materialdoc IS NOT INITIAL.
     DATA(lt_po) = lv_materialdoc.
         SELECT SINGLE FROM I_ManufacturingOrderStatus FIELDS StatusCode WHERE ManufacturingOrder = @lt_po
         AND StatusCode = 'I0321' AND StatusIsActive = 'X'    "Status should be active only (Reverse scenario)
           INTO @DATA(lv_sts).

           IF lv_sts IS NOT INITIAL.

    MODIFY ENTITIES OF zr_batch_sheet_hdr
                      ENTITY ZrBatchSheetHdr

                    UPDATE FIELDS ( BatchStatus )
                     WITH VALUE
               #( (

             Productionorder = lt_po

          BatchStatus = 'G'

               ) )
                MAPPED DATA(lt_mapped)
                      FAILED DATA(lt_failed)
                        REPORTED DATA(lt_reported).
           ENDIF.
            data(y) = 0.
            ENDIF.
            ENDIF.
        ENDLOOP.
    ENDIF.
  ENDMETHOD.
*  METHOD consume_modified.
*   IF modified_instances IS NOT INITIAL.
*
*      LOOP AT modified_instances INTO DATA(lwa_modified_instance).
*        DATA(lt_po) = lwa_modified_instance-ProcessOrder.
* SELECT SINGLE FROM I_ManufacturingOrderStatus FIELDS StatusCode WHERE ManufacturingOrder = @lt_po
* AND StatusCode = 'I0321'
*           INTO @DATA(lv_sts).
*           IF lv_sts IS NOT INITIAL.
*  MODIFY ENTITIES OF zr_batch_sheet_hdr
*                      ENTITY ZrBatchSheetHdr
*
*                    UPDATE FIELDS ( BatchStatus )
*                     WITH VALUE
*               #( (
*
*             Productionorder = lt_po
*
*          BatchStatus = 'G'
*
*               ) )
*                MAPPED DATA(lt_mapped)
*                      FAILED DATA(lt_failed)
*                        REPORTED DATA(lt_reported).
*           ENDIF.
*       DATA(x) = 0.
*        ENDLOOP.
*        ENDIF.
*  ENDMETHOD.
  ENDCLASS.
