@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PROJECTION'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_PARKINGSLOT as projection on ZR_PARKINGSLOT
{
    key SlotUuid,
    SlotId,
    VehicleType,
    IsOccupied,
    PriorityScore,
    LastChangedAt
}
