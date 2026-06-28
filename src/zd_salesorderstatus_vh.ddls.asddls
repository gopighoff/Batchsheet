@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Valuehelp - Sales Order Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
sizeCategory: #S,
dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZD_SALESORDERSTATUS_VH as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name:
'ZD_SALESORDERSTATUS') {
@UI.hidden: true
key domain_name,
@UI.hidden: true
key value_position,
@UI.hidden: true 
@Semantics.language: true
key language,
 
@EndUserText.label: 'Sales Order Status'
value_low,
@EndUserText.label: 'Sales Order Status Description' // status description
@Semantics.text: true
text
}
