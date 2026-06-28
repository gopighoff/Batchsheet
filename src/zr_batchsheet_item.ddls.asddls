@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'View Entity - Batch Sheet Item'

@Metadata.ignorePropagatedAnnotations: true

define view entity ZR_BATCHSHEET_ITEM
  as select from zbatchsheet_item

  association        to parent ZR_BATCH_SHEET_HDR as _root          on  $projection.Productionorder = _root.Productionorder
  association [0..1] to I_ProductDescription      as _product       on  $projection.Itemcode = _product.Product  and _product.Language   = $session.system_language
  association [0..1] to ZD_ITEMTYPE               as _itmtype       on  $projection.Type = _itmtype.code

  //      association[0..*] to ZC_MFGORDERCOMPONENT as _component on $projection.Productionorder = _component.ManufacturingOrder
  //and $projection.Itemcode = _component.Material and $projection.BatchReservationitm = _component.BillOfMaterialItemNumber_2

  association [0..*] to ZC_MFGORDERCOMPONENT      as _component     on  $projection.Productionorder             = _component.ManufacturingOrder


                                                                 and $projection.Itemcode                    = _component.Material
                                                                    
                                                                    and 
                                                                    //Batch Split (multiple)
                                                              ( $projection.ReserveItmno                 = _component.BatchMasterReservationItem 
                                                              //Normal Batch (single)
                                                              or $projection.ReserveItmno = _component.ReservationItem )
                                                              
                                                                     
                                                                  and _component.IsSplitBatch                 = 'X' 


  // and _component.BatchSplitType = '2'
  association [0..1] to I_User                    as _CreatedByUser on  $projection.Createdby = _CreatedByUser.UserID
  association [0..1] to I_User                    as _ChangedByUser on  $projection.Locallastchangedby = _ChangedByUser.UserID

  association [0..1] to I_Batch                   as _batchsupplier on  $projection.Batch    = _batchsupplier.Batch
                                                                    and $projection.Itemcode = _batchsupplier.Material
                                                                    and $projection.Plant    = _batchsupplier.Plant
  association [0..1] to I_MaterialDocumentItem_2  as _MaterialDoc   on  $projection.Productionorder    = _MaterialDoc.ManufacturingOrder
                                                                    and $projection.Itemcode           = _MaterialDoc.Material
                                                                    and $projection.Plant              = _MaterialDoc.Plant
                                                                    and $projection.Batch              = _MaterialDoc.Batch
                                                                    and $projection.ReserveItmno       = _MaterialDoc.ReservationItem
                                                                    and _MaterialDoc.GoodsMovementType = '261'

{
  key itemno                           as Itemno,
  key productionorder                  as Productionorder,
      itemcode                         as Itemcode,
      //itemdesc as Itemdesc,
      cast( itemno as abap.int4 ) as ItemNoInt,
      //cast(itemno as abap.numc(4)) as ItemNumc,
    
      plant                            as Plant,
      reservationitm                   as ReserveItmno,
      batchreservationitm              as BatchReservationitm, //Bill of material item no
      stdqty                           as Stdqty,
      unitcode                         as Unitcode,
      totbatchsize                     as Totbatchsize,
      batchsize                        as Batchsize,
      storageloc                       as Storageloc,
      batch                            as Batch,
      isdelete                         as IsDelete,
      type                             as Type,
      comments                         as Comments,
      additionalqty                    as AdditionalQty,
      newqty                           as NewQty,
      _batchsupplier.BatchBySupplier   as SupplierBatchNo,
      // consumedqty as ConsumedQty,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      _MaterialDoc.QuantityInEntryUnit as ConsumedQty,
      _MaterialDoc.EntryUnit           as EntryUnit,
      requirementqty                   as RequireQty,
      @Semantics.user.createdBy: true
      createdby                        as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat                        as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      locallastchangedby               as Locallastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchangedat               as Locallastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat                    as Lastchangedat,
      _product.ProductDescription      as ItemDesc,
      _itmtype.Description             as typedesc,
      _CreatedByUser.UserDescription   as itemcreatedby,
      _ChangedByUser.UserDescription   as itemchangedby,
      _root,
      _product,
      _itmtype,
      _CreatedByUser,
      _ChangedByUser,
      _batchsupplier,
      _MaterialDoc,
      _component,
      // _batch
      
      prt_select as prt_select
}
