// lib/features/admin/entries/all_recent_entries_screen.dart
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

// Entry Data Model
class EntryData {
  final String batch;
  final String product;
  final String units;
  final String date;

  const EntryData({
    required this.batch,
    required this.product,
    required this.units,
    required this.date,
  });
}

// Actual Recent Entries Data
const List<EntryData> _allEntries = [
  EntryData(batch: '#2025-089', product: 'Lamb/Shoulder', units: '79 Unit', date: '08 Aug 2025, 11:00 UTC'),
  EntryData(batch: '#2025-077', product: 'Veal/Chest', units: '60 Unit', date: '03 Aug 2025, 08:00 UTC'),
  EntryData(batch: '#2025-062', product: 'Goat/Leg', units: '55 Unit', date: '28 Jul 2025, 10:30 UTC'),
  EntryData(batch: '#2025-050', product: 'Beef/Chest', units: '120 Unit', date: '20 Jul 2025, 09:00 UTC'),
  EntryData(batch: '#2025-045', product: 'Veal/Shoulder', units: '85 Unit', date: '15 Jul 2025, 12:45 UTC'),
  EntryData(batch: '#2025-040', product: 'Lamb/Rack', units: '30 Unit', date: '10 Jul 2025, 13:00 UTC'),
  EntryData(batch: '#2025-032', product: 'Beef/Brisket', units: '95 Unit', date: '01 Jul 2025, 07:00 UTC'),
  EntryData(batch: '#2025-020', product: 'Veal/Neck', units: '45 Unit', date: '20 Jun 2025, 16:00 UTC'),
];

class AllRecentEntriesScreen extends StatelessWidget {
  const AllRecentEntriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'All Recent Entries',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.p24),
        itemCount: _allEntries.length,
        separatorBuilder: (context, index) => const SizedBox(height: AppSizes.p16),
        itemBuilder: (context, index) {
          final entry = _allEntries[index];
          return _RecentEntryCard(entry: entry);
        },
      ),
    );
  }
}

class _RecentEntryCard extends StatelessWidget {
  final EntryData entry;

  const _RecentEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05), // Light themed background
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: AppColors.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Batch ${entry.batch}',
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.r12),
                ),
                child: Text(
                  entry.units,
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.p10),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.product,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.date,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}