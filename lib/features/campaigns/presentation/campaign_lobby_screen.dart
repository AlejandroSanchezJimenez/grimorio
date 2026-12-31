import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/grimorio_drawer.dart';
import '../../../core/widgets/parchment_widgets.dart';
import '../../auth/data/auth_repository.dart';
import '../../characters/data/character_repository.dart';
import '../../characters/domain/dice_roller.dart';
import '../../characters/domain/volkrum_character.dart';
import '../../characters/presentation/widgets/combat_section.dart';
import '../../characters/presentation/widgets/equipment_section.dart';
import '../../characters/presentation/widgets/profile_corruption_section.dart';
import '../data/campaign_repository.dart';
import '../domain/campaign.dart';

class CampaignLobbyScreen extends ConsumerStatefulWidget {
  const CampaignLobbyScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<CampaignLobbyScreen> createState() =>
      _CampaignLobbyScreenState();
}

class _CampaignLobbyScreenState extends ConsumerState<CampaignLobbyScreen> {
  final _roller = DiceRoller();
  final _exprCtrl = TextEditingController(text: '1d20');
  final _labelCtrl = TextEditingController(text: 'Tirada de campaña');
  static const _uuid = Uuid();

  @override
  void dispose() {
    _exprCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _broadcastDie(
    Campaign campaign,
    AppUser user, {
    required String label,
    required String expression,
  }) async {
    final result = _roller.rollExpression(
      label: label,
      expression: expression,
    );
    final member = campaign.members[user.uid];
    final roll = SharedRoll(
      id: _uuid.v4(),
      uid: user.uid,
      playerName: user.displayName ?? user.email,
      characterName: member?.characterName ?? 'Master',
      label: result.label,
      expression: result.expression,
      rolls: result.rolls,
      modifier: result.modifier,
      total: result.total,
      isCrit: result.expression.startsWith('1d20') && result.rolls.first == 20,
      isFumble: result.expression.startsWith('1d20') && result.rolls.first == 1,
      createdAt: DateTime.now(),
    );

    await ref.read(campaignRepositoryProvider).broadcastRoll(
          campaignId: campaign.id,
          roll: roll,
        );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final repo = ref.watch(campaignRepositoryProvider);
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;

    return StreamBuilder<Campaign?>(
      stream: repo.watchCampaign(widget.campaignId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final campaign = snapshot.data;
        if (campaign == null) {
          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: () => context.go('/campaigns')),
              title: const Text('Campaña no encontrada'),
            ),
            body: const Center(child: Text('No se encontró esta campaña.')),
          );
        }

        final isMaster = user?.uid == campaign.masterUid;

        return Scaffold(
          drawer: isDesktop ? const GrimorioDrawer() : null,
          bottomNavigationBar:
              isDesktop ? null : const GrimorioBottomNav(currentIndex: 1),
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/campaigns'),
            ),
            title: Text(campaign.name),
            actions: [
              IconButton(
                tooltip: 'Copiar código de invitación',
                icon: const Icon(Icons.share_outlined),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: campaign.inviteCode),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Código "${campaign.inviteCode}" copiado para invitar jugadores.',
                        ),
                      ),
                    );
                  }
                },
              ),
              if (isMaster)
                IconButton(
                  tooltip: 'Configurar Master y Privacidad',
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  onPressed: () => _showMasterSettingsDialog(context, campaign),
                ),
            ],
          ),
          body: DragonBackground(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;

                final membersCard = _buildMembersCard(
                  context,
                  campaign,
                  user,
                );
                final diceCard = _buildSharedDiceCard(
                  context,
                  campaign,
                  user,
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Cabecera de Campaña
                      ParchmentCard(
                        title: 'Lobby de Mesa · Código ${campaign.inviteCode}',
                        icon: Icons.castle_outlined,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Chip(
                              avatar: const Icon(
                                Icons.workspace_premium_outlined,
                                size: 16,
                              ),
                              label: Text('Master: ${campaign.masterName}'),
                            ),
                            Chip(
                              avatar: Icon(
                                campaign.sheetsPublicToAll
                                    ? Icons.visibility_outlined
                                    : Icons.lock_outline,
                                size: 16,
                              ),
                              label: Text(
                                campaign.sheetsPublicToAll
                                    ? 'Fichas visibles para todos'
                                    : 'Fichas privadas (solo Master)',
                              ),
                            ),
                            if (user != null)
                              OutlinedButton.icon(
                                onPressed: () => _syncMySheet(
                                  context,
                                  campaign,
                                  user.uid,
                                ),
                                icon: const Icon(Icons.sync, size: 16),
                                label: const Text('Sincronizar mi ficha'),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: membersCard),
                            const SizedBox(width: 14),
                            Expanded(flex: 5, child: diceCard),
                          ],
                        )
                      else ...[
                        diceCard,
                        const SizedBox(height: 14),
                        membersCard,
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildMembersCard(
    BuildContext context,
    Campaign campaign,
    AppUser? user,
  ) {
    final members = campaign.members.values.toList();
    return ParchmentCard(
      title: 'Aventureros en la Mesa (${members.length})',
      icon: Icons.groups_outlined,
      child: Column(
        children: members.map((m) {
          final isMemberMaster = m.uid == campaign.masterUid;
          final canView = user != null && campaign.canViewSheet(user.uid, m.uid);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.parchmentBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isMemberMaster
                    ? AppColors.goldBronze
                    : AppColors.parchmentBorder,
                width: isMemberMaster ? 1.6 : 1,
              ),
            ),
            child: ListTile(
              leading: CharacterPortrait(portraitUrl: m.portraitUrl, size: 48),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      m.characterName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (isMemberMaster)
                    const Icon(
                      Icons.workspace_premium,
                      size: 18,
                      color: AppColors.goldBronze,
                    ),
                ],
              ),
              subtitle: Text(
                '${m.displayName} · Nvl ${m.characterLevel} ${m.characterClass}'
                '${canView ? '\nPG ${m.currentHp}/${m.maxHp} · CA ${m.armorClass}' : '\nFicha privada (solo Master)'}',
              ),
              trailing: Icon(
                canView ? Icons.open_in_new : Icons.lock_outline,
                color: canView ? AppColors.terracottaDark : AppColors.inkFaint,
              ),
              onTap: canView
                  ? () => _openMemberSheetModal(context, campaign, m)
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Esta ficha es privada y solo puede verla el Master.',
                          ),
                        ),
                      );
                    },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSharedDiceCard(
    BuildContext context,
    Campaign campaign,
    AppUser? user,
  ) {
    final repo = ref.watch(campaignRepositoryProvider);
    final quickDice = ['1d4', '1d6', '1d8', '1d10', '1d12', '1d20', '1d100'];

    return ParchmentCard(
      title: 'Tirador Común en Vivo',
      icon: Icons.casino_outlined,
      accentColor: AppColors.crimsonWax,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (user != null) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: quickDice.map((d) {
                return ActionChip(
                  label: Text(
                    d,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => _broadcastDie(
                    campaign,
                    user,
                    label: 'Dado $d',
                    expression: d,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _exprCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Expresión',
                      hintText: '2d6+3',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _labelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Motivo',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _broadcastDie(
                    campaign,
                    user,
                    label: _labelCtrl.text.trim().isEmpty
                        ? 'Tirada'
                        : _labelCtrl.text.trim(),
                    expression: _exprCtrl.text.trim(),
                  ),
                  child: const Text('Tirar'),
                ),
              ],
            ),
            const Divider(height: 20),
          ],
          StreamBuilder<List<SharedRoll>>(
            stream: repo.watchRolls(campaign.id),
            builder: (context, snap) {
              final rolls = snap.data ?? const [];
              if (rolls.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Aún no hay tiradas en esta mesa. ¡Tira un dado para que todos lo vean!',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rolls.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (_, i) {
                  final r = rolls[i];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.parchmentBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: r.isCrit
                            ? AppColors.hpGreen
                            : (r.isFumble
                                ? AppColors.crimsonWax
                                : AppColors.parchmentBorder),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.terracottaDark,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${r.total}',
                            style: const TextStyle(
                              color: AppColors.goldLight,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r.characterName} (${r.playerName})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                '${r.label} · ${r.expression} ${r.breakdown}'
                                '${r.isCrit ? ' · ¡CRÍTICO!' : ''}'
                                '${r.isFumble ? ' · ¡PIFIA!' : ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _syncMySheet(
    BuildContext context,
    Campaign campaign,
    String uid,
  ) async {
    final member = campaign.members[uid];
    if (member == null) return;
    final myChars = ref.read(charactersStreamProvider).value ?? const [];
    final char = myChars.where((c) => c.id == member.characterId).firstOrNull;
    if (char == null) return;

    await ref.read(campaignRepositoryProvider).syncMemberSheet(
          campaign: campaign,
          uid: uid,
          sheet: char.activeSheet,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ficha sincronizada con la campaña.')),
      );
    }
  }

  Future<void> _showMasterSettingsDialog(
    BuildContext context,
    Campaign campaign,
  ) async {
    bool publicSheets = campaign.sheetsPublicToAll;
    String selectedMasterUid = campaign.masterUid;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: AppColors.parchmentLight,
          title: const Text('Ajustes de Campaña (Master)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.terracotta,
                title: const Text('Fichas visibles para todos'),
                subtitle: const Text(
                  'Si lo desactivas, solo el Master podrá ver las fichas de los demás.',
                ),
                value: publicSheets,
                onChanged: (v) => setLocal(() => publicSheets = v),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedMasterUid,
                decoration: const InputDecoration(labelText: 'Elegir Master'),
                items: campaign.members.values
                    .map(
                      (m) => DropdownMenuItem(
                        value: m.uid,
                        child: Text('${m.displayName} (${m.characterName})'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setLocal(() => selectedMasterUid = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final newMaster = campaign.members[selectedMasterUid];
      await ref.read(campaignRepositoryProvider).updateCampaignSettings(
            campaign: campaign,
            masterUid: selectedMasterUid,
            masterName: newMaster?.displayName ?? campaign.masterName,
            sheetsPublicToAll: publicSheets,
          );
    }
  }

  void _openMemberSheetModal(
    BuildContext context,
    Campaign campaign,
    CampaignMember member,
  ) {
    final repo = ref.read(campaignRepositoryProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchmentBg,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        maxChildSize: 0.96,
        builder: (_, scrollCtrl) => StreamBuilder<CharacterSheet?>(
          stream: repo.watchMemberSheet(
            campaignId: campaign.id,
            memberUid: member.uid,
          ),
          builder: (ctx, snap) {
            final sheet = snap.data;
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: AppColors.terracottaDark,
                  child: Row(
                    children: [
                      CharacterPortrait(
                        portraitUrl: member.portraitUrl,
                        size: 42,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${member.characterName} · ${member.displayName}',
                          style: const TextStyle(
                            color: AppColors.parchmentLight,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.parchmentLight,
                        ),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: sheet == null
                      ? const Center(
                          child: Text(
                            'Este miembro aún no ha sincronizado su ficha.',
                          ),
                        )
                      : SingleChildScrollView(
                          controller: scrollCtrl,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              CombatSection(
                                sheet: sheet,
                                canEditStructure: false,
                                canEditPlay: false,
                                onChanged: (_) {},
                              ),
                              const SizedBox(height: 14),
                              EquipmentSection(
                                sheet: sheet,
                                canEditStructure: false,
                                canEditPlay: false,
                                onChanged: (_) {},
                              ),
                              const SizedBox(height: 14),
                              ProfileCorruptionSection(
                                sheet: sheet,
                                canEditStructure: false,
                                canEditPlay: false,
                                onChanged: (_) {},
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
