import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'order.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = ModalRoute.of(context)!.settings.arguments as Order?;

    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الطلب')),
      body: order == null
          ? const Center(child: Text('لا يوجد طلب'))
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تم تأكيد الطلب!',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text('رقم الطلب: ${order.id}'),
            Text('الاسم: ${order.customerName}'),
            Text('رقم الهاتف: ${order.phone}'),
            Text('العنوان: ${order.address}'),
            Text('الإجمالي: ${order.total.toStringAsFixed(2)} ريال'),
            Text('التاريخ: ${DateFormat('yyyy-MM-dd').format(order.createdAt)}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
              child: const Text('العودة إلى الرئيسية'),
            ),
          ],
        ),
      ),
    );
  }
}