@AbapCatalog.sqlViewName: 'Z_OUTBNDDELILIST'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery List'
@Metadata.ignorePropagatedAnnotations: true
define view ZD_OUTBOUNDDELIVERYLIST
  as select from I_OutboundDeliveryItem as OutboundItem
  association [0..*] to ZD_MATERIALDOCUMENTITEM as _MaterialDocumentItem on  $projection.ReferenceSDDocument     = _MaterialDocumentItem.ReferenceSDDocument
                                                                         and $projection.ReferenceSDDocumentItem = _MaterialDocumentItem.ReferenceSDDocumentItem
                                                                         and $projection.OutboundDelivery        = _MaterialDocumentItem.OutboundDelivery
                                                                         and $projection.OutboundDeliveryItem    = _MaterialDocumentItem.OutboundDeliveryItem
{
  key OutboundItem.ReferenceSDDocument,
  key OutboundItem.ReferenceSDDocumentItem,
  key OutboundItem.OutboundDelivery,
  key OutboundItem.OutboundDeliveryItem,

      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      sum(_MaterialDocumentItem.QuantityInBaseUnit)       as QuantityInBaseUnit,


      max( _MaterialDocumentItem.MaterialBaseUnit )       as MaterialBaseUnit,
      max( _MaterialDocumentItem.GoodsMovementType )      as GoodsMovementType,
      max( _MaterialDocumentItem.DocumentDate )           as DocumentDate,
      max( _MaterialDocumentItem.PostingDate )            as PostingDate,
      max( _MaterialDocumentItem.ActualDeliveryQuantity ) as ActualDeliveryQuantity,
      max( _MaterialDocumentItem.DeliveryQuantityUnit )   as DeliveryQuantityUnit,
      max( _MaterialDocumentItem.EntryUnit )              as EntryUnit,
      max(_MaterialDocumentItem.GoodsMovementStatus)      as GoodsMovementStatus
}
group by
  OutboundItem.ReferenceSDDocument,
  OutboundItem.ReferenceSDDocumentItem,
  OutboundItem.OutboundDelivery,
  OutboundItem.OutboundDeliveryItem
