CLASS zbp_r_batch_sheet_hdr DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zr_batch_sheet_hdr .

  PUBLIC SECTION.


    CLASS-DATA isdelete TYPE abap_bool.
    TYPES ty_msg_ref TYPE REF TO if_abap_behv_message.
    TYPES ty_msg_tab TYPE STANDARD TABLE OF ty_msg_ref WITH EMPTY KEY.
    CLASS-DATA:  lt_messages TYPE ty_msg_tab.
    CLASS-DATA gv_root_marked TYPE abap_bool.

    CLASS-DATA: lt_prtselect    TYPE TABLE FOR ACTION IMPORT zr_batch_sheet_hdr\\item~prtselect.
    CLASS-DATA: lt_prtunselect    TYPE TABLE FOR ACTION IMPORT zr_batch_sheet_hdr\\item~prtunselect.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZBP_R_BATCH_SHEET_HDR IMPLEMENTATION.
ENDCLASS.
