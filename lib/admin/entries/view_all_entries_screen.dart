// lib/all_recent_entries_screen.dart
import 'package:flutter/material.dart';

// Assuming these color definitions are imported/shared globally, 
// but defining locally for completion.
const Color _kPrimaryColor = Color(0xFF00C79A); 
const Color _kCardBackground = Color(0xFFE6F8F3); 

// Data model placeholder (for repeated use)
class EntryData {
  final String batch;
  final String product;
  final String units;
  final String date;

  const EntryData({required this.batch, required this.product, required this.units, required this.date});
}

const List<EntryData> _allEntries = [
  EntryData(batch: '#2025-089', product: 'Lamb/Shoulder', units: '79 Unit', date: '08 Aug 2025, 11:00 UTC'),
  EntryData(batch: '#2025-077', product: 'Veal/Chest', units: '60 Unit', date: '03 Aug 2025, 08:00 UTC'),
  EntryData(batch: '#2025-062', product: 'Goat/Leg', units: '55 Unit', date: '28 Jul 2025, 10:30 UTC'),
  EntryData(batch: '#2025-050', product: 'Beef/Chest', units: '120 Unit', date: '20 Jul 2025, 09:00 UTC'),
  EntryData(batch: '#2025-045', product: 'Veal/Shoulder', units: '85 Unit', date: '15 Jul 2025, 12:45 UTC'),
  EntryData(batch: '#2025-040', product: 'Lamb/Rack', units: '30 Unit', date: '10 Jul 2025, 13:00 UTC'),
  EntryData(batch: '#2025-032', product: 'Beef/Brisket', units: '95 Unit', date: '01 Jul 2025, 07:00 UTC'),
  EntryData(batch: '#2025-020', product: 'Veal/Neck', units: '45 Unit', date: '20 Jun 2025, 16:00 UTC'),
  // Add more dummy entries here
];

class AllRecentEntriesScreen extends StatelessWidget {
  const AllRecentEntriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'All Recent Entries',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _allEntries.length,
        itemBuilder: (context, index) {
          final entry = _allEntries[index];
          // Reusing the same card structure, but without fixed width 
          // and with larger vertical margin for list view.
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: _RecentEntryCard(
              batch: entry.batch,
              product: entry.product,
              units: entry.units,
              date: entry.date,
              // Card width is now dynamic (full width)
            ),
          );
        },
      ),
    );
  }
}

// Reusable Widget for Recent Entry Cards (Adapted for List/Detail view)
class _RecentEntryCard extends StatelessWidget {
  final String batch;
  final String product;
  final String units;
  final String date;

  const _RecentEntryCard({
    required this.batch,
    required this.product,
    required this.units,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Removed fixed width (170) to allow it to fill the list view width
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2), 
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Batch $batch',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              Text(
                units,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: _kPrimaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, size: 18, color: Colors.black54),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  product,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.black54),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  date,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}