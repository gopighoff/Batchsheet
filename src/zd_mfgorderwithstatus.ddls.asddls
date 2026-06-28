@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Valuehelp - Manufacturing Order'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZD_MFGORDERWITHSTATUS as select from I_MfgOrderWithStatus
//define view entity ZD_MFGORDERWITHSTATUS as select from I_MfgOrderStdVH
//association[0..1] to I_MfgOrderWithStatus as _STS on $projection.ManufacturingOrder = _STS.ManufacturingOrder
association[0..1] to I_ManufacturingOrder as _MfgOrder on $projection.ManufacturingOrder = _MfgOrder.ManufacturingOrder
{ 
    key ManufacturingOrder,
 
   _MfgOrder.Product,
ManufacturingOrderType,
   @Semantics.quantity.unitOfMeasure: 'ProductionUnit'
_MfgOrder.MfgOrderPlannedTotalQty,
_MfgOrder.ProductionUnit,
_MfgOrder.MfgOrderPlannedStartDate,
    ProductionPlant,
    @Consumption.filter.hidden: true

OrderIsCreated
    //_STS.OrderIsCreated as IsCreated
}
where  OrderIsCreated = 'X'
 