import 'package:flutter/material.dart';
import 'package:myledger/models/contact_model.dart';
import 'package:myledger/models/payment_model.dart';

class ContactComponent extends StatelessWidget {
  final ContactObject contact;
  final void Function()? goTo;

  const ContactComponent({
    super.key,
    required this.contact,
    required this.goTo,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 10, top: 10, right: 10),
    child: TextButton(
      onPressed: goTo,
      style: TextButton.styleFrom(
        padding: EdgeInsetsGeometry.all(20),
        backgroundColor: ColorScheme.of(context).secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        foregroundColor: ColorScheme.of(context).onSecondary,
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Row(
            spacing: 10,
            children: [
              Icon(Icons.person),
              Text(
                contact.name,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
              ),
            ],
          ),
          if (contact.balance != 0)
            Row(
              spacing: contact.balance > 0 ? 0 : 3,
              children: [
                Text(
                  (contact.balance > 0 ? "+" : "-"),
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
                ),
                Text(
                  PaymentObject.formatCurrency(contact.balance.abs()),
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}
