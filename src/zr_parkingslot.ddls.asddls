@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PARKING SLOT ROOT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_PARKINGSLOT as select from zdb_parking

{
    key slot_uuid as SlotUuid,
    slot_id as SlotId,
    vehicle_type as VehicleType,
    is_occupied as IsOccupied,
    priority_score as PriorityScore,
    @Semantics.systemDateTime.lastChangedAt: true
    last_changed_at as LastChangedAt
  
}
