@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Material Stock Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_MATERIALSTOCKDETAILS
  as projection on ZD_MATERIALSTOCKDETAILS
{
  key Product,
  key Batch,
  key SO,
  key SOItem,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
  key MatlWrhsStkQtyInMatlBaseUnit,
      FGBatch,
      MaterialBaseUnit,
      CustomerName,
      AllocateQty,
      StorageLocation,
      UnrestrictedStockQty,
      RestrictedQty,
      
      //Added by E022 23-03-2026
      BlockedStockQty,
      QualityStockQty
      
}
