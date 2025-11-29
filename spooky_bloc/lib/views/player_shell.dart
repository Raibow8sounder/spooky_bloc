import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';

import 'package:spooky_bloc/views/menu_widget.dart';
import 'package:spooky_bloc/views/player.dart';

class PlayerShell extends StatefulWidget {
  final AudioPlayer audioPlayer;

  const PlayerShell({
    Key? key,
    required this.audioPlayer,
  }) : super(key: key);

  @override
  State<PlayerShell> createState() => _PlayerShellState();
}

class _PlayerShellState extends State<PlayerShell> {
  final GlobalKey<SliderDrawerState> _drawerKey =
  GlobalKey<SliderDrawerState>();

  void _onMenuTap(String item) {
    _drawerKey.currentState?.closeSlider();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Seleccionaste $item'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffcdb4db),
      body: SafeArea(
        child: SliderDrawer(
          key: _drawerKey,
          appBar: SliderAppBar(
            config: SliderAppBarConfig(
              title: const Text(
                'Reproductor Moderno',
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
            ),
            ),
          ),

          slider: MenuWidget(onItemClick: _onMenuTap),


          child: Player(
            audioPlayer: widget.audioPlayer,
            embedded: true,
          ),
        ),
      ),
    );
  }
}
