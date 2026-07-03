import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/trade.dart';

class TradeListScreen extends StatefulWidget {
  const TradeListScreen({super.key});

  @override
  State<TradeListScreen> createState() => _TradeListScreenState();
}

class _TradeListScreenState extends State<TradeListScreen> {
  final ApiClient _api = ApiClient();
  List<Trade> _trades = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchTrades();
  }

  Future<void> _fetchTrades() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final List<dynamic> data = await _api.get('/trades/');
      setState(() {
        _trades = data.map((e) => Trade.fromJson(e)).toList();
        // Sort by created at descending
        _trades.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'FIAT_SENT': return Colors.blue;
      case 'COMPLETED': return Colors.green;
      case 'CANCELLED': return Colors.red;
      case 'DISPUTED': return Colors.purple;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trades'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchTrades),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error', style: TextStyle(color: Theme.of(context).colorScheme.error)));
    }
    if (_trades.isEmpty) {
      return const Center(child: Text('No active trades found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _trades.length,
      itemBuilder: (context, index) {
        final trade = _trades[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text('Trade #${trade.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${trade.cryptoAmount} USDT for ${trade.fiatAmount} NGN\nStarted: ${trade.createdAt.toLocal().toString().split(".")[0]}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(trade.status).withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _getStatusColor(trade.status)),
              ),
              child: Text(
                trade.status,
                style: TextStyle(color: _getStatusColor(trade.status), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            onTap: () {
              // Navigate to active trade
            },
          ),
        );
      },
    );
  }
}
