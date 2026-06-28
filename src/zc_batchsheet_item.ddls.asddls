@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity - Batch Sheet Item'
@Metadata.allowExtensions: true

define view entity ZC_BATCHSHEET_ITEM
  as projection on ZR_BATCHSHEET_ITEM
{
  key Itemno,
      @UI.hidden: true

  key Productionorder,
  //@UI.hidden: true
  ItemNoInt,
 
      Plant,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_PRODUCT_VH', element: 'Product' } } ]
      Itemcode,
      @UI.hidden: true
      ReserveItmno,
      ItemDesc,
      @UI.hidden: true
      BatchReservationitm,
      Stdqty,
      @UI.hidden: true

      Unitcode,
      Totbatchsize,
      Batchsize,
      IsDelete,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'I_StorageLocation', element: 'StorageLocation' } } ]
      Storageloc,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZC_MATERIALSTOCKVALUEHELP', element: 'Batch'},
      additionalBinding: [{ element: 'Material' ,localElement: 'Itemcode' },
      { element: 'Plant' ,localElement: 'Plant' }] }]
      //  @Consumption.valueHelpDefinition: [{ entity : { element: 'Batch' , name: 'i_batch' },
      //  additionalBinding: [{ element: 'Material' ,localElement: 'Itemcode' },
      //  { element: 'Plant' ,localElement: 'Plant' }] }]
      Batch,
      Comments,
      AdditionalQty,
      NewQty,
      SupplierBatchNo,
      ConsumedQty,
      EntryUnit,
      @EndUserText.label: 'Requirement Quantity'
      RequireQty,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_ITEMTYPE', element: 'code' } } ]
      @ObjectModel.text.element: ['typedesc']
      @EndUserText.label: 'Status'
      Type,
      @UI.hidden: true
      typedesc,
      @UI.hidden: true
      @Semantics.user.createdBy: true
      Createdby           as Createdby,

      @Semantics.systemDateTime.createdAt: true
      Createdat           as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      @UI.hidden: true
      Locallastchangedby  as Locallastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      @UI.hidden: true
      Locallastchangedat  as Locallastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      Lastchangedat       as Lastchangedat,
      _product,
      _root : redirected to parent ZC_BATCH_SHEET_HDR,
      _itmtype,
      _component,
      @EndUserText.label: 'Created By'
      itemcreatedby,
      @EndUserText.label: 'Changed By'

      itemchangedby,
      _CreatedByUser,
      _ChangedByUser,
      _MaterialDoc,
      
//      @UI.hidden
      prt_select

//      _component.Batch    as BatchNo,
//      _component.BaseUnit as bunit,
//      @Semantics.quantity.unitOfMeasure: 'bunit'
//      _component.RequiredQuantity
//      

      // _batchsupplier


}
