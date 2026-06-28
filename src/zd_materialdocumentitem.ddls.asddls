@AbapCatalog.sqlViewName: 'Z_ODMATELDOCITEM'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document Item Details'
@Metadata.ignorePropagatedAnnotations: true
define view ZD_MATERIALDOCUMENTITEM
  as select from I_OutboundDeliveryItem as _ODMaterialDocumentItem
  association [0..*] to I_MaterialDocumentItem_2 as _MaterialDocumentItem on  $projection.OutboundDelivery     = _MaterialDocumentItem.DeliveryDocument
                                                                          and $projection.OutboundDeliveryItem = _MaterialDocumentItem.DeliveryDocumentItem
{


  key _ODMaterialDocumentItem.ReferenceSDDocument,
  key _ODMaterialDocumentItem.ReferenceSDDocumentItem,
      _ODMaterialDocumentItem.OutboundDelivery,
      _ODMaterialDocumentItem.OutboundDeliveryItem,
      max(_ODMaterialDocumentItem.GoodsMovementStatus)    as GoodsMovementStatus,
      sum(_ODMaterialDocumentItem.ActualDeliveryQuantity) as ActualDeliveryQuantity,
      max(_ODMaterialDocumentItem.DeliveryQuantityUnit)   as DeliveryQuantityUnit,

      sum(
        case
          when _MaterialDocumentItem.GoodsMovementType = '601'
            then _MaterialDocumentItem.QuantityInEntryUnit
          when _MaterialDocumentItem.GoodsMovementType = '602'
            then - _MaterialDocumentItem.QuantityInEntryUnit
          else 0
        end
      )                                                   as QuantityInBaseUnit,
      
      max(_MaterialDocumentItem.EntryUnit)         as EntryUnit,
      max(_MaterialDocumentItem.MaterialBaseUnit)         as MaterialBaseUnit,
      max(_MaterialDocumentItem.GoodsMovementType)        as GoodsMovementType,
      max(_MaterialDocumentItem.DocumentDate)             as DocumentDate,
      max(_MaterialDocumentItem.PostingDate)              as PostingDate
}
group by
  _ODMaterialDocumentItem.ReferenceSDDocument,
  _ODMaterialDocumentItem.ReferenceSDDocumentItem,
  _ODMaterialDocumentItem.OutboundDelivery,
  _ODMaterialDocumentItem.OutboundDeliveryItem
