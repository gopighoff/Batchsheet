@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity - Sales Order Item'
@Metadata.allowExtensions: true
define view entity ZC_SALESORDER as projection on ZR_SALESORDER
{
    key Soitmid,
       @UI.hidden: true
    key Productionorder,
    key Smpno,
    Customer,
    Orderqty,
    AllocateQty,
    Zlabel,
    Printinstruct,
        @Consumption.valueHelpDefinition: [ { entity: { name: 'ZD_STATUS', element: 'code' } } ]
 @ObjectModel.text.element: ['StsDesc']
      @EndUserText.label: 'Status'
      Status,
      @UI.hidden: true 
      StsDesc,
         @UI.hidden: true
    Createdby,
       @UI.hidden: true
    Createdat,
       @UI.hidden: true
    Locallastchangedby,
       @UI.hidden: true
    Locallastchangedat,
       @UI.hidden: true
    Lastchangedat,
    /* Associations */
    _root: redirected to parent ZC_BATCH_SHEET_HDR,
    _SalesOrderItm,
    _sts,
    FGBatchNo,
    Epgrade,
    
       @UI.hidden: true
      sochangedby,
         @UI.hidden: true                               
      socreatedby,
     _CreatedByUser,
      _ChangedByUser
}
