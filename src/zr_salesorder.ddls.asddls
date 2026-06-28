@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: 'Sales Order Item'

@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_SALESORDER as select from zsalesorder_tbl
association        to parent ZR_BATCH_SHEET_HDR as _root           on $projection.Productionorder = _root.Productionorder
 association [0..1] to I_SalesOrderItem                         as _SalesOrderItm                 on  $projection.Smpno = _SalesOrderItm.SalesOrder and $projection.Soitmid = _SalesOrderItm.SalesOrderItem
  association[0..1] to ZD_STATUS as _sts on $projection.Status = _sts.code
    association [0..1] to I_User                         as _CreatedByUser                 on  $projection.Createdby = _CreatedByUser.UserID
association [0..1] to I_User                         as _ChangedByUser                 on  $projection.Locallastchangedby = _ChangedByUser.UserID
 {
    key soitemno as Soitmid,
  key  productionorder as Productionorder,
   key salesorder as Smpno,
    
 
   customer as Customer,
    orderqty as Orderqty,
    allocateqty as AllocateQty,
    zlabel as Zlabel,
    printinstruct as Printinstruct,
    createdby as Createdby,
    createdat as Createdat,
    locallastchangedby as Locallastchangedby,
    locallastchangedat as Locallastchangedat,
    lastchangedat as Lastchangedat,
    status as Status,
    _sts.Description as StsDesc,
   _CreatedByUser.UserDescription as socreatedby,
     _ChangedByUser.UserDescription as sochangedby,
    _root,
    _root.FGBatchNo,
    _root.Epgrade,
    _SalesOrderItm,
    _sts,
    _ChangedByUser,
    _CreatedByUser
}
