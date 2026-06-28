@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK

@EndUserText.label: 'Batch Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZD_BATCHSTOCK as select from I_Batch as b
    inner join I_MaterialStock_2 as s
      on  s.Material = b.Material
      and s.Plant    = b.Plant
      and s.Batch    = b.Batch
{
  key b.Material,
  key b.Batch,
  key b.Plant,
      b.ShelfLifeExpirationDate,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      s.MatlWrhsStkQtyInMatlBaseUnit as MatlWrhsStkQtyInMatlBaseUnit,

      s.MaterialBaseUnit
}
where b.ShelfLifeExpirationDate is not null  
