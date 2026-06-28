@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Material Stock Details'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZD_MATERIALSTOCKDETAILS
  as select from ZD_BATCHDETAILSWITHSTOCK as _Stock
{
  key       _Stock.Product                      as Product,
  key       _Stock.Batch,
  key       _Stock.SO,
  key       _Stock.SOItem,
             @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
  key       _Stock.MatlWrhsStkQtyInMatlBaseUnit as MatlWrhsStkQtyInMatlBaseUnit,
            _Stock.FGBatch,
            _Stock.MaterialBaseUnit,
            _Stock.CustomerFullName             as CustomerName,
            _Stock.AllocateQty,
            _Stock.StorageLocation,
            _Stock.UnrestrictedStockQty,
            _Stock.RestrictedQty,
            
            //Added by E022 23-03-2026
            _Stock.BlockedStockQty,
            _Stock.QualityStockQty
            
}
