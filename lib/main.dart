import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// DATA_MODEL
class Ruleta {
  final String id;
  String name;
  bool isFavorite;

  Ruleta({required this.id, required this.name, this.isFavorite = false});

  // Method to create a new Ruleta instance with updated values
  Ruleta copyWith({String? name, bool? isFavorite}) {
    return Ruleta(
      id: id,
      name: name ?? this.name,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

class RuletaNotifier extends ChangeNotifier {
  final List<Ruleta> _roulettes = [];

  // Initializer list for setting up initial data
  RuletaNotifier() {
    _roulettes.addAll([
      Ruleta(id: '1', name: "Mi ruleta 1", isFavorite: true),
      Ruleta(id: '2', name: "Mi ruleta 2"),
      Ruleta(id: '3', name: "Mi ruleta 3"),
    ]);
  }

  List<Ruleta> get roulettes => List<Ruleta>.unmodifiable(_roulettes);

  void addRuleta(String name) {
    _roulettes.add(Ruleta(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name));
    notifyListeners();
  }

  void deleteRuleta(String id) {
    _roulettes.removeWhere((Ruleta ruleta) => ruleta.id == id);
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final int index = _roulettes.indexWhere((Ruleta ruleta) => ruleta.id == id);
    if (index != -1) {
      _roulettes[index] = _roulettes[index].copyWith(isFavorite: !_roulettes[index].isFavorite);
      notifyListeners();
    }
  }

  void editRuletaName(String id, String newName) {
    final int index = _roulettes.indexWhere((Ruleta ruleta) => ruleta.id == id);
    if (index != -1) {
      _roulettes[index] = _roulettes[index].copyWith(name: newName);
      notifyListeners();
    }
  }

  void playRuleta(String id) {
    // In a real app, this would navigate to a play screen or trigger an animation.
    // For now, we'll just print to the console.
    final Ruleta? ruleta = _roulettes.firstWhereOrNull((Ruleta r) => r.id == id);
    if (ruleta != null) {
      debugPrint('Playing roulette: ${ruleta.name}');
      // Could also trigger a temporary visual feedback, e.g., highlight
    }
  }
}

// Helper extension for Iterable to safely get the first element or null
extension IterableExtension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (final T element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => RuletaNotifier(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mis Ruletas Coloridas',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          scaffoldBackgroundColor: Colors.transparent,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const MisRuletasScreen(),
      ),
    );
  }
}

class MisRuletasScreen extends StatelessWidget {
  const MisRuletasScreen({super.key});

  static const Color colorFondoInicio = Color(0xFFE0F7FA);
  static const Color colorFondoFin = Color(0xFFB2EBF2);
  static const Color colorPrimario = Color(0xFF3949AB);
  static const Color colorAcento = Color(0xFFFF4081);
  static const Color colorLista = Colors.white;
  static const Color colorIconos = Color(0xFF5C6BC0);

  @override
  Widget build(BuildContext context) {
    final RuletaNotifier ruletaNotifier = context.watch<RuletaNotifier>();
    final List<Ruleta> roulettes = ruletaNotifier.roulettes;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colorFondoInicio, colorFondoFin],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Icon(Icons.arrow_back_ios_new, size: 28, color: colorPrimario),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'Mis Ruletas',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: colorPrimario,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 28),
                  ],
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: ListView.builder(
                    itemCount: roulettes.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Ruleta ruleta = roulettes[index];
                      return RuletaItem(
                        key: ValueKey<String>(ruleta.id), // Unique key for efficient list updates
                        ruleta: ruleta,
                        onDelete: () => context.read<RuletaNotifier>().deleteRuleta(ruleta.id),
                        onEdit: () => context.read<RuletaNotifier>().editRuletaName(ruleta.id, '${ruleta.name} (editado)'),
                        onPlay: () => context.read<RuletaNotifier>().playRuleta(ruleta.id),
                        onToggleFavorite: () => context.read<RuletaNotifier>().toggleFavorite(ruleta.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 50),
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorAcento,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: colorAcento.withOpacity(0.4),
                          spreadRadius: 2,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: () {
                          // Add a new roulette with a generic name
                          context.read<RuletaNotifier>().addRuleta("Nueva Ruleta ${roulettes.length + 1}");
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(width: 10),
                              Text(
                                "Crear Ruleta",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RuletaItem extends StatelessWidget {
  final Ruleta ruleta;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onPlay;
  final VoidCallback onToggleFavorite;

  const RuletaItem({
    super.key,
    required this.ruleta,
    required this.onDelete,
    required this.onEdit,
    required this.onPlay,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Container(
        decoration: BoxDecoration(
          color: MisRuletasScreen.colorLista,
          borderRadius: BorderRadius.circular(15),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  ruleta.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF424242),
                  ),
                  overflow: TextOverflow.ellipsis, // Prevent text overflow
                ),
              ),
              // Using SizedBox instead of Spacer for explicit control and to prevent excessive pushing
              const SizedBox(width: 10),

              // Delete (Rojo suave)
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 26, color: Colors.redAccent),
                onPressed: onDelete,
                tooltip: 'Borrar',
              ),

              // Edit (Azul icono por defecto)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 26, color: MisRuletasScreen.colorIconos),
                onPressed: onEdit,
                tooltip: 'Editar',
              ),

              // Play (Verde vibrante)
              IconButton(
                icon: const Icon(Icons.play_circle_fill, size: 30, color: Color(0xFF4CAF50)),
                onPressed: onPlay,
                tooltip: 'Reproducir',
              ),

              // Favorito (Rosa acento)
              IconButton(
                icon: Icon(
                  ruleta.isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: 26,
                  color: MisRuletasScreen.colorAcento,
                ),
                onPressed: onToggleFavorite,
                tooltip: ruleta.isFavorite ? 'Quitar de favoritos' : 'Marcar como favorito',
              ),
            ],
          ),
        ),
      ),
    );
  }
}