import 'package:flutter/foundation.dart';
import 'package:myledger/models/contact_model.dart';
import 'package:myledger/repositories/contact_repository.dart';
import 'package:myledger/routing/routes.dart';

enum ContactBalanceFilter { all, positive, negative }

extension ContactBalanceFilterExtension on ContactBalanceFilter {
  String get title => switch (this) {
    ContactBalanceFilter.all => "Todos",
    ContactBalanceFilter.positive => "Positivos",
    ContactBalanceFilter.negative => "Negativos",
  };
}

class HomeViewModel extends ChangeNotifier {
  final ContactRepository _contactRepository;

  HomeViewModel({required ContactRepository contactRepository})
    : _contactRepository = contactRepository {
    load();
  }

  List<ContactObject> _contacts = [];
  ContactCompareKey _compareKey = ContactCompareKey.balance;
  bool _isReversed = false;
  ContactBalanceFilter _balanceFilter = ContactBalanceFilter.all;
  bool _isLoading = false;
  String? errorMessage;

  List<ContactObject> get contacts => List.unmodifiable(_contacts);
  ContactCompareKey get compareKey => _compareKey;
  bool get isReversed => _isReversed;
  ContactBalanceFilter get balanceFilter => _balanceFilter;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _contacts = await _contactRepository.list();
    } catch (error) {
      errorMessage = 'Não foi possível carregar os contatos.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addContact(ContactObject contact) async {
    await _contactRepository.create(contact);
    _contacts = [..._contacts, contact];
    notifyListeners();
  }

  Future<void> updateContact(ContactObject contact) async {
    await _contactRepository.update(contact);
    final index = _contacts.indexWhere((item) => item.name == contact.name);
    if (index != -1) {
      _contacts[index] = contact;
      notifyListeners();
    }
  }

  Future<void> deleteContact(ContactObject contact) async {
    await _contactRepository.delete(contact.name);
    _contacts.removeWhere((item) => item.name == contact.name);
    notifyListeners();
  }

  Future<void> handleContactResult(ContactResult result) async {
    switch (result.action) {
      case ContactViewAction.update:
        await updateContact(result.contact);
      case ContactViewAction.delete:
        await deleteContact(result.contact);
      case ContactViewAction.none:
        break;
    }
  }

  void changeSort(ContactCompareKey key) {
    if (_compareKey == key) return;
    _compareKey = key;
    _isReversed = false;
    notifyListeners();
  }

  void changeSortDirection(bool isReversed) {
    if (_isReversed == isReversed) return;
    _isReversed = isReversed;
    notifyListeners();
  }

  void changeBalanceFilter(ContactBalanceFilter filter) {
    if (_balanceFilter == filter) return;
    _balanceFilter = filter;
    notifyListeners();
  }

  List<ContactObject> getDisplayedContacts() {
    final contacts = switch (_balanceFilter) {
      ContactBalanceFilter.all => [..._contacts],
      ContactBalanceFilter.positive => [
        ..._contacts.where((contact) => contact.balance > 0),
      ],
      ContactBalanceFilter.negative => [
        ..._contacts.where((contact) => contact.balance < 0),
      ],
    };

    contacts.sort((a, b) {
      final comparison = switch (_compareKey) {
        ContactCompareKey.balance =>
          (a.balance == 0) != (b.balance == 0)
              ? a.balance == 0
                    ? _isReversed
                          ? -1
                          : 1
                    : _isReversed
                    ? 1
                    : -1
              : a.balance.compareTo(b.balance),
        ContactCompareKey.name => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
      };

      return _isReversed ? -comparison : comparison;
    });

    return contacts;
  }
}
