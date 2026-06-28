@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Valuehelp - Batch Sheet Header'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZD_BATCHSHEET_VH as select from ZR_BATCH_SHEET_HDR
{
    key Productionorder,
    Orderqty,
    ProductionUnit,
    Losspercent,
    Totalloss,
    Bagweight,
    Balanceqty,
    Qtytoproduce,
    Machine,
    Epgrade, 
    Color,
    Noofbatches,
    Carrierqty,
    Carrierbatchno,
    AppTest,
    AppDesc,
    SplInstruct,
    SplInstructDesc,
    Comments,
    FGBatchNo,
   // BatchCreate,
   Batchcreated,
    Createdby,
    Createdat,
    Locallastchangedby,
    Locallastchangedat,
    Lastchangedat,
    created_by,
    changedby,
    /* Associations */
    _apptest,
    _ChangedByUser,
    _CreatedByUser,
    _item,
    _Processorder,
    _sodetails,
    _splinstruct
}
