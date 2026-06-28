CLASS ztest_class_form DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZTEST_CLASS_FORM IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*  DATA: lv_xml TYPE string.
*
***--------------------------------------------------
*** Input parameters batch sheet and process parameter
***--------------------------------------------------
***000001000033
**
*  DATA(lv_productionorder) = '000000100302'.
*
**process parameter input
*  DATA(lv_machine) = 'AM-01'.
*  DATA(lv_epgrade) = 'EP-61890'.
*
**--------------------------------------------------
** 1. BATCH SHEET DATA
**--------------------------------------------------
*
** Header table
*  SELECT * FROM zc_batch_sheet_hdr WHERE productionorder = @lv_productionorder
*    INTO @DATA(ls_hdr).
*  ENDSELECT.
*
*  SELECT * FROM zbtch_shet_hdr_d WHERE productionorder = @lv_productionorder
*    INTO @DATA(ls_header_draft).
*  ENDSELECT.
*
** Sales order table
*  SELECT * FROM zc_salesorder WHERE productionorder = @lv_productionorder
*  AND Status = '02'
*   ORDER BY Smpno
*   INTO TABLE @DATA(lt_so).
*
*  SELECT * FROM zsalesorder_db_d WHERE productionorder = @lv_productionorder
*    INTO TABLE @DATA(lt_so_draft).
*
** Item table
*  SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder
*    ORDER BY ItemNoInt
*    INTO TABLE @DATA(lt_item).
*
*  SELECT * FROM zbatchsht_item_d WHERE productionorder = @lv_productionorder
*    INTO TABLE @DATA(lt_item_draft).
*
** Order date
*  SELECT FROM zr_batch_sheet_hdr
*    WITH PRIVILEGED ACCESS
*    FIELDS Orderdate
*    WHERE Productionorder = @ls_hdr-productionorder
*    INTO @DATA(lv_OrderDate).
*  ENDSELECT.
*
*  DATA(lv_orderdate_fmt) = |{ lv_orderdate+6(2) }-{ lv_orderdate+4(2) }-{ lv_orderdate(4) }|.
*
** Bag Type
*  SELECT FROM I_Product
*    WITH PRIVILEGED ACCESS
*    FIELDS ProductionOrInspectionMemoTxt
*    WHERE Product = @ls_hdr-epgrade
*    INTO @DATA(lv_BagType).
*  ENDSELECT.
*
** Current date and time
*  DATA(lv_date1) = cl_abap_context_info=>get_system_date(  ).
*  DATA(lv_time1) = cl_abap_context_info=>get_system_time(  ).
*  DATA(lv_date_fmt1) = |{ lv_date1+6(2) }-{ lv_date1+4(2) }-{ lv_date1(4) }|.
*  DATA(lv_time_fmt1) = |{ lv_time1(2) }:{ lv_time1+2(2) }:{ lv_time1+4(2) }|.
*
** Remove leading zeros
*  DATA lv_orderno_n TYPE string.
*  lv_orderno_n = |{ ls_hdr-productionorder ALPHA = OUT }|.
*  CONDENSE lv_orderno_n NO-GAPS.
*
*  DATA lv_NoOfBatch TYPE string.
*  lv_noofbatch = |{ ls_hdr-Noofbatches ALPHA = OUT }|.
*  CONDENSE lv_NoOfBatch NO-GAPS.
*
*  DATA lv_CoBatchNo TYPE string.
*  lv_CoBatchNo = |{ ls_hdr-Carrierbatchno ALPHA = OUT }|.
*  CONDENSE lv_CoBatchNo NO-GAPS.
*
*  DATA lv_Comments TYPE string.
*lv_Comments =  ls_hdr-comments .
*  CONDENSE lv_Comments NO-GAPS.
*
* out->write( |lv_Comments: { lv_Comments }| ).
*  out->write( |ls_hdr-comments : { ls_hdr-comments }| ).
*
*"--------------------------------------------------
*" Items Section (Normal items first, then C/O items)
*"--------------------------------------------------
*
*DATA lv_last_itemno TYPE i VALUE 0.
*
*"--------------------------------------------------
*" 1. Get last item number from normal items
*"--------------------------------------------------
*LOOP AT lt_item INTO DATA(ls_item_tmp).
*  IF ls_item_tmp-itemno > lv_last_itemno.
*    lv_last_itemno = ls_item_tmp-itemno.
*  ENDIF.
*ENDLOOP.
*
**"--------------------------------------------------
**"  Read C/O components
**"--------------------------------------------------
*SELECT
*    Material,
*    RequiredQuantity,
*    Batch,
*    StorageLocation
*  FROM I_ProcessOrderComponentTP
*  WITH PRIVILEGED ACCESS
*  WHERE ProcessOrder = @lv_productionorder
*  ORDER BY Material
*  INTO TABLE @DATA(lt_component).
*
**--------------------------------------------------
** 2. PROCESS ORDER DATA
**--------------------------------------------------
*
** Process Order Header
*  SELECT * FROM zc_processpara_hdr
*    WHERE machine = @lv_machine
*      AND epgrade = @lv_epgrade
*    INTO @DATA(ls_hdr_po).
*    ENDSELECT.
*
*  IF sy-subrc <> 0.
*    out->write( 'Process Order Header data not found' ).
*    RETURN.
*  ENDIF.
*
** Processing Temperature – Production
*  SELECT *
*    FROM zc_processtemp_itm
*    WHERE machine = @lv_machine
*      AND epgrade = @lv_epgrade
*    INTO TABLE @DATA(lt_temp).
*
** Standard Process Parameter – Lab
*  SELECT *
*    FROM zc_stdprocesslab
*    WHERE machine = @lv_machine
*      AND epgrade = @lv_epgrade
*    INTO TABLE @DATA(lt_lab).
*
** Current FG Batch
*  SELECT FROM zr_batch_sheet_hdr
*    WITH PRIVILEGED ACCESS
*    FIELDS FGBatchNo, Epgrade, Createdat
*    WHERE Productionorder = @lv_productionorder
*    INTO @DATA(ls_current).
*  ENDSELECT.
*
** Previous FG Batch
*  SELECT FROM zr_batch_sheet_hdr
*    WITH PRIVILEGED ACCESS
*    FIELDS FGBatchNo
*    WHERE Epgrade = @ls_current-Epgrade
*      AND Createdat < @ls_current-Createdat
*    ORDER BY Createdat ASCENDING
*    INTO @DATA(lv_prev_fg_batch).
*  ENDSELECT.
*
**--------------------------------------------------
** 3. BUILD MERGED XML
**--------------------------------------------------
*
*  lv_xml = lv_xml && |<MergeForm>|.
*
**--------------------------------------------------
** 3.1 Batch Sheet Section
**--------------------------------------------------
*  lv_xml = lv_xml && |<BatchSheet>|.
*  lv_xml = lv_xml && |<Header>|.
*
** Batch Sheet Header
*  lv_xml = lv_xml && |<OrderNo>{ lv_orderno_n }</OrderNo>|.
*  lv_xml = lv_xml && |<OrderDate>{ lv_orderdate_fmt }</OrderDate>|.
*  lv_xml = lv_xml && |<BatchNo>{ ls_hdr-fgbatchno }</BatchNo>|.
*  lv_xml = lv_xml && |<Machine>{ ls_hdr-machine }</Machine>|.
*  lv_xml = lv_xml && |<EPGrade>{ ls_hdr-epgrade }</EPGrade>|.
*  lv_xml = lv_xml && |<CMNNo>{ ls_hdr-cmnno }</CMNNo>|.
*  lv_xml = lv_xml && |<Color>{ ls_hdr-color }</Color>|.
*  lv_xml = lv_xml && |<AppTest>{ ls_hdr-AppDesc }</AppTest>|.
*
*  lv_xml = lv_xml && |<OrderQty>{ ls_hdr-orderqty }</OrderQty>|.
*  lv_xml = lv_xml && |<OrderLoss>{ ls_hdr-totalloss }</OrderLoss>|.
*  lv_xml = lv_xml && |<LossPercent>{ ls_hdr-losspercent }</LossPercent>|.
*  lv_xml = lv_xml && |<NoOfBatch>{ lv_noofbatch }</NoOfBatch>|.
*  lv_xml = lv_xml && |<BatchSize>{ ls_hdr-totalbatchsize }</BatchSize>|.
*
*  lv_xml = lv_xml && |<BatchStatus>{ ls_hdr-BatchstsDesc }</BatchStatus>|.
*  lv_xml = lv_xml && |<BagType>{ lv_bagtype }</BagType>|.
*  lv_xml = lv_xml && |<BagWeight>{ ls_hdr-bagweight }</BagWeight>|.
*  lv_xml = lv_xml && |<Comments>{ ls_hdr-Comments }</Comments>|.
*  lv_xml = lv_xml && |<SpecialInstruction>{ ls_hdr-SplInstructDesc }</SpecialInstruction>|.
*  lv_xml = lv_xml && |<CarryOver>{ ls_hdr-carrierqty }</CarryOver>|.
*  lv_xml = lv_xml && |<CarryOverBatchNo>{ lv_CoBatchNo }</CarryOverBatchNo>|.
*
*  lv_xml = lv_xml && |<CurrentDate>{ lv_date_fmt1 }</CurrentDate>|.
*  lv_xml = lv_xml && |<CurrentTime>{ lv_time_fmt1 }</CurrentTime>|.
*
*  lv_xml = lv_xml && |<PreparedBy>{ ls_hdr-PreparedBy }</PreparedBy>|.
*  lv_xml = lv_xml && |<ReleasedBy>{ ls_hdr-ReleasedBy }</ReleasedBy>|.
*
** Sales Orders
*  lv_xml = lv_xml && |<SalesOrders>|.
*  LOOP AT lt_so INTO DATA(ls_so).
*    lv_xml = lv_xml && |<Order>|.
*    lv_xml = lv_xml && |<SMPNo>{ ls_so-Smpno }</SMPNo>|.
*    lv_xml = lv_xml && |<Customer>{ ls_so-customer }</Customer>|.
*    lv_xml = lv_xml && |<Quantity>{ ls_so-orderqty }</Quantity>|.
*    lv_xml = lv_xml && |<LabelAs>{ ls_so-zlabel }</LabelAs>|.
*    lv_xml = lv_xml && |<PrintInstruction>{ ls_so-printinstruct }</PrintInstruction>|.
*    lv_xml = lv_xml && |</Order>|.
*  ENDLOOP.
*  lv_xml = lv_xml && |</SalesOrders>|.
*
** Items
*  lv_xml = lv_xml && |<Items>|.
*  LOOP AT lt_item INTO DATA(ls_item).
*   if  ls_item-itemdesc is not INITIAL.
*    lv_xml = lv_xml && |<Item>|.
*    lv_xml = lv_xml && |<SlNo>{ ls_item-itemno }</SlNo>|.
*    lv_xml = lv_xml && |<ItemName>{ ls_item-itemdesc }</ItemName>|.
*    lv_xml = lv_xml && |<StdQty>{ ls_item-stdqty }</StdQty>|.
*    lv_xml = lv_xml && |<TotalBatch>{ ls_item-totbatchsize }</TotalBatch>|.
*    lv_xml = lv_xml && |<ItemComments>{ ls_item-comments }</ItemComments>|.
*    lv_xml = lv_xml && |</Item>|.
*    ENDIF.
*  ENDLOOP.
*"--------------------------------------------------
*"  C/O ITEMS (Only if exists)
*"--------------------------------------------------
**IF lt_component IS NOT INITIAL.
**
**  LOOP AT lt_component INTO DATA(ls_component).
**
**    lv_last_itemno = lv_last_itemno + 1.
**
**    lv_xml = lv_xml && |<Item>|.
**    lv_xml = lv_xml && |<SlNo>{ lv_last_itemno }</SlNo>|.
**    lv_xml = lv_xml && |<ItemName>{ ls_component-Material }</ItemName>|.
**    lv_xml = lv_xml && |<StdQty></StdQty>|.
**    lv_xml = lv_xml && |<TotalBatch>{ ls_component-RequiredQuantity }</TotalBatch>|.
**    lv_xml = lv_xml && |<Batch>{ ls_component-Batch }</Batch>|.
**    lv_xml = lv_xml && |<ItemComments>{ ls_component-StorageLocation }</ItemComments>|.
**    lv_xml = lv_xml && |</Item>|.
**
**  ENDLOOP.
**
**ENDIF.
*  lv_xml = lv_xml && |</Items>|.
*
*  lv_xml = lv_xml && |</Header>|.
*  lv_xml = lv_xml && |</BatchSheet>|.
*
**--------------------------------------------------
** 3.2 Process Order Section
**--------------------------------------------------
*  lv_xml = lv_xml && |<ProcessOrder>|.
*  lv_xml = lv_xml && |<Header>|.
*
** Process Order Header
*  lv_xml = lv_xml && |<Machine>{ ls_hdr_po-machine }</Machine>|.
*  lv_xml = lv_xml && |<EPGrade>{ ls_hdr_po-epgrade }</EPGrade>|.
*  lv_xml = lv_xml && |<BatchsheetNo>W100005903</BatchsheetNo>|.
*
** Processing Temperature – Production
*  lv_xml = lv_xml && |<ProcessingTemperatureProduction>|.
*  LOOP AT lt_temp INTO DATA(ls_temp).
*    lv_xml = lv_xml && |<ProcessTemp>|.
*    lv_xml = lv_xml && |<Zone1>{ ls_temp-zone1 }</Zone1>|.
*    lv_xml = lv_xml && |<Zone2>{ ls_temp-zone2 }</Zone2>|.
*    lv_xml = lv_xml && |<Zone3>{ ls_temp-zone3 }</Zone3>|.
*    lv_xml = lv_xml && |<Zone4>{ ls_temp-zone4 }</Zone4>|.
*    lv_xml = lv_xml && |<Zone5>{ ls_temp-zone5 }</Zone5>|.
*    lv_xml = lv_xml && |<Zone6>{ ls_temp-zone6 }</Zone6>|.
*    lv_xml = lv_xml && |<Zone7>{ ls_temp-zone7 }</Zone7>|.
*    lv_xml = lv_xml && |<Zone8>{ ls_temp-zone8 }</Zone8>|.
*    lv_xml = lv_xml && |<Zone9>{ ls_temp-zone9 }</Zone9>|.
*    lv_xml = lv_xml && |<Zone10>{ ls_temp-zone10 }</Zone10>|.
*    lv_xml = lv_xml && |<DH>{ ls_temp-dh }</DH>|.
*    lv_xml = lv_xml && |<DIE>{ ls_temp-die }</DIE>|.
*    lv_xml = lv_xml && |<ExtruderRPM>{ ls_temp-extruderrfm }</ExtruderRPM>|.
*    lv_xml = lv_xml && |<ExtruderAmpere>{ ls_temp-extruderamp }</ExtruderAmpere>|.
*    lv_xml = lv_xml && |<MaximumAmpere>{ ls_temp-maxampere }</MaximumAmpere>|.
*    lv_xml = lv_xml && |<ExtruderTorque>{ ls_temp-extrudertor }</ExtruderTorque>|.
*    lv_xml = lv_xml && |<TorqueMax>{ ls_temp-tormaximum }</TorqueMax>|.
*    lv_xml = lv_xml && |<FeederRPM>{ ls_temp-feeder }</FeederRPM>|.
*    lv_xml = lv_xml && |<NoOfDieHoles>{ ls_temp-noofdie }</NoOfDieHoles>|.
*    lv_xml = lv_xml && |<DieHolesOpen>{ ls_temp-dieopen }</DieHolesOpen>|.
*    lv_xml = lv_xml && |<StdOutput>{ ls_temp-stdoutput }</StdOutput>|.
*    lv_xml = lv_xml && |<MeshSize>{ ls_temp-mesh }</MeshSize>|.
*    lv_xml = lv_xml && |<PelletizerMake>{ ls_temp-pelletmake }</PelletizerMake>|.
*    lv_xml = lv_xml && |<PelletizerRPM>{ ls_temp-pelletrpm }</PelletizerRPM>|.
*    lv_xml = lv_xml && |<MixerBatchSize>{ ls_temp-mixbatch }</MixerBatchSize>|.
*    lv_xml = lv_xml && |<MixingTimeSlow>{ ls_temp-timeslow }</MixingTimeSlow>|.
*    lv_xml = lv_xml && |<MixingTimeMedium>{ ls_temp-timemedium }</MixingTimeMedium>|.
*    lv_xml = lv_xml && |<MixingTimeFast>{ ls_temp-timefast }</MixingTimeFast>|.
*    lv_xml = lv_xml && |<MixingTemperature>{ ls_temp-mixtemp }</MixingTemperature>|.
*    lv_xml = lv_xml && |<MixingAmpere>{ ls_temp-mixampere }</MixingAmpere>|.
*    lv_xml = lv_xml && |<Comments>{ ls_temp-comments }</Comments>|.
*    lv_xml = lv_xml && |</ProcessTemp>|.
*  ENDLOOP.
*  lv_xml = lv_xml && |</ProcessingTemperatureProduction>|.
*
** Standard Process Parameter – Lab
*  lv_xml = lv_xml && |<StandardProcessParameterLab>|.
*  LOOP AT lt_lab INTO DATA(ls_lab).
*
*  IF ls_lab-inspplancharc  CP 'MFI*'.
*    lv_xml = lv_xml && |<MFI>|.
*      lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|.
*      lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|.
*      lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|.
*    lv_xml = lv_xml && |</MFI>|.
*
*  ELSEIF ls_lab-inspplancharc  CP 'PPG*'.
*    lv_xml = lv_xml && |<PPG>|.
*      lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|.
*      lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|.
*      lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|.
*    lv_xml = lv_xml && |</PPG>|.
*
*  ELSEIF ls_lab-inspplancharc CP 'ASH*'.
*    lv_xml = lv_xml && |<ASH>|.
*      lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|.
*      lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|.
*      lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|.
*    lv_xml = lv_xml && |</ASH>|.
*
*  ELSEIF ls_lab-inspplancharc CP 'SG*'.
*    lv_xml = lv_xml && |<SPGRV>|.
*      lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue }</Standard>|.
*      lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|.
*      lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|.
*    lv_xml = lv_xml && |</SPGRV>|.
*
*  ELSEIF ls_lab-inspplancharc CP 'Pellet*'.
*    lv_xml = lv_xml && |<PelletShape>|.
*      lv_xml = lv_xml && |<Standard>{ ls_lab-targetvalue   }</Standard>|.
*      lv_xml = lv_xml && |<Percentage>{ ls_lab-percent }</Percentage>|.
*      lv_xml = lv_xml && |<Tolerance>{ ls_lab-tolerance }</Tolerance>|.
*    lv_xml = lv_xml && |</PelletShape>|.
*
*   ENDIF.
*  ENDLOOP.
*  lv_xml = lv_xml && |</StandardProcessParameterLab>|.
*
** Previous Batch
*  lv_xml = lv_xml && |<PreviousBatch>|.
*  lv_xml = lv_xml && |<BatchsheetNo>W100005902</BatchsheetNo>|.
*  lv_xml = lv_xml && |<MFI>4.21</MFI>|.
*  lv_xml = lv_xml && |<PPG>60</PPG>|.
*  lv_xml = lv_xml && |<ASH>7</ASH>|.
*  lv_xml = lv_xml && |<SPGRV>0.86</SPGRV>|.
*  lv_xml = lv_xml && |<PelletShape>-</PelletShape>|.
*  lv_xml = lv_xml && |</PreviousBatch>|.
*
*  lv_xml = lv_xml && |</Header>|.
*  lv_xml = lv_xml && |</ProcessOrder>|.
*
**--------------------------------------------------
** 4. CLOSE MERGE FORM ROOT
**--------------------------------------------------
*  lv_xml = lv_xml && |</MergeForm>|.
*
**--------------------------------------------------
** 5. OUTPUT XML
**--------------------------------------------------
*out->write( lv_xml ).


*=============================================PickList======================================
*        DATA: lv_xml TYPE string.
**          DATA(lv_productionorder) = '000000100157'.
**         DATA(lv_productionorder) = '000000100302'.
*DATA(lv_productionorder) = '000000100402'.
*
**        DATA lt_batch type zc_mfgordercomponent.
*
*
** Header table
*        SELECT * FROM zc_batch_sheet_hdr WHERE productionorder = @lv_productionorder INTO  @DATA(ls_hdr).ENDSELECT.
*        SELECT * FROM zbtch_shet_hdr_d WHERE productionorder = @lv_productionorder INTO @DATA(ls_header_draft).ENDSELECT.
*
**  sales order table
*            SELECT * FROM zc_salesorder WHERE productionorder = @lv_productionorder
*             order by Smpno
*            INTO TABLE @DATA(lt_so).
*
*            SELECT * FROM zsalesorder_db_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_so_draft).
*
** Item table
*
*            SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder
*            ORDER BY itemno
*              INTO TABLE @DATA(lt_item).
*            SELECT * FROM zbatchsht_item_d WHERE productionorder = @lv_productionorder INTO TABLE @DATA(lt_item_draft).
**
**sub node data
**DATA(lv_productionorder1) = '000000100160'.
**DATA(lv_ItemCode) = 'RM001'.
**SELECT FROM ZC_BATCHSHEET_ITEM
**     WITH PRIVILEGED ACCESS
**       FIELDS Batch_c, RequiredQuantity
**WHERE Productionorder = @lv_productionorder1
**       AND Itemcode = @lv_ItemCode
**   INTO TABLE @DATA(lt_batch).
**
**out->write( lt_batch ).
*
*SELECT
*    Material,
*    RequiredQuantity,
*    Batch,
*    StorageLocation
*  FROM I_ProcessOrderComponentTP
*  WITH PRIVILEGED ACCESS
*  WHERE ProcessOrder = @lv_productionorder
*  ORDER BY Material
*  INTO TABLE @DATA(lt_component).
**
**=======================Sub node=========================================
**
**=============================================================
*
*
**                order date:
*                 SELECT FROM zr_batch_sheet_hdr
*                    WITH PRIVILEGED ACCESS
*                    FIELDS Orderdate
*                     WHERE Productionorder = @ls_hdr-productionorder
*                      INTO @DATA(lv_OrderDate).
*                  ENDSELECT.
*
*                 out->write( |lv_OrderDate) : { lv_OrderDate }| ).
*
*                DATA(lv_orderdate_fmt) = |{ lv_orderdate+6(2) }-{ lv_orderdate+4(2) }-{ lv_orderdate(4) }|.
*
*                  out->write( |lv_orderdate_fmt : { lv_orderdate_fmt }| ).
*
*
**                Bag Type:
*                 SELECT FROM I_Product
*                    WITH PRIVILEGED ACCESS
*                    FIELDS ProductionOrInspectionMemoTxt
*                     WHERE Product = @ls_hdr-epgrade
*                      INTO @DATA(lv_BagType).
*                  ENDSELECT.
*                  out->write( |lv_BagType : { lv_BagType }| ).
*
*
*                  DATA(lv_date1) = cl_abap_context_info=>get_system_date(  ).
*                  DATA(lv_time1) = cl_abap_context_info=>get_system_time(  ).
**                  lv_xml = lv_xml && |        <Timestamp>{ lv_date+6(2) }-{ lv_date+4(2) }-{ lv_date(4) } { lv_time(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }</Timestamp>|.
*                  DATA(lv_date_fmt1) = | { lv_date1+6(2) }-{ lv_date1+4(2) }-{ lv_date1(4) }|.
*                  DATA(lv_time_fmt1) = | { lv_time1(2) }:{ lv_time1+2(2) }:{ lv_time1+4(2) }|.
*
*                   out->write( |lv_date1 : { lv_date1 }| ).
*                    out->write( |lv_time1 : { lv_time1 }| ).
*                     out->write( |lv_date_fmt1 : { lv_date_fmt1 }| ).
*                      out->write( |lv_time_fmt1: { lv_time_fmt1 }| ).
*
**  ============********remove leading zeros:********===============
*                   DATA lv_orderno_n TYPE string.
*                    lv_orderno_n = |{ ls_hdr-productionorder ALPHA = OUT }|.
*                    CONDENSE lv_orderno_n NO-GAPS.
**                    this is for remove extra space
*                    out->write( |lv_orderno_n: { lv_orderno_n }| ).
*
*                   DATA lv_NoOfBatch TYPE string.
*                   lv_noofbatch = |{ ls_hdr-Noofbatches ALPHA = OUT }|.
*                   CONDENSE lv_NoOfBatch NO-GAPS.
*                   out->write( |lv_NoOfBatch: { lv_noofbatch }| ).
*
*                   DATA lv_CoBatchNo TYPE string.
*                   lv_CoBatchNo = |{ ls_hdr-Carrierbatchno ALPHA = OUT }|.
*                   CONDENSE lv_CoBatchNo NO-GAPS.
*                   out->write( |lv_CoBatchNo: {  lv_CoBatchNo }| ).
*
*
*
**===========================-============================================
*
***===========================**********xml start**********=====================================================
**=========================== XML START ===========================*
*
*
*
*lv_xml &&= |<BatchSheet>| .
*lv_xml &&= |<Header>| .
*
*lv_xml &&= |<OrderNo>{ lv_orderno_n }</OrderNo>| .
*lv_xml &&= |<OrderDate>{ lv_orderdate_fmt }</OrderDate>| .
*lv_xml &&= |<BatchNo>{ ls_hdr-fgbatchno }</BatchNo>| .
*lv_xml &&= |<Machine>{ ls_hdr-machine }</Machine>| .
*lv_xml &&= |<EPGrade>{ ls_hdr-epgrade }</EPGrade>| .
*lv_xml &&= |<CMNNo>{ ls_hdr-cmnno }</CMNNo>| .
*lv_xml &&= |<Color>{ ls_hdr-color }</Color>| .
*lv_xml &&= |<AppTest>{ ls_hdr-AppDesc }</AppTest>| .
*
*lv_xml &&= |<OrderQty>{ ls_hdr-orderqty }</OrderQty>| .
*lv_xml &&= |<OrderLoss>{ ls_hdr-totalloss }</OrderLoss>| .
*lv_xml &&= |<LossPercent>{ ls_hdr-losspercent }</LossPercent>| .
*lv_xml &&= |<NoOfBatch>{ lv_noofbatch }</NoOfBatch>| .
*lv_xml &&= |<BatchSize>{ ls_hdr-totalbatchsize }</BatchSize>| .
*
*lv_xml &&= |<BatchStatus>{ ls_hdr-batchstatus }</BatchStatus>| .
*lv_xml &&= |<BagType>{ lv_bagtype }</BagType>| .
*lv_xml &&= |<BagWeight>{ ls_hdr-bagweight }</BagWeight>| .
*lv_xml &&= |<Comments>{ ls_hdr-comments }</Comments>| .
*lv_xml &&= |<SpecialInstruction>{ ls_hdr-SplInstructDesc }</SpecialInstruction>| .
*lv_xml &&= |<CarryOver>{ ls_hdr-carrierqty }</CarryOver>| .
*lv_xml &&= |<CarryOverBatchNo>{ lv_CoBatchNo }</CarryOverBatchNo>| .
*
*lv_xml &&= |<CurrentDate>{ lv_date_fmt1 }</CurrentDate>| .
*lv_xml &&= |<CurrentTime>{ lv_time_fmt1 }</CurrentTime>| .
*
*
**---------------------- Items inside Header ----------------------*
*lv_xml &&= |<Items>| .
*
*LOOP AT lt_item INTO DATA(ls_item).
* if  ls_item-itemcode is not INITIAL.
*  DATA(lv_first_row) = abap_true.
*
*  "Fetch batches using full association keys
*  SELECT ManufacturingOrder,
*         Material,
*         Batch,
*         RequiredQuantity
*    FROM zc_mfgordercomponent
*    WITH PRIVILEGED ACCESS
*    WHERE ManufacturingOrder = @ls_item-productionorder
*      AND Material            = @ls_item-itemcode
*      AND ( BatchMasterReservationItem = @ls_item-reserveitmno
*         OR BatchMasterReservationItem = '0000' )
*      AND IsSplitBatch        = 'X'
*    INTO TABLE @DATA(lt_batch).
*
*  "==================== CASE 1: Batch EXISTS ====================
*  IF lt_batch IS NOT INITIAL.
*
*    LOOP AT lt_batch INTO DATA(ls_batch).
*
*      lv_xml &&= |<Item>|.
*      lv_xml &&= |<ItemCode>{ ls_item-itemcode }</ItemCode>|.
*      lv_xml &&= |<ItemName>{ ls_item-itemdesc }</ItemName>|.
*
*      IF lv_first_row = abap_true.
*
*      "First batch → item-level data
*  lv_xml &&= |<StdQty>{ ls_item-stdqty }</StdQty>|.
*  lv_xml &&= |<BatchSize>{ ls_item-batchsize }</BatchSize>|.
*  lv_xml &&= |<SLoc>{ ls_item-storageloc }</SLoc>|.
*  lv_xml &&= |<AddMatQty>{ ls_item-additionalqty }</AddMatQty>|.
*  lv_xml &&= |<NewMatQty>{ ls_item-newqty }</NewMatQty>|.
*  lv_xml &&= |<SupplierBatchNumber>{ ls_item-supplierbatchno }</SupplierBatchNumber>|.
*
*ELSE.
*
*  "Next batches → blank item-level fields
*  lv_xml &&= |<StdQty></StdQty>|.
*  lv_xml &&= |<BatchSize></BatchSize>|.
*  lv_xml &&= |<SLoc></SLoc>|.
*  lv_xml &&= |<AddMatQty></AddMatQty>|.
*  lv_xml &&= |<NewMatQty></NewMatQty>|.
*  lv_xml &&= |<SupplierBatchNumber></SupplierBatchNumber>|.
*
*      ENDIF.
*
*  "Batch-level data → always
*lv_xml &&= |<Batch>{ ls_batch-batch }</Batch>|.
*IF ls_item-type = '01' OR ls_item-type = '02'.
*  lv_xml &&= |<TotalBatchSize>0.000</TotalBatchSize>|.
*ELSE.
*  lv_xml &&= |<TotalBatchSize>{ ls_batch-requiredquantity }</TotalBatchSize>|.
*ENDIF.
*      lv_xml &&= |</Item>|.
*
*      lv_first_row = abap_false.
*
*    ENDLOOP.
*
*  "==================== CASE 2: NO Batch ====================
*  ELSE.
*
*    lv_xml &&= |<Item>|.
*    lv_xml &&= |<ItemCode>{ ls_item-itemcode }</ItemCode>|.
*    lv_xml &&= |<ItemName>{ ls_item-itemdesc }</ItemName>|.
*    lv_xml &&= |<StdQty>{ ls_item-stdqty }</StdQty>|.
*    lv_xml &&= |<TotalBatchSize>{ ls_item-Totbatchsize }</TotalBatchSize>|.
*    lv_xml &&= |<BatchSize>{ ls_item-batchsize }</BatchSize>|.
*    lv_xml &&= |<SLoc>{ ls_item-storageloc }</SLoc>|.
*    lv_xml &&= |<AddMatQty>{ ls_item-additionalqty }</AddMatQty>|.
*    lv_xml &&= |<NewMatQty>{ ls_item-newqty }</NewMatQty>|.
*    lv_xml &&= |<Batch/>|.
*    lv_xml &&= |<RequiredQty/>|.
*    lv_xml &&= |<SupplierBatchNumber>{ ls_item-supplierbatchno }</SupplierBatchNumber>|.
*    lv_xml &&= |</Item>|.
*
*  ENDIF.
*
*  CLEAR lt_batch.
*endif.
*ENDLOOP.
*
*out->write( '============================component===========================' ).
***=========================component:================================
**IF lt_component IS NOT INITIAL.
***
**  LOOP AT lt_component INTO DATA(ls_component).
**
**      lv_xml &&= |<Item>|.
**
**     lv_xml &&= |<ItemCode>{ ls_component-Material }</ItemCode>|.
**    lv_xml &&= |<ItemName></ItemName>|.
**
**    lv_xml &&= |<TotalBatchSize>{ ls_component-RequiredQuantity  }</TotalBatchSize>|.
**
**    lv_xml &&= |<SLoc>{ ls_component-StorageLocation }</SLoc>|.
**    lv_xml &&= |<AddMatQty></AddMatQty>|.
**    lv_xml &&= |<NewMatQty></NewMatQty>|.
**    lv_xml &&= |<Batch>{ ls_component-Batch }</Batch>|.
**
**    lv_xml &&= |<SupplierBatchNumber></SupplierBatchNumber>|.
**     lv_xml &&= |</Item>|.
**
**  ENDLOOP.
**
**ENDIF.
*
****=================================================================================
*
*
*lv_xml &&= |</Items>| .
*
*lv_xml &&= |</Header>| .
*lv_xml &&= |</BatchSheet>| .
*
**=========================== XML END =============================*
**--------------------------------------------------
** 5. OUTPUT XML
**--------------------------------------------------
*out->write( lv_xml ).

*===============================******Xml End********==============================================

*===================================pick list end=========================================================

*===========================pre batch logic======================================
*this is for average calculation:ZC_ViewEntityProcessParameter

*LOOP AT lt_avg INTO DATA(ls_avg).
*
*  ls_avg-MeanValueAvg =
*    round(
*      val  = ls_avg-MeanValueAvg
*      dec  = 2
*    ).
*
*  MODIFY lt_avg FROM ls_avg.
*
*ENDLOOP.

* LOOP AT ls_prebatch INTO DATA(ls_item).
*   out->write( |production order : { ls_item-Productionorder }| ).
*      out->write( |charcteristcic: { ls_item-InspectionCharacteristicText }| ).
*         out->write( |mean value : { ls_item-MeanValueAvg }| ).
* ENDLOOP.
*first(p_batch = 'Z120000000),p_batch = '0000000079' p_batch = '0000000056'
*=========================================pre bach num===================================================
*SELECT *
*  FROM ZC_ViewEntityProcessParameter( p_batch = 'Z120000000' )
*  INTO TABLE @DATA(lt_avg).
* out->write( lt_avg ).
*
* DATA: lv_mfi   TYPE string,
*      lv_ppg   TYPE string,
*      lv_ash   TYPE string,
*      lv_spgrv TYPE string,
*      lv_mfi_nor   TYPE string.
*
*LOOP AT lt_avg INTO DATA(ls_avg).
*
* IF ls_avg-InspectionSpecification CP 'MFI*'.
*    lv_mfi = round( val = ls_avg-MeanValueAvg dec = 2 ).
*      out->write( |lv_mfi : { lv_mfi  }| ).
*
*  ELSEIF ls_avg-InspectionSpecification CP 'PPG*'.
*    lv_ppg = round( val = ls_avg-MeanValueAvg dec = 2 ).
*     out->write( |lv_ppg : { lv_ppg  }| ).
*
*
*  ELSEIF ls_avg-InspectionSpecification CP 'ASH*'.
*    lv_ash = round( val = ls_avg-MeanValueAvg dec = 2 ).
*     out->write( |lv_ash  : { lv_ash  }| ).
*
*
*  ELSEIF ls_avg-InspectionSpecification CP 'SG*'.
*    lv_spgrv = round( val = ls_avg-MeanValueAvg dec = 2 ).
*     out->write( | lv_spgrv : {  lv_spgrv }| ).
*
*
*   ENDIF.
*
*ENDLOOP.
*=============================================================

* DATA(lv_productionorder) = '000001000033'.
*
*           SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder
*          ORDER BY itemno
*             INTO TABLE @DATA(lt_item).
*
*LOOP AT lt_item INTO DATA(ls_item).
*SELECT FROM zr_batchsheet_item
*     WITH PRIVILEGED ACCESS
*       FIELDS Batch,
*         RequireQty
*WHERE Productionorder = @ls_item-Productionorder
*       AND Itemcode = @ls_item-Itemcode
*   INTO TABLE @DATA(lt_batch).
*      out->write( '==================pick list subnode============' ).
*
*         out->write( |Productionorder: { ls_item-Productionorder }| ).
*         out->write( |ItemCode: { ls_item-Itemcode }| ).
**         out->write( |Batch: {  lt_batch-Batch }| ).
**         out->write( | RequireQty: { lt_batch-RequireQty }| ).
*
*        out->write( '==================pick list subnode============' ).
*
*ENDLOOP.


*================================Batch no and required qty=====================================

*DATA(lv_productionorder) = '000000100160'.
*SELECT Productionorder,
*       Itemcode,
*       Batch_c,
*       RequiredQuantity
*  FROM ZC_BATCHSHEET_ITEM
*  WITH PRIVILEGED ACCESS
*  WHERE Productionorder = @lv_productionorder
*  INTO TABLE @DATA(lt_batch).

*DATA(lv_ItemCode) = 'RM001'.
*SELECT FROM ZC_BATCHSHEET_ITEM
*     WITH PRIVILEGED ACCESS
*       FIELDS Batch_c, RequiredQuantity
*WHERE Productionorder = @lv_productionorder1
*       AND Itemcode = @lv_ItemCode
*   INTO TABLE @DATA(lt_batch).
*
*out->write( lt_batch ).
**
*out->write( '====================================================== ').
*
*    DATA(lv_productionorder3) = '000000100160'.
*    DATA(lv_ItemCode3) = 'RM001'.
*    DATA(lv_ReservationItem3) = '0001'.
*
*    DATA(lv_IsSplitBatch3) = 'X'.
*
*    SELECT ManufacturingOrder,
*           Material,
*           Batch,
*           RequiredQuantity
*      FROM zc_mfgordercomponent
*      WITH PRIVILEGED ACCESS
*      WHERE ManufacturingOrder = @lv_productionorder3
*          AND  Material = @lv_itemcode3
*           AND ( BatchMasterReservationItem = @lv_reservationitem3 OR BatchMasterReservationItem = '0000' )
*           AND  IsSplitBatch = @lv_issplitbatch3
*
*      INTO TABLE @DATA(lt_batch3).
*
*    out->write( lt_batch3 ).

*===========================================================================
*DATA(lv_productionorder4) = '000000100174'.
* SELECT * FROM zc_batch_sheet_hdr
* WHERE productionorder = @lv_productionorder4
*  INTO  @DATA(ls_hdr1).
*  ENDSELECT.
*
* out->write( | TotalBatch Size: { ls_hdr1-totalbatchsize }| ).
* out->write( | Batch Size: { ls_hdr1-batchsize }| ).

*=================================================================

*        SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder4
*        ORDER BY itemno
*        INTO TABLE @DATA(lt_item1).
*
*         LOOP AT lt_item1 INTO DATA(ls_item1).
*
*              out->write( | TotalBatch Size: { ls_item1-Totbatchsize }| ).
*
*         ENDLOOP.

* ====================================================================
*DATA(lv_productionorder5) = '000000100156'.
*        SELECT SUM( Totbatchsize ) FROM zc_batchsheet_item
*        WHERE productionorder = @lv_productionorder5
*        INTO @DATA(lv_total).
*
*         out->write( | TotalBatch Size: { lv_total }| ).


* Sales order table
*DATA(lv_productionorder5) = '000000100138'.
*DATA: lv_xml TYPE string.
**
*SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder5
*    ORDER BY ItemNoInt
*    INTO TABLE @DATA(lt_item).
*
*
**  SORT lt_item BY itemno ASCENDING.
*
*
*  LOOP AT lt_item INTO DATA(ls_item).
*
*       out->write( | ItemNo: { ls_item-ItemNoInt }| ).
*
*  ENDLOOP.

**========================================
*DATA(lv_productionorder6) = '000000100138'.
*DATA: lv_xml TYPE string.
**
***================================
**
*SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder6
*    ORDER BY ItemNoInt
*    INTO TABLE @DATA(lt_item).

*DATA lv_last_itemno TYPE i VALUE 0.
*
*LOOP AT lt_item INTO DATA(ls_item).
*  IF ls_item-ItemNoInt > lv_last_itemno.
*    lv_last_itemno = ls_item-ItemNoInt.
*  ENDIF.
*ENDLOOP.
*
*
*out->write( |  lv_last_itemno: {  lv_last_itemno }| ).
**=================================
*
*select from I_ProcessOrderComponentTP
*with PRIVILEGED ACCESS
*FIELDS Material,
*RequiredQuantity,Batch, StorageLocation
*where ProcessOrder = @lv_productionorder6
*INTO TABLE @DATA(lt_component).
*
*LOOP AT lt_component INTO DATA(ls_component).
*
*
*  lv_last_itemno = lv_last_itemno + 1.
*
*  lv_xml = lv_xml && |<Item>|.
*  lv_xml = lv_xml && |<SlNo>{ lv_last_itemno }</SlNo>|.
*  lv_xml = lv_xml && |<ItemName>{ ls_component-Material }</ItemName>|.
*  lv_xml = lv_xml && |<StdQty></StdQty>|.
*  lv_xml = lv_xml && |<TotalBatch>{ ls_component-RequiredQuantity }</TotalBatch>|.
*  lv_xml = lv_xml &&  |<Batch></Batch> |.
*  lv_xml = lv_xml &&  |<ItemComments></ItemComments> |.
*
**  lv_xml = lv_xml && |<ItemComments>| &&
**                      |Batch: { ls_component-Batch }, | &&
**                      |SLoc: { ls_component-StorageLocation }| &&
**                      |</ItemComments>|.
**  lv_xml = lv_xml && |</Item>|.
*
*ENDLOOP.
*out->write( lv_xml ).

*=============================================================
    "--------------------------------------------------
    " Items Section (Normal items first, then C/O items)
    "--------------------------------------------------
*
*DATA lv_last_itemno TYPE i VALUE 0.
*
*"--------------------------------------------------
*" 1. Get last item number from normal items
*"--------------------------------------------------
*LOOP AT lt_item INTO DATA(ls_item_tmp).
*  IF ls_item_tmp-itemno > lv_last_itemno.
*    lv_last_itemno = ls_item_tmp-itemno.
*  ENDIF.
*ENDLOOP.

*"--------------------------------------------------
*" 2. Start Items XML
*"--------------------------------------------------
*lv_xml = lv_xml && |<Items>|.
*
*"--------------------------------------------------
*" 3. NORMAL ITEMS (Always printed first)
*"--------------------------------------------------
*LOOP AT lt_item INTO DATA(ls_item).
*
*  lv_xml = lv_xml && |<Item>|.
*  lv_xml = lv_xml && |<SlNo>{ ls_item-itemno }</SlNo>|.
*  lv_xml = lv_xml && |<ItemName>{ ls_item-itemdesc }</ItemName>|.
*  lv_xml = lv_xml && |<StdQty>{ ls_item-stdqty }</StdQty>|.
*  lv_xml = lv_xml && |<TotalBatch>{ ls_item-totbatchsize }</TotalBatch>|.
*  lv_xml = lv_xml && |<ItemComments>{ ls_item-comments }</ItemComments>|.
*  lv_xml = lv_xml && |</Item>|.
*
*ENDLOOP.
*


***========================================material==========================
*DATA(lv_productionorder6) = '000000100138'.
*DATA: lv_xml TYPE string.
**
***================================
**
*SELECT * FROM zc_batchsheet_item WHERE productionorder = @lv_productionorder6
*    ORDER BY ItemNoInt
*    INTO TABLE @DATA(lt_item).
*
*"--------------------------------------------------
*" Items Section (Normal items first, then C/O items)
*"--------------------------------------------------
*
*DATA lv_last_itemno TYPE i VALUE 0.
*
*"--------------------------------------------------
*" 1. Get last item number from normal items
*"--------------------------------------------------
*LOOP AT lt_item INTO DATA(ls_item_tmp).
*  IF ls_item_tmp-itemno > lv_last_itemno.
*    lv_last_itemno = ls_item_tmp-itemno.
*  ENDIF.
*ENDLOOP.
**"--------------------------------------------------
**" 4. Read C/O components
**"--------------------------------------------------
*SELECT
*    Material,
*    RequiredQuantity,
*    Batch,
*    StorageLocation
*  FROM I_ProcessOrderComponentTP
*  WITH PRIVILEGED ACCESS
*  WHERE ProcessOrder = @lv_productionorder6
*  ORDER BY Material
*  INTO TABLE @DATA(lt_component).
*
* DATA(lv_Material) = 'EP-61890'.
** SELECT  product,
**productdescription
**  FROM I_PRODUCTDESCRIPTION_2
**  WITH PRIVILEGED ACCESS
**  WHERE Product = @lv_Material
**    INTO TABLE @DATA(lt_material).
**
**    out->write( lt_material ).
*
*
**   out->write( | lt_material: { lt_material } | ).
*
*
*"--------------------------------------------------
*" 5. C/O ITEMS (Only if exists)
*"--------------------------------------------------
*IF lt_component IS NOT INITIAL.
*
*  LOOP AT lt_component INTO DATA(ls_component).
*
*    SELECT SINGLE product,
*productdescription
*  FROM I_PRODUCTDESCRIPTION_2
*  WITH PRIVILEGED ACCESS
*  WHERE Product = @ls_component-Material
*    INTO  @DATA(lt_material).
*
**    data(concat) = |{ lt_material[ 1 ]-Product } = { lt_material[ 1 ]-ProductDescription }|.
*        data(concat) = |{ lt_material-Product } = { lt_material-ProductDescription }|.
*
* out->write( concat ).
*
*
**    lv_last_itemno = lv_last_itemno + 1.
**
**    lv_xml = lv_xml && |<Item>|.
**    lv_xml = lv_xml && |<SlNo>{ lv_last_itemno }</SlNo>|.
**    lv_xml = lv_xml && |<ItemName>{ l }</ItemName>|.
**    lv_xml = lv_xml && |<StdQty></StdQty>|.
**    lv_xml = lv_xml && |<TotalBatch>{ ls_component-RequiredQuantity }</TotalBatch>|.
**    lv_xml = lv_xml && |<Batch>{ ls_component-Batch }</Batch>|.
**    lv_xml = lv_xml && |<ItemComments>{ ls_component-StorageLocation }</ItemComments>|.
**    lv_xml = lv_xml && |</Item>|.
**
*lv_xml = lv_xml && |<Item>|.
*
*     lv_xml &&= |<ItemCode>{ ls_component-Material }</ItemCode>|.
*    lv_xml &&= |<ItemName> { lt_material-ProductDescription } </ItemName>|.
*
*    lv_xml &&= |<TotalBatchSize>{ ls_component-RequiredQuantity  }</TotalBatchSize>|.
*
*    lv_xml &&= |<SLoc>{ ls_component-StorageLocation }</SLoc>|.
*    lv_xml &&= |<AddMatQty></AddMatQty>|.
*    lv_xml &&= |<NewMatQty></NewMatQty>|.
*    lv_xml &&= |<Batch>{ ls_component-Batch }</Batch>|.
*
*    lv_xml &&= |<SupplierBatchNumber></SupplierBatchNumber>|.
* lv_xml = lv_xml && |</Item>|.
*
*  ENDLOOP.
*
*ENDIF.
*
*"--------------------------------------------------
*" 6. Close Items XML
*"--------------------------------------------------
*lv_xml = lv_xml && |</Items>|.
*out->write( lv_xml ).


*===============================================================
*===========================batch number:=======================
*    SELECT SINGLE product,
*productdescription
*  FROM I_PRODUCTDESCRIPTION_2
*  WITH PRIVILEGED ACCESS
*  WHERE Product = @ls_component-Material
*    INTO  @DATA(lt_material).


*DATA(lv_productionorder6) = '000000100150'.
*
*SELECT * FROM zc_batch_sheet_hdr WHERE productionorder = @lv_productionorder6 INTO  @DATA(ls_hdr).ENDSELECT.
*
*SELECT SINGLE
*    Material,
*    RequiredQuantity,
*    Batch,
*    StorageLocation
*  FROM I_ProcessOrderComponentTP
*  WITH PRIVILEGED ACCESS
*  WHERE ProcessOrder = @lv_productionorder6
*  and Material = @ls_hdr-Epgrade
*INTO  @DATA(lt_component).
*
*Data(Lv_Batch_No) = lt_component-Batch .
*
*  out->write( | Batch Number: { lv_batch_no } | ).


*=========================pellete shape=================
*select SINGLE
* inspectionlot,
* inspectionspecificationtext,
* inspectioncharacteristic
* from I_InspectionCharacteristic
*WITH PRIVILEGED ACCESS
* WHERE inspectionspecificationtext = 'PELLET SHAPE'
*  and inspectionlot = '040000000109'
*  INTO @DATA(lv_pellet_shape).
*
* out->write( lv_pellet_shape ).
*
* Select SINGLE
* inspectionlot,
* inspectioncharacteristic,
* inspresultvalueinternalid,
* CharacteristicAttributeCode
*from I_InspectionResultValue
*WITH PRIVILEGED ACCESS
* WHERE InspectionCharacteristic = @lv_pellet_shape-InspectionCharacteristic
*  and inspectionlot = '040000000109'
*  and  inspresultvalueinternalid = '00000001'
*INTO @DATA(lv_ins_char).
*
* out->write( lv_ins_char ).
*
*
* Select SINGLE
* CharacteristicAttributeCode,
*  CharacteristicAttributeCodegrp,
*  CharacteristicAttributeCodeTxt
*
*from I_charcattributecode
*WITH PRIVILEGED ACCESS
* WHERE  CharacteristicAttributeCode = @lv_ins_char-CharacteristicAttributeCode
* INTO @DATA(lv_ins_charcode).
*
* out->write( lv_ins_charcode ).
*
**=================================================================================================
**=========================================pre bach num===================================================
*Z120000000
*    SELECT *
*      FROM ZC_ViewEntityProcessParameter( p_batch = 'Z120000000' )
*      INTO TABLE @DATA(lt_avg).
**    out->write( lt_avg ).
*
*    DATA: lv_mfi     TYPE string,
*          lv_ppg     TYPE string,
*          lv_ash     TYPE string,
*          lv_spgrv   TYPE string,
*          lv_mfi_nor TYPE string,
*          lv_pallet  TYPE string.
*
*
*
*    LOOP AT lt_avg INTO DATA(ls_avg).
*
*      IF ls_avg-InspectionSpecification CP 'MFI*'.
*        lv_mfi = round( val = ls_avg-MeanValueAvg dec = 2 ).
*        out->write( |lv_mfi : { lv_mfi  }| ).
*
*      ELSEIF ls_avg-InspectionSpecification CP 'PPG*'.
*        lv_ppg = round( val = ls_avg-MeanValueAvg dec = 2 ).
*        out->write( |lv_ppg : { lv_ppg  }| ).
*
*
*      ELSEIF ls_avg-InspectionSpecification CP 'ASH*'.
*        lv_ash = round( val = ls_avg-MeanValueAvg dec = 2 ).
*        out->write( |lv_ash  : { lv_ash  }| ).
*
*
*      ELSEIF ls_avg-InspectionSpecification CP 'SG*'.
*        lv_spgrv = round( val = ls_avg-MeanValueAvg dec = 2 ).
*        out->write( | lv_spgrv : {  lv_spgrv }| ).
*
*      ELSEIF ls_avg-InspectionSpecification = 'PELLET'.
*        DATA(lv_inslot) = ls_avg-InspectionLot.
*        DATA(lv_charoperationid) = ls_avg-InspPlanOperationInternalID.
*        DATA(lv_Charid) = ls_avg-InspectionCharacteristic.
*
*        SELECT InspectionCharacteristic,InspPlanOperationInternalID,InspectionLot,CharacteristicAttributeCode FROM I_InspectionResultValue WHERE InspectionLot = @lv_inslot AND InspectionCharacteristic = @lv_Charid AND
*        InspPlanOperationInternalID = @lv_charoperationid INTO TABLE @DATA(lt_resultvalue).
*        IF lt_resultvalue IS NOT INITIAL.
*          IF lt_resultvalue[ 1 ]-CharacteristicAttributeCode IS NOT INITIAL.
*            DATA(lv_charattributecode) = lt_resultvalue[ 1 ]-CharacteristicAttributeCode.
*            SELECT CharacteristicAttributeCode,CharacteristicAttributeCodeTxt FROM I_CharcAttributeCode WHERE CharacteristicAttributeCode = @lv_charattributecode INTO TABLE @DATA(lt_charattribudecode).
*            IF lt_charattribudecode IS NOT INITIAL.
*              IF lt_charattribudecode[ 1 ]-CharacteristicAttributeCodeTxt IS NOT INITIAL.
*                DATA(lv_charattrcodetext) = lt_charattribudecode[ 1 ]-CharacteristicAttributeCodeTxt.
*                lv_pallet = |{ lv_charattrcodetext }|.
*                    out->write( | lv_pallet  : {  lv_pallet   }| ).
*              ENDIF.
*            ENDIF.
*          ENDIF.
*        ENDIF.
*      ENDIF.
*
*    ENDLOOP.
**==========================================end===========================================\
*    DATA(num) = '10'.

*=================================================================================================
*'Z120000000'  0000000015  0000000016   AA02001371


    SELECT *
      FROM ZC_ViewEntityProcessParameter( p_batch = 'AA02001371' )
      INTO TABLE @DATA(lt_avg).
*    out->write( lt_avg ).


 DATA: lv_mfi     TYPE p DECIMALS 3,
      lv_ppg     TYPE p DECIMALS 3,
      lv_ash     TYPE p DECIMALS 3,
      lv_spgrv   TYPE p DECIMALS 3,
      lv_mfi_nor TYPE p DECIMALS 3,
      lv_pallet  TYPE string.


    LOOP AT lt_avg INTO DATA(ls_avg).

      IF ls_avg-InspectionSpecification CP 'MFI*'.
        lv_mfi = ls_avg-MeanValueAvg.
        out->write( |lv_mfi : { lv_mfi  }| ).

      ELSEIF ls_avg-InspectionSpecification CP 'PPG*'.
        lv_ppg = ls_avg-MeanValueAvg.
        out->write( |lv_ppg : { lv_ppg  }| ).


      ELSEIF ls_avg-InspectionSpecification CP 'ASH*'.
        lv_ash = ls_avg-MeanValueAvg.
        out->write( |lv_ash  : { lv_ash  }| ).


      ELSEIF ls_avg-InspectionSpecification CP 'SG*'.
        lv_spgrv = ls_avg-MeanValueAvg.
        out->write( | lv_spgrv : {  lv_spgrv }| ).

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
                    out->write( | lv_pallet  : {  lv_pallet   }| ).
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

    ENDLOOP.
*==========================================end===========================================\
    DATA(num) = '10'.

  ENDMETHOD.
ENDCLASS.
