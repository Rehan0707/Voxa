import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';

class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.intent,
    required this.actionData,
  });

  final String intent;
  final Map<String, dynamic> actionData;

  @override
  Widget build(BuildContext context) {
    return _BaseCard(
      title: _getTitle(),
      icon: _getIcon(),
      accentColor: _getAccentColor(),
      children: _buildContent(context),
    );
  }

  String _getTitle() {
    switch (intent) {
      case 'UBER_BOOKING':
        return 'Uber to ${actionData['destination'] ?? 'Selected Destination'}';
      case 'AMAZON_SEARCH':
        return 'Amazon Search Results';
      case 'BLINKIT_ORDER':
        return 'Blinkit Cart Summary';
      default:
        return 'Results';
    }
  }

  IconData _getIcon() {
    switch (intent) {
      case 'UBER_BOOKING':
        return Icons.directions_car_rounded;
      case 'AMAZON_SEARCH':
        return Icons.shopping_bag_rounded;
      case 'BLINKIT_ORDER':
        return Icons.flash_on_rounded;
      default:
        return Icons.info_outline;
    }
  }

  Color _getAccentColor() {
    switch (intent) {
      case 'UBER_BOOKING':
        return Colors.black;
      case 'AMAZON_SEARCH':
        return const Color(0xFFFF9900);
      case 'BLINKIT_ORDER':
        return const Color(0xFFFFD100);
      default:
        return AppTheme.primaryGreen;
    }
  }

  List<Widget> _buildContent(BuildContext context) {
    if (intent == 'UBER_BOOKING' && actionData.containsKey('options')) {
      final options = actionData['options'] as List<dynamic>;
      return options.map((opt) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(opt['type'] ?? 'Uber'),
          subtitle: Text(opt['duration'] ?? '5 mins away'),
          trailing: Text(
            opt['price'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
          ),
          onTap: () => _launchWebUrl(_getUberUrl()),
        );
      }).toList();
    } else if (intent == 'AMAZON_SEARCH' && actionData.containsKey('products')) {
      final products = actionData['products'] as List<dynamic>;
      return products.map((prod) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(prod['name'] ?? 'Product'),
          subtitle: Text(prod['rating'] ?? '4.5 ★'),
          trailing: Text(
            prod['price'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          onTap: () => _launchWebUrl(_getAmazonUrl()),
        );
      }).toList();
    } else if (intent == 'BLINKIT_ORDER' && actionData.containsKey('items')) {
      final items = actionData['items'] as List<dynamic>;
      return [
        ...items.map((item) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item['name'] ?? 'Item'),
            subtitle: Text(item['quantity'] ?? '1 unit'),
            trailing: Text(item['price'] ?? '', style: const TextStyle(color: Colors.black87)),
          );
        }),
        const Divider(),
        ElevatedButton(
          onPressed: () => _launchWebUrl(_getBlinkitUrl()),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFD100),
            foregroundColor: Colors.black,
            minimumSize: const Size(double.infinity, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Checkout on Blinkit'),
        ),
      ];
    }
    return [const Text('Processing your request...')];
  }

  Future<void> _launchWebUrl(String url) async {
    final uri = Uri.parse(url);
    // Use externalApplication to ensure it opens in a real browser/app
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _getUberUrl() {
    final dest = Uri.encodeComponent(actionData['destination'] ?? '');
    return 'https://m.uber.com/ul/?action=setPickup&dropoff[formatted_address]=$dest';
  }

  String _getAmazonUrl() {
    // Check for query or use the first product name
    final query = Uri.encodeComponent(
      actionData['query'] ?? (actionData['products'] as List?)?.first['name'] ?? 'headphones',
    );
    return 'https://www.amazon.in/s?k=$query';
  }

  String _getBlinkitUrl() {
    final query = Uri.encodeComponent((actionData['items'] as List?)?.first['name'] ?? 'milk');
    return 'https://blinkit.com/s/?q=$query';
  }
}

class _BaseCard extends StatelessWidget {
  const _BaseCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color accentColor;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accentColor, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
