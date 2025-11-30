import 'package:flutter/material.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MusicPlayScreen extends StatefulWidget {
  const MusicPlayScreen({super.key});

  @override
  State<MusicPlayScreen> createState() => _MusicPlayScreenState();
}

class _MusicPlayScreenState extends State<MusicPlayScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _listenToPlayer();
    _playSong(0);
  }

  bool isPause = false;
  bool isRepeat = false;
  void isRepeatFunc() {
    setState(() {
      isRepeat = !isRepeat;
    });
  }

  bool isListSongRunning = false;
  void _listenToPlayer() {
    audioPlayer.onDurationChanged.listen((duration) {
      setState(() {
        _duration = duration;
      });
    });
    audioPlayer.onPositionChanged.listen((position) {
      setState(() {
        _position = position;
      });
    });
    audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() {
        isPlaying = state == PlayerState.playing;
      });
    });
    audioPlayer.onPlayerComplete.listen((_) {
      if (isRepeat == true) {
        _playSong(_currentIndex);
      } else {
        _next();
      }
    });
  }

  final AudioPlayer audioPlayer = AudioPlayer();
  List<Song> playList = [
    Song("sample-3s", "artiestName01", "https://samplelib.com/lib/preview/mp3/sample-3s.mp3", 3),
     Song("sample-6s", "artiestName02", "https://samplelib.com/lib/preview/mp3/sample-6s.mp3", 6),
     Song("sample-9s", "artiestName03", "https://samplelib.com/lib/preview/mp3/sample-9s.mp3", 9),
     Song("sample-12s", "artiestName04", "https://samplelib.com/lib/preview/mp3/sample-12s.mp3", 12),
     Song("sample-19s", "artiestName05", "https://samplelib.com/lib/preview/mp3/sample-19s.mp3", 19),

  ];
  int _currentIndex = 0;
  bool isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Future<void> _playSong(int index) async {
    _currentIndex = index;
    final song = playList[index];
    setState(() {
      _position = Duration.zero;
      _duration = Duration(seconds: song.durationSecond);
      isPlaying = true;
    });
    await audioPlayer.stop();
    await audioPlayer.play(UrlSource(playList[index].songUrl));
  }

  Future<void> _next() async {
    final int next =
        (_currentIndex + 1) %
        playList
            .length; //to use that way we can go from last Song to first Song
    _playSong(next);
  }

  Future<void> _previous() async {
    final int previous =
        (_currentIndex - 1 + playList.length) %
        playList
            .length; //to use that way we can go from first Song to last Song
    _playSong(previous);
  }

  Future<void> _playPauseToggle() async {
    if (isPlaying == true) {
      audioPlayer.pause();
      setState(() {
        isPause = true;
      });
    } else if (isPlaying == false) {
      audioPlayer.resume();
      setState(() {
        isPause = false;
      });
    }
  }

  void onPreviousSkipButtonPress() {
    _previous();
  }

  void onPlayPauseButtonPress() {
    _playPauseToggle();
    debugPrint("isPlaying :${isPlaying.toString()}");
    debugPrint("isRepeat :${isRepeat.toString()}");
    debugPrint("isPause :${isPause.toString()}");
  }

  void onNextSkipButtonPress() {
    _next();
  }

  void onRepeatButtonPress() {
    isRepeatFunc();
  }

  void onListSongPlayButtonPress(int index) {}

  String formateDuration(Duration duration) {
    if (duration.inHours > 0) {
      return "${duration.inHours.toString().padLeft(2, "0")}:"
          "${duration.inMinutes.toString().padLeft(2, "0")}:"
          "${duration.inSeconds.toString().padLeft(2, "0")}";
    } else {
      return "${duration.inMinutes.toString().padLeft(2, "0")}:"
          "${duration.inSeconds.toString().padLeft(2, "0")}";
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxSecond = max(_duration.inSeconds.toDouble(), 1);
    final double currentSecond = _position.inSeconds.toDouble().clamp(
      0,
      maxSecond,
    );
    return Scaffold(
      appBar: AppBar(title: Text("Music Player")),
      body: Column(
        children: [
          SizedBox(
            height: 568,
            child: ListView.builder(
              itemCount: playList.length,
              itemBuilder: (context, index) {
                final Song song = playList[index];
                bool isCurrent = index == _currentIndex;

                return Card(
                  child: ListTile(
                    onTap: () {
                      onPlayPauseButtonPress();
                      _playSong(index);
                    },
                    title: Text(song.songUrl),
                    subtitle: Text(song.artiestName),
                    leading: CircleAvatar(
                      child: Text("${(index + 1)}".padLeft(2, "0")),
                    ),
                    selected: isCurrent,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formateDuration(
                            Duration(seconds: song.durationSecond),
                          ),
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: Icon(
                            (isCurrent && isPlaying == true)
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 15),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.all(Radius.circular(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  Text(
                    playList[_currentIndex].songName,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23),
                  ),
                  Text(playList[_currentIndex].artiestName),
                  Slider(
                    min: 0,
                    max: maxSecond,
                    value: currentSecond,
                    onChanged: (value) async {
                      final position = Duration(seconds: value.toInt());
                      await audioPlayer.seek(position);
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Current:${formateDuration(_position)}"),
                      Text("Total:${formateDuration(_duration)}"),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(width: 50),
                      IconButton(
                        onPressed: onPreviousSkipButtonPress,
                        icon: Icon(Icons.skip_previous),
                      ),
                      IconButton(
                        onPressed: () {
                          onPlayPauseButtonPress();
                          debugPrint("cr:$_currentIndex");
                        },
                        icon: Icon(
                          (isPlaying == true)
                              ? Icons.pause_circle_rounded
                              : Icons.play_circle,
                          size: 50,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: onNextSkipButtonPress,
                            icon: Icon(Icons.skip_next_outlined),
                          ),
                          IconButton(
                            onPressed: onRepeatButtonPress,
                            icon: Icon(
                              (isRepeat) ? Icons.repeat_one : Icons.repeat,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void playerButtonToggle() {}

class Song {
  String songName;
  String artiestName;
  String songUrl;
  int durationSecond;
  Song(this.songName, this.artiestName, this.songUrl, this.durationSecond);
}
