import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';

void main() {
  runApp(const IronKeyApp());
}

class IronKeyApp extends StatelessWidget {
  const IronKeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const IronKeyScreen(),
    );
  }
}

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  //controller para armazenar oq está sendo escrito (_ no começo para ser uma variável privada)
  final TextEditingController _passwordController = TextEditingController();

  int _maxCharacters = 12;
  bool isPin = false;
  bool _isEditable = false;

  int passwordLength = 6;

  bool _includeUppercase = true;
  bool _includeLowercase = true;
  bool _includeNumbers = true;
  bool _includeSymbols = true;

  PasswordComplexity passwordComplexity = PasswordComplexity.medium;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  //sempre q registrar addListener, dar dispose
  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

   void copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Senha copiada!')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: Image.asset(
                    "assets/images/ironman.png",
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                "Blindagem total",
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _passwordController,
                maxLength: _maxCharacters,
                enabled: _isEditable,
                decoration: InputDecoration(
                  //placeholder
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock),
                  //se tiver alguma coisa escrita, mostra o ícone de copiar, senão, não mostra nada
                  suffixIcon: _passwordController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            copyPassword(_passwordController.text);
                          },
                          icon: Icon(Icons.copy),
                        )
                      : null,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Tipo de senha"),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              value: true,
                              groupValue: isPin,
                              onChanged: (value) {
                                setState(() {
                                  isPin = true;
                                });
                              },
                              title: Text("PIN"),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile(
                              value: false,
                              groupValue: isPin,
                              onChanged: (value) {
                                setState(() {
                                  isPin = false;
                                });
                              },
                              title: Text("Senha Padrão"),
                            ),
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),

                      Row(
                        children: [
                          Icon(_isEditable ? Icons.lock_open : Icons.lock),
                          SizedBox(width: 8),
                          Expanded(child: Text("Permitir editar senha?")),
                          Switch(
                            value: _isEditable,
                            onChanged: (value) {
                              setState(() {
                                _isEditable = value;
                              });
                            },
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),
                      SizedBox(height: 20),

                      if (_isEditable) ...[
                        DropdownButtonFormField<PasswordComplexity>(
                          value: passwordComplexity,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: "Complexidade da senha",
                            border: OutlineInputBorder(),
                          ),

                          items: PasswordComplexity.values.map((complexity) {
                            return DropdownMenuItem(
                              value: complexity,
                              child: Text(complexity.title),
                            );
                          }).toList(),

                          onChanged: (value) {
                            setState(() {
                              passwordComplexity = value!;
                              passwordLength =
                                  ((passwordComplexity.maxLength +
                                              passwordComplexity.minLength) /
                                          2)
                                      .toInt();
                            });
                          },
                        ),

                        SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tamanho da senha $passwordLength"),
                        ),

                        Slider(
                          value: passwordLength.toDouble(),
                          min: passwordComplexity.minLength.toDouble(),
                          max: passwordComplexity.maxLength.toDouble(),
                          onChanged: (value) {
                            setState(() {
                              passwordLength = value.toInt();
                              _maxCharacters = passwordLength;
                              if (_passwordController.text.length >
                                  value.toInt()) {
                                _passwordController.text = _passwordController
                                    .text
                                    .substring(0, value.toInt());
                              }
                            });
                          },
                        ),

                        if (!isPin) ...[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text("Caracteres para senha"),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: CheckboxListTile(
                                  value: _includeUppercase,
                                  onChanged: (value) {
                                    setState(() {
                                      _includeUppercase = value ?? true;
                                    });
                                  },
                                  title: Text("Maiúsculas"),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                              ),

                              Expanded(
                                child: CheckboxListTile(
                                  value: _includeLowercase,
                                  onChanged: (value) {
                                    setState(() {
                                      _includeLowercase = value ?? true;
                                    });
                                  },
                                  title: Text("Minúsculas"),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                              ),
                            ],
                          ),

                          Row(
                            children: [
                              Expanded(
                                child: CheckboxListTile(
                                  value: _includeNumbers,
                                  onChanged: (value) {
                                    setState(() {
                                      _includeNumbers = value ?? true;
                                    });
                                  },
                                  title: Text("Números"),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                              ),

                              Expanded(
                                child: CheckboxListTile(
                                  value: _includeSymbols,
                                  onChanged: (value) {
                                    setState(() {
                                      _includeSymbols = value ?? true;
                                    });
                                  },
                                  title: Text("Símbolos"),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final PasswordGenerator generator = isPin
                          ? PinPasswordGenerator()
                          : StandardPasswordGenerator(
                              includeUppercase: _includeUppercase,
                              includeLowercase: _includeLowercase,
                              includeNumbers: _includeNumbers,
                              includeSymbols: _includeSymbols,
                            );
                      final result = generator.generate(passwordLength);
                      setState(() {
                        _passwordController.text = result;
                      });
                    },
                    child: Text("Gerar senha"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract interface class PasswordGenerator {
  String generate(int length);
}

class PinPasswordGenerator implements PasswordGenerator {
  @override
  String generate(int length) {
    const digits = '0123456789';
    final random = Random();

    return List.generate(
      length,
      (_) => digits[random.nextInt(digits.length)],
    ).join();
  }
}

class StandardPasswordGenerator implements PasswordGenerator {
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;
  StandardPasswordGenerator({
    this.includeUppercase = true,
    this.includeLowercase = true,
    this.includeNumbers = true,
    this.includeSymbols = true,
  });
  @override
  String generate(int length) {
    final buffer = StringBuffer();
    if (includeUppercase) buffer.write('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    if (includeLowercase) buffer.write('abcdefghijklmnopqrstuvwxyz');
    if (includeNumbers) buffer.write('0123456789');
    if (includeSymbols) buffer.write('!@#\$%&*()_-+=<>?');
    final chars = buffer.toString();
    if (chars.isEmpty) return '';
    final random = Random();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}

// enum PasswordComplexity {

//   low(title: 'Baixa', length: 6),
//   medium(title: 'Média', length: 10),
//   hig(title: 'Alta', length: 16),

//   final String title;
//   final int length;

//   const PasswordComplexity({required this.title, required this.length});
// }

enum PasswordComplexity { low, medium, high }

extension PasswordComplexityExtension on PasswordComplexity {
  String get title {
    switch (this) {
      case PasswordComplexity.low:
        return 'Baixa';
      case PasswordComplexity.medium:
        return 'Média';
      case PasswordComplexity.high:
        return 'Alta';
    }
  }

  int get minLength {
    switch (this) {
      case PasswordComplexity.low:
        return 4;
      case PasswordComplexity.medium:
        return 4;
      case PasswordComplexity.high:
        return 4;
    }
  }

  int get maxLength {
    switch (this) {
      case PasswordComplexity.low:
        return 8;
      case PasswordComplexity.medium:
        return 12;
      case PasswordComplexity.high:
        return 16;
    }
  }
}

