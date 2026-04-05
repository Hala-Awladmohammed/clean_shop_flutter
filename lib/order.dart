class Order {
  final int id;
  final String customerName;
  final String phone;
  final String address;
  final double total;
  final DateTime createdAt;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.total,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerName: json['customer_name'],
      phone: json['phone'],
      address: json['address'],
      total: double.parse(json['total'].toString()),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}