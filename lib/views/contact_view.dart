import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myledger/components/payment_component.dart';
import 'package:myledger/models/payment_model.dart';
import 'package:myledger/routing/routes.dart';
import 'package:myledger/viewmodels/contact_viewmodel.dart';

class ContactView extends StatefulWidget {
  final ContactViewModel viewModel;
  const ContactView({super.key, required this.viewModel});

  @override
  State<ContactView> createState() => _ContactViewState();
}

class _ContactViewState extends State<ContactView> {
  Future<void> _goToNewPayment() async {
    final result = await context.push<NewPaymentResult>(
      newPaymentPath,
      extra: NewPaymentExtra(contact: widget.viewModel.contact),
    );

    final payment = result?.payment;
    if (payment == null) return;
    await widget.viewModel.addPayment(payment);
  }

  Future<void> _goToPayment(PaymentObject payment) async {
    final result = await context.push<PaymentResult>(
      '/payment',
      extra: PaymentExtra(payment: payment, contact: widget.viewModel.contact),
    );

    if (result == null) return;
    if (result.action == PaymentViewAction.none) return;

    if (result.action == PaymentViewAction.delete) {
      await widget.viewModel.deletePayment(payment);
    } else if (result.action == PaymentViewAction.update) {
      await widget.viewModel.updatePayment(result.payment);
    }
  }

  Future<void> _deleteContactDialogBuilder(BuildContext context) =>
      showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          backgroundColor: ColorScheme.of(context).secondary,
          title: Text("Excluir contato?"),
          content: Text("Os pagamentos registrados também serão excluídos."),
          actions: [
            TextButton(
              onPressed: () {
                context.pop();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.all(20),
                foregroundColor: ColorScheme.of(context).onSecondary,
                backgroundColor: ColorScheme.of(context).primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                "Cancelar",
                style: TextStyle(color: ColorScheme.of(context).onPrimary),
              ),
            ),
            TextButton(
              onPressed: () {
                context.pop();
                context.pop<ContactResult>(
                  ContactResult(
                    contact: widget.viewModel.contact,
                    action: ContactViewAction.delete,
                  ),
                );
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.all(20),
                foregroundColor: ColorScheme.of(context).onSecondary,
                backgroundColor: ColorScheme.of(context).error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(
                "Excluir",
                style: TextStyle(color: ColorScheme.of(context).onError),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.viewModel,
    builder: (context, child) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (result == null) {
            context.pop<ContactResult>(
              ContactResult(
                contact: widget.viewModel.contact,
                action: widget.viewModel.action,
              ),
            );
          } else {
            context.pop<ContactResult>(result as ContactResult);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ColorScheme.of(context).primary,
            title: Text(
              "Contato",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ColorScheme.of(context).onPrimary,
              ),
            ),
            iconTheme: IconThemeData(color: ColorScheme.of(context).onPrimary),

            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: IconButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ListTile(
                            leading: Icon(Icons.delete),
                            title: Text("Excluir contato"),
                            onTap: () {
                              context.pop();
                              _deleteContactDialogBuilder(context);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  icon: Icon(Icons.more_vert),
                ),
              ),
            ],

            leading: BackButton(
              onPressed: () {
                context.pop<ContactResult>(
                  ContactResult(
                    contact: widget.viewModel.contact,
                    action: widget.viewModel.action,
                  ),
                );
              },
            ),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          "Saldo com ${widget.viewModel.contact.name}",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                            color: ColorScheme.of(context).onSecondary,
                          ),
                        ),

                        Row(
                          spacing: widget.viewModel.contact.balance >= 0
                              ? 0
                              : 3,
                          children: <Widget>[
                            Text(
                              widget.viewModel.contact.balance >= 0 ? "+" : "-",
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              PaymentObject.formatCurrency(
                                widget.viewModel.contact.balance.abs(),
                              ),
                              textAlign: TextAlign.start,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        Text(
                          "Histórico",
                          textAlign: TextAlign.start,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ...widget.viewModel.payments.map(
                    (payment) => PaymentComponent(
                      payment: payment,
                      onTap: () => _goToPayment(payment),
                    ),
                  ),

                  SizedBox(height: 70),
                ],
              ),
            ),
          ),
          floatingActionButton: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: ColorScheme.of(context).primary,
            ),
            onPressed: _goToNewPayment,
            icon: Icon(Icons.add),
            iconSize: 40,
            color: ColorScheme.of(context).onPrimary,
            padding: EdgeInsetsGeometry.all(10),
          ),
        ),
      );
    },
  );
}
