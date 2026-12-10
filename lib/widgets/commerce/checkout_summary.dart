import 'package:flutter/material.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/widgets/app/app_button.dart';
import 'package:travex/widgets/product/product_shared.dart';

class CheckoutSummary extends StatefulWidget {
  final num subtotal;
  final num shipping;
  final num discount;
  final num tax;
  final String currency;
  final int itemCount;
  final String? promoCode;
  final ValueChanged<String>? onApplyPromo;
  final VoidCallback? onCheckout;
  final String checkoutLabel;
  final bool loading;
  final bool sticky;

  const CheckoutSummary({
    super.key,
    required this.subtotal,
    this.shipping = 0,
    this.discount = 0,
    this.tax = 0,
    this.currency = 'USD',
    this.itemCount = 0,
    this.promoCode,
    this.onApplyPromo,
    this.onCheckout,
    this.checkoutLabel = 'Passer commande',
    this.loading = false,
    this.sticky = false,
  });

  @override
  State<CheckoutSummary> createState() => _CheckoutSummaryState();
}

class _CheckoutSummaryState extends State<CheckoutSummary> {
  late final TextEditingController _promoCtrl;

  @override
  void initState() {
    super.initState();
    _promoCtrl = TextEditingController(text: widget.promoCode ?? '');
  }

  @override
  void didUpdateWidget(covariant CheckoutSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.promoCode != widget.promoCode &&
        (widget.promoCode ?? '') != _promoCtrl.text) {
      _promoCtrl.text = widget.promoCode ?? '';
    }
  }

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  num get total =>
      (widget.subtotal + widget.shipping + widget.tax - widget.discount)
          .clamp(0, double.infinity);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: TravexColors.white,
        borderRadius: widget.sticky
            ? const BorderRadius.vertical(top: Radius.circular(24))
            : BorderRadius.circular(22),
        border: Border.all(color: TravexColors.border.withValues(alpha: 0.85)),
        boxShadow: widget.sticky
            ? [
                BoxShadow(
                  color: TravexColors.primaryDark.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, -8),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Résumé',
                style: TravexTypography.style(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (widget.itemCount > 0)
                Text(
                  '${widget.itemCount} article${widget.itemCount > 1 ? 's' : ''}',
                  style: TravexTypography.style(
                    fontSize: 13,
                    color: TravexColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (widget.onApplyPromo != null) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promoCtrl,
                    style: TravexTypography.style(fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      hintText: 'Code promo',
                      prefixIcon: Icon(Icons.local_offer_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 100,
                  child: AppButton(
                    label: 'Appliquer',
                    size: AppButtonSize.medium,
                    expanded: true,
                    variant: AppButtonVariant.soft,
                    onPressed: () =>
                        widget.onApplyPromo!(_promoCtrl.text.trim()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          _Line(
            label: 'Sous-total',
            value: formatTravexMoney(widget.subtotal, currency: widget.currency),
          ),
          _Line(
            label: 'Livraison',
            value: widget.shipping == 0
                ? 'Offerte'
                : formatTravexMoney(widget.shipping, currency: widget.currency),
            valueColor: widget.shipping == 0 ? TravexColors.success : null,
          ),
          if (widget.tax > 0)
            _Line(
              label: 'Taxes',
              value: formatTravexMoney(widget.tax, currency: widget.currency),
            ),
          if (widget.discount > 0)
            _Line(
              label: 'Réduction',
              value:
                  '-${formatTravexMoney(widget.discount, currency: widget.currency)}',
              valueColor: TravexColors.success,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(),
          ),
          Row(
            children: [
              Text(
                'Total',
                style: TravexTypography.style(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                formatTravexMoney(total, currency: widget.currency),
                style: TravexTypography.style(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: TravexColors.primaryDark,
                ),
              ),
            ],
          ),
          if (widget.onCheckout != null) ...[
            const SizedBox(height: 14),
            AppButton(
              label: widget.checkoutLabel,
              loading: widget.loading,
              icon: Icons.lock_rounded,
              onPressed: widget.onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Line({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: TravexTypography.style(
              fontSize: 13.5,
              color: TravexColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TravexTypography.style(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? TravexColors.textMain,
            ),
          ),
        ],
      ),
    );
  }
}
