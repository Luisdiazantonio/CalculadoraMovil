import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String expression = '';

  void onButtonPressed(String value) {
    setState(() {
      // LIMPIAR
      if (value == 'C') {
        expression = '';
        return;
      }

      // BACKSPACE
      if (value == '⌫') {
        if (expression.isNotEmpty) {
          expression = expression.substring(0, expression.length - 1);
        }
        return;
      }

      // IGUAL
      if (value == '=') {
        if (!_isValidExpression(expression)) {
          expression = 'Error';
          return;
        }

        try {
          Parser p = Parser();
          Expression exp = p.parse(expression);
          double result = exp.evaluate(EvaluationType.REAL, ContextModel());

          expression = result
              .toStringAsFixed(8)
              .replaceAll(RegExp(r'0+$'), '')
              .replaceAll(RegExp(r'\.$'), '');
        } catch (_) {
          expression = 'Error';
        }
        return;
      }

      // EVITAR OPERADORES DUPLICADOS
      if (_isOperator(value)) {
        if (expression.isEmpty || _isOperator(expression.characters.last)) {
          return;
        }
      }

      expression += value;
    });
  }

  bool _isOperator(String v) {
    return v == '+' || v == '-' || v == '*' || v == '/';
  }

  bool _isValidExpression(String exp) {
    if (exp.isEmpty) return false;
    if (_isOperator(exp.characters.last)) return false;
    if (exp.contains('/0')) return false;
    return true;
  }

  Widget buildButton(String text, {bool isLarge = false}) {
    return ElevatedButton(
      onPressed: () => onButtonPressed(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: isLarge ? Colors.green : Colors.grey[850],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: EdgeInsets.zero,
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: isLarge ? 40 : 32,
            color: Colors.white,
            fontWeight: isLarge ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget buildDisplay({required int flex}) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        alignment: Alignment.bottomRight,
        color: Colors.black,
        child: Text(
          expression.isEmpty ? '0' : expression,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 48),
        ),
      ),
    );
  }

  Widget buildToolbar() {
    return Container(
      height: 50,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      child: IconButton(
        icon: const Icon(Icons.backspace_outlined, color: Colors.pinkAccent),
        iconSize: 30,
        onPressed: () => onButtonPressed('⌫'),
      ),
    );
  }

  Widget verticalLayout() {
    return Column(
      children: [buildDisplay(flex: 3), buildToolbar(), buildButtonsGrid()],
    );
  }

  Widget horizontalLayout() {
    return Column(
      children: [buildDisplay(flex: 2), buildToolbar(), buildButtonsGridH()],
    );
  }

  Widget buildButtonsGrid() {
    return Expanded(
      flex: 5,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _row(['C', '(', ')', '/']),
            _row(['7', '8', '9', '*']),
            _row(['4', '5', '6', '-']),
            _row(['1', '2', '3', '+']),
            Row(
              children: [
                Expanded(child: buildButton('0')),
                const SizedBox(width: 14),
                Expanded(child: buildButton('.')),
                const SizedBox(width: 14),
                Expanded(flex: 2, child: buildButton('=', isLarge: true)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButtonsGridH() {
    return Expanded(
      flex: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Fila superior: control y operadores
            _row(['C', '(', ')', '/', '*', '+', '-']),

            // Fila de números (asimétrica)
            _row(['7', '8', '9', '4', '5', '6', '']),

            // Fila inferior con =
            Row(
              children: [
                Expanded(child: buildButton('0')),
                const SizedBox(width: 12),
                Expanded(child: buildButton('1')),
                const SizedBox(width: 12),
                Expanded(child: buildButton('2')),
                const SizedBox(width: 12),
                Expanded(child: buildButton('3')),
                const SizedBox(width: 12),
                Expanded(child: buildButton('.')),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: buildButton('=', isLarge: true)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<String> values) {
    return Expanded(
      child: Row(
        children: values.map((v) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: v.isEmpty ? const SizedBox() : buildButton(v),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: OrientationBuilder(
        builder: (context, orientation) {
          return orientation == Orientation.portrait
              ? verticalLayout()
              : horizontalLayout();
        },
      ),
    );
  }
}
