//@AbapCatalog.sqlViewName: ''
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Order Item Details With BOM Header'
@Metadata.ignorePropagatedAnnotations: true  
define root view entity ZC_SALESORDERITEMWITHBOMHEADER
  as select from I_SalesDocumentItem
  association [0..*] to ZD_BILLOFMATERIALDETAILS as _BOM on $projection.Product = _BOM.EpGrade
{
  key Product,
     SalesDocument as SalesOrder,
     SalesDocumentItem as SalesOrderItem,
      max(_BOM.EpGradeBOM) as BillofMaterial

}
group by
  SalesDocument,
  SalesDocumentItem,
  Product
