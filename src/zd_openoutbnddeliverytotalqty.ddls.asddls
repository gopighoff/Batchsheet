//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Outbound Delivery Total Quantity'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_OPENOUTBNDDELIVERYTOTALQTY
  as select from ZD_OPENOUTBOUNDDELIVERY
{
  key ODProduct as ODProduct,

      cast(
      sum(
      case
      when DeliveryQuantityUnit = 'KG' then ActualDeliveryQuantity 
      when DeliveryQuantityUnit = 'TO' then ActualDeliveryQuantity * 1000
      else 0
      end
      ) as abap.dec(15,3)
      )         as OpenDeliveryQuantity

}
group by
  ODProduct
