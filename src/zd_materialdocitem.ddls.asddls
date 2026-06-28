@AbapCatalog.sqlViewName: 'ZMATERIALDOCQRY'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document Item - Consumed Qty'
@Metadata.ignorePropagatedAnnotations: true
define view ZD_MATERIALDOCITEM as select from I_MaterialDocumentItem_2
{
    
    key MaterialDocument,
    key MaterialDocumentItem,
    Material,
    Plant,
    StorageLocation,
  
 
    Batch,

    QuantityInEntryUnit,
    EntryUnit,   
    ManufacturingOrder,
    ManufacturingOrderItem
   
   
}
where  GoodsMovementType = '261'
