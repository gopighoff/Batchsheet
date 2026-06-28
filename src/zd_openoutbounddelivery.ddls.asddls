//@AbapCatalog.sqlViewName: 'Z_OPOUTBNTDELIRY'
//@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Outbound Delivery'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_OPENOUTBOUNDDELIVERY
  as select from I_OutboundDeliveryItem as _Opendelivery
{
  key       _Opendelivery.Product as ODProduct,
  key       _Opendelivery.ReferenceSDDocument,
  key       _Opendelivery.ReferenceSDDocumentItem,
            @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
            sum(_Opendelivery.ActualDeliveryQuantity)                             as ActualDeliveryQuantity,
            max(_Opendelivery.OutboundDelivery)                                   as OutboundDelivery,
            _Opendelivery.DeliveryQuantityUnit                                    as DeliveryQuantityUnit,
            max(_Opendelivery.PickingStatus)                                      as PickingStatus,
            max(_Opendelivery._ReferenceSDDocument.SalesDocumentDate)             as SalesDocumentDate,
            max(_Opendelivery.CreationDate)                                       as DeliveryCreationDate,
            max(_Opendelivery._ReferenceSDDocument._SoldToParty.CustomerFullName) as CustomerFullName
}
where
      GoodsMovementStatus     != 'C'
  and ReferenceSDDocument     is not initial
  and ReferenceSDDocumentItem is not initial
group by
  _Opendelivery.Product,
  _Opendelivery.ReferenceSDDocument,
  _Opendelivery.ReferenceSDDocumentItem,
  _Opendelivery.DeliveryQuantityUnit
