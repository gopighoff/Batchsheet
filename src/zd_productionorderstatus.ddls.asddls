//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Production Order Status'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_PRODUCTIONORDERSTATUS
  as select from    I_SalesDocumentItem  as SalesOrder
    left outer join ZC_BATCHSHEETDETAILS as NewBatchSheet     on  SalesOrder.SalesDocument     = NewBatchSheet.Smpno
                                                              and SalesOrder.SalesDocumentItem = NewBatchSheet.Soitmid
                                                              and (
                                                                 NewBatchSheet.BatchStatus     = ''
                                                                 or NewBatchSheet.BatchStatus  = 'H'
                                                               )
    left outer join ZC_BATCHSHEETDETAILS as ReleaseBatchSheet on  SalesOrder.SalesDocument      = ReleaseBatchSheet.Smpno
                                                              and SalesOrder.SalesDocumentItem  = ReleaseBatchSheet.Soitmid
                                                              and ReleaseBatchSheet.BatchStatus = 'R'
    left outer join ZC_BATCHSHEETDETAILS as GmpsBatchSheet    on  SalesOrder.SalesDocument     = GmpsBatchSheet.Smpno
                                                              and SalesOrder.SalesDocumentItem = GmpsBatchSheet.Soitmid
                                                              and GmpsBatchSheet.BatchStatus   = 'G'
    left outer join ZC_BATCHSHEETDETAILS as ComBatchSheet     on  SalesOrder.SalesDocument     = ComBatchSheet.Smpno
                                                              and SalesOrder.SalesDocumentItem = ComBatchSheet.Soitmid
                                                              and ComBatchSheet.BatchStatus    = 'C'
{
  key SalesOrder.SalesDocument     as SalesOrder,
  key SalesOrder.SalesDocumentItem as SalesOrderItem,

      case
        when count( distinct NewBatchSheet.Productionorder ) > 0
        then 'BATCH SHEET CREATED'
        when count( distinct ReleaseBatchSheet.Productionorder ) > 0
        then 'RELEASED'
        when count( distinct GmpsBatchSheet.Productionorder ) > 0
        then 'RM ISSUED'
        when count( distinct ComBatchSheet.Productionorder ) > 0
        then 'COMPLETED'
        else 'NEW ORDER'
      end                          as PrdOrderStatus
}
group by
  SalesOrder.SalesDocument,
  SalesOrder.SalesDocumentItem
