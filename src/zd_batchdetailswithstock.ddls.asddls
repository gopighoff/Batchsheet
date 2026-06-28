@AbapCatalog.sqlViewName: 'Z_BATCHWITHSTOCK'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Batch Details With Stock'
@Metadata.ignorePropagatedAnnotations: true
define view ZD_BATCHDETAILSWITHSTOCK
  as select from    I_MaterialStock_2 as _MaterialStock
    left outer join ZR_SALESORDER     as _SalesOrderDetails on  _MaterialStock.Batch    = _SalesOrderDetails.FGBatchNo
                                                            and _MaterialStock.Material = _SalesOrderDetails.Epgrade

{
  key _MaterialStock.Material                                        as Product,
  key _MaterialStock.Batch                                           as Batch,
      _SalesOrderDetails.FGBatchNo                                   as FGBatch,
      max(_SalesOrderDetails._SalesOrderItm._SalesOrder.SoldToParty) as customer,
      max(_SalesOrderDetails.Customer)                               as CustomerFullName,
      _MaterialStock.Plant                                           as Plant,
      _MaterialStock.StorageLocation                                 as StorageLocation,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum(_MaterialStock.MatlWrhsStkQtyInMatlBaseUnit)               as MatlWrhsStkQtyInMatlBaseUnit,
      _MaterialStock.MaterialBaseUnit                                as MaterialBaseUnit,
      _SalesOrderDetails.Smpno                                       as SO,
      _SalesOrderDetails.Soitmid                                     as SOItem,
      _SalesOrderDetails.AllocateQty                                 as AllocateQty,
      //      =============================================================
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_1,
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_2,
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_3,
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_4,
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_5,
      _MaterialStock._UnitOfMeasure.UnitOfMeasure_E                  as MaterialBaseUnit_6,



      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit_1'

      sum(
        case
          when _MaterialStock.InventoryStockType = '01'
          then cast( _MaterialStock.MatlWrhsStkQtyInMatlBaseUnit as abap.dec(31,3) )
          else cast( 0 as abap.dec(31,3) )
        end
      )                                                              as UnrestrictedStockQty,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit_2'
      sum(
        case
          when _MaterialStock.InventoryStockType = '02'
          then cast( _MaterialStock.MatlWrhsStkQtyInMatlBaseUnit as abap.dec(31,3) )
          else cast( 0 as abap.dec(31,3) )
        end
      )                                                              as QualityStockQty,

      //@Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit_3'
      sum(
        case
          when _MaterialStock.InventoryStockType = '07'
          then cast(_MaterialStock.MatlWrhsStkQtyInMatlBaseUnit as abap.dec(31,3) )
          else cast( 0 as abap.dec(31,3) )
        end
      )                                                              as BlockedStockQty,

      //@Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit_4'
      sum(
        case
          when _MaterialStock.InventoryStockType = '02' or _MaterialStock.InventoryStockType = '07'
          then cast(_MaterialStock.MatlWrhsStkQtyInMatlBaseUnit as abap.dec(31,3) )
          else cast( 0 as abap.dec(31,3) )
        end
      )                                                              as RestrictedQty

      //            =================================================================

}
where
  (
       _MaterialStock.InventoryStockType           = '01'
    or _MaterialStock.InventoryStockType           = '02'
    or _MaterialStock.InventoryStockType           = '07'
  )
  and(
       _MaterialStock.MatlWrhsStkQtyInMatlBaseUnit > 0
    or _MaterialStock.MatlWrhsStkQtyInMatlBaseUnit is not initial
  )


group by
  _MaterialStock.Material,
  _MaterialStock.Batch,
  _MaterialStock.MaterialBaseUnit,
  _SalesOrderDetails.FGBatchNo,
  _MaterialStock.Plant,
  _MaterialStock.StorageLocation,
  _SalesOrderDetails.Smpno,
  _SalesOrderDetails.Soitmid,
  _SalesOrderDetails.AllocateQty,
  _MaterialStock._UnitOfMeasure.UnitOfMeasure_E
