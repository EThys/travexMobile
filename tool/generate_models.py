"""Split grouped Flutter models into one *Model file each."""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(r"D:\myproject\protocolAir\travex\lib\models")
LIB = Path(r"D:\myproject\protocolAir\travex\lib")

# Old class name -> (filename without .dart, new class name)
RENAMES: dict[str, tuple[str, str]] = {
    "Country": ("country_model", "CountryModel"),
    "Currency": ("currency_model", "CurrencyModel"),
    "Agency": ("agency_model", "AgencyModel"),
    "UserProfile": ("user_profile_model", "UserProfileModel"),
    "UserAddress": ("user_address_model", "UserAddressModel"),
    "UserSession": ("user_session_model", "UserSessionModel"),
    "SellerProfile": ("seller_profile_model", "SellerProfileModel"),
    "Shop": ("shop_model", "ShopModel"),
    "Category": ("category_model", "CategoryModel"),
    "ProductMedia": ("product_media_model", "ProductMediaModel"),
    "ProductVariant": ("product_variant_model", "ProductVariantModel"),
    "Product": ("product_model", "ProductModel"),
    "Cart": ("cart_model", "CartModel"),
    "CartItem": ("cart_item_model", "CartItemModel"),
    "Quote": ("quote_model", "QuoteModel"),
    "QuoteItem": ("quote_item_model", "QuoteItemModel"),
    "QuoteCharge": ("quote_charge_model", "QuoteChargeModel"),
    "Order": ("order_model", "OrderModel"),
    "SubOrder": ("sub_order_model", "SubOrderModel"),
    "OrderItem": ("order_item_model", "OrderItemModel"),
    "Payment": ("payment_model", "PaymentModel"),
    "PaymentWebhook": ("payment_webhook_model", "PaymentWebhookModel"),
    "CommissionEntry": ("commission_entry_model", "CommissionEntryModel"),
    "LedgerEntry": ("ledger_entry_model", "LedgerEntryModel"),
    "Payout": ("payout_model", "PayoutModel"),
    "Refund": ("refund_model", "RefundModel"),
    "RateTable": ("rate_table_model", "RateTableModel"),
    "RateRule": ("rate_rule_model", "RateRuleModel"),
    "PickupMission": ("pickup_mission_model", "PickupMissionModel"),
    "Parcel": ("parcel_model", "ParcelModel"),
    "ParcelEvent": ("parcel_event_model", "ParcelEventModel"),
    "DeliveryMission": ("delivery_mission_model", "DeliveryMissionModel"),
    "Dispute": ("dispute_model", "DisputeModel"),
    "DisputeMessage": ("dispute_message_model", "DisputeMessageModel"),
    "DisputeEvidence": ("dispute_evidence_model", "DisputeEvidenceModel"),
    "SupportTicket": ("support_ticket_model", "SupportTicketModel"),
    "User": ("user_model", "UserModel"),
    "Role": ("role_model", "RoleModel"),
    "Permission": ("permission_model", "PermissionModel"),
    "AuthSession": ("auth_session_model", "AuthSessionModel"),
    "LoginRequest": ("login_request_model", "LoginRequestModel"),
    "RegisterRequest": ("register_request_model", "RegisterRequestModel"),
    "ApiResponse": ("api_response_model", "ApiResponseModel"),
    "ApiListMeta": ("api_list_meta_model", "ApiListMetaModel"),
}

GROUPED = [
    "geo.dart",
    "account_models.dart",
    "catalog.dart",
    "commerce_models.dart",
    "order_models.dart",
    "payment_models.dart",
    "logistics_models.dart",
    "support_models.dart",
    "user.dart",
    "role.dart",
    "permission.dart",
    "auth_session.dart",
    "api_response.dart",
]

KEEP = {
    "json_helpers.dart",
    "listing.dart",
    "models.dart",
}


def rename_identifiers(src: str) -> str:
    # Longest names first to avoid partial replacements (Product before ProductMedia is wrong —
    # ProductMedia before Product).
    names = sorted(RENAMES.keys(), key=len, reverse=True)
    for old in names:
        new = RENAMES[old][1]
        src = re.sub(rf"\b{old}\b", new, src)
    return src


def extract_classes(text: str) -> list[tuple[str, str]]:
    """Return list of (class_name, class_body_including_class_keyword)."""
    results: list[tuple[str, str]] = []
    pattern = re.compile(r"(?:^|\n)((?:///[^\n]*\n)*)(class\s+(\w+)[^{]*\{)", re.M)
    matches = list(pattern.finditer(text))
    for i, m in enumerate(matches):
        start = m.start(1) if m.group(1) else m.start(2)
        # find matching brace from class opening brace
        brace_start = text.find("{", m.start(2))
        depth = 0
        j = brace_start
        while j < len(text):
            c = text[j]
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    end = j + 1
                    break
            j += 1
        else:
            raise RuntimeError(f"Unbalanced braces for {m.group(3)}")
        # include trailing newline
        while end < len(text) and text[end] in "\r\n":
            end += 1
        body = text[start:end].strip() + "\n"
        results.append((m.group(3), body))
    return results


def imports_for(class_body: str, self_name: str) -> list[str]:
    needed: set[str] = set()
    if "asInt(" in class_body or "asString(" in class_body or "asNum(" in class_body or "asDate(" in class_body or "asBool(" in class_body or "asMap(" in class_body or "asList(" in class_body or "asDouble(" in class_body:
        needed.add("json_helpers.dart")
    for old, (file_stem, new) in RENAMES.items():
        if new == self_name:
            continue
        if re.search(rf"\b{re.escape(new)}\b", class_body):
            needed.add(f"{file_stem}.dart")
    # stable order: helpers first, then alpha
    ordered = []
    if "json_helpers.dart" in needed:
        ordered.append("json_helpers.dart")
        needed.discard("json_helpers.dart")
    ordered.extend(sorted(needed))
    return [f"import 'package:travex/models/{f}';" for f in ordered]


def write_model(file_stem: str, class_name: str, class_body: str) -> None:
    imports = imports_for(class_body, class_name)
    # role/permission previously had private helpers — after rename they may still
    content = ""
    if imports:
        content += "\n".join(imports) + "\n\n"
    content += class_body
    if not content.endswith("\n"):
        content += "\n"
    path = ROOT / f"{file_stem}.dart"
    path.write_text(content, encoding="utf-8")
    print(f"wrote {path.name} ({class_name})")


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)

    # Collect all class sources from grouped + already-single files that need rename
    sources: dict[str, str] = {}
    for fname in GROUPED:
        path = ROOT / fname
        if not path.exists():
            print(f"skip missing {fname}")
            continue
        text = path.read_text(encoding="utf-8")
        # strip imports / top comments that aren't attached to class — extract_classes keeps /// docs
        for name, body in extract_classes(text):
            sources[name] = body

    # Also handle ApiResponse file helpers _asInt that are top-level
    api_path = ROOT / "api_response.dart"
    api_helpers = ""
    if api_path.exists():
        api_text = api_path.read_text(encoding="utf-8")
        if "int? _asInt" in api_text:
            api_helpers = api_text[api_text.index("int? _asInt") :].strip() + "\n"

    # Write each renamed model
    for old, (stem, new) in RENAMES.items():
        if old not in sources:
            print(f"WARN missing class {old}")
            continue
        body = rename_identifiers(sources[old])
        # Role/Permission use private helpers — keep them after rename if present
        if old == "ApiListMeta" and api_helpers:
            # ApiListMeta uses _asInt at bottom — attach helpers into same file
            body = body.rstrip() + "\n\n" + rename_identifiers(api_helpers)
        write_model(stem, new, body)

    # models.dart barrel
    exports = [
        "/// Models Flutter alignés sur les migrations `movago_api` (1 classe / fichier).",
        *[f"export '{stem}.dart';" for _, (stem, _) in sorted(RENAMES.items(), key=lambda x: x[1][0])],
        "export 'json_helpers.dart';",
        "export 'listing.dart';",
    ]
    (ROOT / "models.dart").write_text("\n".join(exports) + "\n", encoding="utf-8")
    print("wrote models.dart")

    # Delete grouped files
    for fname in GROUPED:
        path = ROOT / fname
        if path.exists():
            path.unlink()
            print(f"deleted {fname}")

    # Update references across lib (outside models already rewritten)
    # Sort old names by length desc
    old_names = sorted(RENAMES.keys(), key=len, reverse=True)
    pattern = re.compile(r"\b(" + "|".join(map(re.escape, old_names)) + r")\b")

    for dart in LIB.rglob("*.dart"):
        if dart.parent == ROOT:
            # models already written with new names; skip rewrite of new files
            # but fix any leftover old imports if any
            continue
        text = dart.read_text(encoding="utf-8")
        new_text = text
        # update import paths for deleted files
        new_text = new_text.replace(
            "package:travex/models/geo.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/account_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/catalog.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/commerce_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/order_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/payment_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/logistics_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/support_models.dart",
            "package:travex/models/models.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/user.dart",
            "package:travex/models/user_model.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/role.dart",
            "package:travex/models/role_model.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/permission.dart",
            "package:travex/models/permission_model.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/auth_session.dart",
            "package:travex/models/auth_session_model.dart",
        )
        new_text = new_text.replace(
            "package:travex/models/api_response.dart",
            "package:travex/models/api_response_model.dart",
        )

        def repl(m: re.Match[str]) -> str:
            return RENAMES[m.group(1)][1]

        new_text2 = pattern.sub(repl, new_text)
        if new_text2 != text:
            dart.write_text(new_text2, encoding="utf-8")
            print(f"updated refs {dart.relative_to(LIB)}")

    print("DONE")


if __name__ == "__main__":
    main()
