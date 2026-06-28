@EndUserText.label: 'Create Batchsheet Data'

define root abstract entity ZD_CreateBatchData
{
   
@Consumption.valueHelpDefinition: [{ entity:{name: 'ZD_MFGORDERWITHSTATUS', element: 'ManufacturingOrder'} }] 

    @EndUserText.label: 'Order ID'
    orderid  : aufnr;
@Consumption.valueHelpDefinition: [{ entity:{name: 'ZD_BATCHSHEET_VH', element: 'Productionorder'} }] 

    @EndUserText.label: 'Copy From Batch Sheet'
    copyfrom   : aufnr;
}
 