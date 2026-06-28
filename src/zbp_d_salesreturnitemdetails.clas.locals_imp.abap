CLASS lhc_ZD_SALESRETURNITEMDETAILS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zd_salesreturnitemdetails RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zd_salesreturnitemdetails RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ zd_salesreturnitemdetails RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zd_salesreturnitemdetails.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE zd_salesreturnitemdetails.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE zd_salesreturnitemdetails.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE zd_salesreturnitemdetails.

ENDCLASS.

CLASS lhc_ZD_SALESRETURNITEMDETAILS IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD create.
  ENDMETHOD.

  METHOD update.
  ENDMETHOD.

  METHOD delete.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZD_SALESRETURNITEMDETAILS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZD_SALESRETURNITEMDETAILS IMPLEMENTATION.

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
