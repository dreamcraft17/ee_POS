import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/pos_theme.dart';
import '../providers/ui_state.dart';

class ProductSearchBar extends ConsumerWidget {
  const ProductSearchBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);

    return TextField(
      onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
      decoration: PosTheme.searchFieldDecoration(
        hint: 'Search Menu',
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear',
                onPressed: () {
                  ref.read(searchQueryProvider.notifier).state = '';
                  FocusScope.of(context).unfocus();
                },
                icon: const Icon(Icons.clear),
              ),
      ),
      textInputAction: TextInputAction.search,
    );
  }
}
