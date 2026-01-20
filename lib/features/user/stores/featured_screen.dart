import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zentify/core/constants/widgets/app_storecard.dart';
import 'package:zentify/data/models/verified_stores.dart';

class FeaturedStoresScreen extends StatelessWidget {
  const FeaturedStoresScreen({super.key});

  Stream<List<VerifiedStore>> _getStores() {
    return FirebaseFirestore.instance
        .collection('verified_stores')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VerifiedStore.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Featured Stores',
          style: Theme.of(context).textTheme.displayMedium
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Text(
              'Explore hand-picked, premium Halal meat suppliers and farms.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: Colors.grey.shade600,
  ),
          ),
          ),
          Expanded(
            child: StreamBuilder<List<VerifiedStore>>(
              stream: _getStores(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No stores available.'));
                }

                final stores = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                  itemCount: stores.length,
                  itemBuilder: (context, index) => StoreCard(
                    store: stores[index],
                    isLarge: true, // Uses the large full-width style
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
