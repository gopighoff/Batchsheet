//@AbapCatalog.sqlViewName: ''
//@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Document Type Value Help'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZD_SALESDOCUMENTTYPEVH as select from I_SalesDocumentType
{
    key SalesDocumentType,
    _Text[ Language = 'E' ].SalesDocumentTypeName as SalesDocumentTypeName
}
