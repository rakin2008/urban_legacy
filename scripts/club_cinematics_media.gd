extends RefCounted
## Optional clips, not a club progression or gameplay controller.
const PATHS := {
	"cricket|practice": "res://assets/club_cinematics/cricket/club_cricket_practice.ogv",
	"cricket|match": "res://assets/club_cinematics/cricket/club_cricket_match.ogv",
	"football|practice": "res://assets/club_cinematics/football/club_football_practice.ogv",
	"football|match": "res://assets/club_cinematics/football/club_football_match.ogv",
}

static func video_path(sport: String, event: String) -> String:
	return str(PATHS.get(sport + "|" + event, ""))

static func stream_for(sport: String, event: String) -> VideoStream:
	var path := video_path(sport, event)
	if path.is_empty() or not ResourceLoader.exists(path, "VideoStream"):
		return null
	return load(path) as VideoStream
