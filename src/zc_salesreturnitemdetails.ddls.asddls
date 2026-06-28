//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Return Item Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SALESRETURNITEMDETAILS
  as projection on ZD_SALESRETURNITEMDETAILS
{
  key SalesOrder,
  key SalesOrderItem,
  key Product,
      SalesOrderItemText,
      Customer,
      BPCustomerName,
      SalesOrderDate,
      RequestedDeliveryDate,
      SalesOrganization,
      DistributionChannel,
      DistributionChannelName,
      OverallSDProcessStatus,
      OverallSDProcessStatusDesc,
      OverallSDDocumentRejectionSts,
      OvrlSDDocumentRejectionStsDesc,
      Material,
      //@Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      OrderQuantity,
      OrderQuantityUnit,
      Plant,
      SDProcessStatus,
      SDProcessStatusDesc,
      SalesDocumentRjcnReason,
      SalesDocumentRjcnReasonName,
      SDDocumentRejectionStatus,
      SDDocumentRejectionStatusDesc,
      CreationDate,
      CreationTime,
      Country,
      SalesOrderType,
      SalesOrderTypeName,
      PersonID,
      PersonFullName,
      CreatedByUser,
      CreatedByUserName,
      ProductGroup,
      PurchaseOrderByCustomer,
      CustomerPurchaseOrderDate,
      LabelAs,
      PrintInstructions,
      HoldReason,
      BillOfMaterial,
      AccCategory,
      SalesOrderCreationIdentity
}
