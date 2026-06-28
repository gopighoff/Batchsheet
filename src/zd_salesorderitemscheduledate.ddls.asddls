//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Order Item Schedule Date'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_SALESORDERITEMSCHEDULEDATE 
    as select from I_SalesDocumentScheduleLine
{
    key SalesDocument,
    key SalesDocumentItem,
    min(DeliveryDate) as DeliveryDate
}
group by SalesDocument, SalesDocumentItem
