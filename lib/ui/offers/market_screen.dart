import 'package:flutter/material.dart';
import '../../core/api_client.dart';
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
      final List<dynamic> data = await _api.get('/offers/');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('P2P Market'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchOffers),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to create offer
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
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
            title: Text('${offer.type} USDT', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Limits: ${offer.minAmount} - ${offer.maxAmount} USDT\nMethods: ${offer.paymentMethods.join(", ")}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${offer.price} NGN', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                ElevatedButton(
                  onPressed: () {
                    // Navigate to Offer Details
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                  child: Text(offer.type == 'SELL' ? 'Buy' : 'Sell'),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
