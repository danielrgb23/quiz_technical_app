import 'package:auto_route/auto_route.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:user_profile_module/user_profile_module.dart';

import '../../l10n/generated/profile_localizations.dart';
import '../bloc/profile_cubit.dart';

/// Edita os campos do perfil que são locais (telefone e bio). Nome e e-mail
/// pertencem à conta (Firebase Auth) e aparecem só para leitura.
@RoutePage()
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context)!;

    return BlocProvider(
      create: (_) => GetIt.I<ProfileCubit>()..loadProfile(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.editProfile)),
        body: SafeArea(
          top: false,
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) => switch (state) {
              ProfileLoaded(:final profile) => _EditProfileForm(
                profile: profile,
              ),
              ProfileFailure(:final message) => DsError(
                message: message,
                retryLabel: l10n.retry,
                onRetry: () => context.read<ProfileCubit>().loadProfile(),
              ),
              _ => const DsLoading(),
            },
          ),
        ),
      ),
    );
  }
}

class _EditProfileForm extends StatefulWidget {
  const _EditProfileForm({required this.profile});

  final Profile profile;

  @override
  State<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<_EditProfileForm> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _bio = TextEditingController(text: widget.profile.bio);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final router = context.router;
    final cubit = context.read<ProfileCubit>();
    await cubit.updateProfile(
      widget.profile.copyWith(
        phone: _phone.text.trim(),
        bio: _bio.text.trim(),
      ),
    );
    if (cubit.state is ProfileLoaded) await router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        DsTextField(controller: _name, label: l10n.name, enabled: false),
        const SizedBox(height: AppSpacing.md),
        DsTextField(controller: _email, label: l10n.email, enabled: false),
        const SizedBox(height: AppSpacing.md),
        DsTextField(
          controller: _phone,
          label: l10n.phone,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacing.md),
        DsTextField(controller: _bio, label: l10n.bio),
        const SizedBox(height: AppSpacing.lg),
        DsButton(label: l10n.save, onPressed: _save),
      ],
    );
  }
}
