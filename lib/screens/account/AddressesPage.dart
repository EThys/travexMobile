import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:travex/controllers/AddressCtrl.dart';
import 'package:travex/models/user_address_model.dart';
import 'package:travex/screens/account/AddressFormPage.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/Routes.dart';
import 'package:travex/widgets/app/app_toast.dart';
import 'package:travex/widgets/app/form_shimmer.dart';
import 'package:travex/widgets/app/travex_pull_refresh.dart';

class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  final _ctrl = AddressCtrl();
  List<UserAddressModel> _addresses = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    if (refresh && _addresses.isEmpty) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final result = await _ctrl.list(refresh: refresh);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (result.success) {
        _addresses = result.data ?? [];
      } else {
        _error = result.message;
      }
    });
  }

  Future<void> _openForm({UserAddressModel? address}) async {
    final saved = await Navigator.of(context).pushNamed(
      Routes.addressFormRoute,
      arguments: AddressFormArgs(
        address: address,
        isFirstAddress: _addresses.isEmpty && address == null,
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _makeDefault(UserAddressModel address) async {
    final result = await _ctrl.setDefault(address.id);
    if (!mounted) return;
    _toast(result.message, ok: result.success);
    if (result.success) _load();
  }

  Future<void> _remove(UserAddressModel address) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Retirer cette adresse ?',
                style: TravexTypography.style(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Elle ne sera plus proposée pour les livraisons. Les commandes déjà passées gardent leur destination.',
                style: TravexTypography.style(
                  color: TravexColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: TravexColors.error),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('Retirer'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Annuler'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    final result = await _ctrl.remove(address.id);
    if (!mounted) return;
    _toast(result.message, ok: result.success);
    if (result.success) _load();
  }

  void _toast(String message, {required bool ok}) {
    AppToast.show(
      context,
      message: message,
      kind: ok ? AppToastKind.success : AppToastKind.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TravexColors.white,
      appBar: AppBar(title: const Text('Adresses')),
      bottomNavigationBar: _loading
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ajouter une adresse'),
                ),
              ),
            ),
      body: _loading
          ? const AddressCardsShimmer()
          : TravexPullRefresh(
              onRefresh: () => _load(refresh: true),
              child: _buildBody(),
            ),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 80),
          Icon(Icons.wifi_off_rounded, size: 42, color: TravexColors.textMuted),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: TravexTypography.style(
                color: TravexColors.textMuted,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(onPressed: _load, child: const Text('Réessayer')),
          ),
        ],
      );
    }
    if (_addresses.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(28, 48, 28, 24),
        children: [
          Container(
            width: 84,
            height: 84,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TravexColors.surface,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              size: 36,
              color: TravexColors.primaryDark,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Où livrer vos commandes ?',
            style: TravexTypography.style(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ajoutez une ou plusieurs adresses. La première devient automatiquement celle utilisée pour les livraisons.',
            style: TravexTypography.style(
              fontSize: 15,
              color: TravexColors.textMuted,
              height: 1.45,
            ),
          ),
        ],
      );
    }

    final current = _addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => _addresses.first,
    );
    final others = _addresses.where((a) => a.id != current.id).toList();

    return SlidableAutoCloseBehavior(
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Utilisée pour les livraisons',
          style: TravexTypography.style(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: TravexColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        _AddressTile(
          address: current,
          onEdit: () => _openForm(address: current),
          onDelete: () => _remove(current),
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(
            'Autres adresses',
            style: TravexTypography.style(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: TravexColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          ...others.map(
            (address) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _AddressTile(
                address: address,
                onEdit: () => _openForm(address: address),
                onDelete: () => _remove(address),
                onMakeDefault: () => _makeDefault(address),
              ),
            ),
          ),
        ],
      ],
    ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  final UserAddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMakeDefault;

  const _AddressTile({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    this.onMakeDefault,
  });

  @override
  Widget build(BuildContext context) {
    final title = (address.label ?? '').trim().isEmpty
        ? 'Adresse'
        : address.label!.trim();
    final lines = address.summary.isEmpty
        ? 'Adresse incomplète'
        : address.summary;

    return Slidable(
      key: ValueKey(address.id),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.28,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: TravexColors.error,
            foregroundColor: TravexColors.white,
            icon: Icons.close_rounded,
            label: 'Retirer',
            borderRadius: BorderRadius.circular(22),
          ),
        ],
      ),
      child: Material(
      color: TravexColors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onMakeDefault,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            color: TravexColors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE7E9EE)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C0F172A),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 44, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: address.isDefault
                        ? const Color(0xFFE7F6F4)
                        : TravexColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    address.isDefault
                        ? Icons.home_rounded
                        : Icons.location_on_outlined,
                    color: TravexColors.primaryDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TravexTypography.style(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lines,
                        style: TravexTypography.style(
                          fontSize: 13.5,
                          height: 1.35,
                          color: TravexColors.textMuted,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Utilisée pour les livraisons',
                          style: TravexTypography.style(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _RoundIcon(
                  icon: Icons.edit_outlined,
                  onTap: onEdit,
                ),
              ],
            ),
          ),
              Positioned(
                top: 2,
                right: 2,
                child: _RoundIcon(
                  icon: Icons.close_rounded,
                  onTap: onDelete,
                  danger: true,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  const _RoundIcon({
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? TravexColors.error : TravexColors.primaryDark;
    return IconButton(
      onPressed: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 20, color: color),
    );
  }
}
