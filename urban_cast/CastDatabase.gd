extends RefCounted
## Read-only data adapter. No autoload, player changes, save changes, or spawn side effects.
const DATA_PATH := "res://urban_cast/data/factions.json"
var _data: Dictionary = {}
var _by_id: Dictionary = {}

func load_database(path: String = DATA_PATH) -> Error:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return FileAccess.get_open_error()
    var parser := JSON.new()
    if parser.parse(file.get_as_text()) != OK:
        push_error("Urban cast JSON: " + parser.get_error_message())
        return ERR_PARSE_ERROR
    if not parser.data is Dictionary:
        return ERR_INVALID_DATA
    var candidate: Dictionary = parser.data
    if candidate.get("schema_version") != 1:
        return ERR_INVALID_DATA
    var chars = candidate.get("characters")
    var groups = candidate.get("groups")
    var factions = candidate.get("factions")
    var relationships = candidate.get("relationships")
    if not chars is Array or not groups is Dictionary or not factions is Dictionary or not relationships is Array:
        return ERR_INVALID_DATA
    var by_id: Dictionary = {}
    for row in chars:
        if not row is Dictionary:
            return ERR_INVALID_DATA
        var id := String(row.get("id", ""))
        var group := String(row.get("group_id", ""))
        var faction := String(row.get("faction_id", ""))
        if id.is_empty() or by_id.has(id) or not groups.has(group) or not factions.has(faction):
            return ERR_INVALID_DATA
        if groups[group].get("faction_id", "") != faction:
            return ERR_INVALID_DATA
        if String(row.get("display_alias", "")).is_empty():
            return ERR_INVALID_DATA
        by_id[id] = row
    for group in groups:
        if not groups[group] is Dictionary or not groups[group].get("member_ids") is Array:
            return ERR_INVALID_DATA
        var seen: Dictionary = {}
        for member in groups[group]["member_ids"]:
            if not by_id.has(member) or by_id[member]["group_id"] != group or seen.has(member):
                return ERR_INVALID_DATA
            seen[member] = true
        for id in by_id:
            if by_id[id]["group_id"] == group and not seen.has(id):
                return ERR_INVALID_DATA
        for leader in groups[group].get("leader_ids", []):
            if not seen.has(leader):
                return ERR_INVALID_DATA
    for relation in relationships:
        if not relation is Dictionary:
            return ERR_INVALID_DATA
        for endpoint in [relation.get("from_id", ""), relation.get("to_id", "")]:
            if not by_id.has(endpoint) and not String(endpoint).begins_with("external:"):
                return ERR_INVALID_DATA
    _data = candidate
    _by_id = by_id
    return OK

func get_character(id: String) -> Dictionary:
    return _by_id.get(id, {}).duplicate(true)

func all_characters() -> Array:
    return _data.get("characters", []).duplicate(true)

func get_group(id: String) -> Dictionary:
    return _data.get("groups", {}).get(id, {}).duplicate(true)

func get_groups() -> Dictionary:
    return _data.get("groups", {}).duplicate(true)

func get_faction(id: String) -> Dictionary:
    return _data.get("factions", {}).get(id, {}).duplicate(true)

func members_of(group_id: String) -> Array:
    var result: Array = []
    for id in get_group(group_id).get("member_ids", []):
        result.append(get_character(id))
    return result

func characters_for_faction(faction_id: String) -> Array:
    var result: Array = []
    for row in all_characters():
        if row["faction_id"] == faction_id:
            result.append(row)
    return result

func relationships_for(id: String) -> Array:
    var result: Array = []
    for row in _data.get("relationships", []):
        if id == row["from_id"] or id == row["to_id"]:
            result.append(row.duplicate(true))
    return result
