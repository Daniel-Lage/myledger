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

              SingleChildScrollView(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 5,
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
                        padding: WidgetStatePropertyAll(EdgeInsets.all(0))
                      ),
                      menuChildren: <Widget>[
                        ...ContactCompareKey.values.map(
                          (key) => MenuItemButton(
                            closeOnActivate: false,
                            onPressed: () {
                              if (widget.viewModel.compareKey == key) {
                                widget.viewModel.changeSortDirection(
                                  !widget.viewModel.isReversed,
                                );
                                return;
                              }

                              widget.viewModel.changeSort(key);
                            },
                            child: Row(
                              spacing: 5,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  key.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    height: 1,
                                  ),
                                  textHeightBehavior: TextHeightBehavior(
                                    applyHeightToLastDescent: false,
                                  ),
                                ),
                                Icon(
                                  widget.viewModel.isReversed
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: (widget.viewModel.compareKey == key)
                                      ? ColorScheme.of(context).onSurface
                                      : Colors.transparent,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      builder: (context, controller, child) => TextButton(
                        onPressed: () => controller.isOpen
                            ? controller.close()
                            : controller.open(),
                        style: TextButton.styleFrom(
                          backgroundColor: ColorScheme.of(context).secondary,
                          foregroundColor: ColorScheme.of(context).onSecondary,
                          padding: EdgeInsets.only(left: 10, right: 8),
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
                                height: 1,
                              ),
                              textHeightBehavior: TextHeightBehavior(
                                applyHeightToLastDescent: false,
                              ),
                            ),
                            Icon(Icons.sort, size: 25),
                          ],
                        ),
                      ),
                    ),

                    ...ContactBalanceFilter.values.map(
                      (filter) => FilterButton(
                        filter: filter,
                        isSelected: widget.viewModel.balanceFilter == filter,
                        select: (filter) {
                          widget.viewModel.changeBalanceFilter(filter);
                        },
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
  final ContactBalanceFilter filter;
  final bool isSelected;
  final void Function(ContactBalanceFilter? filter) select;

  const FilterButton({
    super.key,
    required this.filter,
    required this.isSelected,
    required this.select,
  });

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => select(isSelected ? null : filter),
    style: TextButton.styleFrom(
      foregroundColor: isSelected
          ? ColorScheme.of(context).primary
          : ColorScheme.of(context).secondary,
      side: BorderSide(
        color: isSelected
            ? ColorScheme.of(context).primary
            : ColorScheme.of(context).secondary,
        width: 1,
      ),
      padding: EdgeInsets.only(left: 10, right: isSelected ? 6 : 10),
    ),
    child: Row(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          filter.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            height: 1,
          ),
          textHeightBehavior: TextHeightBehavior(
            applyHeightToLastDescent: false,
          ),
        ),
        if (isSelected) Icon(Icons.close, size: 25),
      ],
    ),
  );
}
