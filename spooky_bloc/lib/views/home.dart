import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:spooky_bloc/views/player_shell.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  AudioPlayer? audioPlayer;

  @override
  void initState() {
    super.initState();
    audioPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  }

  @override
  void dispose() {
    audioPlayer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlayerShell(audioPlayer: audioPlayer!);
  }
}
