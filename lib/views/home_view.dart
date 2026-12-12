import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myledger/components/contact_component.dart';
import 'package:myledger/models/contact_model.dart';
import 'package:myledger/models/payment_model.dart';
import 'package:myledger/models/preferences_model.dart';
import 'package:myledger/routing/routes.dart';
import 'package:myledger/viewmodels/home_viewmodel.dart';

class HomeView extends StatefulWidget {
  final HomeViewModel viewModel;
  const HomeView({super.key, required this.viewModel});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  Future<void> _goToNewContact() async {
    final result = await context.push<NewContactResult>('/new_contact');

    if (result?.contact == null) return;

    await widget.viewModel.addContact(result!.contact!);
  }

  Future<void> _goToContact(ContactObject contact) async {
    final result = await context.push<ContactResult>(
      '/contact',
      extra: ContactExtra(contact: contact),
    );

    if (result == null) return;
    await widget.viewModel.handleContactResult(result);
  }

  Future<void> _goToPrefs() async {
    final result = await context.push<PreferencesResult>('/preferences');

    if (result == null) return;
    if (result.actions.updatedIsUsingLocalContacts ||
        result.actions.dataErased) {
      await widget.viewModel.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) => Scaffold(
        appBar: AppBar(
          backgroundColor: ColorScheme.of(context).primary,
          iconTheme: IconThemeData(
            color: ColorScheme.of(context).onPrimary,
            size: 35,
          ),
          title: Text(
            'Início',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ColorScheme.of(context).onPrimary,
            ),
          ),
          leading: IconButton(
            onPressed: _goToPrefs,
            icon: Icon(Icons.settings),
            padding: EdgeInsetsGeometry.all(5),
          ),
        ),
        body: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                spacing: 20,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: ColorScheme.of(context).secondary,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "A Receber",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            PaymentObject.formatCurrency(
                              widget.viewModel.contacts.fold(
                                0,
                                (total, contact) =>
                                    total +
                                    (contact.balance > 0 ? contact.balance : 0),
                              ),
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: ColorScheme.of(context).tertiary,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "A Pagar",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            PaymentObject.formatCurrency(
                              widget.viewModel.contacts.fold(
                                0,
                                (total, contact) =>
                                    total +
                                    (contact.balance < 0 ? contact.balance : 0),
                              ),
                            ),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                spacing: 10,
                children: <Widget>[
                  MenuAnchor(
                    style: MenuStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        ColorScheme.of(context).secondary,
                      ),
                    ),
                    menuChildren: [
                      MenuItemButton(
                        closeOnActivate: false,
                        onPressed: () {
                          if (widget.viewModel.compareKey ==
                              ContactCompareKey.name) {
                            widget.viewModel.changeSortDirection(
                              !widget.viewModel.isReversed,
                            );
                            return;
                          }

                          widget.viewModel.changeSort(ContactCompareKey.name);
                        },
                        trailingIcon:
                            widget.viewModel.compareKey ==
                                ContactCompareKey.name
                            ? widget.viewModel.isReversed
                                  ? const Icon(Icons.arrow_downward)
                                  : const Icon(Icons.arrow_upward)
                            : null,
                        child: const Text('Nome'),
                      ),
                      MenuItemButton(
                        closeOnActivate: false,
                        onPressed: () {
                          if (widget.viewModel.compareKey ==
                              ContactCompareKey.balance) {
                            widget.viewModel.changeSortDirection(
                              !widget.viewModel.isReversed,
                            );
                            return;
                          }

                          widget.viewModel.changeSort(
                            ContactCompareKey.balance,
                          );
                        },
                        trailingIcon:
                            widget.viewModel.compareKey ==
                                ContactCompareKey.balance
                            ? widget.viewModel.isReversed
                                  ? const Icon(Icons.arrow_downward)
                                  : const Icon(Icons.arrow_upward)
                            : null,
                        child: const Text('Saldo'),
                      ),
                    ],
                    builder: (context, controller, child) => TextButton(
                      onPressed: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      style: TextButton.styleFrom(
                        backgroundColor: ColorScheme.of(context).secondary,
                        foregroundColor: ColorScheme.of(context).onSecondary,
                      ),
                      child: Row(
                        spacing: 5,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Ordenar",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                            textHeightBehavior: TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                            ),
                          ),
                          Icon(Icons.sort),
                        ],
                      ),
                    ),
                  ),
                  MenuAnchor(
                    style: MenuStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        ColorScheme.of(context).secondary,
                      ),
                    ),
                    menuChildren: [
                      MenuItemButton(
                        closeOnActivate: false,
                        onPressed: () => widget.viewModel.changeBalanceFilter(
                          ContactBalanceFilter.all,
                        ),
                        trailingIcon:
                            widget.viewModel.balanceFilter ==
                                ContactBalanceFilter.all
                            ? const Icon(Icons.check)
                            : null,
                        child: const Text('Todos'),
                      ),
                      MenuItemButton(
                        closeOnActivate: false,
                        onPressed: () => widget.viewModel.changeBalanceFilter(
                          ContactBalanceFilter.positive,
                        ),
                        trailingIcon:
                            widget.viewModel.balanceFilter ==
                                ContactBalanceFilter.positive
                            ? const Icon(Icons.check)
                            : null,
                        child: const Text('Saldo Positivo'),
                      ),
                      MenuItemButton(
                        closeOnActivate: false,
                        onPressed: () => widget.viewModel.changeBalanceFilter(
                          ContactBalanceFilter.negative,
                        ),
                        trailingIcon:
                            widget.viewModel.balanceFilter ==
                                ContactBalanceFilter.negative
                            ? const Icon(Icons.check)
                            : null,
                        child: const Text('Saldo Negativo'),
                      ),
                    ],
                    builder: (context, controller, child) => TextButton(
                      onPressed: () => controller.isOpen
                          ? controller.close()
                          : controller.open(),
                      style: TextButton.styleFrom(
                        backgroundColor: ColorScheme.of(context).secondary,
                        foregroundColor: ColorScheme.of(context).onSecondary,
                      ),
                      child: Row(
                        spacing: 5,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Filtrar",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                            textHeightBehavior: TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                            ),
                          ),
                          Icon(Icons.filter_alt_outlined),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            ...widget.viewModel.getDisplayedContacts().map(
              (contact) => ContactComponent(
                contact: contact,
                goTo: () => _goToContact(contact),
              ),
            ),

            SizedBox(height: 90),
          ],
        ),
        floatingActionButton: IconButton(
          style: IconButton.styleFrom(
            backgroundColor: ColorScheme.of(context).primary,
          ),
          onPressed: _goToNewContact,
          icon: Icon(Icons.add),
          iconSize: 40,
          color: ColorScheme.of(context).onPrimary,
          padding: EdgeInsetsGeometry.all(10),
        ),
      ),
    );
  }
}
