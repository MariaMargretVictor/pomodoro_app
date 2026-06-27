import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PomodoroHome(),
    );
  }
}

class PomodoroHome extends StatefulWidget {
  const PomodoroHome({super.key});

  @override
  State<PomodoroHome> createState() => _PomodoroHomeState();
}

class _PomodoroHomeState extends State<PomodoroHome> {
  static const int workTime = 5;
  static const int shortBreak = 3;
  static const int longBreak = 15;

  int remainingTime = workTime;
  int cycleCount = 0;
  bool isWorkSession = true;
  bool isRunning = false;
  bool isCompleted = false;

  Timer? timer;
  final AudioPlayer _audioPlayer = AudioPlayer();


  void startTimer() {
    if (isRunning || isCompleted) return;

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime > 0) {
        setState(() {
          remainingTime--;
        });
      } else {
        timer.cancel();
        sessionComplete();
      }
    });

    setState(() {
      isRunning = true;
    });
  }


  void pauseTimer() {
    timer?.cancel();
    setState(() {
      isRunning = false;
    });
  }


  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingTime = workTime;
      isWorkSession = true;
      cycleCount = 0;
      isRunning = false;
      isCompleted = false;
    });
  }


  void sessionComplete() async {
    setState(() {
      isRunning = false;
    });

    await _audioPlayer.play(AssetSource('alarm.wav'));

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Time's Up!"),
        content: Text(isWorkSession
            ? "Study session completed!"
            : "Break session completed!"),
        actions: [
          TextButton(
            onPressed: () {
              _audioPlayer.stop();
              Navigator.pop(context);
              switchSession();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }


  void switchSession() {


    if (!isWorkSession) {
      setState(() {
        cycleCount++;
      });

      if (cycleCount == 4) {
        showCompletionDialog();
        return;
      }
    }

    setState(() {
      if (isWorkSession) {

        if (cycleCount == 3) {
          remainingTime = longBreak;
        } else {
          remainingTime = shortBreak;
        }
      } else {

        remainingTime = workTime;
      }

      isWorkSession = !isWorkSession;
    });

    startTimer();
  }


  void showCompletionDialog() {
    setState(() {
      isCompleted = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Completed 🎉"),
        content: const Text(
            "All 4 Pomodoro cycles completed."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }


  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }


  @override
  Widget build(BuildContext context) {
    Color backgroundColor =
    isWorkSession ? const Color(0xFFE57373) : const Color(0xFF81C784);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Pomodoro Timer",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Text(
              isWorkSession ? "Study Time" : "Break Time",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 40),


            Container(
              height: 220,
              width: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.2),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Center(
                child: Text(
                  formatTime(remainingTime),
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // BUTTON SECTION
            if (!isCompleted) ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: isRunning ? pauseTimer : startTimer,
                child: Text(
                  isRunning ? "Pause" : "Start",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: resetTimer,
                child: const Text(
                  "Reset",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ] else ...[
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: resetTimer,
                child: const Text(
                  "Start Again",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],

            const SizedBox(height: 25),

            Text(
              "Completed Cycles: $cycleCount / 4",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}