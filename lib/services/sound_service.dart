import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  // Suara klik biasa (opsional kalau mau dipake)
  static Future<void> playClick() async {
    await _player.play(AssetSource('sounds/nyah.wav'), volume: 0.5);
  }

  // Suara pas berhasil simpan/tambah data
  static Future<void> playSuccess() async {
    await _player.play(AssetSource('sounds/muhehehe.mp3'), volume: 0.8);
  }
}