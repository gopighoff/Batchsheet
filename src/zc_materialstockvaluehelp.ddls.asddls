@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help for Material Stock'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Search.searchable: true
define view entity ZC_MATERIALSTOCKVALUEHELP
  as select from I_MaterialStock_2
  association [0..1] to I_Batch              as _BatchMaster on  $projection.Batch    = _BatchMaster.Batch
                                                             and $projection.Plant    = _BatchMaster.Plant
                                                             and $projection.Material = _BatchMaster.Material
  association [0..1] to ZC_RESERVATIONDOCITM as _ReserveItem on  $projection.Batch    = _ReserveItem.Batch
                                                             and $projection.Plant    = _ReserveItem.Plant
                                                             and $projection.Material = _ReserveItem.Product
  //association[0..1] to I_ReservationDocumentItem as _ReserveItem on $projection.Batch = _ReserveItem.Batch
  //and $projection.Plant = _ReserveItem.Plant
  //and $projection.Material = _ReserveItem.Product
{
      @EndUserText.label: 'Material'
    
  key Material,
  key Plant,
      @EndUserText.label: 'Storage Location'
  key StorageLocation,
      @EndUserText.label: 'Batch'
       @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
 
  key Batch,
      @EndUserText.label: 'Supplier'

      max(Supplier)                             as Supplier,
       @EndUserText.label: 'Supplier Batch'
      max(_BatchMaster.BatchBySupplier)         as SupplierBatch,
       @EndUserText.label: 'Stock Quantity'

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum(MatlWrhsStkQtyInMatlBaseUnit)         as StockQuantity,
      MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @EndUserText.label: 'Reserved Quantity'
      max(_ReserveItem.ReservedQty)             as ReservedQty,
    
      @EndUserText.label: 'ShelfLife Expiration Date'
      max(_BatchMaster.ShelfLifeExpirationDate) as ShelfLifeExpirationDate,
      @EndUserText.label: 'Manufacture Date'
      max(_BatchMaster.ManufactureDate)         as ManufactureDate,
       @EndUserText.label: 'Company Code'
      max(CompanyCode)                          as CompanyCode,
     
      /* Associations */

      _BatchMaster,
      _ReserveItem

}
where StorageLocation = 'EP01' and
      InventoryStockType = '01'
  and Batch              is not initial // and _ReserveItem.ReservationItemIsFinallyIssued <> 'X'
//and _ReserveItem.ReservationItmIsMarkedForDeltn <> 'X'
group by
  Material,
  Plant,
  StorageLocation,
  Batch,
  MaterialBaseUnit

  having sum(MatlWrhsStkQtyInMatlBaseUnit ) > 0 
