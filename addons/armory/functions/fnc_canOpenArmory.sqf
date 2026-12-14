#include "..\script_component.hpp"
/*
 * Author: Jonpas
 * Checks if armory can be opened (vanilla, or Chronos with Apollo running and an Armory for this server, and it is
 * not in use by someone else).
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Can Open Armory <BOOL>
 *
 * Example:
 * [object] call tac_armory_fnc_canOpenArmory
 *
 * Public: No
 */

params ["_object"];

// Chronos: only once Apollo said this server has an Armory (unset while Apollo is off or failed to start)
(GVAR(system) != 1 || {missionNamespace getVariable [QEGVAR(apollo,armory), false]})
&& {isNil {_object getVariable QGVAR(inUse)}}
