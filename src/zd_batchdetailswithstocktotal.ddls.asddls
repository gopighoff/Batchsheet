//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Batch Details With Stock Total'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_BATCHDETAILSWITHSTOCKTOTAL
  as select from I_MaterialStock_2 as _MaterialStock
{
  key _MaterialStock.Material                          as Product,

      _MaterialStock.MaterialBaseUnit                  as MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum(MatlWrhsStkQtyInMatlBaseUnit) as MatlWrhsStkQtyInMatlBaseUnit
}
where
  (
       _MaterialStock.InventoryStockType = '01'
    or _MaterialStock.InventoryStockType = '02'
    or _MaterialStock.InventoryStockType = '07'
  )
group by
  _MaterialStock.Material,
  _MaterialStock.MaterialBaseUnit
