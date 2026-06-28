@EndUserText.label: 'Abstract Entity for Get Key'

define  abstract entity ZABS_ProductionOrder 
{
    key  productionorder : aufnr;
     key machine        : abap.sstring(8);
     key epgrade        : matnr;
}

