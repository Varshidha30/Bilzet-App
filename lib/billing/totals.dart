import 'package:flutter/material.dart';
import 'models.dart';

class Totals extends StatelessWidget {
  const Totals(this.bill, {super.key});
  final Bill bill;

  Widget _row(String label, int value, {bool bold = false}) {
    final style = TextStyle(
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontSize: bold ? 18 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(label, style: style)),
        Text(money(value), style: style),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        _row('Subtotal', bill.subtotal),
        if (bill.interState)
          _row('IGST', bill.igst)
        else ...[
          _row('CGST', bill.cgst),
          _row('SGST', bill.sgst),
        ],
        const Divider(),
        _row('Total', bill.total, bold: true),
      ]);
}
