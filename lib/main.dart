import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulyator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const CalculatorHomePage(),
    );
  }
}

class CalculatorHomePage extends StatefulWidget {
  const CalculatorHomePage({super.key});

  @override
  State<CalculatorHomePage> createState() => _CalculatorHomePageState();
}

class _CalculatorHomePageState extends State<CalculatorHomePage> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'Oddiy Kalkulyator',
    'Ilmiy Kalkulyator',
    'Valyuta Kalkulyator',
    'BMI Kalkulyator',
    'Unit Konverter',
  ];

  final List<IconData> _icons = [
    Icons.calculate,
    Icons.science,
    Icons.currency_exchange,
    Icons.monitor_weight,
    Icons.swap_horiz,
  ];

  final List<Color> _accentColors = [
    const Color(0xFFFF9500),
    const Color(0xFFFF9500),
    const Color(0xFFFF9500),
    const Color(0xFFFF9500),
    const Color(0xFFFF9500),
  ];

  final List<Widget> _screens = [
    const BasicCalculatorScreen(),
    const ScientificCalculatorScreen(),
    const CurrencyCalculatorScreen(),
    const BmiCalculatorScreen(),
    const UnitConverterScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showMenu(context);
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: _screens[_selectedIndex],
      ),
    );
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Kalkulyator',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(_titles.length, (index) {
              return ListTile(
                leading: Icon(_icons[index], color: _accentColors[index]),
                title: Text(
                  _titles[index],
                  style: const TextStyle(color: Colors.white),
                ),
                selected: _selectedIndex == index,
                selectedTileColor: Colors.white.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () {
                  setState(() => _selectedIndex = index);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1C1C1E),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.calculate, size: 48, color: Color(0xFFFF9500)),
                  SizedBox(height: 16),
                  Text(
                    'Kalkulyator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.grey),
            Expanded(
              child: ListView.builder(
                itemCount: _titles.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Icon(
                      _icons[index],
                      color: _selectedIndex == index
                          ? _accentColors[index]
                          : Colors.grey,
                    ),
                    title: Text(
                      _titles[index],
                      style: TextStyle(
                        color: _selectedIndex == index
                            ? Colors.white
                            : Colors.grey,
                        fontWeight: _selectedIndex == index
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                    selected: _selectedIndex == index,
                    selectedTileColor: Colors.white.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BasicCalculatorScreen extends StatefulWidget {
  const BasicCalculatorScreen({super.key});

  @override
  State<BasicCalculatorScreen> createState() => _BasicCalculatorScreenState();
}

class _BasicCalculatorScreenState extends State<BasicCalculatorScreen> {
  String _output = '0';
  String _expression = '';
  double _num1 = 0;
  double _num2 = 0;
  String _operator = '';
  bool _waitingForOperand = false;
  bool _shouldResetDisplay = false;

  void _buttonPressed(String buttonText) {
    setState(() {
      switch (buttonText) {
        case 'AC':
          _output = '0';
          _expression = '';
          _num1 = 0;
          _num2 = 0;
          _operator = '';
          _waitingForOperand = false;
          _shouldResetDisplay = false;
          break;
        case 'C':
          _output = '0';
          _shouldResetDisplay = false;
          break;
        case '+/-':
          if (_output != '0') {
            if (_output.startsWith('-')) {
              _output = _output.substring(1);
            } else {
              _output = '-$_output';
            }
          }
          break;
        case '%':
          double num = double.parse(_output);
          _output = _formatResult(num / 100);
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
          _handleOperator(buttonText);
          break;
        case '=':
          _handleEquals();
          break;
        case '.':
          _handleDecimal();
          break;
        default:
          _handleDigit(buttonText);
      }
    });
  }

  void _handleDigit(String digit) {
    if (_shouldResetDisplay || _output == '0') {
      _output = digit;
      _shouldResetDisplay = false;
    } else if (_output.length < 9) {
      _output += digit;
    }
  }

  void _handleDecimal() {
    if (_shouldResetDisplay) {
      _output = '0.';
      _shouldResetDisplay = false;
    } else if (!_output.contains('.')) {
      _output += '.';
    }
  }

  void _handleOperator(String op) {
    double input = double.parse(_output);

    if (_operator.isNotEmpty && !_shouldResetDisplay) {
      _calculate();
      input = double.parse(_output);
    }

    _num1 = input;
    _operator = op;
    _expression = '$_output $op';
    _shouldResetDisplay = true;
  }

  void _handleEquals() {
    if (_operator.isEmpty) return;

    _num2 = double.parse(_output);
    _calculate();
    _expression = '';
    _operator = '';
  }

  void _calculate() {
    double result = 0;
    switch (_operator) {
      case '+':
        result = _num1 + _num2;
        break;
      case '-':
        result = _num1 - _num2;
        break;
      case '×':
        result = _num1 * _num2;
        break;
      case '÷':
        if (_num2 == 0) {
          _output = 'Error';
          return;
        }
        result = _num1 / _num2;
        break;
    }

    _output = _formatResult(result);
    _shouldResetDisplay = true;

    if (result == result.toInt() && result.toString().length <= 9) {
      _output = result.toInt().toString();
    }
  }

  String _formatResult(double result) {
    if (result.isInfinite || result.isNaN) return 'Error';
    if (result == result.toInt() && result.toString().length <= 9) {
      return result.toInt().toString();
    }
    String str = result.toStringAsFixed(8);
    str = str.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    if (str.length > 9) {
      if (result.abs() >= 1e9 || (result.abs() < 1e-6 && result != 0)) {
        return result.toStringAsExponential(4);
      }
      return result.toStringAsFixed(9 - result.toInt().toString().length);
    }
    return str;
  }

  Widget _buildButton(
    String text, {
    Color? bgColor,
    Color textColor = Colors.white,
    double fontSize = 32,
    int flex = 1,
  }) {
    final bool isOrange = bgColor == null;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: GestureDetector(
          onTap: () => _buttonPressed(text),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: bgColor ?? const Color(0xFF333333),
              borderRadius: BorderRadius.circular(36),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_expression.isNotEmpty)
                    Text(
                      _expression,
                      style: TextStyle(fontSize: 24, color: Colors.grey[400]),
                    ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _output,
                      style: TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.w300,
                        color: _output == 'Error' ? Colors.red : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildButton(
                        'AC',
                        bgColor: const Color(0xFFA5A5A5),
                        textColor: Colors.black,
                      ),
                      _buildButton(
                        '+/-',
                        bgColor: const Color(0xFFA5A5A5),
                        textColor: Colors.black,
                      ),
                      _buildButton(
                        '%',
                        bgColor: const Color(0xFFA5A5A5),
                        textColor: Colors.black,
                      ),
                      _buildButton('÷', bgColor: const Color(0xFFFF9500)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('7'),
                      _buildButton('8'),
                      _buildButton('9'),
                      _buildButton('×', bgColor: const Color(0xFFFF9500)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('4'),
                      _buildButton('5'),
                      _buildButton('6'),
                      _buildButton('-', bgColor: const Color(0xFFFF9500)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('1'),
                      _buildButton('2'),
                      _buildButton('3'),
                      _buildButton('+', bgColor: const Color(0xFFFF9500)),
                    ],
                  ),
                  Row(
                    children: [
                      _buildButton('0', flex: 2),
                      _buildButton('.'),
                      _buildButton('=', bgColor: const Color(0xFFFF9500)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class ScientificCalculatorScreen extends StatefulWidget {
  const ScientificCalculatorScreen({super.key});

  @override
  State<ScientificCalculatorScreen> createState() =>
      _ScientificCalculatorScreenState();
}

class _ScientificCalculatorScreenState
    extends State<ScientificCalculatorScreen> {
  String _output = '0';
  String _expression = '';
  bool _isRadians = false;
  double _memory = 0;

  final List<String> _scientificFunctions = [
    'sin',
    'cos',
    'tan',
    'log',
    'ln',
    '√',
    'x²',
    'x³',
    'π',
    'e',
    '1/x',
    'x^',
    '(',
    ')',
    'n!',
  ];

  final List<String> _history = [];

  void _handleScientificFunction(String function) {
    setState(() {
      double num = double.parse(_output);
      double result = 0;
      String expr = '';

      switch (function) {
        case 'sin':
          expr = 'sin($num)';
          result = _isRadians ? math.sin(num) : math.sin(num * math.pi / 180);
          break;
        case 'cos':
          expr = 'cos($num)';
          result = _isRadians ? math.cos(num) : math.cos(num * math.pi / 180);
          break;
        case 'tan':
          expr = 'tan($num)';
          result = _isRadians ? math.tan(num) : math.tan(num * math.pi / 180);
          break;
        case 'log':
          expr = 'log($num)';
          result = math.log(num) / math.ln10;
          break;
        case 'ln':
          expr = 'ln($num)';
          result = math.log(num);
          break;
        case '√':
          expr = '√($num)';
          result = math.sqrt(num);
          break;
        case 'x²':
          expr = '$num²';
          result = num * num;
          break;
        case 'x³':
          expr = '$num³';
          result = num * num * num;
          break;
        case 'π':
          expr = 'π';
          result = math.pi;
          break;
        case 'e':
          expr = 'e';
          result = math.e;
          break;
        case '1/x':
          expr = '1/$num';
          result = num != 0 ? 1 / num : 0;
          break;
        case 'n!':
          expr = '$num!';
          result = _factorial(num.toInt()).toDouble();
          break;
        default:
          return;
      }

      if (_history.length > 4) _history.removeLast();
      _history.insert(0, '$expr = ${_formatResult(result)}');

      _output = _formatResult(result);
      _expression = expr;
    });
  }

  int _factorial(int n) {
    if (n < 0) return 0;
    if (n <= 1) return 1;
    int result = 1;
    for (int i = 2; i <= n; i++) result *= i;
    return result;
  }

  String _formatResult(double result) {
    if (result.isInfinite || result.isNaN) return 'Error';
    if (result == result.toInt() && result.abs() < 1e10) {
      return result.toInt().toString();
    }
    String str = result.toStringAsFixed(10);
    str = str.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    if (str.length > 9) {
      return result.toStringAsExponential(4);
    }
    return str;
  }

  void _buttonPressed(String text) {
    setState(() {
      switch (text) {
        case 'AC':
          _output = '0';
          _expression = '';
          break;
        case 'C':
          _output = '0';
          break;
        case '⌫':
          if (_output.length > 1) {
            _output = _output.substring(0, _output.length - 1);
          } else {
            _output = '0';
          }
          break;
        case '=':
          _calculate();
          break;
        case 'DEG':
        case 'RAD':
          _isRadians = text == 'RAD';
          break;
        default:
          if (_output == '0' || _expression.isNotEmpty) {
            _output = text;
            _expression = '';
          } else if (_output.length < 9) {
            _output += text;
          }
      }
    });
  }

  void _calculate() {
    try {
      String expr = _output
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', math.pi.toString())
          .replaceAll('e', math.e.toString());

      if (expr.contains('^')) {
        expr = expr.replaceAllMapped(
          RegExp(r'(\d+\.?\d*)\^(\d+\.?\d*)'),
          (m) => 'pow(${m[1]},${m[2]})',
        );
      }

      Parser parser = Parser();
      Expression e = parser.parse(expr);
      double result = e.evaluate();

      _output = _formatResult(result);
    } catch (e) {
      _output = 'Error';
    }
  }

  Widget _buildSciButton(
    String text, {
    bool isOrange = false,
    bool isGray = false,
  }) {
    Color bgColor = const Color(0xFF333333);
    Color textColor = Colors.white;

    if (isOrange) {
      bgColor = const Color(0xFFFF9500);
    } else if (isGray) {
      bgColor = const Color(0xFFA5A5A5);
      textColor = Colors.black;
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: GestureDetector(
          onTap: () {
            if (_scientificFunctions.contains(text)) {
              _handleScientificFunction(text);
            } else {
              _buttonPressed(text);
            }
          },
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: text.length > 2 ? 16 : 20,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_history.isNotEmpty)
                    ...(_history
                        .take(2)
                        .map(
                          (h) => Text(
                            h,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        )),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      _output,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF333333),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => _buttonPressed('DEG'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: !_isRadians
                            ? const Color(0xFFFF9500)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'DEG',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _buttonPressed('RAD'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _isRadians
                            ? const Color(0xFFFF9500)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'RAD',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.count(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildSciButton('sin', isOrange: true),
                    _buildSciButton('cos', isOrange: true),
                    _buildSciButton('tan', isOrange: true),
                    _buildSciButton('AC', isGray: true),
                    _buildSciButton('⌫'),
                    _buildSciButton('log', isOrange: true),
                    _buildSciButton('ln', isOrange: true),
                    _buildSciButton('√', isOrange: true),
                    _buildSciButton('x²', isOrange: true),
                    _buildSciButton('x³', isOrange: true),
                    _buildSciButton('π', isOrange: true),
                    _buildSciButton('e', isOrange: true),
                    _buildSciButton('1/x', isOrange: true),
                    _buildSciButton('n!', isOrange: true),
                    _buildSciButton('('),
                    _buildSciButton('7'),
                    _buildSciButton('8'),
                    _buildSciButton('9'),
                    _buildSciButton('÷', isOrange: true),
                    _buildSciButton(')'),
                    _buildSciButton('4'),
                    _buildSciButton('5'),
                    _buildSciButton('6'),
                    _buildSciButton('×', isOrange: true),
                    _buildSciButton('^'),
                    _buildSciButton('1'),
                    _buildSciButton('2'),
                    _buildSciButton('3'),
                    _buildSciButton('-', isOrange: true),
                    _buildSciButton('C'),
                    _buildSciButton('0'),
                    _buildSciButton('.'),
                    _buildSciButton('=', isOrange: true),
                    _buildSciButton('+', isOrange: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class Parser {
  Expression parse(String expr) {
    return _parseExpression(expr.replaceAll(' ', ''));
  }

  Expression _parseExpression(String expr) {
    return _parseAddSub(expr, 0);
  }

  Expression _parseAddSub(String expr, int pos) {
    Expression left = _parseMulDiv(expr, pos);

    while (left is! Number && expr.isNotEmpty) {
      if (expr.contains('+')) {
        int idx = expr.indexOf('+');
        Expression right = _parseMulDiv(expr, idx + 1);
        return Add(left, right);
      } else if (expr.contains('-')) {
        int idx = expr.indexOf('-');
        if (idx == 0) {
          Expression right = _parseMulDiv(expr, idx + 1);
          return Subtract(Number(0.0), right);
        }
        Expression right = _parseMulDiv(expr, idx + 1);
        return Subtract(left, right);
      }
      break;
    }
    return left;
  }

  Expression _parseMulDiv(String expr, int pos) {
    Expression left = _parsePower(expr, pos);

    while (expr.isNotEmpty) {
      if (expr.contains('*')) {
        int idx = expr.indexOf('*');
        Expression right = _parsePower(expr, idx + 1);
        return Multiply(left, right);
      } else if (expr.contains('/')) {
        int idx = expr.indexOf('/');
        Expression right = _parsePower(expr, idx + 1);
        return Divide(left, right);
      }
      break;
    }
    return left;
  }

  Expression _parsePower(String expr, int pos) {
    if (expr.contains('pow')) {
      int start = expr.indexOf('pow(');
      int comma = expr.indexOf(',');
      int end = expr.indexOf(')');
      double base = double.parse(expr.substring(start + 4, comma));
      double exp = double.parse(expr.substring(comma + 1, end));
      return Power(Number(base), Number(exp));
    }

    String numStr = '';
    int i = 0;
    while (i < expr.length && (expr[i].contains(RegExp(r'[0-9.]')))) {
      numStr += expr[i];
      i++;
    }
    if (numStr.isEmpty) return Number(0.0);
    return Number(double.parse(numStr));
  }
}

abstract class Expression {
  double evaluate();
}

class Number extends Expression {
  final double value;
  Number(this.value);

  @override
  double evaluate() => value;
}

class Add extends Expression {
  final Expression left, right;
  Add(this.left, this.right);

  @override
  double evaluate() => left.evaluate() + right.evaluate();
}

class Subtract extends Expression {
  final Expression left, right;
  Subtract(this.left, this.right);

  @override
  double evaluate() => left.evaluate() - right.evaluate();
}

class Multiply extends Expression {
  final Expression left, right;
  Multiply(this.left, this.right);

  @override
  double evaluate() => left.evaluate() * right.evaluate();
}

class Divide extends Expression {
  final Expression left, right;
  Divide(this.left, this.right);

  @override
  double evaluate() => left.evaluate() / right.evaluate();
}

class Power extends Expression {
  final Expression base, exponent;
  Power(this.base, this.exponent);

  @override
  double evaluate() =>
      math.pow(base.evaluate(), exponent.evaluate()).toDouble();
}

class CurrencyCalculatorScreen extends StatefulWidget {
  const CurrencyCalculatorScreen({super.key});

  @override
  State<CurrencyCalculatorScreen> createState() =>
      _CurrencyCalculatorScreenState();
}

class _CurrencyCalculatorScreenState extends State<CurrencyCalculatorScreen> {
  final TextEditingController _controller = TextEditingController();
  String _result = '';
  String _fromCurrency = 'USD';
  String _toCurrency = 'UZS';
  double _amount = 0;

  final Map<String, Map<String, dynamic>> _currencies = {
    'USD': {'rate': 12650.0, 'flag': '🇺🇸', 'name': 'AQSH dollari'},
    'EUR': {'rate': 13600.0, 'flag': '🇪🇺', 'name': 'Yevro'},
    'RUB': {'rate': 138.0, 'flag': '🇷🇺', 'name': 'Rubl'},
    'GBP': {'rate': 15800.0, 'flag': '🇬🇧', 'name': 'Funt'},
    'CNY': {'rate': 1750.0, 'flag': '🇨🇳', 'name': 'Yuan'},
    'KZT': {'rate': 28.0, 'flag': '🇰🇿', 'name': 'Tenge'},
  };

  void _convert() {
    if (_controller.text.isEmpty) return;

    double amount = double.tryParse(_controller.text) ?? 0;
    double rate = _currencies[_fromCurrency]!['rate'];
    double converted = amount * rate;

    setState(() {
      _amount = amount;
      _result = converted
          .toStringAsFixed(0)
          .replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]} ',
          );
    });
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
      _result = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'From',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF9500).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _currencies[_fromCurrency]!['flag'],
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _fromCurrency,
                        dropdownColor: const Color(0xFF1C1C1E),
                        underline: const SizedBox(),
                        items: _currencies.keys.map((c) {
                          return DropdownMenuItem(
                            value: c,
                            child: Text(
                              c,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() {
                          _fromCurrency = v!;
                          _result = '';
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '0',
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                    onChanged: (_) => _convert(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _swapCurrencies,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.swap_vert,
                  color: Color(0xFFFF9500),
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        'To',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF9500).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '🇺🇿',
                          style: TextStyle(fontSize: 24),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'UZS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _result.isEmpty ? '0' : '$_result UZS',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kurslar',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: _currencies.entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Text(
                                e.value['flag'],
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '1 ${e.key}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              const Spacer(),
                              Text(
                                '${e.value['rate'].toStringAsFixed(0)} UZS',
                                style: const TextStyle(
                                  color: Color(0xFFFF9500),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  String _weight = '';
  String _height = '';
  String _result = '';
  String _status = '';
  Color _statusColor = Colors.grey;

  void _calculate() {
    if (_weight.isEmpty || _height.isEmpty) return;

    double w = double.tryParse(_weight) ?? 0;
    double h = (double.tryParse(_height) ?? 0) / 100;

    if (w <= 0 || h <= 0) return;

    double bmi = w / (h * h);
    bmi = double.parse(bmi.toStringAsFixed(1));

    String status;
    Color color;

    if (bmi < 18.5) {
      status = "Ozg'in";
      color = const Color(0xFF42A5F5);
    } else if (bmi < 25) {
      status = 'Normal';
      color = const Color(0xFF4CAF50);
    } else if (bmi < 30) {
      status = 'Ortiqcha vazn';
      color = const Color(0xFFFF9800);
    } else {
      status = 'Semiz';
      color = const Color(0xFFF44336);
    }

    setState(() {
      _result = bmi.toString();
      _status = status;
      _statusColor = color;
    });
  }

  Widget _buildInputField(
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 8),
          TextField(
            keyboardType: TextInputType.number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w300,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: '0',
              hintStyle: TextStyle(color: Colors.grey),
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Icon(
                      Icons.monitor_weight,
                      color: Color(0xFFFF9500),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'BMI Kalkulyator',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildInputField('Vazn (kg)', _weight, (v) {
                      _weight = v;
                      _calculate();
                    }),
                    const SizedBox(height: 16),
                    _buildInputField("Bo'y (cm)", _height, (v) {
                      _height = v;
                      _calculate();
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (_result.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _statusColor, width: 6),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _result,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                              const Text(
                                'BMI',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          _status,
                          style: TextStyle(
                            color: _statusColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "BMI Shkalasi:",
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        _buildScaleRow(
                          "Ozg'in",
                          '< 18.5',
                          const Color(0xFF42A5F5),
                        ),
                        _buildScaleRow(
                          'Normal',
                          '18.5 - 24.9',
                          const Color(0xFF4CAF50),
                        ),
                        _buildScaleRow(
                          'Ortiqcha vazn',
                          '25 - 29.9',
                          const Color(0xFFFF9800),
                        ),
                        _buildScaleRow(
                          'Semiz',
                          '≥ 30',
                          const Color(0xFFF44336),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScaleRow(String label, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white)),
          ),
          Text(
            range,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController _controller = TextEditingController();
  String _fromUnit = 'm';
  String _toUnit = 'km';
  String _result = '';
  String _selectedCategory = 'Uzunlik';

  final Map<String, Map<String, dynamic>> _categories = {
    'Uzunlik': {
      'icon': Icons.straighten,
      'units': {
        'm': 1.0,
        'km': 1000.0,
        'cm': 0.01,
        'mm': 0.001,
        'ft': 0.3048,
        'in': 0.0254,
      },
    },
    'Vazn': {
      'icon': Icons.scale,
      'units': {
        'kg': 1.0,
        'g': 0.001,
        'mg': 0.000001,
        'lb': 0.453592,
        'oz': 0.0283495,
      },
    },
    'Harorat': {
      'icon': Icons.thermostat,
      'units': {'°C': 1.0, '°F': 1.0, 'K': 1.0},
      'special': true,
    },
  };

  void _convert() {
    if (_controller.text.isEmpty) return;

    double value = double.tryParse(_controller.text) ?? 0;
    double converted = 0;

    if (_selectedCategory == 'Harorat') {
      converted = _convertTemperature(value, _fromUnit, _toUnit);
    } else {
      var units =
          _categories[_selectedCategory]!['units'] as Map<String, double>;
      converted = value * units[_fromUnit]! / units[_toUnit]!;
    }

    setState(() {
      _result = _formatResult(converted);
    });
  }

  double _convertTemperature(double value, String from, String to) {
    double celsius = value;
    if (from == '°F') celsius = (value - 32) * 5 / 9;
    if (from == 'K') celsius = value - 273.15;

    if (to == '°C') return celsius;
    if (to == '°F') return celsius * 9 / 5 + 32;
    if (to == 'K') return celsius + 273.15;
    return celsius;
  }

  String _formatResult(double value) {
    if (value == value.toInt() && value.abs() < 1e10) {
      return value.toInt().toString();
    }
    String str = value.toStringAsFixed(6);
    str = str.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    if (str.length > 9) {
      return value.toStringAsExponential(4);
    }
    return str;
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _result = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    var units =
        (_categories[_selectedCategory]!['units'] as Map<String, dynamic>).keys
            .toList();

    return Container(
      color: Colors.black,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      String category = _categories.keys.elementAt(index);
                      bool isSelected = _selectedCategory == category;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                            var u =
                                (_categories[category]!['units']
                                        as Map<String, dynamic>)
                                    .keys
                                    .toList();
                            _fromUnit = u[0];
                            _toUnit = u[1];
                            _result = '';
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFF9500)
                                : const Color(0xFF1C1C1E),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            child: Row(
                              children: [
                                Icon(
                                  _categories[category]!['icon'] as IconData,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Dan',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<String>(
                                value: _fromUnit,
                                dropdownColor: const Color(0xFF1C1C1E),
                                underline: const SizedBox(),
                                isExpanded: true,
                                items: units
                                    .map(
                                      (u) => DropdownMenuItem(
                                        value: u,
                                        child: Text(
                                          u,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => setState(() {
                                  _fromUnit = v!;
                                  _result = '';
                                }),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _swapUnits,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF9500).withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.swap_horiz,
                              color: Color(0xFFFF9500),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Ga',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButton<String>(
                                value: _toUnit,
                                dropdownColor: const Color(0xFF1C1C1E),
                                underline: const SizedBox(),
                                isExpanded: true,
                                items: units
                                    .map(
                                      (u) => DropdownMenuItem(
                                        value: u,
                                        child: Text(
                                          u,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => setState(() {
                                  _toUnit = v!;
                                  _result = '';
                                }),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C1E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '0',
                    hintStyle: const TextStyle(color: Colors.grey),
                    suffixText: _fromUnit,
                    suffixStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 18,
                    ),
                  ),
                  onChanged: (_) => _convert(),
                ),
              ),
              const SizedBox(height: 24),
              if (_result.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _controller.text,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 24,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _fromUnit,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.arrow_forward, color: Color(0xFFFF9500)),
                      const SizedBox(width: 12),
                      Text(
                        _result,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _toUnit,
                        style: const TextStyle(
                          color: Color(0xFFFF9500),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
