CLASS lhc_ZD_SALESORDERITEMDETAILS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zd_salesorderitemdetails RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zd_salesorderitemdetails RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zd_salesorderitemdetails.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zd_salesorderitemdetails.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zd_salesorderitemdetails.

    METHODS read FOR READ
      IMPORTING keys FOR READ zd_salesorderitemdetails RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zd_salesorderitemdetails.
    METHODS updatesalesorderitem FOR MODIFY
      IMPORTING keys FOR ACTION zd_salesorderitemdetails~updatesalesorderitem.
    METHODS updatermcheck FOR MODIFY
      IMPORTING keys FOR ACTION zd_salesorderitemdetails~updatermcheck.
    METHODS updatenonprodrelcheck FOR MODIFY
      IMPORTING keys FOR ACTION zd_salesorderitemdetails~updatenonprodrelcheck.

ENDCLASS.

CLASS lhc_ZD_SALESORDERITEMDETAILS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD create.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD UpdateSalesOrderItem.
    LOOP AT keys INTO DATA(SoItem).
      IF SoItem IS NOT INITIAL.
        MODIFY ENTITIES OF I_SalesOrderTP FORWARDING PRIVILEGED
          ENTITY SalesOrderItem
            UPDATE FIELDS ( YY1_HoldReason_SDI )
            WITH VALUE #(
              ( %key-SalesOrder     = SoItem-SalesOrder
                %key-SalesOrderItem = SoItem-SalesOrderItem
                YY1_HoldReason_SDI  = SoItem-%param-HoldReason
                ) )
          REPORTED DATA(lt_reported)
          FAILED   DATA(lt_failed).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD UpdateRMCheck.
    LOOP AT keys INTO DATA(SoItem).
      IF SoItem IS NOT INITIAL.
        MODIFY ENTITIES OF I_SalesOrderTP FORWARDING PRIVILEGED
          ENTITY SalesOrderItem
            UPDATE FIELDS ( SalesDocumentRjcnReason )
            WITH VALUE #(
              ( %key-SalesOrder     = SoItem-SalesOrder
                %key-SalesOrderItem = SoItem-SalesOrderItem
                SalesDocumentRjcnReason = ''
                ) )
          REPORTED DATA(lt_reported)
          FAILED   DATA(lt_failed).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD UpdateNonProdRelCheck.
    DATA: lt_update TYPE TABLE FOR UPDATE I_SalesOrderItemTP.

    READ ENTITIES OF I_SalesOrderTP FORWARDING PRIVILEGED
      ENTITY SalesOrderItem
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    DATA: "count TYPE i VALUE 0,
    lv_error_text TYPE string.

    LOOP AT lt_items INTO DATA(ls_groupinfo).
      SELECT FROM zr_salesorder FIELDS Status WHERE Smpno = @ls_groupinfo-SalesOrder AND Soitmid = @ls_groupinfo-SalesOrderItem AND Status = '02' INTO TABLE @DATA(SalesInfo).
      IF SalesInfo IS NOT INITIAL.
       " count = count + 1.

        lv_error_text = |SO { ls_groupinfo-SalesOrder } Item { ls_groupinfo-SalesOrderItem ALPHA = OUT } already confirmed|.

    APPEND VALUE #(
      %msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text = lv_error_text )
    ) TO reported-zd_salesorderitemdetails.


      ENDIF.
    ENDLOOP.

    IF lv_error_text IS INITIAL.
      DATA(x) = keys[ 1 ]-%param-NonProductiveRelevant.

      LOOP AT lt_items INTO DATA(ls_item)
           GROUP BY ( SalesOrder = ls_item-SalesOrder ) INTO DATA(ls_group).

        CLEAR lt_update.

        lt_update = VALUE #(
            FOR ls_item2 IN GROUP ls_group
            (
              %key-SalesOrder     = ls_item2-SalesOrder
              %key-SalesOrderItem = ls_item2-SalesOrderItem
              YY1_NonProductionRelev_SDI = x
              %control-YY1_NonProductionRelev_SDI = if_abap_behv=>mk-on
            )
        ).

        MODIFY ENTITIES OF I_SalesOrderTP
          FORWARDING PRIVILEGED
          ENTITY SalesOrderItem
          UPDATE FIELDS ( YY1_NonProductionRelev_SDI )
          WITH lt_update
          REPORTED DATA(lt_reported)
          FAILED   DATA(lt_failed).

      ENDLOOP.
*    ELSE.
*      APPEND VALUE #(
*%msg = new_message_with_text(
*severity = if_abap_behv_message=>severity-error
*text = 'Batch sheet already confirmed for SO Item.' )
*) TO reported-zd_salesorderitemdetails.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZD_SALESORDERITEMDETAILS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZD_SALESORDERITEMDETAILS IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
