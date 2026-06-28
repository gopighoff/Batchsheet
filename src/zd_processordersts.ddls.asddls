@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Process Order Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZD_PROCESSORDERSTS

  as select from I_MfgOrderWithStatus
    association[0..1] to I_ManufacturingOrder as _MfgOrder
      on $projection.ManufacturingOrder = _MfgOrder.ManufacturingOrder
{
     key ManufacturingOrder,

  _MfgOrder.Product,
  ManufacturingOrderType,

  @Semantics.quantity.unitOfMeasure: 'ProductionUnit'
  _MfgOrder.MfgOrderPlannedTotalQty,

  _MfgOrder.ProductionUnit,
  _MfgOrder.MfgOrderPlannedStartDate,
  ProductionPlant,

  OrderIsCreated
}

