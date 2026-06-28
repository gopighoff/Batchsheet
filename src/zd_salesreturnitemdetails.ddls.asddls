//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Return Item Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_SALESRETURNITEMDETAILS
  as select from I_SalesDocumentItem
  association [0..*] to ZC_SALESORDERITEMWITHBOMHEADER as _BillofMaterial on  $projection.SalesOrder     = _BillofMaterial.SalesOrder
                                                                          and $projection.SalesOrderItem = _BillofMaterial.SalesOrderItem
  association [0..1] to E_SalesDocumentItemBasic       as _SalesItemExt   on  $projection.SalesOrder     = _SalesItemExt.SalesDocument
                                                                          and $projection.SalesOrderItem = _SalesItemExt.SalesDocumentItem
  association [0..1] to ZD_SALESORDERITEMSCHEDULEDATE  as _ScheduleDate   on  $projection.SalesOrder     = _ScheduleDate.SalesDocument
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
      max(_ScheduleDate.DeliveryDate)                                                                          as RequestedDeliveryDate,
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
      max(_SalesDocument.CreationDate)                                                                          as CreationDate,
      max(_SalesDocument.CreationTime)                                                                          as CreationTime,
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

      max(_SalesItemExt.YY1_LabelAs_SDI)                                                                        as LabelAs,
      max(_SalesItemExt.YY1_PrintInstructions_SDI)                                                              as PrintInstructions,
      max(_SalesItemExt.YY1_HoldReason_SDI)                                                                     as HoldReason,
      max(_BillofMaterial.BillofMaterial)                                                                       as BillOfMaterial,
      
      max(MatlAccountAssignmentGroup)                                                                           as AccCategory,
       cast(concat(max(_SalesDocument.CreationDate) , max(_SalesDocument.CreationTime) ) as timestamp)           as SalesOrderCreationIdentity
      



}
group by
  I_SalesDocumentItem.SalesDocument,
  I_SalesDocumentItem.SalesDocumentItem,
  Product,
  OrderQuantityUnit,
  _SalesDocument.SalesDocumentType
having
  _SalesDocument.SalesDocumentType = 'CBAR'
