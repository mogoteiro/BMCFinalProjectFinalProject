import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/widgets/price_text.dart';
import 'package:intl/intl.dart'; // 1. Import the intl package

class OrderCard extends StatelessWidget {
  // 2. We'll pass in the entire order data map
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  // Helper method to safely format price
  String _formatPrice(dynamic price) {
    if (price == null) return '0.00';
    
    // Convert to double, handling both int and double cases
    double numberPrice;
    if (price is int) {
      numberPrice = price.toDouble();
    } else if (price is double) {
      numberPrice = price;
    } else {
      // Try parsing string or return 0 if invalid
      numberPrice = double.tryParse(price.toString()) ?? 0.0;
    }
    
    return numberPrice.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    
    // 3. Safely get the timestamp
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate;

    if (timestamp != null) {
      // 4. Use DateFormat to make it readable
      //    (e.g., "11/06/2025 - 10:51 AM")
      formattedDate = DateFormat('MM/dd/yyyy - hh:mm a')
          .format(timestamp.toDate());
    } else {
      formattedDate = 'Date not available';
    }

    // 5. Use a Card for a nice UI
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        // 6. Use a ListTile for clean, structured content
        child: ListTile(
          // 7. Title: Total Price with safe number conversion
          title: Row(
            children: [
              const Text('Total: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              PriceText(
                price: _formatPrice(orderData['totalPrice']),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ],
          ),
          
          // 8. Subtitle: Item count and Status with null safety
          subtitle: Text(
            'Items: ${orderData['itemCount'] ?? 0}\n'
            'Status: ${orderData['status'] ?? 'Processing'}',
          ),
          
          // 9. Trailing: The formatted date
          trailing: Text(
            formattedDate,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          
          // 10. Allows the subtitle to have 2 lines
          isThreeLine: true,
        ),
      ),
    );
  }
}
