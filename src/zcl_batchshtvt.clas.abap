CLASS zcl_batchshtvt DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_sadl_exit .
    INTERFACES if_sadl_exit_calc_element_read .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BATCHSHTVT IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~calculate.
   DATA lt_original_data TYPE STANDARD TABLE OF zc_batch_sheet_hdr WITH DEFAULT KEY.
    TYPES: tt_type_range TYPE RANGE OF string.

    DATA lr_exclude TYPE tt_type_range.

    lr_exclude = VALUE #(
        ( sign = 'I' option = 'EQ' low = |01| )
        ( sign = 'I' option = 'EQ' low = |02| )
    ).


    lt_original_data = CORRESPONDING #( it_original_data ).

    LOOP AT lt_original_data ASSIGNING FIELD-SYMBOL(<fs_original_data>).
         DATA: lv_totstdqty TYPE p DECIMALS 3,
         lv_totbatchsize TYPE p DECIMALS 3,
         lv_totbatchsz TYPE p DECIMALS 3.

    CLEAR: lv_totstdqty,lv_totbatchsize,lv_totbatchsz.

    SELECT * FROM zbatchsht_item_d
      WHERE
      productionorder = @<fs_original_data>-Productionorder INTO TABLE @DATA(lt_draft).
      SELECT * FROM zbatchsheet_item
      WHERE
      Productionorder = @<fs_original_data>-Productionorder
      INTO TABLE @DATA(lt_saved).

      IF lt_draft IS NOT INITIAL.
        LOOP AT lt_draft INTO DATA(ls_draft)  WHERE Type NOT IN lr_exclude.
          lv_totstdqty = lv_totstdqty + ls_draft-stdqty.
            lv_totbatchsize = lv_totbatchsize + ls_draft-totbatchsize.
            lv_totbatchsz = lv_totbatchsz + ls_draft-batchsize.
        ENDLOOP.
      ELSEIF lt_saved IS NOT INITIAL.
        LOOP AT lt_saved INTO DATA(ls_saved)  WHERE Type NOT IN lr_exclude.
 lv_totstdqty = lv_totstdqty + ls_saved-stdqty.
   lv_totbatchsize = lv_totbatchsize + ls_saved-totbatchsize.
            lv_totbatchsz = lv_totbatchsz + ls_saved-batchsize.
        ENDLOOP.
      ENDIF.
 <fs_original_data>-totalstdqty = lv_totstdqty.
<fs_original_data>-totalbatchsize = lv_totbatchsize.
<fs_original_data>-batchsz = lv_totbatchsz.
    ENDLOOP.
     ct_calculated_data = CORRESPONDING #(  lt_original_data ).
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
  ENDMETHOD.
ENDCLASS.
