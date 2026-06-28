@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZC_BATCH_SHEET_HDR
  provider contract transactional_query
  as projection on ZR_BATCH_SHEET_HDR
  //association [1..1] to ZR_BATCH_SHEET_HDR as _BaseEntity on $projection.PRODUCTIONORDER = _BaseEntity.PRODUCTIONORDER
{
     //@Consumption.valueHelpDefinition: [{ entity:{name: 'ZD_MFGORDERWITHSTATUS', element: 'ManufacturingOrder'} }]
@Consumption.valueHelpDefinition: [{ entity:{name: 'ZD_PROCESSORDERSTS', element: 'ManufacturingOrder'} }]
  key Productionorder,
      @Semantics.quantity.unitOfMeasure: 'ProductionUnit'
      Orderqty,
      //@Consumption.valueHelpDefinition: [{ entity:{name: 'i_unitofmeasure', element: 'UnitOfMeasure'} }]

      @UI.hidden: true
      ProductionUnit,
      Orderdate,
      Losspercent,
      Totalloss,
      Bagweight,
      Balanceqty,
      Qtytoproduce, 
      @UI.hidden: true
     PreparedBy,
     @UI.hidden: true
     ReleasedBy,
     
     CarryReserveItm,
      ProcessOrderText,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'i_workcenter', element: 'WorkCenter'} }]

      Machine,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'i_product', element: 'Product'} }]

      @EndUserText.label: 'EP Grade'
      Epgrade,
      Color,
      Noofbatches,
      Carrierqty,
      @Consumption.valueHelpDefinition: [{ entity:{name: 'ZC_MATERIALSTOCKVALUEHELP', element: 'Batch'},
      additionalBinding: [{ element: 'Material' ,localElement: 'Epgrade' } ] } ] 

      Carrierbatchno,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_APPTEST', element: 'code' } } ]
      @ObjectModel.text.element: ['AppDesc']
      @EndUserText.label: 'App Test'
      AppTest,
      @UI.hidden: true
      AppDesc,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_SPLINSTRUCTION', element: 'code' } } ]
      @ObjectModel.text.element: ['SplInstructDesc']
      @EndUserText.label: 'Special Instruction'
      SplInstruct,
      @UI.hidden: true
      SplInstructDesc,
      @UI.multiLineText: true
      Comments,
      FGBatchNo,
     // BatchCreate,
     Batchcreated,
      CMNno,
        @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_CALCULATE', element: 'code' } } ]
      @ObjectModel.text.element: ['CalcDesc']
      @EndUserText.label: 'Calculate Type'
      CalculateType,
      @UI.hidden: true
      CalcDesc,
      BatchSize,
     
     // Releaseact,
@Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_BATCHSTATUS', element: 'code' } } ]
      @ObjectModel.text.element: ['BatchstsDesc']
      @EndUserText.label: 'Batch Status'   
         BatchStatus,
      BatchstsDesc,
      @Semantics: {
        user.createdBy: true
      }
      Createdby,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Createdat,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Locallastchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Locallastchangedat,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Lastchangedat,
      created_by,
      changedby,
      @UI.hidden: true
      Copieddata,
//============prepared and released by================
  
//====================================================
     
      //_BaseEntity,
      _CreatedByUser,
      _ChangedByUser,
      _Processorder,
      _apptest,
      _splinstruct,
      _batchsts,
      _calculate,

      _item      : redirected to composition child ZC_BATCHSHEET_ITEM,
      _sodetails : redirected to composition child ZC_SALESORDER,
           @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_BATCHSHTVT'
  virtual totalstdqty    : abap.dec(30,3),
   @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_BATCHSHTVT'
  virtual totalbatchsize    : abap.dec(30,3),
   @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_BATCHSHTVT'
  virtual batchsz    : abap.dec(30,3)
}
