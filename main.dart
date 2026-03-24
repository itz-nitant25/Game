import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const DotsGame(),
    );
  }
}

class DotsGame extends StatefulWidget {
  const DotsGame({super.key});

  @override
  State<DotsGame> createState() => _DotsGameState();
}

class _DotsGameState extends State<DotsGame> {
  int gridSize = 4;

  Set<String> lines = {};
  Set<String> boxes = {};

  bool player1Turn = true;
  int p1 = 0;
  int p2 = 0;

  void drawLine(String id) {
    if (lines.contains(id)) return;

    setState(() {
      lines.add(id);
      bool scored = checkBoxes();
      if (!scored) player1Turn = !player1Turn;
      checkGameOver();
    });
  }

  bool checkBoxes() {
    bool scored = false;

    for (int i = 0; i < gridSize - 1; i++) {
      for (int j = 0; j < gridSize - 1; j++) {
        String top = "h-$i-$j";
        String bottom = "h-${i + 1}-$j";
        String left = "v-$i-$j";
        String right = "v-$i-${j + 1}";
        String boxId = "$i-$j";

        if (lines.contains(top) &&
            lines.contains(bottom) &&
            lines.contains(left) &&
            lines.contains(right) &&
            !boxes.contains(boxId)) {

          boxes.add(boxId);
          scored = true;

          if (player1Turn) {
            p1++;
          } else {
            p2++;
          }
        }
      }
    }
    return scored;
  }

  void checkGameOver() {
    int totalBoxes = (gridSize - 1) * (gridSize - 1);

    if (boxes.length == totalBoxes) {
      String winner;

      if (p1 > p2) {
        winner = "Player 1 Wins!";
      } else if (p2 > p1) {
        winner = "Player 2 Wins!";
      } else {
        winner = "Draw!";
      }

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text("Game Over"),
          content: Text(winner),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                resetGame();
              },
              child: const Text("Play Again"),
            )
          ],
        ),
      );
    }
  }

  void resetGame() {
    setState(() {
      lines.clear();
      boxes.clear();
      p1 = 0;
      p2 = 0;
      player1Turn = true;
    });
  }

  Widget dot() {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget box(int i, int j) {
    String id = "$i-$j";

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: boxes.contains(id)
            ? (player1Turn
                ? Colors.blue.withOpacity(0.4)
                : Colors.red.withOpacity(0.4))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget hLine(int i, int j) {
    String id = "h-$i-$j";

    return GestureDetector(
      onTap: () => drawLine(id),
      child: Container(
        margin: const EdgeInsets.all(2),
        width: 60,
        height: 8,
        decoration: BoxDecoration(
          color: lines.contains(id)
              ? (player1Turn ? Colors.blue : Colors.red)
              : Colors.grey[800],
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget vLine(int i, int j) {
    String id = "v-$i-$j";

    return GestureDetector(
      onTap: () => drawLine(id),
      child: Container(
        margin: const EdgeInsets.all(2),
        width: 8,
        height: 60,
        decoration: BoxDecoration(
          color: lines.contains(id)
              ? (player1Turn ? Colors.blue : Colors.red)
              : Colors.grey[800],
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text("TriBattle"),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          Text(
            "Player 1: $p1   |   Player 2: $p2",
            style: const TextStyle(fontSize: 18),
          ),

          const SizedBox(height: 10),

          Text(
            player1Turn ? "Player 1 Turn" : "Player 2 Turn",
            style: TextStyle(
              fontSize: 16,
              color: player1Turn ? Colors.blue : Colors.red,
            ),
          ),

          const SizedBox(height: 20),

          Column(
            children: List.generate(gridSize, (i) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(gridSize, (j) {
                      return Row(
                        children: [
                          dot(),
                          if (j < gridSize - 1) hLine(i, j),
                        ],
                      );
                    }),
                  ),
                  if (i < gridSize - 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(gridSize, (j) {
                        return Row(
                          children: [
                            vLine(i, j),
                            if (j < gridSize - 1) box(i, j),
                          ],
                        );
                      }),
                    ),
                ],
              );
            }),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueGrey,
            ),
            onPressed: resetGame,
            child: const Text("Restart"),
          )
        ],
      ),
    );
  }
}