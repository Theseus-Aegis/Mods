#include "..\script_component.hpp"
/*
 * Author: Mike
 * Selects a random location and moves units to it, area is used for getMissionLayerEntities. Used specifically for replayable missions with the current setup.
 * Stay Garrisoned is the chance for enabling AI & having AI push whoever activates the group. (To hold garrison just leave at default of 0)
 * Call from initServer.sqf
 *
 * Arguments:
 * 0: Groups <ARRAY>
 * 1: Area <STRING>
 * 2: Radius <NUMBER> (default: 40)
 * 3: Break Garrison Chance <NUMBER> (default: 0)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_groups, "Name"] call MFUNC(replayableStatic)
 */

params ["_groups", "_area", ["_radius", 40], ["_breakGarrisonChance", 0]];

private _formatStaticLocations = format ["%1 Static Locations", _area];
private _staticLocations = (getMissionLayerEntities _formatStaticLocations) select 0;

{
    [{
        params ["_group", "_locations", "_radius", "_breakGarrisonChance"];
        private _object = selectRandom _locations;
        private _position = getPosATL _object;

        _locations deleteAt (_locations find _object);
        deleteVehicle _object;

        {
            _x setPosATL _position;
        } forEach (units _group);

        [[_group], _radius] call FUNC(garrison);

        if (random 1 < _breakGarrisonChance) then {
            [["Combat", "Patrol"], [_group]] call FUNC(reaction);
        };
    }, [_x, _staticLocations, _radius, _breakGarrisonChance], _forEachIndex * 3] call CBA_fnc_waitAndExecute;
} forEach _groups;
