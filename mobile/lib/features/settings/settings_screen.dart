import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_version.dart';
import '../../core/legal.dart';
import '../../core/platform/ads.dart';
import '../../core/state/ads.dart';
import '../../core/localization/strings.dart';
import '../../core/network/api_client.dart';
import '../../core/state/appearance.dart';
import '../../core/state/hearts.dart';
import '../../core/state/language.dart';
import '../../core/state/moly_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../shared/components/moly_page.dart';
import '../../shared/components/needs_partner.dart';
import 'notice_settings.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late MolyState _shown;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final moly = ref.read(molyProvider.notifier);
    final now = ref.watch(molyProvider);
    // Signed out means that this page is on its way out. It keeps its words until it is gone.
    if (now.phase != Phase.signedOut) _shown = now;
    final state = _shown;
    final pair = state.pair;
    final guest = state.phase == Phase.guest;

    Future<void> disconnect(String name) async {
      if (await ask(context, title: s.disconnectTitle(name), body: s.disconnectBody, yes: s.disconnectYes)) {
        await moly.disconnect();
      }
    }

    return MolyPage(
      title: s.settings,
      children: [
        if (guest) ...[
          MolyHeading(s.previewSettings, body: s.previewHelp),
          MolyButton(s.previewConnect, onPressed: () async => connect(context, ref)),
          const SizedBox(height: MolyTokens.spaceSm),
          MolyButton.soft(
            s.previewReset,
            key: const ValueKey('reset-preview'),
            onPressed: () async {
              await ref.read(appearanceProvider.notifier).forgetGuest();
              await moly.resetPreview();
            },
          ),
          const SizedBox(height: MolyTokens.spaceSm),
          MolyButton.soft(
            s.previewExit,
            key: const ValueKey('exit-preview'),
            onPressed: () async => moly.leavePreview(),
          ),
        ] else if (pair != null) ...[
          MolyHeading(s.settingsPrivacy),
          SwitchListTile(
            key: const ValueKey('pause'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.settingsPause, style: context.text.labelLarge),
            subtitle: Text(s.settingsPauseBody, style: context.text.bodySmall),
            value: pair.paused,
            onChanged: (paused) async {
              try {
                await moly.setPaused(paused);
              } on ApiFailure catch (failure) {
                if (context.mounted) reportFailure(context, failure);
              }
            },
          ),
        ],
        if (pair != null && state.phase == Phase.paired) NoticeSettings(pair.partner),
        MolyHeading(s.settingsAppearance),
        if (pair != null) ...[
          MolyButton.soft(s.personalizeOpen, onPressed: () async => context.go('/personalize')),
          const SizedBox(height: MolyTokens.spaceSm),
          MolyButton.soft(s.widgetsTitle, onPressed: () async => context.go('/widgets')),
          const SizedBox(height: MolyTokens.spaceSm),
        ],
        if (pair != null && ref.watch(heartsProvider.select((hearts) => hearts != null))) ...[
          SwitchListTile(
            key: const ValueKey('streak'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.streakShow, style: context.text.labelLarge),
            value: ref.watch(appearanceProvider.select((look) => look.streak)),
            onChanged: (shown) =>
                ref.read(appearanceProvider.notifier).save(ref.read(appearanceProvider).copyWith(streak: shown)),
          ),
          SwitchListTile(
            key: const ValueKey('sounds'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.sounds, style: context.text.labelLarge),
            value: ref.watch(appearanceProvider.select((look) => look.sounds)),
            onChanged: (on) =>
                ref.read(appearanceProvider.notifier).save(ref.read(appearanceProvider).copyWith(sounds: on)),
          ),
          const SizedBox(height: MolyTokens.spaceSm),
        ],
        MolyButton.soft(s.plans, onPressed: () => context.push('/plans')),
        const SizedBox(height: MolyTokens.spaceSm),
        Text(s.settingsAccessibility, style: context.text.bodySmall),
        MolyHeading(s.language),
        MolyButton.soft(
          LanguageChoice.names[ref.watch(languageProvider)] ?? s.brightnessSystem,
          key: const ValueKey('language'),
          icon: const Icon(Icons.language_rounded, size: 20),
          onPressed: () async {
            final chosen = await pickOne(
              context,
              title: s.language,
              options: {'': s.brightnessSystem, ...LanguageChoice.names},
              selected: ref.read(languageProvider) ?? '',
            );
            if (chosen != null) ref.read(languageProvider.notifier).choose(chosen.isEmpty ? null : chosen);
          },
        ),
        MolyHeading(guest ? s.characters : s.settingsAccount),
        MolyButton.soft(s.editCharacter, onPressed: () => context.push('/character')),
        const SizedBox(height: MolyTokens.spaceSm),
        if (!guest) MolyButton.soft(s.logOut, onPressed: moly.logOut),
        if (pair != null && state.phase == Phase.paired) ...[
          const SizedBox(height: MolyTokens.spaceLg),
          TextButton(
            key: const ValueKey('disconnect'),
            onPressed: () => disconnect(pair.partner.nickname),
            child: Text(s.disconnect(pair.partner.nickname)),
          ),
        ],
        if (!guest) ...[
          const SizedBox(height: MolyTokens.spaceSm),
          TextButton(
            key: const ValueKey('delete-account'),
            onPressed: () => context.push('/delete-account'),
            child: Text(s.deleteAccount),
          ),
        ],
        MolyHeading(s.settingsAbout),
        if (pair != null) ...[
          MolyButton.soft(s.guide, key: const ValueKey('guide'), onPressed: () async => context.push('/guide')),
          const SizedBox(height: MolyTokens.spaceSm),
        ],
        for (final (text, label) in [(LegalText.terms, s.legalTerms), (LegalText.privacy, s.legalPrivacy)]) ...[
          MolyButton.soft(label, key: ValueKey(text), onPressed: () => context.push(text.path)),
          const SizedBox(height: MolyTokens.spaceSm),
        ],
        if (ref.watch(adChoicesProvider).value ?? false) ...[
          MolyButton.soft(s.adChoices, key: const ValueKey('ad-choices'), onPressed: ref.read(adsProvider).askAgain),
          const SizedBox(height: MolyTokens.spaceSm),
        ],
        MolyButton.soft(
          s.settingsLicences,
          onPressed: () async =>
              showLicensePage(context: context, applicationName: s.appName, applicationVersion: appVersion),
        ),
        const SizedBox(height: MolyTokens.spaceLg),
        const Center(child: MolyWordmark(size: 22)),
        const SizedBox(height: MolyTokens.spaceXs),
        Text(
          s.settingsVersion(appVersion),
          key: const ValueKey('version'),
          textAlign: TextAlign.center,
          style: context.text.bodySmall,
        ),
      ],
    );
  }
}
