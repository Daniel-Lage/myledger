import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:myledger/models/contact_model.dart';
import 'package:myledger/models/preferences_model.dart';
import 'package:myledger/notifiers/preferences_notifier.dart';
import 'package:myledger/repositories/contact_repository.dart';
import 'package:myledger/utils/result.dart';

class PreferencesViewModel extends ChangeNotifier {
  final ContactRepository _contactRepository;
  final PreferenceNotifier _preferenceNotifier;

  PreferencesViewModel({
    required ContactRepository contactRepository,
    required PreferenceNotifier preferenceNotifier,
  }) : _contactRepository = contactRepository,
       _preferenceNotifier = preferenceNotifier;

  final PreferenceViewActions _actions = PreferenceViewActions();

  bool get isDarkTheme => _preferenceNotifier.isDarkTheme;
  bool get isUsingLocalContacts => _preferenceNotifier.isUsingLocalContacts;
  PreferenceViewActions get actions => _actions;

  Future<Result<void>> setDarkTheme(bool value) =>
      _preferenceNotifier.setDarkTheme(value);

  Future<Result<void>> setUsingLocalContacts(bool value) async {
    if (value == _preferenceNotifier.isUsingLocalContacts) {
      return Result.ok(null);
    }

    final result = await _preferenceNotifier.setUsingLocalContacts(value);
    if (result case Error<void>()) return result;

    _actions.updatedIsUsingLocalContacts = true;

    if (!Platform.isWindows && await FlutterContacts.requestPermission()) {
      if (value) {
        final newContacts = await FlutterContacts.getContacts();
        await Future.wait(
          newContacts.map((contact) async {
            await _contactRepository.create(
              ContactObject(name: contact.displayName),
            );
          }),
        );
      } else {
        final deletedContacts = await FlutterContacts.getContacts();
        await Future.wait(
          deletedContacts.map((contact) async {
            await _contactRepository.delete(contact.displayName);
          }),
        );
      }
    }

    notifyListeners();
    return result;
  }

  Future<void> eraseData() async {
    await _contactRepository.deleteAll();
    _actions.dataErased = true;
    notifyListeners();
  }
}
