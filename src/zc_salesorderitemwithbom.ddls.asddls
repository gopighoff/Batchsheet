@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Order Item Details With BOM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SALESORDERITEMWITHBOM
  as projection on ZD_SALESORDERITEMWITHBOM
{
  key         Product,

  key         SalesOrder,
  key         SalesOrderItem,
  key         EpGradeBOM,
  key         RawMaterial,
              SalesOrderItemText,
              EpGrade,
              EpGradeVariant,
              @Semantics.quantity.unitOfMeasure: 'ComponentQtyUnit'
              ComponentQty,
              ComponentQtyUnit,
              @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
              BOMHeaderQuantityInBaseUnit,
              BOMHeaderBaseUnit,
              ProductDescription,
              ScaledQuantity,
              RequiredQty
}
