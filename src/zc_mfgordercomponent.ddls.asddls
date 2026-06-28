@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manufacturing Order Component'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZC_MFGORDERCOMPONENT as select from I_MfgOrderOperationComponent
association [0..1] to I_Batch  as _batchsupplier        on $projection.Batch = _batchsupplier.Batch
and $projection.Material = _batchsupplier.Material and $projection.Plant = _batchsupplier.Plant
{
    key Reservation,
    key ReservationItem,
    key RecordType,
    MaterialGroup,
    Material,
    Plant, 
    ManufacturingOrderCategory,
    ManufacturingOrderType,
    ManufacturingOrder,
    ManufacturingOrderSequence,
    MfgOrderSequenceCategory,
    BaseUnit,
     @Semantics.quantity.unitOfMeasure: 'BaseUnit'
 RequiredQuantity,
    ManufacturingOrderOperation_2,
    ProductionPlant,
    OrderInternalBillOfOperations,
    OrderIntBillOfOperationsItem,
    AssemblyMRPController,
    ProductionSupervisor,
    OrderObjectInternalID,
    MatlCompRequirementDate,
    MatlCompRequirementTime,
    LatestRequirementDate,
    MfgOrderActualReleaseDate,
    ReservationItemCreationCode,
    ReservationIsFinallyIssued,
    MatlCompIsMarkedForDeletion,
    MaterialComponentIsMissing,
    IsBulkMaterialComponent,
    MatlCompIsMarkedForBackflush,
    MatlCompIsTextItem,
    MaterialPlanningRelevance,
    MatlCompIsConfigurable,
    MaterialComponentIsClassified,
    MaterialCompIsIntraMaterial,
    MaterialIsDirectlyProduced,
    MaterialIsDirectlyProcured,
    LongTextLanguageCode,
    LongTextExists,
    RequirementType,
    SalesOrder,
    SalesOrderItem,
  
    WBSElementInternalID_2,
    ProductConfiguration,
    ChangeNumber,
    MaterialRevisionLevel,
    EffectivityParameterVariant,
    SortField,
    MaterialComponentSortText,
    ObjectInternalID,
    BillOfMaterialCategory,
  
    BillOfMaterialInternalID_2,
    BillOfMaterialVariantUsage,
    BillOfMaterialVariant,
   
    BOMItem,
    BillOfMaterialVersion,
    BOMItemInternalChangeCount,
    InheritedBOMItemNode,
    BOMItemCategory,
    BillOfMaterialItemNumber_2,
    BOMItemDescription,
    BOMItemText2,
    BOMExplosionDateID,
    PurchasingInfoRecord,
    PurchasingGroup,
    PurchaseRequisition,
    PurchaseRequisitionItem,
    PurchaseOrder,
    PurchaseOrderItem,
    PurchaseOrderScheduleLine,
    Supplier,
    DeliveryDurationInDays,
    MaterialGoodsReceiptDuration,
    
    NumberOfOperationPriceUnits,
    GoodsMovementIsAllowed,
    StorageLocation,
    DebitCreditCode,
    GoodsMovementType,
    InventorySpecialStockType,
    InventorySpecialStockValnType,
    ConsumptionPosting,
    SupplyArea,
    GoodsRecipientName,
    UnloadingPointName,
    StockSegment,
    RequirementSegment,
    Batch,
    BatchEntryDeterminationCode,
    BatchSplitType,
    BatchMasterReservationItem,
    BatchClassification,
    MaterialStaging,
    Warehouse,
    StorageType,
    StorageBin,
    MaterialCompIsCostRelevant,
    BusinessArea,
    CompanyCode,
    GLAccount,
    FunctionalArea,
    ControllingArea,
    AccountAssignmentCategory,
 _batchsupplier.BatchBySupplier as SupplierBatch,
    CommitmentItemShortID,
    FundsCenter,

    MaterialCompIsVariableSized,
cast(
    case 
        when BatchSplitType = '2' then 'X'
        when Batch is not initial and BatchMasterReservationItem = '0000' then 'X'
        else ''
    end 
as abap.char(1)) as IsSplitBatch,

 
    _batchsupplier
}
