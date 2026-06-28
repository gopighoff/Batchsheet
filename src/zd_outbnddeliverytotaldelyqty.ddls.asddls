//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Total Delivered Qty'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_OUTBNDDELIVERYTOTALDELYQTY
  as select from ZD_OUTBOUNDDELIVERYLIST
{
  key ReferenceSDDocument,
  key ReferenceSDDocumentItem,

      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      sum(QuantityInBaseUnit) as QuantityInBaseUnit,
      
      EntryUnit
}
where QuantityInBaseUnit > 0
group by
  ReferenceSDDocument,
  ReferenceSDDocumentItem,
  EntryUnit
