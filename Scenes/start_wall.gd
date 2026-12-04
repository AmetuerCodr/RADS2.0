extends StaticBody2D

# Complete tracks (not the Loopable cuts), CC0 from Not Jam.
const SONG_PATHS: Array[String] = [
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/BreakbeatChips.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/ChillMenu.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/CrashingOut.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/CriticalTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/DarkCavern_PhoneHome.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/DescendGameplay.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/DragAndDreadTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/HaroldParanormalInstigatorTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaCavernsA.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaCavernsB.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaCredits.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaMountainA.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaMountainB.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/KleptoLindaTitles.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/MeltdownTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/PitcherPerfectTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/SeeingDouble.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/SwitchWithMeTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/TitleTheme_PhoneHome.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/TypeCastTheme.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/UntitledTrack01.ogg",
	"res://Assets/Used Assets/audio/NotJamMusicPack_ogg/Standalone_ogg/VictoryLap.ogg",
]

var triggered := false
var player: Node2D

var _remaining: Array[String] = []

@onready var game_soundtrack: AudioStreamPlayer = $AudioStreamPlayer


func _ready() -> void:
	game_soundtrack.finished.connect(_play_next)


func _on_trigger_body_entered(body: Node2D) -> void:
	if triggered or body.name != "Player":
		return
	triggered = true
	player = get_tree().current_scene.find_child("Player", true, false)
	player.set("drain_paused", false)
	if not game_soundtrack.playing:
		_play_next()


# Shuffle once, then walk the shuffled list so no song repeats until all played.
func _play_next() -> void:
	if _remaining.is_empty():
		_remaining = SONG_PATHS.duplicate()
		_remaining.shuffle()
	game_soundtrack.stream = load(_remaining.pop_back())
	game_soundtrack.play()
