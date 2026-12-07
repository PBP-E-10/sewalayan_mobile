import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import 'item_card.dart';
import 'item_detail_screen.dart';
import 'item_model.dart';
import 'item_provider.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final token = context.read<AuthProvider>().token;
      context.read<ItemProvider>().loadItems(token: token);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshItems() async {
    final token = context.read<AuthProvider>().token;
    await context.read<ItemProvider>().loadItems(token: token);
  }

  void _openDetail(Item item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemDetailScreen(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemProvider = context.watch<ItemProvider>();
    final items = itemProvider.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Barang'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: itemProvider.updateSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari nama barang, kategori, atau lokasi...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: itemProvider.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          itemProvider.updateSearchQuery('');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _buildBody(context, itemProvider, items),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ItemProvider provider,
    List<Item> items,
  ) {
    if (provider.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshItems,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 64),
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Center(
              child: FilledButton.icon(
                onPressed: _refreshItems,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ),
          ],
        ),
      );
    }

    if (items.isEmpty) {
      final emptyMessage = provider.searchQuery.trim().isEmpty
          ? 'Belum ada barang tersedia di katalog.'
          : 'Tidak ada barang yang cocok dengan pencarian.';

      return RefreshIndicator(
        onRefresh: _refreshItems,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshItems,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return ItemCard(
            item: item,
            onTap: () => _openDetail(item),
          );
        },
      ),
    );
  }
}