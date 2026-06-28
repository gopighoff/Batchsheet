@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Sales Order Item Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@VDM.viewType: #BASIC
define root view entity ZC_SALESORDERITEMDETAILS
  as projection on ZD_SALESORDERITEMDETAILS
{
  key       SalesOrder,
  key       SalesOrderItem,
  key       Product,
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
            EntryUnit,
            //@Semantics.quantity.unitOfMeasure: 'EntryUnit'
            QuantityInBaseUnit,
            OnHandqty,
            DeliveryOpenQuantity,
            BalanceQuantity,
            ODProduct,
            LabelAs,
            PrintInstructions,
            HoldReason,
            NonProductionRelevant,
            BillOfMaterial,
            ProductionOrderStatus,
            RejectReason,
            RMCheck,
            AccCategory,
            SalesOrderStatus,
            SalesOrderCreationIdentity
            
            //again move to test v3
}
