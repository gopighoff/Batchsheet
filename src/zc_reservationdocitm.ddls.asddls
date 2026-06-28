@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Reservation Document Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZC_RESERVATIONDOCITM 
  as select from I_ReservationDocumentItem
{
    key Plant,
    key StorageLocation,
    key Product,

    Batch as Batch,

BaseUnit,
    @Semantics.quantity.unitOfMeasure: 'BaseUnit'
    sum(ResvnItmRequiredQtyInBaseUnit) as ReservedQty
}
where ReservationItemIsFinallyIssued <> 'X' and ReservationItmIsMarkedForDeltn <> 'X'
group by Product, Plant, StorageLocation,BaseUnit,Batch


