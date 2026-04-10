CLASS lhc_ParkingSlot DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR ParkingSlot RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ParkingSlot RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ParkingSlot RESULT result.

    METHODS occupySlot FOR MODIFY
      IMPORTING keys FOR ACTION ParkingSlot~occupySlot RESULT result.

ENDCLASS.

CLASS lhc_ParkingSlot IMPLEMENTATION.

  METHOD get_instance_features.
    " Read the occupancy status to decide if the 'occupySlot' action should be enabled
    READ ENTITIES OF ZR_PARKINGSLOT IN LOCAL MODE
      ENTITY ParkingSlot
      FIELDS ( IsOccupied ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_slots).

    result = VALUE #( FOR slot IN lt_slots (
        %tky = slot-%tky
        %action-occupySlot = COND #( WHEN slot-IsOccupied = 'X'
                                     THEN if_abap_behv=>fc-o-disabled
                                     ELSE if_abap_behv=>fc-o-enabled )
    ) ).
  ENDMETHOD.

  METHOD get_instance_authorizations.
    " Placeholder for instance-level security (e.g., check if user belongs to a specific parking zone)
  ENDMETHOD.

  METHOD get_global_authorizations.
    " Placeholder for global security (e.g., check if user has 'Update' permissions)
  ENDMETHOD.

  METHOD occupySlot.
    " --- UNIQUE FUNCTIONALITY: Smart Assessment Logic ---

    " 1. Read current data
    READ ENTITIES OF ZR_PARKINGSLOT IN LOCAL MODE
      ENTITY ParkingSlot
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_slots).

    " 2. Calculate priority and update occupancy
    " Logic: EV = 10, SUV = 95, SEDAN = 10
    MODIFY ENTITIES OF ZR_PARKINGSLOT IN LOCAL MODE
      ENTITY ParkingSlot
      UPDATE FIELDS ( IsOccupied PriorityScore )
      WITH VALUE #( FOR slot IN lt_slots (
          %tky          = slot-%tky
          IsOccupied    = 'X'
          PriorityScore = SWITCH #( slot-VehicleType
                                     WHEN 'EV'      THEN 1
                                     WHEN 'SEDAN'     THEN 100
                                     WHEN 'HATCHBACK' THEN 75
                                     WHEN 'SUV' THEN 90
                                     ELSE 10 )
      ) )
      REPORTED DATA(lt_reported)
      FAILED DATA(lt_failed).

    " 3. Fill the result parameter to refresh the UI
    READ ENTITIES OF ZR_PARKINGSLOT IN LOCAL MODE
      ENTITY ParkingSlot
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_updated_slots).

    result = VALUE #( FOR updated IN lt_updated_slots ( %tky = updated-%tky %param = updated ) ).
  ENDMETHOD.

ENDCLASS.
