@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'

@VDM.viewType: #BASIC
define root view entity ZR_BATCH_SHEET_HDR
  as select from zbatch_sheet_hdr
  composition [0..*] of ZR_BATCHSHEET_ITEM as _item
  composition [0..*] of ZR_SALESORDER as _sodetails
     association [0..1] to I_User                         as _CreatedByUser                 on  $projection.Createdby = _CreatedByUser.UserID
association [0..1] to I_User                         as _ChangedByUser                 on  $projection.Locallastchangedby = _ChangedByUser.UserID
association [0..1] to I_ManufacturingOrder as _Processorder on $projection.Productionorder = _Processorder.ManufacturingOrder
 association[0..1] to ZD_APPTEST as _apptest on $projection.AppTest = _apptest.code
  association[0..1] to ZD_SPLINSTRUCTION as _splinstruct on $projection.SplInstruct = _splinstruct.code
    association[0..1] to ZD_BATCHSTATUS as _batchsts on $projection.BatchStatus = _batchsts.code
        association[0..1] to ZD_CALCULATE as _calculate on $projection.CalculateType = _calculate.code
    
{ 
  key productionorder as Productionorder,
  orderqty as Orderqty,
  unitcode as ProductionUnit,
  losspercent as Losspercent,
  totalloss as Totalloss,
  bagweight as Bagweight,
  balanceqty as Balanceqty,
  qtytoproduce as Qtytoproduce,
  machine as Machine,
  epgrade as Epgrade,
  color as Color, 
  noofbatches as Noofbatches,
  carrierqty as Carrierqty,
  carrierbatchno as Carrierbatchno,
 apptest as AppTest,
   _apptest.Description as AppDesc,
   splinstruct as SplInstruct,
   _splinstruct.Description as SplInstructDesc,
   comments as Comments,
   fgbatchno as FGBatchNo,
   batchcreate as Batchcreated,
releaseact as Releaseact,
   cmnno as CMNno,
calculatetype as CalculateType,
_calculate.Description as CalcDesc,
batchsize as BatchSize,
batchstatus as BatchStatus,

preparedby as PreparedBy,
releasedby as ReleasedBy,
_batchsts.Description as BatchstsDesc,
_Processorder.ManufacturingOrderText as ProcessOrderText,
reservationitm as CarryReserveItm,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  locallastchangedby as Locallastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  iscopied as Copieddata,
     _item,
     
 _CreatedByUser.UserDescription as created_by,
     _ChangedByUser.UserDescription as changedby,
     _Processorder.MfgOrderPlannedStartDate as Orderdate,
   _CreatedByUser,
  _ChangedByUser,
  _Processorder,
  _apptest,
  _splinstruct,
  _sodetails,
  _batchsts,
  _calculate
}
