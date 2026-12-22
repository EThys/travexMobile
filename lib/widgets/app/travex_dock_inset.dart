import 'package:flutter/material.dart';

/// Espace à laisser sous le contenu pour que le dock flottant ne le recouvre pas.
double travexDockScrollInset(BuildContext context) {
  return MediaQuery.viewPaddingOf(context).bottom + 112;
}
