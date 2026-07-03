import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/localization.dart';
import '../../models/offer.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final ApiClient _api = ApiClient();
  List<Offer> _offers = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCurrency = 'ETB';

  @override
  void initState() {
    super.initState();
    _fetchOffers();
  }

  Future<void> _fetchOffers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<dynamic> data = await _api.get('/offers/?fiat_currency=$_selectedCurrency');
      setState(() {
        _offers = data.map((e) => Offer.fromJson(e)).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showCreateOfferSheet() async {
    List<String> availableMethods = ['Telebirr', 'CBE transfer', 'Bank of Abyssinia transfer'];
    try {
      final List<dynamic> pmData = await _api.get('/offers/payment-methods');
      if (pmData.isNotEmpty) {
        availableMethods = pmData.map((e) => e['name'].toString()).toList();
      }
    } catch (_) {}

    if (!mounted) return;
    final localizations = AppLocalizations.of(context)!;
    String offerType = 'SELL';
    String currency = 'ETB';
    final priceController = TextEditingController();
    final minAmountController = TextEditingController();
    final maxAmountController = TextEditingController();
    final termsController = TextEditingController();
    List<String> selectedMethods = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      localizations.translate('create_offer'),
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => setModalState(() => offerType = 'BUY'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: offerType == 'BUY' ? Colors.green : Colors.grey[800],
                            ),
                            child: Text(localizations.translate('buy')),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => setModalState(() => offerType = 'SELL'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: offerType == 'SELL' ? Colors.red : Colors.grey[800],
                            ),
                            child: Text(localizations.translate('sell')),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.grey[900],
                      value: currency,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      ),
                      items: ['ETB', 'NGN', 'USD'].map((curr) => DropdownMenuItem(value: curr, child: Text(curr))).toList(),
                      onChanged: (val) => setModalState(() => currency = val ?? 'ETB'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Price per USDT',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: minAmountController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: localizations.translate('crypto_amount') + ' (Min USDT)',
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: maxAmountController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: localizations.translate('crypto_amount') + ' (Max USDT)',
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    Text(localizations.translate('payment_method') + ':', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...availableMethods.map((method) {
                      return CheckboxListTile(
                        title: Text(method, style: const TextStyle(color: Colors.white)),
                        value: selectedMethods.contains(method),
                        activeColor: Colors.amber,
                        checkColor: Colors.black,
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (bool? val) {
                          setModalState(() {
                            if (val == true) {
                              selectedMethods.add(method);
                            } else {
                              selectedMethods.remove(method);
                            }
                          });
                        },
                      );
                    }).toList(),
                    const SizedBox(height: 12),
                    TextField(
                      controller: termsController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: localizations.translate('terms'),
                        labelStyle: const TextStyle(color: Colors.white70),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white38)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          await _api.post('/offers/', {
                            'type': offerType,
                            'fiat_currency': currency,
                            'price': double.parse(priceController.text),
                            'min_amount': double.parse(minAmountController.text),
                            'max_amount': double.parse(maxAmountController.text),
                            'payment_methods': selectedMethods,
                            'terms': termsController.text,
                          });
                          if (context.mounted) {
                            Navigator.pop(context);
                            _fetchOffers();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to create offer: $e')),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Create Offer', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('p2p_market')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchOffers),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          _buildCurrencyFilter(),
          const Divider(height: 1),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateOfferSheet,
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildCurrencyFilter() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: ['ETB', 'NGN', 'USD'].map((curr) {
          final isSelected = _selectedCurrency == curr;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(curr, style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
              selected: isSelected,
              selectedColor: Colors.amber,
              backgroundColor: Colors.grey[800],
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _selectedCurrency = curr;
                  });
                  _fetchOffers();
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody() {
    final localizations = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error', style: TextStyle(color: Theme.of(context).colorScheme.error)));
    }
    if (_offers.isEmpty) {
      return const Center(child: Text('No active offers found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _offers.length,
      itemBuilder: (context, index) {
        final offer = _offers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text('${offer.type == 'SELL' ? localizations.translate('sell') : localizations.translate('buy')} USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Limits: ${offer.minAmount} - ${offer.maxAmount} USDT\nMethods: ${offer.paymentMethods.join(", ")}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${offer.price} ${offer.fiatCurrency}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                ElevatedButton(
                  onPressed: () {
                    // Start trade flow (can show standard quick-action or detail)
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: Text(offer.type == 'SELL' ? localizations.translate('buy') : localizations.translate('sell')),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
