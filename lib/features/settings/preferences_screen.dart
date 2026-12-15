import 'package:budgetti/core/l10n.dart';
import 'package:budgetti/core/providers/providers.dart';
import 'package:budgetti/core/services/notification_logic.dart';
import 'package:budgetti/core/settings_rules.dart';
import 'package:budgetti/core/theme/strumento.dart';
import 'package:budgetti/core/widgets/instrument/choice_sheet.dart';
import 'package:budgetti/core/widgets/instrument/header.dart';
import 'package:budgetti/core/widgets/instrument/notice.dart';
import 'package:budgetti/core/widgets/instrument/row.dart';
import 'package:budgetti/core/widgets/instrument/switch.dart';
import 'package:budgetti/core/widgets/instrument/tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _currencies = [
  (code: 'EUR', symbol: '€'),
  (code: 'USD', symbol: r'$'),
  (code: 'GBP', symbol: '£'),
  (code: 'JPY', symbol: '¥'),
];

String _currencyName(BuildContext context, String code) => switch (code) {
  'EUR' => context.l10n.setCurrencyEur,
  'USD' => context.l10n.setCurrencyUsd,
  'GBP' => context.l10n.setCurrencyGbp,
  'JPY' => context.l10n.setCurrencyJpy,
  _ => code,
};

/// *Preferenze* (`KitImpostazioni.png`): the notifications' card (its lamp lit
/// only while the phone blocks what the owner asked for, with the key to the
/// system settings), the currency, and the switches.
class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});

  @override
  ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen>
    with WidgetsBindingObserver {
  // ponytail: false until the first check answers (a frame), so a phone that
  // blocks draws the calm card for that frame; a null state would need a spinner.
  bool _permissionMissing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissionStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back from the system settings, where the permission may have been given.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPermissionStatus();
  }

  Future<void> _checkPermissionStatus() async {
    final granted = await ref
        .read(notificationServiceProvider)
        .isPermissionGranted();
    final enabledInSettings = ref
        .read(persistenceServiceProvider)
        .getNotificationsEnabled();
    if (!mounted) return;
    final blocked = permissionBlocked(
      granted: granted,
      enabled: enabledInSettings,
      flagged: _permissionMissing,
    );
    if (blocked != _permissionMissing) {
      setState(() => _permissionMissing = blocked);
    }
  }

  Future<void> _updateCurrency(String newCurrency) async {
    await ref.read(persistenceServiceProvider).setCurrency(newCurrency);
    ref.invalidate(userProfileProvider);
  }

  Future<void> _chooseCurrency(String current) async {
    final choice = await showChoiceSheet(
      context,
      title: context.l10n.setSelectCurrency,
      selectedId: current,
      options: [
        for (final c in _currencies)
          ChoiceOption(
            id: c.code,
            title: _currencyName(context, c.code),
            subtitle: c.code,
            amount: c.symbol,
          ),
      ],
    );
    final id = choice?.id;
    if (id != null && id != current) await _updateCurrency(id);
  }

  Future<void> _pickReminderTime() async {
    final persistence = ref.read(persistenceServiceProvider);
    final timeStr = persistence.getDailyReminderTime();
    final bits = timeStr.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(bits[0]) ?? 20,
        minute: int.tryParse(bits[1]) ?? 0,
      ),
    );
    if (picked != null) {
      final s =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      await persistence.setDailyReminderTime(s);
      await ref.read(notificationLogicProvider).updateDailyReminder();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = StrumentoTokens.of(context);
    final l10n = context.l10n;
    final persistence = ref.watch(persistenceServiceProvider);
    final feel = ref.watch(feelSettingsProvider);
    final currency =
        ref.watch(userProfileProvider).value?['currency'] as String? ?? 'EUR';
    final hasProfile = ref.watch(pivaProfileProvider).value != null;
    final masterOn = persistence.getNotificationsEnabled();
    final reading = notificationsReading(
      enabled: masterOn,
      blocked: _permissionMissing,
    );

    final notice = switch (reading) {
      NotificationsReading.blocked => InstrumentNotice(
        label: l10n.setNotifications,
        lamp: true,
        title: l10n.setNotifBlockedTitle,
        body: l10n.setNotifBlockedBody,
        primary: l10n.setFixPermissions,
        onPrimary: () =>
            ref.read(notificationServiceProvider).openSystemSettings(),
      ),
      NotificationsReading.on => InstrumentNotice(
        label: l10n.setNotifications,
        title: l10n.setNotifOnTitle,
        body: l10n.setNotifOnBody,
      ),
      NotificationsReading.off => InstrumentNotice(
        label: l10n.setNotifications,
        title: l10n.setNotifOffTitle,
        body: l10n.setNotifOffBody,
      ),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: InstrumentHeader(title: l10n.setPreferences),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  children: [
                    notice,
                    const SizedBox(height: 12),
                    // the chevron is the board's, at the tile's middle: over it, not
                    // in its label row, whose height it would stretch
                    Stack(
                      alignment: Alignment.centerRight,
                      children: [
                        InstrumentTile(
                          label: l10n.setCurrency,
                          value:
                              '${_currencyName(context, currency)} ($currency)',
                          height: 66,
                          valueStyle: StrumentoText.value.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                          inset: 14,
                          onPressed: () => _chooseCurrency(currency),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: ExcludeSemantics(
                            child: IgnorePointer(
                              child: Icon(
                                Icons.chevron_right,
                                size: 22,
                                color: t.soft,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: t.sheet,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    6,
                    24,
                    MediaQuery.viewPaddingOf(context).bottom + 24,
                  ),
                  child: Column(
                    children: [
                      _switchRow(
                        title: l10n.setPushNotifications,
                        subtitle: l10n.setPushNotificationsSubtitle,
                        value: masterOn,
                        onChanged: _setNotifications,
                      ),
                      _switchRow(
                        title: l10n.setBudgetAlerts,
                        subtitle: l10n.setBudgetAlertsSubtitle,
                        value: persistence.getBudgetAlertsEnabled(),
                        onChanged: (v) async {
                          await persistence.setBudgetAlertsEnabled(v);
                          if (mounted) setState(() {});
                        },
                      ),
                      _switchRow(
                        title: l10n.setDailyReminder,
                        subtitle: l10n.setDailyReminderSubtitle,
                        value: persistence.getDailyReminderEnabled(),
                        onChanged: (v) async {
                          await persistence.setDailyReminderEnabled(v);
                          await ref
                              .read(notificationLogicProvider)
                              .updateDailyReminder();
                          if (mounted) setState(() {});
                        },
                      ),
                      if (persistence.getDailyReminderEnabled())
                        InstrumentRow(
                          title: l10n.setReminderTime,
                          trailing: Text(
                            persistence.getDailyReminderTime(),
                            style: StrumentoText.value.copyWith(
                              color: t.ink,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                          onTap: _pickReminderTime,
                        ),
                      _pivaRemindersRow(
                        hasProfile: hasProfile,
                        masterOn: masterOn,
                        prefOn: persistence.getPivaRemindersEnabled(),
                      ),
                      // the feel of the dials and sliders ([Feel]): theirs to turn
                      // off, whatever the phone's own touch feedback says
                      _switchRow(
                        title: l10n.setHaptics,
                        subtitle: l10n.setHapticsSubtitle,
                        value: feel.haptics,
                        onChanged: ref
                            .read(feelSettingsProvider.notifier)
                            .setHaptics,
                      ),
                      _switchRow(
                        title: l10n.setSounds,
                        subtitle: l10n.setSoundsSubtitle,
                        value: feel.sounds,
                        onChanged: ref
                            .read(feelSettingsProvider.notifier)
                            .setSounds,
                        hairline: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setNotifications(bool v) async {
    final persistence = ref.read(persistenceServiceProvider);
    if (v) {
      final granted = await ref
          .read(notificationServiceProvider)
          .requestPermissions();
      if (!granted) {
        if (mounted) setState(() => _permissionMissing = true);
        return;
      }
      if (mounted) setState(() => _permissionMissing = false);
    }
    // Not wanted any more, so nothing is blocked: the card goes calm.
    if (!v && mounted) setState(() => _permissionMissing = false);
    await persistence.setNotificationsEnabled(v);
    await ref.read(notificationLogicProvider).updateDailyReminder();
    // The Partita IVA reminders count only under this switch.
    ref.invalidate(pivaRemindersSyncProvider);
    if (mounted) setState(() {});
  }

  /// The Partita IVA reminders row. The first of these that holds decides it: no
  /// profile, the general switch off (neither can be turned on from here), the
  /// system blocking notifications (shown off, and turning it on asks again),
  /// else the preference itself.
  Widget _pivaRemindersRow({
    required bool hasProfile,
    required bool masterOn,
    required bool prefOn,
  }) {
    final l10n = context.l10n;
    final (value, subtitle, tappable) = switch ((
      hasProfile,
      masterOn,
      _permissionMissing,
    )) {
      (false, _, _) => (false, l10n.pivaRemNoProfile, false),
      (_, false, _) => (false, l10n.pivaRemMasterOff, false),
      (_, _, true) => (false, l10n.pivaRemBlocked, true),
      _ => (prefOn, l10n.pivaRemSwitchSubtitle, true),
    };
    return _switchRow(
      title: l10n.pivaRemSwitch,
      subtitle: subtitle,
      value: value,
      onChanged: tappable ? _setPivaReminders : null,
    );
  }

  Future<void> _setPivaReminders(bool v) async {
    if (v) {
      final granted = await ref
          .read(notificationServiceProvider)
          .requestPermissions();
      if (!granted) {
        if (mounted) setState(() => _permissionMissing = true);
        return;
      }
      if (mounted) setState(() => _permissionMissing = false);
    }
    await ref.read(persistenceServiceProvider).setPivaRemindersEnabled(v);
    ref.invalidate(pivaRemindersSyncProvider);
    if (mounted) setState(() {});
  }

  /// A row with a switch: the whole row turns it, a null [onChanged] leaves it
  /// disabled (the groove is then only the picture of its state).
  Widget _switchRow({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
    bool hairline = true,
  }) => InstrumentRow(
    title: title,
    subtitle: subtitle,
    toggled: value,
    trailing: InstrumentSwitch(value: value, onChanged: null),
    onTap: onChanged == null ? null : () => onChanged(!value),
    hairline: hairline,
    vertical: 11,
  );
}
