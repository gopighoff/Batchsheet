@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Outbound Delivery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_OPENOUTBOUNDDELIVERY
  as projection on ZD_OPENOUTBOUNDDELIVERY
{
  key           ODProduct,
  key           ReferenceSDDocument,
  key           ReferenceSDDocumentItem,
                @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
                ActualDeliveryQuantity,
                OutboundDelivery,
                DeliveryQuantityUnit,
                PickingStatus,
                SalesDocumentDate,
                DeliveryCreationDate,
                CustomerFullName
}
