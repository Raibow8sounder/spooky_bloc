import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';
import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';
import '../db/playoor_db.dart';
import 'swiper.dart';

class Player extends StatefulWidget {
  final AudioPlayer audioPlayer;
  final bool embedded;

  const Player({
    Key? key,
    required this.audioPlayer,
    this.embedded = false,
  }) : super(key: key);

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  List<AudioItem> audioList = [];
  PlayerBloc? bloc;                       // ahora es nullable
  late final PageController pageController;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double? _dragValue;
  final Color wormColor = const Color(0xffda1cd2);

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    pageController = PageController();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final db = PlayoorDatabase();

    // Asegura que se inserten las canciones solo la primera vez
    await db.seedIfEmpty();

    final items = await db.getAllAudioItems();

    setState(() {
      audioList = items;
      bloc = PlayerBloc(audioPlayer: widget.audioPlayer, canciones: audioList);
      _isLoading = false;
    });

    bloc!.add(const LoadingEvent(index: 0));
  }

  @override
  void dispose() {
    pageController.dispose();
    bloc?.close();
    super.dispose();
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours,
        m = d.inMinutes.remainder(60),
        s = d.inSeconds.remainder(60);
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  void _openSettings() {
    if (bloc == null) return;

    final playerBloc = bloc!;
    final ctx = _scaffoldKey.currentContext ?? context;

    showModalBottomSheet(
      context: ctx,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Theme.of(ctx).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return BlocProvider.value(
          value: playerBloc,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: BlocBuilder<PlayerBloc, PlayState>(
              builder: (context, state) {
                double rate = 1.0;
                double volume = 1.0;
                String estadoTxt = '—';
                Duration dur = Duration.zero;
                Duration pos = Duration.zero;

                if (state is PlayingState) {
                  rate = state.rate;
                  volume = state.volume;
                  estadoTxt = state.isPlaying ? 'Reproduciendo' : 'Pausado';
                  dur = state.duration;
                  pos = state.position;
                }

                String fmt(Duration d) {
                  String two(int n) => n.toString().padLeft(2, '0');
                  final h = d.inHours,
                      m = d.inMinutes.remainder(60),
                      s = d.inSeconds.remainder(60);
                  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
                }

                final rates = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Configuración de Audio',
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: const [
                        Icon(Icons.volume_up_rounded, size: 20),
                        SizedBox(width: 8),
                        Text('Volumen'),
                      ],
                    ),
                    Slider(
                      value: volume.clamp(0.0, 1.0),
                      min: 0.0,
                      max: 1.0,
                      onChanged: (v) {
                        context.read<PlayerBloc>().add(SetVolumeEvent(v));
                      },
                    ),
                    Text('Volumen: ${(volume * 100).round()}%'),
                    const SizedBox(height: 16),

                    const Text('Velocidad de Reproducción'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: rates.map((r) {
                        final selected = (r - rate).abs() < 0.001;
                        return ChoiceChip(
                          label: Text('${r}x'),
                          selected: selected,
                          onSelected: (_) {
                            context.read<PlayerBloc>().add(SetRateEvent(r));
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DefaultTextStyle(
                        style: const TextStyle(color: Colors.white),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Información del Audio',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('Estado: $estadoTxt'),
                            Text('Duración: ${fmt(dur)}'),
                            Text('Posición: ${fmt(pos)}'),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.pop(sheetCtx),
                        icon: const Icon(Icons.check),
                        label: const Text('Cerrar'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmbeddedHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Reproductor Moderno',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Configuración de Audio',
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || bloc == null) {
      return Scaffold(
        key: _scaffoldKey,
        appBar: widget.embedded
            ? null
            : AppBar(
          title: const Text('Reproductor Moderno'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final playerBloc = bloc!;

    return BlocProvider.value(
      value: playerBloc,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: widget.embedded
            ? null
            : AppBar(
          title: const Text('Reproductor Moderno'),
          actions: [
            IconButton(
              tooltip: 'Configuración de Audio',
              icon: const Icon(Icons.settings),
              onPressed: _openSettings,
            ),
          ],
        ),
        body: SafeArea(
          child: BlocListener<PlayerBloc, PlayState>(
            listenWhen: (_, curr) => curr is PlayingState,
            listener: (context, state) {
              final s = state as PlayingState;
              if (!mounted || !pageController.hasClients) return;

              final currentPage = pageController.page?.round();
              if (currentPage != s.currentIndex) {
                pageController.animateToPage(
                  s.currentIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                );
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (pageController.hasClients &&
                      pageController.page?.round() != s.currentIndex) {
                    pageController.jumpToPage(s.currentIndex);
                  }
                });
              }
            },
            child: BlocBuilder<PlayerBloc, PlayState>(
              builder: (context, state) {
                final isLoadingState =
                    state is! PlayingState && state is! ErrorState;
                if (isLoadingState) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ErrorState) {
                  return Center(child: Text(state.error));
                }

                final ps = state as PlayingState;
                final item = audioList[ps.currentIndex];

                final totalMs = ps.duration.inMilliseconds;
                final curMs =
                ps.position.inMilliseconds.clamp(0, totalMs > 0 ? totalMs : 1);
                final percent =
                (totalMs > 0) ? ((_dragValue ?? curMs) / totalMs) : 0.0;

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.embedded) _buildEmbeddedHeader(),

                        SizedBox(
                          height: (MediaQuery.of(context).size.height * .35)
                              .clamp(220.0, 320.0),
                          child: Swiper(
                            pageController: pageController,
                            audioList: audioList,
                            color: wormColor,
                            bloc: playerBloc,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Text(item.title,
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(item.artist,
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 4),
                        const Text(
                          'Doble toque en la portada para Play/Pause',
                          style: TextStyle(color: Colors.white54),
                        ),

                        const SizedBox(height: 16),

                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 120,
                              width: 120,
                              child: CircularProgressIndicator(
                                value: totalMs == 0
                                    ? null
                                    : percent.clamp(0.0, 1.0),
                                strokeWidth: 8,
                                backgroundColor: Colors.white10,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  wormColor,
                                ),
                              ),
                            ),
                            InkWell(
                              borderRadius: BorderRadius.circular(60),
                              onTap: () => context
                                  .read<PlayerBloc>()
                                  .add(PlayingPauseEvent()),
                              child: CircleAvatar(
                                radius: 35,
                                backgroundColor: wormColor,
                                child: Icon(
                                  ps.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Text(_fmt(ps.position)),
                            Expanded(
                              child: Slider(
                                value: (totalMs > 0
                                    ? (_dragValue ?? curMs.toDouble())
                                    : 0.0)
                                    .clamp(
                                    0.0,
                                    (totalMs > 0
                                        ? totalMs.toDouble()
                                        : 1.0)),
                                max: (totalMs > 0 ? totalMs.toDouble() : 1.0),
                                onChanged: (totalMs > 0)
                                    ? (v) => setState(() => _dragValue = v)
                                    : null,
                                onChangeEnd: (totalMs > 0)
                                    ? (v) {
                                  context.read<PlayerBloc>().add(
                                    SeekEvent(
                                      position: Duration(
                                        milliseconds: v.toInt(),
                                      ),
                                    ),
                                  );
                                  setState(() => _dragValue = null);
                                }
                                    : null,
                              ),
                            ),
                            Text(_fmt(ps.duration)),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              iconSize: 40,
                              tooltip: 'Anterior',
                              onPressed: () => context
                                  .read<PlayerBloc>()
                                  .add(PreviousEvent()),
                              icon:
                              const Icon(Icons.skip_previous_rounded),
                            ),
                            const SizedBox(width: 20),
                            IconButton(
                              iconSize: 40,
                              tooltip: 'Siguiente',
                              onPressed: () => context
                                  .read<PlayerBloc>()
                                  .add(NextEvent()),
                              icon: const Icon(Icons.skip_next_rounded),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
