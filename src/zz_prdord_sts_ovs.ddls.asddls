@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Profit Center Upload Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZZ_PRDORD_STS_OVS
as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:
'ZD_PRODUCTIONORDERSTATUS') {
@UI.hidden: true
key domain_name,
@UI.hidden: true
key value_position,
@UI.hidden: true 
@Semantics.language: true
key language,
 
@EndUserText.label: 'Production Order Status'
value_low,
@EndUserText.label: 'Production Order Status Description' // status description
@Semantics.text: true
text
}
