//@AbapCatalog.sqlViewName: 'Z_SALSORDERLIST'
//@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Order Item Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

@VDM.viewType: #BASIC
define root view entity ZD_SALESORDERITEMDETAILS
  as select from I_SalesDocumentItem
  association [0..1] to ZD_OUTBNDDELIVERYTOTALDELYQTY  as _OutboundTotalDeliveredQty on  $projection.SalesOrder     = _OutboundTotalDeliveredQty.ReferenceSDDocument
                                                                                     and $projection.SalesOrderItem = _OutboundTotalDeliveredQty.ReferenceSDDocumentItem
  association [0..1] to ZD_BATCHDETAILSWITHSTOCKTOTAL  as _BatchsheetwithQuantity    on  $projection.Product = _BatchsheetwithQuantity.Product

  association [0..1] to E_SalesDocumentItemBasic       as _SalesItemExt              on  $projection.SalesOrder     = _SalesItemExt.SalesDocument
                                                                                     and $projection.SalesOrderItem = _SalesItemExt.SalesDocumentItem
  association [0..*] to ZC_SALESORDERITEMWITHBOMHEADER as _BillofMaterial            on  $projection.SalesOrder     = _BillofMaterial.SalesOrder
                                                                                     and $projection.SalesOrderItem = _BillofMaterial.SalesOrderItem
  association [0..1] to ZD_PRODUCTIONORDERSTATUS       as _ProductionOrderStatus     on  $projection.SalesOrder     = _ProductionOrderStatus.SalesOrder
                                                                                     and $projection.SalesOrderItem = _ProductionOrderStatus.SalesOrderItem
  association [0..1] to ZD_OPENOUTBNDDELIVERYTOTALQTY  as _OpenODQty                 on  $projection.Product = _OpenODQty.ODProduct
  association [0..1] to ZD_SALESORDERITEMSCHEDULEDATE  as _ScheduleDate              on  $projection.SalesOrder     = _ScheduleDate.SalesDocument
                                                                                     and $projection.SalesOrderItem = _ScheduleDate.SalesDocumentItem
{
  key I_SalesDocumentItem.SalesDocument                                                                         as SalesOrder,
  key I_SalesDocumentItem.SalesDocumentItem                                                                     as SalesOrderItem,
  key Product                                                                                                   as Product,

      max(SalesDocumentItemText)                                                                                as SalesOrderItemText,
      max(
      ltrim( cast( _SoldToParty.Customer as abap.char(10) ), '0' )
      )                                                                                                         as Customer,
      max(_SoldToParty.BPCustomerName)                                                                          as BPCustomerName,

      max(_SalesDocument.SalesDocumentDate)                                                                     as SalesOrderDate,
      max(_ScheduleDate.DeliveryDate)                                                                           as RequestedDeliveryDate,

      max(SalesOrganization)                                                                                    as SalesOrganization,
      max(DistributionChannel)                                                                                  as DistributionChannel,
      max(_DistributionChannel._Text[ Language = 'E' ].DistributionChannelName)                                 as DistributionChannelName,
      max(_SalesDocument.OverallSDProcessStatus)                                                                as OverallSDProcessStatus,
      max(_SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc)            as OverallSDProcessStatusDesc,
      max(_SalesDocument.OverallSDDocumentRejectionSts)                                                         as OverallSDDocumentRejectionSts,
      max(_SalesDocument._OverallSDDocumentRejectionSts._Text[ Language = 'E' ].OvrlSDDocumentRejectionStsDesc) as OvrlSDDocumentRejectionStsDesc,
      max(Material)                                                                                             as Material,

      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      case
      when OrderQuantityUnit = 'TO'
      then cast( max( OrderQuantity ) * 1000 as abap.dec(15,3) )
      else
      cast( max( OrderQuantity ) as abap.dec(15,3) )
      end                                                                                                       as OrderQuantity,
      OrderQuantityUnit,
      max(Plant)                                                                                                as Plant,
      max(SDProcessStatus)                                                                                      as SDProcessStatus,
      max(_SDProcessStatus._Text[ Language = 'E' ].SDProcessStatusDesc)                                         as SDProcessStatusDesc,
      max(SalesDocumentRjcnReason)                                                                              as SalesDocumentRjcnReason,
      max(_SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName)                         as SalesDocumentRjcnReasonName,
      max(SDDocumentRejectionStatus)                                                                            as SDDocumentRejectionStatus,
      max(_SDDocumentRejectionStatus._Text[ Language = 'E' ].SDDocumentRejectionStatusDesc)                     as SDDocumentRejectionStatusDesc,
      max(CreationDate)                                                                                         as CreationDate,
      max(CreationTime)                                                                                         as CreationTime,
      max(_SalesDocument._SoldToParty.Country)                                                                  as Country,
      max(_SalesDocument.SalesDocumentType)                                                                     as SalesOrderType,
      max(_SalesDocument._SalesDocumentType._Text[ Language = 'E' ].SalesDocumentTypeName)                      as SalesOrderTypeName,
      max(_SalesEmployee.Person)                                                                                as PersonID,
      max(_SalesEmployee.PersonFullName)                                                                        as PersonFullName,
      max(_SalesDocument.CreatedByUser)                                                                         as CreatedByUser,
      max(_SalesDocument._CreatedByUser.UserDescription)                                                        as CreatedByUserName,
      max(ProductGroup)                                                                                         as ProductGroup,
      max(_SalesDocument.PurchaseOrderByCustomer)                                                               as PurchaseOrderByCustomer,
      max(_SalesDocument.CustomerPurchaseOrderDate)                                                             as CustomerPurchaseOrderDate,

      _OutboundTotalDeliveredQty.EntryUnit                                                                      as EntryUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      case
      when _OutboundTotalDeliveredQty.EntryUnit = 'TO'
      then cast (max(_OutboundTotalDeliveredQty.QuantityInBaseUnit) * 1000 as abap.dec(15,3) )
      else
      cast (max(_OutboundTotalDeliveredQty.QuantityInBaseUnit) as abap.dec(15,3) )
      end                                                                                                       as QuantityInBaseUnit,

      cast ( max(_BatchsheetwithQuantity.MatlWrhsStkQtyInMatlBaseUnit)  as abap.dec(15,3) )                     as OnHandqty,
      max(_OpenODQty.ODProduct)                                                                                 as ODProduct,


      cast( max(_OpenODQty.OpenDeliveryQuantity) as abap.dec(15,3) )                                            as DeliveryOpenQuantity,

      cast(
         cast(
            coalesce(max( _BatchsheetwithQuantity.MatlWrhsStkQtyInMatlBaseUnit ),0)
           as abap.dec(15,3)
         )
       - cast(
      coalesce( max( _OpenODQty.OpenDeliveryQuantity ), 0 )
      as abap.dec(15,3)
      )
      as abap.dec(15,3)
      )                                                                                                         as BalanceQuantity,


      max(_SalesItemExt.YY1_LabelAs_SDI)                                                                        as LabelAs,
      max(_SalesItemExt.YY1_PrintInstructions_SDI)                                                              as PrintInstructions,
      max(_SalesItemExt.YY1_HoldReason_SDI)                                                                     as HoldReason,
      case
      when max(_SalesItemExt.YY1_NonProductionRelev_SDI) = 'X' then 'Yes'
      else 'No'
      end                                                                                                       as NonProductionRelevant,
      max(_BillofMaterial.BillofMaterial)                                                                       as BillOfMaterial,

      max(_ProductionOrderStatus.PrdOrderStatus)                                                                as ProductionOrderStatus,

      max( _SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName )                       as RejectReason,

      case
      when max( _SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName ) <> ''
      then cast( 'HOLD' as abap.char(100) )
      else cast( 'RMCHECKED' as abap.char(100) )
      end                                                                                                       as RMCheck,
      max(MatlAccountAssignmentGroup)                                                                           as AccCategory,

      case

       when max( _SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName ) = 'Closed'
        then cast( 'Closed' as abap.char(100) )

      when max( _SalesDocumentRjcnReason._Text[ Language = 'E' ].SalesDocumentRjcnReasonName ) <> ''
        then cast( 'On Hold' as abap.char(100) )
      when ( max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'Open'
      or max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'In Process' )
      and max( _DeliveryStatus._Text[ Language = 'E' ].DeliveryStatusDescription ) = 'Not Delivered'
        then cast( 'New Order' as abap.char(100) )
      when ( max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'In Process' or max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'Completed' )
      and ( max(_OutboundTotalDeliveredQty.QuantityInBaseUnit ) is null or max(_OutboundTotalDeliveredQty.QuantityInBaseUnit ) <= 0 )
        then cast( 'Delivery Created' as abap.char(100) )
      when ( max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'In Process' or max( _SalesDocument._OverallSDProcessStatus._Text[ Language = 'E' ].OverallSDProcessStatusDesc ) = 'Completed' )
      and ( max(OrderQuantity) > max(_OutboundTotalDeliveredQty.QuantityInBaseUnit) )
        then cast( 'Partially Delivered' as abap.char(100) )
      when max(OrderQuantity) = max(_OutboundTotalDeliveredQty.QuantityInBaseUnit)
        then cast( 'Fully Delivered' as abap.char(100) )
      end                                                                                                       as SalesOrderStatus,
      cast(concat(max(CreationDate) , max(CreationTime) ) as timestamp)                                         as SalesOrderCreationIdentity
//again move to test v3

}
group by
  I_SalesDocumentItem.SalesDocument,
  I_SalesDocumentItem.SalesDocumentItem,
  Product,
  OrderQuantityUnit,
  _SalesDocument.SalesDocumentType,
  _OutboundTotalDeliveredQty.EntryUnit
having
  _SalesDocument.SalesDocumentType = 'TA'
