import 'package:flutter/material.dart';

void main() => runApp(const MainApp());

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Aforo – Ferry Isla Mujeres',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0077b6), foregroundColor: Colors.white),
      ),
      home: const AforoControlPage(),
    );
  }
}

class AforoControlPage extends StatefulWidget {
  const AforoControlPage({super.key});
  @override
  State<AforoControlPage> createState() => _AforoControlPageState();
}

class _AforoControlPageState extends State<AforoControlPage> {
  int _aforoActual = 0;
  int _capacidadMaxima = 100;
  bool _capacidadFijada = false; 
  
  final List<String> _historialEventos = [];
  final TextEditingController _capacidadController = TextEditingController(text: '100');
  final FocusNode _capacidadFocusNode = FocusNode();

  @override
  void dispose() {
    _capacidadController.dispose();
    _capacidadFocusNode.dispose();
    super.dispose();
  }

  // Lógica principal: Aplicar capacidad
  void _aplicarCapacidad() {
    if (_capacidadFijada) { 
       ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La capacidad ya fue establecida y no se puede cambiar.')),
       );
       return;
    }
    
    setState(() {
      final int? nuevaCapacidad = int.tryParse(_capacidadController.text);
      if (nuevaCapacidad != null && nuevaCapacidad > 0) {
        _capacidadMaxima = nuevaCapacidad;
        if (_aforoActual > _capacidadMaxima) _aforoActual = _capacidadMaxima;
        _agregarEvento('Capacidad Máxima FIJADA: $_capacidadMaxima personas');
        _capacidadFocusNode.unfocus();
        
        _capacidadFijada = true; 

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Capacidad no válida.')),
        );
      }
    });
  }

  // Lógica principal: Cambiar Aforo con validaciones (sin cambios)
  void _cambiarAforo(int cambio) {
    setState(() {
      int nuevoAforo = _aforoActual + cambio;
      if (nuevoAforo < 0) nuevoAforo = 0; 
      
      if (nuevoAforo > _capacidadMaxima) {
        if (cambio > 0 && _aforoActual == _capacidadMaxima) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aforo Máximo Alcanzado.')),
          );
          return; 
        }
        nuevoAforo = _capacidadMaxima;
      }
      
      if (nuevoAforo != _aforoActual) {
        final String tipo = cambio > 0 ? 'Entraron' : 'Salieron';
        _agregarEvento('$tipo ${cambio.abs()} → Aforo: $nuevoAforo/$_capacidadMaxima');
        _aforoActual = nuevoAforo;
      }
    });
  }

  void _reiniciarAforo() {
    setState(() {
      _aforoActual = 0;
      _historialEventos.clear();
      _agregarEvento('Aforo Reiniciado a 0. Historial limpiado.');
    });
  }

  void _agregarEvento(String evento) {
    _historialEventos.insert(0, '(${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}) $evento');
  }

  double get _porcentajeOcupacion => _capacidadMaxima > 0 ? (_aforoActual / _capacidadMaxima) : 0.0;
  
  Color _getColorSemforo() {
    final double porcentaje = _porcentajeOcupacion * 100;
    if (porcentaje >= 90) return Colors.red; 
    if (porcentaje >= 60) return Colors.amber; 
    return Colors.green; 
  }
  
  Widget _buildLight(Color lightColor, Color activeColor) => Container(
    width: 30, height: 30, margin: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      color: activeColor == lightColor ? lightColor : lightColor.withOpacity(0.2),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.black54, width: 1),
    ),
  );

  // FUNCIÓN CORREGIDA para la validación visual y funcional de botones
  Widget _buildControlButton(String text, int cambio, Color color) {
    // 1. Lógica de Activación/Desactivación
    final bool maximoAlcanzado = (_aforoActual + cambio) > _capacidadMaxima;
    final bool minimoAlcanzado = (_aforoActual + cambio) < 0;

    final bool estaDesactivado = (cambio > 0 && maximoAlcanzado) || (cambio < 0 && minimoAlcanzado);

    // Si está desactivado, onPressed es null.
    final void Function()? onPressed = estaDesactivado ? null : () => _cambiarAforo(cambio);
    
    // 2. Control de Estilo (para que no se ponga gris)
    final Color buttonColor = estaDesactivado ? color.withOpacity(0.4) : color; // Atenúa el color si está deshabilitado.

    return ElevatedButton(
      onPressed: onPressed, 
      style: ElevatedButton.styleFrom(
        // Usamos el color ajustado (atenuado o normal)
        backgroundColor: buttonColor, 
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
  @override
  Widget build(BuildContext context) {
    final double porcentaje = _porcentajeOcupacion;
    final Color semaforoColor = _getColorSemforo();
    
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 225, 244, 255),
      appBar: AppBar(title: const Text('Control de Aforo – Ferry Isla Mujeres'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 7. Imagen ilustrativa
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network('https://escapadas.mexicodesconocido.com.mx/wp-content/uploads/2025/02/Ultramar-ferry-700x438.jpg', height: 120, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            
            // 2. Campo de capacidad + botón aplicar
            if (!_capacidadFijada) 
              Row(
                children: [
                  Expanded(child: TextField(
                    controller: _capacidadController, focusNode: _capacidadFocusNode, 
                    keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Capacidad Máxima', border: OutlineInputBorder()),
                  )),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _aplicarCapacidad, icon: const Icon(Icons.check), label: const Text('Aplicar'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16), backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  ),
                ],
              )
            else 
              Card(
                color: Colors.teal.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Capacidad Máxima FIJADA: $_capacidadMaxima personas.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            
            const SizedBox(height: 16),

            // 5. Panel de estado (aforo, barra, semáforo)
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // 4. Semáforo Visual
                    Container(
                      padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(15)),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        _buildLight(Colors.red, semaforoColor), 
                        _buildLight(Colors.amber, semaforoColor), 
                        _buildLight(Colors.green, semaforoColor),
                      ]),
                    ),
                    const SizedBox(width: 16),
                    // Información de Aforo
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Aforo: $_aforoActual / $_capacidadMaxima personas', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          Text('Ocupación: ${(porcentaje * 100).toStringAsFixed(1)} %', style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
                          const SizedBox(height: 8),
                          // LinearProgressIndicator
                          LinearProgressIndicator(value: porcentaje, backgroundColor: Colors.grey.shade300, valueColor: AlwaysStoppedAnimation<Color>(semaforoColor), minHeight: 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Botonera de control
            Wrap(
              spacing: 8.0, runSpacing: 8.0, alignment: WrapAlignment.center,
              children: [
                _buildControlButton('+1', 1, Colors.green), 
                _buildControlButton('+2', 2, Colors.green), 
                _buildControlButton('+5', 5, Colors.green),
                Container(width: 1, height: 40, color: Colors.grey.shade400),
                _buildControlButton('−1', -1, Colors.red), 
                _buildControlButton('−2', -2, Colors.red), 
                _buildControlButton('−5', -5, Colors.red),
                ElevatedButton.icon(onPressed: _reiniciarAforo, icon: const Icon(Icons.refresh), label: const Text('Reiniciar Aforo'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white)),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Historial de Eventos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),

            // 6. Historial de eventos (Expanded + ListView)
            Expanded(
              child: ListView.builder(
                itemCount: _historialEventos.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      color: const Color.fromARGB(255, 255, 255, 255),
                      child: Text(_historialEventos[index], style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}