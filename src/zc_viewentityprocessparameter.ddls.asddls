@AbapCatalog.sqlViewName: 'ZC_VIEWENTITY'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ProcessParameter'

define view ZC_ViewEntityProcessParameter
  with parameters
    p_batch : abap.char(10)
  as select from I_InspectionLot            as Inspection
    inner join   I_InspectionCharacteristic as Charc  on Charc.InspectionLot = Inspection.InspectionLot
    inner join   I_InspectionResult         as Result on  Result.InspectionLot            = Charc.InspectionLot
                                                      and Result.InspectionCharacteristic = Charc.InspectionCharacteristic
{
  key Inspection.Batch                                     as Batch,
  key Charc.InspectionCharacteristic                       as Characteristic,
      max(Inspection.InspectionLot) as InspectionLot,
      Charc.InspectionSpecification as InspectionSpecification,
      Charc.InspectionCharacteristic as InspectionCharacteristic,
      Charc.InspPlanOperationInternalID as InspPlanOperationInternalID,
      //avg( Result.InspectionResultMeanValue  )           as MeanValueAvg
      avg( Result.InspectionResultMeanValue as abap.fltp ) as MeanValueAvg




}
where
       Inspection.Batch              =    :p_batch
  and(
       Charc.InspectionSpecification like 'MFI%'
    or Charc.InspectionSpecification like 'PPG%'
    or Charc.InspectionSpecification like 'ASH%'
    or Charc.InspectionSpecification like 'SG%'
    or Charc.InspectionSpecification like 'PELLET'
  )
group by
  Inspection.Batch,
  Charc.InspectionCharacteristic,
  Charc.InspectionSpecification,
  Charc.InspPlanOperationInternalID
