//@AbapCatalog.sqlViewName: 'Z_BILLOFMATERIAL'
//@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bill of Material Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZD_BILLOFMATERIALDETAILS
  as select from I_MaterialBOMLinkDEX_2
  association [0..*] to I_BillOfMaterialItemDEX_3   as _BillofMaterialItem  on $projection.EpGradeBOM = _BillofMaterialItem.BillOfMaterial
  association [0..1] to I_BillOfMaterialHeaderDEX_2 as _BillofMatrialHeader on $projection.EpGradeBOM = _BillofMatrialHeader.BillOfMaterial
  association [0..1] to I_ProductDescription_2 as _ProductDescription on $projection.RawMaterial = _ProductDescription.Product
{
  key BillOfMaterial                                 as EpGradeBOM,
      Material                                       as EpGrade,
      BillOfMaterialVariant                          as EpGradeVariant,
      _BillofMaterialItem.BillOfMaterialComponent    as RawMaterial,
      @Semantics.quantity.unitOfMeasure: 'ComponentQtyUnit'
      _BillofMaterialItem.BillOfMaterialItemQuantity as ComponentQty,
      _BillofMaterialItem.BillOfMaterialItemUnit     as ComponentQtyUnit,
      @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
      _BillofMatrialHeader.BOMHeaderQuantityInBaseUnit,
      _BillofMatrialHeader.BOMHeaderBaseUnit,
      _ProductDescription

}
where Material is not initial
