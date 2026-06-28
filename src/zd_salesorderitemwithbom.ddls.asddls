//@AbapCatalog.sqlViewName: 'Z_SOWITHBOM'
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Order Item Details With BOM'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZD_SALESORDERITEMWITHBOM
  as select from I_SalesDocumentItem
  association [0..1] to ZD_BILLOFMATERIALDETAILS as _BOM on $projection.Product = _BOM.EpGrade
{
  key    Product,
  key    SalesDocument                                                                                                     as SalesOrder,
  key    SalesDocumentItem                                                                                                 as SalesOrderItem,
  key    _BOM.EpGradeBOM,
  key    _BOM.RawMaterial,
         SalesDocumentType                                                                                                 as SalesOrderType,
         RequestedDeliveryDate,
         SalesDocumentItemText                                                                                             as SalesOrderItemText,

         OrderQuantityUnit,

         _SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName,
         _BOM.EpGrade,
         _BOM.EpGradeVariant,
         @Semantics.quantity.unitOfMeasure: 'ComponentQtyUnit'
         _BOM.ComponentQty,
         _BOM.ComponentQtyUnit,
         @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
         _BOM.BOMHeaderQuantityInBaseUnit,
         _BOM.BOMHeaderBaseUnit,
         _BOM._ProductDescription.ProductDescription,
         @Semantics.quantity.unitOfMeasure: 'ComponentQtyUnit'
         cast( ( _BOM.ComponentQty / _BOM.BOMHeaderQuantityInBaseUnit ) * 100 as abap.dec( 15, 3 ) )                       as ScaledQuantity,
         // cast( ( OrderQuantity * 1000 ) * ( _BOM.ComponentQty / _BOM.BOMHeaderQuantityInBaseUnit )  as abap.dec( 15, 3 ) ) as RequiredQty,
         cast(
         case
         when OrderQuantityUnit = 'KG'
         then
         OrderQuantity
         * ( _BOM.ComponentQty / _BOM.BOMHeaderQuantityInBaseUnit )
         when OrderQuantityUnit = 'TO'
         then
         OrderQuantity
         * 1000
         * ( _BOM.ComponentQty / _BOM.BOMHeaderQuantityInBaseUnit )
         else
         0
         end
         as abap.dec(15,3)
         )                                                                                                                 as RequiredQty

}
