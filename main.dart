import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

// ====================================================================
// GLOBAL APP STATE & MAIN RUNNER
// ====================================================================

void main() {
  runApp(const PlaygoneApp());
}

// Controls the registration status and user name
class AppState extends ChangeNotifier {
  String? userName;

  void registerUser(String name) {
    userName = name;
    notifyListeners();
  }
}

class PlaygoneApp extends StatelessWidget {
  const PlaygoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // RENAMED: Playgone Game Hub -> PlayZone Game Hub
      title: 'PlayZone Game Hub', 
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey.shade900,
      ),
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, child) {
        if (_appState.userName == null) {
          return RegistrationScreen(appState: _appState);
        } else {
          return HomeScreen(appState: _appState);
        }
      },
    );
  }
}

// ====================================================================
// 1. REGISTRATION SCREEN
// ====================================================================

class RegistrationScreen extends StatefulWidget {
  final AppState appState;
  const RegistrationScreen({required this.appState, super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _submitRegistration() {
    if (_formKey.currentState!.validate()) {
      widget.appState.registerUser(_nameController.text);

      // Show success pop-up message
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Success! 🎉'),
            content: const Text('You\'ve registered successfully.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register for PlayZone'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(_nameController, 'Name', Icons.person, (val) => val!.isEmpty ? 'Enter your name' : null),
                const SizedBox(height: 16),
                _buildTextField(_ageController, 'Age', Icons.cake, (val) => val!.isEmpty ? 'Enter your age' : null, keyboardType: TextInputType.number),
                const SizedBox(height: 16),
                _buildTextField(_numberController, 'Number', Icons.phone, (val) => val!.isEmpty ? 'Enter your number' : null, keyboardType: TextInputType.phone),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _submitRegistration,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple.shade500,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('SUBMIT', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, String? Function(String?) validator, {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.deepPurple.shade300),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.grey.shade800,
      ),
    );
  }
}

// ====================================================================
// 2. HOME SCREEN (GAME SELECTION)
// ====================================================================

class HomeScreen extends StatelessWidget {
  final AppState appState;
  const HomeScreen({required this.appState, super.key});

  void _navigateToGame(BuildContext context, Widget gameScreen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => gameScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String greeting = appState.userName != null
        ? 'Welcome to PlayZone, ${appState.userName}!'
        : 'Welcome to PlayZone!';

    return Scaffold(
      appBar: AppBar(
        title: Text(greeting, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Game Buttons
            _buildGameButton(
              context, 
              'Word Match Puzzle 🧩', 
              const MemoryMatchPuzzleScreen(),
              Colors.green.shade600
            ),
            _buildGameButton(
              context, 
              'Speed Typing Tester ⌨️', 
              const TypingTestScreen(),
              Colors.teal.shade600
            ),
            _buildGameButton(
              context, 
              'Tic-Tac-Toe ❌⭕', 
              const TicTacToeGameScreen(),
              Colors.indigo.shade600
            ),
            _buildGameButton(
              context, 
              'Dungeon Game 👽', 
              const DungeonGameScreen(),
              Colors.brown.shade600
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameButton(BuildContext context, String title, Widget gameScreen, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: ElevatedButton(
        onPressed: () => _navigateToGame(context, gameScreen),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 5,
        ),
        child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// ====================================================================
// 3. INTEGRATED GAME 1: WORD MATCH PUZZLE GAME (MEMORY PAIRS)
// ====================================================================

class PuzzleCard {
  final String word;
  bool isFlipped;
  bool isMatched;
  final int id; 
  PuzzleCard({required this.word, this.isFlipped = false, this.isMatched = false, required this.id});
}

class MemoryMatchPuzzleScreen extends StatefulWidget {
  const MemoryMatchPuzzleScreen({super.key});
  @override
  State<MemoryMatchPuzzleScreen> createState() => _MemoryMatchPuzzleScreenState();
}

class _MemoryMatchPuzzleScreenState extends State<MemoryMatchPuzzleScreen> {
  final List<String> _baseWords = ['Flutter', 'Dart', 'Widget', 'State', 'Timer', 'Build', 'Async', 'Canvas'];
  late List<PuzzleCard> _cards;
  int? _lastSelectedIndex; 
  int _matchesFound = 0;
  String _statusMessage = 'Find all 8 pairs!';
  bool _isProcessingMove = false; 

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    List<PuzzleCard> allCards = [];
    for (int i = 0; i < _baseWords.length; i++) {
      String word = _baseWords[i];
      allCards.add(PuzzleCard(word: word, id: i));
      allCards.add(PuzzleCard(word: word, id: i));
    }
    allCards.shuffle(Random());
    setState(() {
      _cards = allCards;
      _lastSelectedIndex = null;
      _matchesFound = 0;
      _isProcessingMove = false;
      _statusMessage = 'Tap a card to start.';
    });
  }

  void _handleCardTap(int currentIndex) {
    if (_isProcessingMove || _cards[currentIndex].isFlipped) { return; }
    setState(() {
      _cards[currentIndex].isFlipped = true;
    });
    if (_lastSelectedIndex == null) {
      _lastSelectedIndex = currentIndex;
    } else {
      _isProcessingMove = true;
      _compareCards(currentIndex);
    }
  }

  void _compareCards(int currentIndex) {
    final int firstIndex = _lastSelectedIndex!;
    if (_cards[firstIndex].id == _cards[currentIndex].id) {
      _matchesFound++;
      setState(() {
        _cards[firstIndex].isMatched = true;
        _cards[currentIndex].isMatched = true;
        _lastSelectedIndex = null;
        _isProcessingMove = false;
      });
      if (_matchesFound == _baseWords.length) {
        _statusMessage = 'SOLVED! You found all pairs! 🎉';
      } else {
        _statusMessage = 'Match found! Total: $_matchesFound/8';
      }
    } else {
      _statusMessage = 'No match. Try again!';
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          setState(() {
            _cards[firstIndex].isFlipped = false;
            _cards[currentIndex].isFlipped = false;
            _lastSelectedIndex = null;
            _isProcessingMove = false;
          });
        }
      });
    }
  }

  Widget _buildCard(int index) {
    final card = _cards[index];
    
    Color contentColor;
    Color cardColor;

    if (card.isMatched) {
      cardColor = Colors.green.shade800;
      contentColor = Colors.white;
    } else if (card.isFlipped) {
      cardColor = Colors.white;
      contentColor = Colors.black;
    } else {
      cardColor = Colors.green.shade500;
      contentColor = Colors.white;
    }
    
    final double opacity = card.isMatched ? 0.4 : 1.0;
    final content = card.isFlipped || card.isMatched
        ? Text(card.word, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: contentColor))
        : Icon(Icons.psychology, size: 30, color: contentColor);

    return GestureDetector(
      onTap: () => _handleCardTap(index),
      child: Opacity(
        opacity: opacity,
        child: Card(
          color: cardColor,
          elevation: 5,
          child: Center(child: content),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Word Match Puzzle')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(padding: const EdgeInsets.only(bottom: 20.0), 
              child: Text(_statusMessage, style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: _matchesFound == _baseWords.length ? Colors.amberAccent : Colors.white,
              ))
            ),
            SizedBox(
              width: 400, height: 400, 
              child: GridView.builder(
                padding: const EdgeInsets.all(10.0), physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8.0, mainAxisSpacing: 8.0),
                itemCount: 16, itemBuilder: (context, index) => _buildCard(index),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: ElevatedButton.icon(
                onPressed: _initializeGame, icon: const Icon(Icons.refresh), 
                label: const Text('START NEW PUZZLE'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700)
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3.2 SPEED TYPING TESTER ---

class TypingTestScreen extends StatefulWidget {
  const TypingTestScreen({super.key});
  @override
  State<TypingTestScreen> createState() => _TypingTestScreenState();
}

class _TypingTestScreenState extends State<TypingTestScreen> {
  final List<String> _paragraphs = const [
    "Flutter is an open-source UI software development kit created by Google. It is used to develop cross-platform applications from a single codebase for any screen. The framework allows developers to build natively compiled apps for mobile, web, and desktop.",
    "Dart is a client-optimized language for fast apps on any platform. Its core focus is on speed and productivity. Dart compiles to native machine code, providing excellent performance across various target environments.",
    "The concept of widgets is central to Flutter development. Everything you see, from buttons and text to padding and layout structures, is a widget. Widgets are immutable and are combined hierarchically to form the user interface.",
    "Asynchronous programming is handled efficiently in Dart using Future, async, and await. This is crucial for non-blocking operations like fetching data from the internet or reading large files, ensuring the UI remains smooth.",
    "A computer keyboard is one of the primary input devices used with computers and acts as a major interface. It uses an arrangement of buttons or keys to act as mechanical levers or electronic switches that send signals to the computer.",
    "State management in any mobile application is a critical concept. In Flutter, techniques such as setState, Provider, BLoC, and Riverpod are used to efficiently update the user interface when data changes occur in the application.",
    "The World Wide Web was first created by Tim Berners-Lee in the late nineteen-eighties while he was working at CERN. His initial goal was to create a global hypertext system to allow researchers to share information easily.",
  ];
  late String _currentParagraph;
  late TextEditingController _textController;
  late FocusNode _focusNode;
  late Timer _timer;
  late int _timeLeft;
  bool _isRunning = false;
  double _wpm = 0.0;
  double _accuracy = 0.0;
  int _correctChars = 0;
  int _incorrectChars = 0;
  final Map<String, int> _timerOptions = {'30 sec': 30, '1 min': 60, '2 min': 120, '5 min': 300};
  late int _selectedDurationSeconds;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _focusNode = FocusNode();
    _selectedDurationSeconds = _timerOptions['1 min']!;
    _initializeTest();
    _textController.addListener(_onTextChanged);
  }
  
  void _onTextChanged() {
    if (!_isRunning && _textController.text.isNotEmpty) {
      _startTimer();
    }
    _calculateResults();
  }

  void _initializeTest() {
    if (_isRunning) { _timer.cancel(); }

    setState(() {
      _currentParagraph = _paragraphs[Random().nextInt(_paragraphs.length)];
      _textController.clear();
      _timeLeft = _selectedDurationSeconds;
      _isRunning = false;
      _wpm = 0.0; _accuracy = 100.0; _correctChars = 0; _incorrectChars = 0;
    });
    Future.delayed(Duration.zero, () => _focusNode.requestFocus());
  }

  void _startTimer() {
    if (_isRunning) { return; }
    
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
          _calculateResults();
        });
      } else {
        _timer.cancel();
        _isRunning = false;
        _calculateResults(finalResult: true);
      }
    });
  }

  void _calculateResults({bool finalResult = false}) {
    if (!_isRunning && !finalResult) { return; }
    
    String typedText = _textController.text;
    String sourceText = _currentParagraph;
    int totalTypedChars = typedText.length;
    _correctChars = 0; _incorrectChars = 0;

    for (int i = 0; i < totalTypedChars; i++) {
      if (i < sourceText.length && typedText[i] == sourceText[i]) {
        _correctChars++;
      } else {
        _incorrectChars++;
      }
    }
    if (totalTypedChars > 0) {
      int timeElapsed = _selectedDurationSeconds - _timeLeft;
      double minutes = timeElapsed / 60.0;
      if (minutes > 0) { _wpm = (_correctChars / 5) / minutes; } else { _wpm = 0.0; }
      
      _accuracy = (_correctChars / totalTypedChars) * 100.0;
    } else { _wpm = 0.0; _accuracy = 100.0; }
  }

  TextSpan _highlightText(String source, String typed) {
    List<TextSpan> spans = [];
    for (int i = 0; i < source.length; i++) {
      Color color;
      if (i < typed.length) { color = source[i] == typed[i] ? Colors.lightGreen : Colors.redAccent; } 
      else { color = Colors.grey.shade600; }
      spans.add(TextSpan(text: source[i], style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)));
    }
    return TextSpan(children: spans);
  }

  @override
  void dispose() {
    if (_isRunning) { _timer.cancel(); }
    
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Widget _buildStatCard(String title, String value, Color color, {String? unit}) {
    return Card(
      color: Colors.grey.shade800, elevation: 4, 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: color, width: 2)),
      child: Container(
        width: 100, padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 5),
            Text(unit == 'm' ? value : value + (unit ?? ''), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay = '${(_timeLeft ~/ 60).toString().padLeft(2, '0')}:${(_timeLeft % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Typing Speed Test ⏱'), centerTitle: true,
        actions: [
          DropdownButton<int>(
            value: _selectedDurationSeconds, items: _timerOptions.entries.map((entry) => DropdownMenuItem<int>(value: entry.value, child: Text(entry.key))).toList(),
            onChanged: _isRunning ? null : (int? newValue) { if (newValue != null) { setState(() { _selectedDurationSeconds = newValue; _initializeTest(); }); } }, hint: const Text("Select Time"),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Time Left', timeDisplay, Colors.teal.shade300, unit: 'm'),
                _buildStatCard('WPM', _wpm.toStringAsFixed(1), Colors.purple.shade300),
                _buildStatCard('Accuracy', '${_accuracy.toStringAsFixed(1)}%', Colors.orange.shade300),
                _buildStatCard('Errors', _incorrectChars.toString(), Colors.red.shade400),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.teal.shade700, width: 2)),
              child: RichText(text: _highlightText(_currentParagraph, _textController.text)),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _textController, focusNode: _focusNode, enabled: _timeLeft > 0, 
              style: const TextStyle(fontSize: 18, color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Start Typing Here...', labelStyle: TextStyle(color: Colors.teal.shade200),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.grey.shade800,
                suffixIcon: _isRunning ? const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.teal))) : null,
              ),
              maxLines: null,
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _initializeTest, icon: const Icon(Icons.refresh), label: const Text('START NEW TEST', style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3.3 TIC-TAC-TOE ---

class TicTacToeGameScreen extends StatefulWidget {
  const TicTacToeGameScreen({super.key});
  @override
  State<TicTacToeGameScreen> createState() => _TicTacToeGameScreenState();
}

class _TicTacToeGameScreenState extends State<TicTacToeGameScreen> {
  late List<String?> _board;
  late bool _isPlayerXTurn;
  late int _movesCount;
  String _statusMessage = '';
  List<int>? _winningLine;

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    setState(() {
      _board = List.filled(9, null);
      _isPlayerXTurn = true;
      _movesCount = 0;
      _statusMessage = 'Player X\'s turn';
      _winningLine = null;
    });
  }

  void _handleTap(int index) {
    if (_winningLine != null || _board[index] != null) { return; }
    
    setState(() {
      String currentPlayer = _isPlayerXTurn ? 'X' : 'O';
      _board[index] = currentPlayer;
      _movesCount++;

      if (_checkWinner()) {
        _statusMessage = 'Congratulations! Player $currentPlayer wins! 🎉';
      } else if (_movesCount == 9) {
        _statusMessage = 'It\'s a Draw! 🤝';
      } else {
        _isPlayerXTurn = !_isPlayerXTurn;
        _statusMessage = 'Player ${_isPlayerXTurn ? 'X' : 'O'}\'s turn';
      }
    });
  }

  bool _checkWinner() {
    final List<List<int>> winningLines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6],
    ];

    for (var line in winningLines) {
      String? a = _board[line[0]];
      String? b = _board[line[1]];
      String? c = _board[line[2]];
      if (a != null && a == b && a == c) {
        _winningLine = line;
        return true;
      }
    }
    return false;
  }

  Color _getSquareColor(int index) {
    if (_winningLine != null && _winningLine!.contains(index)) {
      return Colors.amber.shade700;
    }
    if (index % 2 == 0) {
      return Colors.indigo.shade600;
    } else {
      return Colors.indigo.shade400;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tic-Tac-Toe')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(padding: const EdgeInsets.only(bottom: 20.0), child: Text(_statusMessage, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: _winningLine != null || _movesCount == 9 ? Colors.amberAccent : Colors.white))),
            SizedBox(
              width: 300, height: 300,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8.0, mainAxisSpacing: 8.0),
                itemCount: 9, 
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _handleTap(index),
                    child: Container(
                      decoration: BoxDecoration(color: _getSquareColor(index), borderRadius: BorderRadius.circular(10.0)),
                      alignment: Alignment.center,
                      child: Text(_board[index] ?? '', style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: _board[index] == 'X' ? Colors.red.shade200 : Colors.lightBlue.shade200)),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30.0),
              child: ElevatedButton.icon(
                onPressed: _initializeGame, icon: const Icon(Icons.refresh), label: const Text('RESET GAME'), 
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo.shade700, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 3.4 DUNGEON GAME (ANIMATED) ---

enum TileType {
  empty(' '), wall('#'), monster('👽'), item('🦾'), player('🧍');
  final String symbol;
  const TileType(this.symbol);
}

class Player {
  int hp = 10;
  int x = 1;
  int y = 1;
  int score = 0;
  int collectedItems = 0;
  bool get isAlive => hp > 0;
}

class DungeonGameScreen extends StatefulWidget {
  const DungeonGameScreen({super.key});
  @override
  State<DungeonGameScreen> createState() => _DungeonGameScreenState();
}

class _DungeonGameScreenState extends State<DungeonGameScreen> {
  late Player _player;
  late List<List<TileType>> _gameMap;
  String _statusMessage = 'Welcome to the DartPad Dungeon!';
  final int _mapSize = 7;
  final Random _random = Random();
  
  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  List<List<TileType>> _generateRandomMap() {
    final newMap = List.generate(_mapSize, (row) => List.filled(_mapSize, TileType.empty));
    for (int i = 0; i < _mapSize; i++) {
      newMap[0][i] = TileType.wall; newMap[_mapSize - 1][i] = TileType.wall;
      newMap[i][0] = TileType.wall; newMap[i][_mapSize - 1] = TileType.wall;
    }
    for (int y = 1; y < _mapSize - 1; y++) {
      for (int x = 1; x < _mapSize - 1; x++) {
        if (_random.nextInt(100) < 15) { newMap[y][x] = TileType.wall; }
      }
    }
    // INCREASED MONSTER COUNT: Ensure at least 4 monsters
    int itemsPlaced = 0; int monstersPlaced = 0;
    while (itemsPlaced < 2 || monstersPlaced < 4) { 
      final x = _random.nextInt(_mapSize - 2) + 1;
      final y = _random.nextInt(_mapSize - 2) + 1;
      if (newMap[y][x] == TileType.empty && (x != 1 || y != 1)) {
        // More monsters get placed here
        if (monstersPlaced < 4 && _random.nextBool()) { newMap[y][x] = TileType.monster; monstersPlaced++; } 
        else if (itemsPlaced < 2) { newMap[y][x] = TileType.item; itemsPlaced++; }
      }
    }
    newMap[1][1] = TileType.empty;
    return newMap;
  }

  void _initializeGame() {
    setState(() {
      _player = Player();
      _gameMap = _generateRandomMap();
      _gameMap[_player.y][_player.x] = TileType.player;
      _statusMessage = 'A new quest begins in a randomized dungeon!';
    });
  }

  void _move(int dx, int dy) {
    if (!_player.isAlive) { return; }
    
    final newX = _player.x + dx;
    final newY = _player.y + dy;

    if (newX >= 0 && newX < _mapSize && newY >= 0 && newY < _mapSize) {
      final targetTile = _gameMap[newY][newX];
      if (targetTile == TileType.wall) { 
        setState(() { _statusMessage = 'The wall is too solid to move through.'; }); 
        return; 
      }

      _gameMap[_player.y][_player.x] = TileType.empty;

      switch (targetTile) {
        case TileType.monster: _handleCombat(); break;
        case TileType.item: _player.collectedItems += 1; _player.score += 10; _statusMessage = 'You found a shiny item! Score +10.'; break;
        default: _statusMessage = 'You move forward.';
      }

      if (_player.isAlive) {
        _player.x = newX; _player.y = newY;
        _gameMap[_player.y][_player.x] = TileType.player;
      }
      setState(() {});
    }
  }

  void _handleCombat() {
    final monsterDamage = _random.nextInt(3) + 1;
    _player.hp -= monsterDamage;
    if (!_player.isAlive) { _statusMessage = 'You were defeated by the monster. Game Over!'; } 
    else { _statusMessage = 'Ouch! You lost $monsterDamage HP fighting an 👽. 👽 defeated.'; }
    _player.score += 5;
    
    _playerHitEffect();
  }

  Color _playerGlowColor = Colors.transparent;

  void _playerHitEffect() {
    setState(() {
      _playerGlowColor = Colors.redAccent;
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _playerGlowColor = Colors.transparent;
        });
      }
    });
  }


  Color _getTileColor(TileType type, int r, int c) {
    Color baseColor;
    switch (type) {
      case TileType.wall: baseColor = Colors.grey.shade800; break;
      case TileType.monster: baseColor = Colors.red.shade800; break;
      case TileType.item: baseColor = Colors.yellow.shade800; break;
      case TileType.player: 
        // Dynamic player color: Red pulse on low HP
        baseColor = _player.hp <= 3 ? Colors.pinkAccent : Colors.green.shade600; 
        break;
      case TileType.empty: baseColor = Colors.brown.shade800; break;
    }
    
    // Apply temporary glow effect only to the player's tile after combat
    if (type == TileType.player && _playerGlowColor != Colors.transparent) {
      return _playerGlowColor;
    }
    
    return baseColor;
  }
  
  Widget _buildControlPad() {
    return Column(
      children: <Widget>[
        _buildDirectionButton(0, -1, Icons.arrow_upward),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _buildDirectionButton(-1, 0, Icons.arrow_back),
            const SizedBox(width: 50),
            _buildDirectionButton(1, 0, Icons.arrow_forward),
          ],
        ),
        _buildDirectionButton(0, 1, Icons.arrow_downward),
      ],
    );
  }

  Widget _buildDirectionButton(int dx, int dy, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: ElevatedButton(
        onPressed: _player.isAlive ? () => _move(dx, dy) : null,
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(12), shape: const CircleBorder(), minimumSize: const Size(50, 50)),
        child: Icon(icon, size: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('The DartPad Dungeon')),
      body: Center(
        child: Column(
          children: <Widget>[
            Padding(padding: const EdgeInsets.all(16.0), child: Text(_player.isAlive ? 'HP: ${_player.hp} | Items: ${_player.collectedItems} | Score: ${_player.score}' : 'GAME OVER!', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: _player.isAlive ? Colors.white : Colors.redAccent, fontWeight: FontWeight.bold))),
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.white24)), width: 350, height: 350,
                child: GridView.builder(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _mapSize, crossAxisSpacing: 1.0, mainAxisSpacing: 1.0),
                  itemCount: _mapSize * _mapSize,
                  itemBuilder: (BuildContext context, int index) {
                    final row = index ~/ _mapSize;
                    final col = index % _mapSize;
                    final tile = _gameMap[row][col];
                    
                    // Use AnimatedContainer for smooth color transitions
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200), // Quick animation duration
                      decoration: BoxDecoration(
                        color: _getTileColor(tile, row, col),
                      ),
                      alignment: Alignment.center,
                      child: Text(tile.symbol, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    );
                  },
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0), child: Text(_statusMessage, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
            Expanded(
              flex: 3,
              child: SingleChildScrollView(child: Column(children: [const SizedBox(height: 10), _buildControlPad(), const SizedBox(height: 20), 
                ElevatedButton.icon(onPressed: _initializeGame, icon: const Icon(Icons.refresh), label: const Text('RESET GAME'), 
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white)),
              ])),
            ),
          ],
        ),
      ),
    );
  }
}