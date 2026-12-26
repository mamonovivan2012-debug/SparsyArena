class_name ArenaMusic
extends Node

var player: AudioStreamPlayer
var generator: AudioStreamGenerator
var playback: AudioStreamGeneratorPlayback
var phase := 0.0
var beat := 0.0
const RATE := 44100.0

func setup(parent: Node) -> void:
    player = AudioStreamPlayer.new()
    generator = AudioStreamGenerator.new()
    generator.mix_rate = RATE
    generator.buffer_length = 0.25
    player.stream = generator
    parent.add_child(player)
    player.play()
    playback = player.get_stream_playback()

func _process(delta: float) -> void:
    if playback == null: return
    var frames := playback.get_frames_available()
    for i in frames:
        phase += 1.0 / RATE
        beat += 1.0 / RATE
        var bpm := 128.0
        var t := fmod(beat, 60.0 / bpm)
        var kick := exp(-t * 35.0) * 0.18
        var bass_phase := fmod(beat * 2.0, 4.0)
        var bass_note := [55.0, 65.41, 73.42, 49.0][int(bass_phase)]
        var bass := sin(TAU * bass_note * phase) * 0.055
        var lead := sin(TAU * (220.0 + 55.0*sin(beat*2.0)) * phase) * 0.018
        var sample := kick + bass + lead
        playback.push_frame(Vector2(sample, sample))
