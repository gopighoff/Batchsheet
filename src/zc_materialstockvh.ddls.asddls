@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Valuehelp - Carrier Batch'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_MATERIALSTOCKVH as select from I_MaterialStock_2 
{
    key Material,
//    key Plant,
//    key StorageLocation,
    key Batch
//    key Supplier,
//    key SDDocument,
//    key SDDocumentItem,
//    key WBSElementInternalID, 
//    key Customer,
//    key SpecialStockIdfgStockOwner,
//    key InventoryStockType,
//    key InventorySpecialStockType,
//    key FiscalYearVariant,
//    key MatlDocLatestPostgDate,
//    key MaterialBaseUnit,
//    key CostEstimate,
//    key ResourceID,
//    CompanyCode,
//     @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//    MatlWrhsStkQtyInMatlBaseUnit,
//         @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//    MatlCnsmpnQtyInMatlBaseUnit,
//         @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//    MatlStkIncrQtyInMatlBaseUnit
   //      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//    MatlStkDecrQtyInMatlBaseUnit,
//    /* Associations */
//    _CompanyCode,
//    _CurrentInvtryPrice,
//    _Customer,
//    _InventoryPriceByPeriodEndDate,
//    _InventorySpecialStockType,
//    _InventoryStockType,
//    _InvtryPrcBasicByPeriodEndDate,
//    _Material,
//    _Plant,
//    _ResourceBasic,
//    _SpclStkIdfgWBSElmntBasicData,
//    _SpecialStockIdfgStockOwner,
//    _StorageLocation,
//    _Supplier,
//    _UnitOfMeasure

}
