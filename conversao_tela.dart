import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConversaoTela extends StatefulWidget {
  const ConversaoTela({super.key});

  @override
  State<ConversaoTela> createState() => _ConversaoTelaState();
}

class _ConversaoTelaState extends State<ConversaoTela> {
  final TextEditingController _valorController = TextEditingController();
  String _moedaSelecionada = 'Dólar';
  String _tipoConversao = 'Real → Moeda';
  double? _resultado;

  // Taxas de câmbio (valores aproximados para exemplo)
  final Map<String, Map<String, dynamic>> _moedas = {
    'Dólar': {'taxa': 5.50, 'simbolo': '\$', 'sigla': 'USD'},
    'Euro': {'taxa': 6.00, 'simbolo': '€', 'sigla': 'EUR'},
    'Peso Argentino': {'taxa': 0.03, 'simbolo': '\$', 'sigla': 'ARS'},
    'Libra': {'taxa': 7.20, 'simbolo': '£', 'sigla': 'GBP'},
    'Iene': {'taxa': 0.038, 'simbolo': '¥', 'sigla': 'JPY'},
  };

  @override
  void dispose() {
    _valorController.dispose();
    super.dispose();
  }

  void _converter() {
    if (_valorController.text.isEmpty) {
      _mostrarMensagem('Por favor, insira um valor');
      return;
    }

    final double? valor = double.tryParse(_valorController.text.replaceAll(',', '.'));
    
    if (valor == null || valor <= 0) {
      _mostrarMensagem('Insira um valor válido maior que zero');
      return;
    }

    setState(() {
      double taxa = _moedas[_moedaSelecionada]!['taxa'];
      
      if (_tipoConversao == 'Real → Moeda') {
        _resultado = valor / taxa;
      } else {
        _resultado = valor * taxa;
      }
    });
  }

  void _limparCampos() {
    setState(() {
      _valorController.clear();
      _resultado = null;
    });
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: Colors.orange[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _obterSimboloOrigem() {
    if (_tipoConversao == 'Real → Moeda') {
      return 'R\$';
    } else {
      return _moedas[_moedaSelecionada]!['simbolo'];
    }
  }

  String _obterSimboloDestino() {
    if (_tipoConversao == 'Real → Moeda') {
      return _moedas[_moedaSelecionada]!['simbolo'];
    } else {
      return 'R\$';
    }
  }

  String _obterNomeDestino() {
    if (_tipoConversao == 'Real → Moeda') {
      return _moedaSelecionada;
    } else {
      return 'Reais';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Conversão de Moedas'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _limparCampos,
            tooltip: 'Limpar tudo',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[700]!, Colors.grey[100]!],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700]),
                        const SizedBox(width: 10),
                        Text(
                          '1 ${_moedas[_moedaSelecionada]!['sigla']} = R\$ ${_moedas[_moedaSelecionada]!['taxa'].toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: DropdownButtonFormField<String>(
                            initialValue: _tipoConversao,
                            decoration: InputDecoration(
                              labelText: 'Tipo de Conversão',
                              prefixIcon: Icon(Icons.swap_horiz, color: Colors.blue[700]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: false,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Real → Moeda',
                                child: Text('Real → Moeda Estrangeira'),
                              ),
                              DropdownMenuItem(
                                value: 'Moeda → Real',
                                child: Text('Moeda Estrangeira → Real'),
                              ),
                            ],
                            onChanged: (String? novoValor) {
                              setState(() {
                                _tipoConversao = novoValor!;
                                _resultado = null;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 20),

                        TextField(
                          controller: _valorController,
                          decoration: InputDecoration(
                            labelText: _tipoConversao == 'Real → Moeda' 
                                ? 'Valor em Reais (R\$)' 
                                : 'Valor em $_moedaSelecionada',
                            prefixIcon: Icon(Icons.attach_money, color: Colors.green[700]),
                            hintText: '0.00',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          onChanged: (value) {
                            if (_resultado != null) {
                              setState(() {
                                _resultado = null;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          initialValue: _moedaSelecionada,
                          decoration: InputDecoration(
                            labelText: 'Selecione a Moeda',
                            prefixIcon: Icon(Icons.currency_exchange, color: Colors.blue[700]),
                          ),
                          items: _moedas.keys.map((String moeda) {
                            return DropdownMenuItem<String>(
                              value: moeda,
                              child: Row(
                                children: [
                                  Text(
                                    _moedas[moeda]!['simbolo'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(moeda),
                                  const SizedBox(width: 5),
                                  Text(
                                    '(${_moedas[moeda]!['sigla']})',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (String? novoValor) {
                            setState(() {
                              _moedaSelecionada = novoValor!;
                              _resultado = null;
                            });
                          },
                        ),
                        const SizedBox(height: 30),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _converter,
                                icon: const Icon(Icons.calculate),
                                label: const Text('Converter'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue[700],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: _limparCampos,
                              icon: const Icon(Icons.clear),
                              label: const Text('Limpar'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                if (_resultado != null)
                  TweenAnimationBuilder(
                    duration: const Duration(milliseconds: 500),
                    tween: Tween<double>(begin: 0, end: 1),
                    builder: (context, double value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: value,
                          child: child,
                        ),
                      );
                    },
                    child: Card(
                      elevation: 8,
                      color: Colors.green[50],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: Colors.green[700]!, width: 2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green[700],
                              size: 48,
                            ),
                            const SizedBox(height: 15),
                            Text(
                              'Resultado',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${_obterSimboloDestino()} ${_resultado!.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _obterNomeDestino(),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Divider(),
                            const SizedBox(height: 10),
                            Text(
                              '${_obterSimboloOrigem()} ${_valorController.text} = ${_obterSimboloDestino()} ${_resultado!.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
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