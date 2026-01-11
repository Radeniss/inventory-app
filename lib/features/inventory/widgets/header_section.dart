import 'package:flutter/material.dart';

import 'metric_card.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({
    super.key,
    required this.totalItems,
    required this.totalQuantity,
    required this.lowStockCount,
  });

  final int totalItems;
  final int totalQuantity;
  final int lowStockCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F4C5C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Inventory Studio',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Pantau stok, ubah jumlah, dan rapikan deskripsi barang secara cepat.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black54,
                ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              MetricCard(
                label: 'Total item',
                value: totalItems.toString(),
                icon: Icons.widgets_outlined,
                color: const Color(0xFFE17C5B),
              ),
              MetricCard(
                label: 'Total stok',
                value: totalQuantity.toString(),
                icon: Icons.stacked_bar_chart,
                color: const Color(0xFF3B8EA5),
              ),
              MetricCard(
                label: 'Stok kritis',
                value: lowStockCount.toString(),
                icon: Icons.warning_amber,
                color: const Color(0xFF6E8B3D),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
