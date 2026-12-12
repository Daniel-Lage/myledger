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
            tooltip: 'Preferências',
            padding: EdgeInsetsGeometry.all(5),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                spacing: 10,
                children: <Widget>[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: ColorScheme.of(context).secondary,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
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
                        children: <Widget>[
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
              Row(
                children: <Widget>[
                  MenuAnchor(
                    style: MenuStyle(
                      backgroundColor: WidgetStateProperty.all<Color>(
                        ColorScheme.of(context).secondary,
                      ),
                      shape: WidgetStateProperty.all<OutlinedBorder>(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    menuChildren: <Widget>[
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
                                  ? const Icon(Icons.keyboard_arrow_up)
                                  : const Icon(Icons.keyboard_arrow_down)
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
                                  ? const Icon(Icons.keyboard_arrow_up)
                                  : const Icon(Icons.keyboard_arrow_down)
                            : null,
                        child: const Text('Saldo'),
                      ),
                    ],
                    builder: (context, controller, child) => Expanded(
                      child: TextButton(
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
                          children: <Widget>[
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
                  ),
                ],
              ),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 5,
                  children: <Widget>[
                    FilterButton(
                      text: "Todos",
                      isSelected:
                          widget.viewModel.balanceFilter ==
                          ContactBalanceFilter.all,
                      onPressed: () => widget.viewModel.changeBalanceFilter(
                        ContactBalanceFilter.all,
                      ),
                    ),

                    FilterButton(
                      text: "A Receber",
                      isSelected:
                          widget.viewModel.balanceFilter ==
                          ContactBalanceFilter.positive,
                      onPressed: () => widget.viewModel.changeBalanceFilter(
                        ContactBalanceFilter.positive,
                      ),
                    ),

                    FilterButton(
                      text: "A Pagar",
                      isSelected:
                          widget.viewModel.balanceFilter ==
                          ContactBalanceFilter.negative,
                      onPressed: () => widget.viewModel.changeBalanceFilter(
                        ContactBalanceFilter.negative,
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

              SizedBox(height: 70),
            ],
          ),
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

class FilterButton extends StatelessWidget {
  final String text;
  final bool isSelected;
  final void Function()? onPressed;

  const FilterButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: isSelected
          ? ColorScheme.of(context).primary
          : ColorScheme.of(context).onSecondary,
      side: BorderSide(
        color: isSelected
            ? ColorScheme.of(context).primary
            : ColorScheme.of(context).onSecondary,
        width: 1,
      ),
    ),
    child: Text(
      text,
      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
      textHeightBehavior: TextHeightBehavior(applyHeightToFirstAscent: false),
    ),
  );
}
