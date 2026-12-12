import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myledger/models/preferences_model.dart';
import 'package:myledger/utils/result.dart';
import 'package:myledger/viewmodels/preferences_viewmodel.dart';

class PreferencesView extends StatefulWidget {
  final PreferencesViewModel viewModel;
  const PreferencesView({super.key, required this.viewModel});

  @override
  State<PreferencesView> createState() => _PreferencesViewState();
}

class _PreferencesViewState extends State<PreferencesView> {
  Future<void> _eraseDataDialogBuilder(BuildContext context) =>
      showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: ColorScheme.of(context).secondary,
          title: Text("Apagar dados?"),
          content: Text("Dados excluídos não poderão ser reconstituídos."),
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
                widget.viewModel.eraseData();
                context.pop();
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

  Future<void> _updatePreference(Future<Result<void>> Function() update) async {
    final result = await update();
    if (!mounted) return;

    if (result case Error<void>(:final error)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possivel atualizar a preferência: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) => Scaffold(
        appBar: AppBar(
          backgroundColor: ColorScheme.of(context).primary,
          iconTheme: IconThemeData(color: ColorScheme.of(context).onPrimary),
          title: Text(
            'Preferências',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ColorScheme.of(context).onPrimary,
            ),
          ),
          leading: BackButton(
            onPressed: () {
              context.pop<PreferencesResult>(
                PreferencesResult(actions: widget.viewModel.actions),
              );
            },
          ),
        ),
        body: ListView(
          children: <Widget>[
            PreferenceCheckBox(
              title: 'Usar modo noturno',
              enabled: widget.viewModel.isDarkTheme,
              onDisable: () =>
                  _updatePreference(() => widget.viewModel.setDarkTheme(false)),
              onEnable: () =>
                  _updatePreference(() => widget.viewModel.setDarkTheme(true)),
            ),
            PreferenceCheckBox(
              unavailable:
                  Platform.isWindows || Platform.isLinux || Platform.isMacOS,
              title: 'Usar contatos locais',
              enabled: widget.viewModel.isUsingLocalContacts,
              onDisable: () => _updatePreference(
                () => widget.viewModel.setUsingLocalContacts(false),
              ),
              onEnable: () => _updatePreference(
                () => widget.viewModel.setUsingLocalContacts(true),
              ),
            ),
            PreferenceButton(
              icon: Icons.delete,
              title: 'Apagar dados',
              onClick: () => _eraseDataDialogBuilder(context),
            ),
          ],
        ),
      ),
    );
  }
}

class PreferenceCheckBox extends StatelessWidget {
  final String title;
  final bool enabled;
  final bool unavailable;
  final void Function()? onEnable;
  final void Function()? onDisable;

  const PreferenceCheckBox({
    super.key,
    required this.title,
    this.unavailable = false,
    required this.enabled,
    required this.onDisable,
    required this.onEnable,
  });

  @override
  Widget build(BuildContext context) => unavailable
      ? Container()
      : Padding(
          padding: EdgeInsetsGeometry.directional(start: 65, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              IconButton(
                onPressed: enabled ? onDisable : onEnable,
                icon: enabled
                    ? Icon(Icons.check_box)
                    : Icon(Icons.check_box_outline_blank),
              ),
              Text(title),
            ],
          ),
        );
}

class PreferenceButton extends StatelessWidget {
  final String title;
  final bool unavailable;
  final IconData icon;
  final void Function()? onClick;

  const PreferenceButton({
    super.key,
    required this.title,
    this.unavailable = false,
    required this.icon,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) => unavailable
      ? Container()
      : Padding(
          padding: EdgeInsetsGeometry.directional(start: 65, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              IconButton(onPressed: onClick, icon: Icon(icon)),
              Text(title),
            ],
          ),
        );
}
