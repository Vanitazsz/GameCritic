import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const ModernRetroCritic());
}

class ModernRetroCritic extends StatelessWidget {
  const ModernRetroCritic({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Modern Retro Critic',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212), // Clean Dark Grey
        primaryColor: const Color(0xFFBB86FC), // Soft Purple
        cardColor: const Color(0xFF1E1E1E), 
        fontFamily: 'Roboto', 
        
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 134, 13, 118),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF03DAC6), // Teal Accent
            foregroundColor: const Color.fromARGB(255, 255, 255, 255),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFBB86FC),
          foregroundColor: Color.fromARGB(255, 255, 255, 255),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

// --- 💾 DATA MODELS ---

class Review {
  final String text;
  final int stars;
  final double score;
  final DateTime date;
  final List<String> tags;

  Review({
    required this.text, 
    required this.stars, 
    required this.score, 
    DateTime? date,
    List<String>? tags
  }) : date = date ?? DateTime.now(), tags = tags ?? [];

  Map<String, dynamic> toJson() => {
    'text': text, 'stars': stars, 'score': score, 
    'date': date.toIso8601String(), 'tags': tags,
  };

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      text: json['text'], stars: json['stars'], score: json['score'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}

class Game {
  String id;
  String name;
  final List<Review> reviews;

  Game({required this.id, required this.name, List<Review>? reviews}) 
      : reviews = reviews ?? [];

  double get averageStars {
    if (reviews.isEmpty) return 0.0;
    double sum = reviews.fold(0, (prev, r) => prev + r.stars);
    return sum / reviews.length;
  }

  String get tier {
    double avg = averageStars;
    if (avg >= 4.7) return "GOD"; 
    if (avg >= 4.0) return "S";
    if (avg >= 3.0) return "A";
    if (avg >= 2.0) return "B";
    return "F";
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 
    'reviews': reviews.map((r) => r.toJson()).toList(),
  };

  factory Game.fromJson(Map<String, dynamic> json) {
    var reviewList = json['reviews'] as List;
    List<Review> reviews = reviewList.map((r) => Review.fromJson(r)).toList();
    return Game(id: json['id'], name: json['name'], reviews: reviews);
  }
}

// --- 🧠 UNIVERSAL SENTIMENT ENGINE (Formal + Slang) ---

class SentimentEngine {
  static final Map<String, int> _wordWeights = {
    // 🌟 EXCEPTIONAL (+3)
    // Slang
    'goat': 3, 'goated': 3, 'peak': 3, 'masterpiece': 3, 'cinema': 3,
    'godlike': 3, 'banger': 3, 'phenomenal': 3,
    // Formal
    'exceptional': 3, 'exquisite': 3, 'extraordinary': 3, 'flawless': 3,
    'revolutionary': 3, 'breathtaking': 3, 'superb': 3, 'magnificent': 3,
    'unparalleled': 3, 'visionary': 3, 'engrossing': 3, 'compelling': 3, 'best': 3,

    // 🔥 POSITIVE (+2)
    // Slang
    'fire': 2, 'gas': 2, 'w': 2, 'cracked': 2, 'clean': 2, 'addicting': 2,
    // Formal
    'excellent': 2, 'impressive': 2, 'commendable': 2, 'superior': 2,
    'robust': 2, 'polished': 2, 'intuitive': 2, 'innovative': 2,
    'seamless': 2, 'refined': 2, 'delightful': 2, 'charming': 2,
    'memorable': 2, 'vibrant': 2, 'sophisticated': 2, 'effective': 2,
    'beautiful': 2, 'gorgeous': 2, 'fluid': 2, 'satisfying': 2,

    // 👍 POSITIVE/NEUTRAL (+1)
    // Slang
    'solid': 1, 'chill': 1, 'based': 1,
    // Formal
    'good': 1, 'decent': 1, 'competent': 1, 'adequate': 1, 'enjoyable': 1,
    'worthwhile': 1, 'functional': 1, 'pleasant': 1, 'passable': 1,
    'fair': 1, 'respectable': 1, 'consistent': 1,

    // 😐 MIXED/NEGATIVE (-1)
    // Slang
    'mid': -1, 'meh': -1, 'cap': -1, 'sus': -1,
    // Formal
    'mediocre': -1, 'average': -1, 'uninspired': -1, 'forgetable': -1,
    'clunky': -1, 'repetitive': -1, 'tedious': -1, 'bland': -1,
    'lackluster': -1, 'underwhelming': -1, 'dated': -1, 'generic': -1,
    'inconsistent': -1, 'confusing': -1, 'subpar': -1, 'questionable': -1,

    // 👎 NEGATIVE (-2)
    // Slang
    'trash': -2, 'L': -2, 'brick': -2, 'cooked': -2, 'bad': -2,
    // Formal
    'poor': -2, 'defective': -2, 'inferior': -2, 'flawed': -2,
    'problematic': -2, 'disappointing': -2, 'frustrating': -2,
    'unpolished': -2, 'shallow': -2, 'hollow': -2, 'messy': -2,
    'chaotic': -2, 'unbalanced': -2, 'weak': -2, 'dull': -2,

    // 💀 ABYSMAL (-3)
    // Slang
    'dogwater': -3, 'unplayable': -3, 'scam': -3, 'garbage': -3,
    // Formal
    'abysmal': -3, 'atrocious': -3, 'dreadful': -3, 'appalling': -3,
    'unacceptable': -3, 'broken': -3, 'disastrous': -3, 'incompetent': -3,
    'catastrophic': -3, 'horrendous': -3, 'repulsive': -3, 'worthless': -3
  };

  static final Set<String> _negations = {
    'not', 'no', 'never', 'neither', 'nor', 'lack', 'lacks', 'without'
  };
  
  static final Set<String> _intensifiers = {
    'very', 'extremely', 'highly', 'incredibly', 'absolutely', 'utterly', 
    'really', 'truly', 'profoundly', 'deeply', 'so', 'too'
  };

  static Map<String, dynamic> analyze(String text) {
    String lowerText = text.toLowerCase();
    
    // Auto-Tagging
    List<String> tags = [];
    if (lowerText.contains('narrative') || lowerText.contains('story') || lowerText.contains('plot') || lowerText.contains('writing')) tags.add('STORY');
    if (lowerText.contains('aesthetic') || lowerText.contains('visual') || lowerText.contains('graphic') || lowerText.contains('art')) tags.add('VISUALS');
    if (lowerText.contains('mechanic') || lowerText.contains('gameplay') || lowerText.contains('system')) tags.add('GAMEPLAY');
    if (lowerText.contains('bug') || lowerText.contains('glitch') || lowerText.contains('performance') || lowerText.contains('crash')) tags.add('TECHNICAL');
    if (lowerText.contains('sound') || lowerText.contains('music') || lowerText.contains('score') || lowerText.contains('audio')) tags.add('AUDIO');

    // Scoring
    List<String> words = lowerText.replaceAll(RegExp(r'[^\w\s]'), '').split(RegExp(r'\s+'));
    double totalScore = 0.0;
    
    for (int i = 0; i < words.length; i++) {
      String word = words[i];
      if (_wordWeights.containsKey(word)) {
        double val = _wordWeights[word]!.toDouble();
        
        // Context Logic
        if (i > 0) {
          String prev = words[i-1];
          // Negation: "not terrible" -> good
          if (_negations.contains(prev)) val = -val;
          // Intensifier: "utterly terrible" -> worse
          if (_intensifiers.contains(prev)) val = (val > 0) ? val + 1 : val - 1;
        }
        totalScore += val;
      }
    }

    int stars;
    if (totalScore >= 4) stars = 5;
    else if (totalScore >= 2) stars = 4;
    else if (totalScore >= 0.5) stars = 3;
    else if (totalScore >= -1.5) stars = 2;
    else stars = 1;

    double polarity = (totalScore / 6.0).clamp(-1.0, 1.0);
    return {'stars': stars, 'score': polarity, 'tags': tags};
  }
}

// --- 📱 MAIN SCREEN ---

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  List<Game> games = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // --- SAVE/LOAD ---
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('universal_reviews_v5');
    
    if (data != null) {
      setState(() {
        games = (jsonDecode(data) as List).map((j) => Game.fromJson(j)).toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    String encoded = jsonEncode(games.map((g) => g.toJson()).toList());
    await prefs.setString('universal_reviews_v5', encoded);
  }

  Future<void> _addGame(String name) async {
    setState(() {
      games.add(Game(id: DateTime.now().toString(), name: name));
    });
    await _saveData(); 
  }

  Future<void> _deleteGame(int index) async {
     setState(() => games.removeAt(index));
     await _saveData();
  }

  Future<void> _forceSave() async {
    setState(() {}); 
    await _saveData();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      GameListScreen(
        games: games, 
        onAdd: _addGame, 
        onDelete: _deleteGame, 
        onForceSave: _forceSave,
      ),
      HallOfFameScreen(games: games),
    ];

    return Scaffold(
      body: isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF03DAC6))) 
        : pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        backgroundColor: const Color.fromARGB(255, 134, 13, 118),
        indicatorColor: const Color(0xFFBB86FC).withOpacity(0.3),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.videogame_asset), label: 'Library'),
          NavigationDestination(icon: Icon(Icons.emoji_events), label: 'Rankings'),
        ],
      ),
    );
  }
}

// --- 🎮 TAB 1: LIBRARY ---

class GameListScreen extends StatelessWidget {
  final List<Game> games;
  final Function(String) onAdd;
  final Function(int) onDelete;
  final VoidCallback onForceSave;

  const GameListScreen({super.key, required this.games, required this.onAdd, required this.onDelete, required this.onForceSave});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("MY LIBRARY")),
      body: games.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.gamepad, size: 60, color: Colors.grey),
                  SizedBox(height: 20),
                  Text("Library Empty", style: TextStyle(fontSize: 18, color: Colors.grey)),
                  Text("Tap the + button to add a game", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                return Dismissible(
                  key: Key(game.id),
                  background: Container(
                    decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.centerRight, 
                    padding: const EdgeInsets.only(right: 20), 
                    margin: const EdgeInsets.only(bottom: 12),
                    child: const Icon(Icons.delete, color: Colors.white)
                  ),
                  onDismissed: (_) => onDelete(index),
                  child: ModernGameCard(
                    game: game,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => GameDetailScreen(game: game, onSaveRequired: onForceSave)),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    TextEditingController c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("New Game", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: c, 
          autofocus: true, 
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "E.g. The Witcher 3", 
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color.fromARGB(31, 255, 255, 255),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              if (c.text.isNotEmpty) { onAdd(c.text); Navigator.pop(ctx); }
            }, 
            child: const Text("Add Game")
          )
        ],
      ),
    );
  }
}

// --- 🏆 TAB 2: RANKINGS ---

class HallOfFameScreen extends StatelessWidget {
  final List<Game> games;
  const HallOfFameScreen({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    List<Game> sorted = List.from(games);
    sorted.sort((a, b) => b.averageStars.compareTo(a.averageStars));

    return Scaffold(
      appBar: AppBar(title: const Text("LEADERBOARD")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          final game = sorted[index];
          final tier = game.tier;
          
          Color tierColor = Colors.grey;
          if (tier == 'GOD') tierColor = const Color(0xFFFFD700);
          if (tier == 'S') tierColor = const Color(0xFFBB86FC);
          if (tier == 'A') tierColor = const Color(0xFF03DAC6);
          if (tier == 'F') tierColor = Colors.redAccent;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: tierColor.withOpacity(0.2),
                child: Text("#${index + 1}", style: TextStyle(color: tierColor, fontWeight: FontWeight.bold)),
              ),
              title: Text(game.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(tier == 'GOD' ? "LEGENDARY STATUS" : "Tier: $tier", style: TextStyle(color: tierColor, fontSize: 12)),
              trailing: Text("${game.averageStars.toStringAsFixed(1)} ⭐", style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          );
        },
      ),
    );
  }
}

// --- 📝 DETAILS & CHART SCREEN ---

class GameDetailScreen extends StatefulWidget {
  final Game game;
  final VoidCallback onSaveRequired;
  const GameDetailScreen({super.key, required this.game, required this.onSaveRequired});

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  void _postReview(String text) {
    var result = SentimentEngine.analyze(text);
    setState(() {
      widget.game.reviews.add(Review(
        text: text,
        stars: result['stars'],
        score: result['score'],
        tags: result['tags'],
      ));
    });
    widget.onSaveRequired(); // FORCE SAVE
  }

  @override
  Widget build(BuildContext context) {
    List<FlSpot> spots = [];
    for (int i = 0; i < widget.game.reviews.length; i++) {
      spots.add(FlSpot(i.toDouble(), widget.game.reviews[i].stars.toDouble()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.game.name)),
      body: Column(
        children: [
          // CHART
          if (spots.length > 1)
            Container(
              height: 150,
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.only(right: 20, top: 10, bottom: 10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.2), blurRadius: 10)],
              ),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minY: 1, maxY: 5,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(0xFFBB86FC),
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: const Color(0xFFBB86FC).withOpacity(0.1)),
                    ),
                  ],
                ),
              ),
            ),

          // REVIEW LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.game.reviews.length,
              itemBuilder: (context, index) {
                final review = widget.game.reviews[widget.game.reviews.length - 1 - index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ...List.generate(review.stars, (i) => const Icon(Icons.star, size: 16, color: Colors.amber)),
                          const Spacer(),
                          // TAGS
                          ...review.tags.map((t) => Container(
                            margin: const EdgeInsets.only(left: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFF03DAC6).withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                            child: Text(t, style: const TextStyle(fontSize: 10, color: Color(0xFF03DAC6), fontWeight: FontWeight.bold)),
                          )),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // HIGHLIGHTED TEXT
                      RichText(text: TextSpan(children: _buildModernHighlight(review.text))),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.edit),
        label: const Text("Write Review"),
        onPressed: () => _showReviewDialog(context),
      ),
    );
  }

  // Modern Text Highlighter (Formal + Slang)
  List<TextSpan> _buildModernHighlight(String text) {
    List<TextSpan> spans = [];
    
    final positives = {
      'goat', 'peak', 'fire', 'clean', 'w', 'good', 'love', 'amazing', 'great', 
      'robust', 'exceptional', 'elegant', 'intuitive', 'compelling', 'solid', 
      'excellent', 'superb', 'beautiful', 'fun'
    };
    
    final negatives = {
      'mid', 'trash', 'l', 'bad', 'buggy', 'cap', 'boring', 'broken', 'tedious',
      'lackluster', 'poor', 'inferior', 'dreadful', 'clunky', 'generic', 'shallow'
    };
    
    for (String word in text.split(' ')) {
      String clean = word.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '');
      Color color = Colors.white70;
      FontWeight weight = FontWeight.normal;

      if (positives.contains(clean)) {
        color = const Color(0xFF03DAC6); // Teal
        weight = FontWeight.bold;
      } else if (negatives.contains(clean)) {
        color = Colors.redAccent;
        weight = FontWeight.bold;
      }
      
      spans.add(TextSpan(text: "$word ", style: TextStyle(color: color, fontWeight: weight, fontSize: 15)));
    }
    return spans;
  }

  void _showReviewDialog(BuildContext context) {
    TextEditingController c = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF121212),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Your Verdict", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            TextField(
              controller: c, maxLines: 3, 
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                filled: true, fillColor: const Color(0xFF1E1E1E),
                hintText: "Is it a masterpiece or a disaster?",
                hintStyle: const TextStyle(color: Colors.grey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () { if (c.text.length > 2) { _postReview(c.text); Navigator.pop(ctx); } },
                child: const Text("Post Review"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// --- 🧩 REUSABLE CARD ---

class ModernGameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;
  const ModernGameCard({super.key, required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.2), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFFBB86FC).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                game.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Color(0xFFBB86FC), fontSize: 22, fontWeight: FontWeight.bold)
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(game.averageStars.toStringAsFixed(1), style: const TextStyle(color: Colors.white70)),
                      const SizedBox(width: 10),
                      Text("•  ${game.reviews.length} Reviews", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey)
          ],
        ),
      ),
    );
  }
}