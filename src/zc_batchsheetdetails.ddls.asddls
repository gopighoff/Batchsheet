@AbapCatalog.sqlViewName: 'Z_BATCHDETAILS'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Batch Details'
@Metadata.ignorePropagatedAnnotations: true
define view ZC_BATCHSHEETDETAILS
  as select from ZR_SALESORDER as _ProductSalesOrder
{
  key _ProductSalesOrder.Productionorder,
  key _ProductSalesOrder.Smpno,
  key _ProductSalesOrder.Soitmid,
      sum(_ProductSalesOrder._root.Orderqty) as Orderqty,
      sum(_ProductSalesOrder._root.Balanceqty) as Balanceqty,
      max(_ProductSalesOrder._root.Epgrade) as Epgrade,
      max(_ProductSalesOrder._root.FGBatchNo) as Carrierbatchno,
      max(_ProductSalesOrder._root.Releaseact) as Releaseact,
      max(_root.BatchStatus) as BatchStatus,
      max(_ProductSalesOrder.Status) as status,
      max(_SalesOrderItm._SoldToParty.BPCustomerFullName) as CustomerName
}
where _ProductSalesOrder.Status = '02'
group by _ProductSalesOrder.Productionorder, _ProductSalesOrder.Smpno, _ProductSalesOrder.Soitmid;
 