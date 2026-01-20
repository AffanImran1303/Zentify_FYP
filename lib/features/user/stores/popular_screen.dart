import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zentify/core/constants/widgets/app_storecard.dart';
import 'package:zentify/data/models/verified_stores.dart';

class PopularStoresScreen extends StatelessWidget {
  const PopularStoresScreen({super.key});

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
          'Popular Stores',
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
              'Explore the highest-rated Halal meat providers nearby.',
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
                  return const Center(child: Text('No stores found.'));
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

// // ignore: unused_element
// class _PopularStoreItem extends StatelessWidget {
//   final VerifiedStore store;
//   const _PopularStoreItem({required this.store});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 215,
//       margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 26.0),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         image: DecorationImage(
//           image: NetworkImage(store.imageUrl),
//           fit: BoxFit.cover,
//         ),
//       ),
//       child: Stack(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(15),
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   store.name,
//                   style: const TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   store.location,
//                   style: const TextStyle(fontSize: 16, color: Colors.white70),
//                 ),
//                 const SizedBox(height: 8),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         const Icon(Icons.star, color: Colors.amber, size: 20),
//                         const SizedBox(width: 6),
//                         Text(
//                           store.rating.toString(),
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const Icon(
//                       Icons.chevron_right,
//                       color: Colors.white,
//                       size: 30,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
