import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';
import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';

class Swiper extends StatefulWidget {
  final PageController pageController;
  final List<AudioItem> audioList;
  final PlayerBloc bloc;
  final Color color;

  const Swiper({
    Key? key,
    required this.pageController,
    required this.audioList,
    required this.color,
    required this.bloc,
  }) : super(key: key);

  @override
  State<Swiper> createState() => _SwiperState();
}

class _SwiperState extends State<Swiper> {
  bool _jumping = false;

  void _go(int index) {
    _jumping = true;
    widget.pageController
        .animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    )
        .whenComplete(() => _jumping = false);
    widget.bloc.add(LoadingEvent(index: index));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayState>(
      bloc: widget.bloc,
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * .30,
              child: NotificationListener<OverscrollIndicatorNotification>(
                onNotification: (o) {
                  o.disallowIndicator();
                  return true;
                },
                child: PageView.builder(
                  key: const PageStorageKey('album_swiper'),
                  controller: widget.pageController,
                  physics: const ClampingScrollPhysics(),
                  pageSnapping: true,
                  allowImplicitScrolling: true,
                  onPageChanged: (i) {
                    if (_jumping) return;
                    final st = widget.bloc.state;
                    if (st is! PlayingState || i != st.currentIndex) {
                      widget.bloc.add(LoadingEvent(index: i));
                    }
                  },
                  itemCount: widget.audioList.length,
                  itemBuilder: (context, index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    child: GestureDetector(
                      onDoubleTap: () => widget.bloc.add(PlayingPauseEvent()),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          widget.audioList[index].imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SmoothPageIndicator(
              controller: widget.pageController,
              count: widget.audioList.length,
              onDotClicked: (i) => _go(i),
              effect: SlideEffect(
                spacing: 8.0,
                radius: 6.0,
                dotWidth: 16.0,
                dotHeight: 16.0,
                paintStyle: PaintingStyle.stroke,
                strokeWidth: 1.5,
                dotColor: Colors.grey,
                activeDotColor: widget.color,
              ),
            ),
          ],
        );
      },
    );
  }
}
