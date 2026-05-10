import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

Future<List<dynamic>> fetchStudySessions(String telegramId) async {
  final url = Uri.parse(
    'https://script.google.com/macros/s/AKfycby4z8mluB4KUVRqHgoe3rgpre7O0Z-C-y_ehqV3UWA_R-lW4KpYoaUKy6UiZuDRPjU/exec?telegram_id=$telegramId',
  );

  final response = await http.get(url);

  if (response.statusCode != 200) {
    throw Exception('Failed to load sessions');
  }

  return jsonDecode(response.body);
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  int totalSeconds = 5;
  int streak = 0;
  bool isStarted = false;
  bool isPaused = false;
  bool isResetHovered = false;
  bool isRest = false;
  String selectedHappyFarmer = 'images/happyfarmer.jpeg';
  String selectedSadFarmer = 'images/sadfarmer.jpeg';
  String name = 'Farmer';
  String telegramId = '';
  List<dynamic> studySessions = [];
  Timer? timer;
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _telegramController = TextEditingController();

  void startTimer() {
    timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        isStarted = true;
        isPaused = false;
        if (totalSeconds > 0) {
          totalSeconds--;
        } else {
          // timer reached 0
          streak++;
          timer?.cancel();
          timer = null;
          isStarted = false;
          if (!isRest) {
            restTimer();
            isRest = true;
          } else {
            resetTimer();
          }
        }
      });
    });
  }

  void pauseTimer() {
    timer?.cancel();
    timer = null;
    setState(() {
      isPaused = true;
    });
  }

  void resetTimer() {
    pauseTimer();
    setState(() {
      isPaused = false;
      totalSeconds = 5;
      isStarted = false;
      isRest = false;
    });
  }

  void restTimer() {
    totalSeconds = 2;

    timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        if (totalSeconds > 0) {
          totalSeconds--;
        } else {
          // timer reached 0
          isRest = false;
          timer?.cancel();
          timer = null;
          resetTimer();
        }
      });
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    _telegramController.dispose();
    super.dispose();
  }

  void selectFarmer(String path) {
    setState(() {
      selectedHappyFarmer = path;
      if (selectedHappyFarmer == 'images/happyfarmer.jpeg') {
        selectedSadFarmer = 'images/sadfarmer.jpeg';
      } else {
        selectedSadFarmer = 'images/boysadfarmer.jpeg';
      }
    });
  }

  String formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  Widget _buildHome() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Image.asset(
            isRest
                ? 'images/partytomato.jpeg'
                : isPaused
                ? 'images/unhappytomato.jpeg'
                : !isResetHovered && isStarted
                ? 'images/studymato.jpeg'
                : isResetHovered && isStarted
                ? 'images/sadtomato.jpeg'
                : 'images/peacefultomato.jpeg',
            height: 200,
          ),

          Text(
            isRest
                ? 'Farmers need to rest too! ${formatTime(totalSeconds)}'
                : isStarted
                ? 'Growing in progress ${formatTime(totalSeconds)}'
                : 'Howdy farmer ${formatTime(totalSeconds)}',
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: startTimer, child: const Text('Start')),
              const SizedBox(width: 10),
              ElevatedButton(onPressed: pauseTimer, child: const Text('Pause')),
              const SizedBox(width: 10),
              MouseRegion(
                onEnter: (_) => setState(() => isResetHovered = true),
                onExit: (_) => setState(() => isResetHovered = false),
                child: ElevatedButton(
                  onPressed: resetTimer,
                  child: const Text('Reset'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForest() {
    return Stack(
      children: [
        Image.asset(
          'images/grass.jpeg',
          width: double.infinity,
          height: 500,
          fit: BoxFit.cover,
        ),

        if (streak == 0)
          Positioned(
            bottom: 0,
            left: 400,
            child: Image.asset(selectedSadFarmer, height: 200),
          )
        else
          Positioned(
            bottom: 0,
            left: 400,
            child: Image.asset(selectedHappyFarmer, height: 200),
          ),

        for (int i = 0; i < streak; i++)
          Positioned(
            left: 20.0 + (i * 45),
            bottom: 20.0 + (i % 3) * 15,
            child: Image.asset('images/peacefultomato.jpeg', height: 100),
          ),
      ],
    );
  }

  Widget _buildProfile() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: 'Farmer name',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _telegramController,
              decoration: InputDecoration(
                labelText: 'Telegram ID',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                name = _controller.text.isEmpty ? 'Farmer' : _controller.text;
                telegramId = _telegramController.text;
              });
            },
            child: Text("Save"),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => selectFarmer('images/happyfarmer.jpeg'),
                child: Image.asset('images/happyfarmer.jpeg', height: 80),
              ),
              const SizedBox(width: 20),
              GestureDetector(
                onTap: () => selectFarmer('images/boyhappyfarmer.jpeg'),
                child: Image.asset('images/boyhappyfarmer.jpeg', height: 80),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudy() {
    if (telegramId.isEmpty) {
      return Center(child: Text('Please set your Telegram ID in Profile'));
    }
    return FutureBuilder<List<dynamic>>(
      future: fetchStudySessions(telegramId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('No study sessions found'));
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              var session = snapshot.data![index];
              return ListTile(
                title: Text(
                  '${session['date']} - ${session['subject']} - ${session['minutes']} min',
                ),
                subtitle: Text('Notes: ${session['notes']}'),
              );
            },
          );
        }
      },
    );
  }

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return _buildStudy();
      case 2:
        return _buildProfile();
      case 3:
        return _buildStudy();
      default:
        return _buildHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildPage(),
      appBar: AppBar(
        title: Text("$name's harvest: $streak"),
        centerTitle: true,
        backgroundColor: Colors.pinkAccent,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Study'),
          BottomNavigationBarItem(icon: Icon(Icons.nature), label: 'Farm'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
