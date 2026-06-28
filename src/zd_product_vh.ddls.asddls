@AbapCatalog.sqlViewName: 'ZPRDQRY'

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Valuehelp'

@Search.searchable: true
define view ZD_PRODUCT_VH  as select from I_ProductDescription_2
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key Product,
  key Language,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #LOW
      ProductDescription,
      LanguageISOCode,
      _Product.ProductType as ProductType
}
where
  Language = 'E'
