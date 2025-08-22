import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lost_and_found/screens/aquireDetailsScreen.dart';
import 'package:lost_and_found/screens/auth_screen.dart';
import 'package:lost_and_found/screens/complete_details_screen.dart';
import 'package:transparent_image/transparent_image.dart';

class FoundPage extends StatefulWidget {
  const FoundPage({super.key});

  @override
  State<FoundPage> createState() => _FoundPageState();
}

class _FoundPageState extends State<FoundPage> {
  TextEditingController searchTextEditingController = TextEditingController();

  final List<String> categories = ['All', 'Earphones', 'Electronics', 'Bottles', 'ID Card'];
  String selectedCategory = 'All';
  final Stream<QuerySnapshot> _stream=FirebaseFirestore.instance.collection("found").snapshots();

  @override
  void initState() {
    super.initState();
    searchTextEditingController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
    searchTextEditingController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade800,
        title: const Text(
          'Found Items',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AuthScreen()),
                    (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: searchTextEditingController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search for items...',
                hintStyle: const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.tealAccent),
                filled: true,
                fillColor: Colors.grey.shade800,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    selectedColor: Colors.tealAccent,
                    backgroundColor: Colors.grey.shade800,
                    labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.white70),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder(
                  stream: _stream,
                  builder: (context,snapshot){
                    if(!snapshot.hasData){
                      return const Center(child: CircularProgressIndicator());
                    }

                    final searchQuery = searchTextEditingController.text.toLowerCase();
                    final filteredDocs = snapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final category = data['category']?.toLowerCase() ?? '';
                      final matchesCategory = selectedCategory == 'All' || category == selectedCategory.toLowerCase();
                      final title = data["title"]?.toLowerCase() ?? '';
                      return title.contains(searchQuery) && matchesCategory;
                    }).toList();

                    if (filteredDocs.isEmpty) {
                      return const Center(
                        child: Text('No items found', style: TextStyle(color: Colors.white70)),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        final document = filteredDocs[index].data() as Map<String, dynamic>;
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 3,
                          shadowColor: Colors.grey.shade50,
                          child: InkWell(
                            onTap: (){
                              Navigator.of(context).push(MaterialPageRoute(builder: (context)=>CompleteDetailsScreen(document: document,)));
                                  },
                            borderRadius: BorderRadius.circular(15),
                            child: Stack(
                              //crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: FadeInImage(
                                    placeholder: MemoryImage(kTransparentImage),
                                    image: NetworkImage(document["image"]),
                                    fit: BoxFit.cover,
                                    height: 250,
                                    width: double.infinity,
                                  ),
                                ),
                                Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child:  Container(
                                      padding: const EdgeInsets.all(12),
                                      //color: Colors.black54,
                                      decoration: const BoxDecoration(
                                          borderRadius:BorderRadius.vertical(bottom: Radius.circular(15)),
                                          gradient: LinearGradient(
                                              colors: [Colors.black54,Colors.black,Colors.black],
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter
                                          )
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            document["title"],
                                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                          ),
                                          const SizedBox(height: 15),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.date_range_outlined, size: 20, color: Colors.tealAccent),
                                                    const SizedBox(width: 5),
                                                    Text(document["date"], style: const TextStyle(fontSize: 14,color: Colors.white70)),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.access_time, size: 20, color: Colors.tealAccent),
                                                    const SizedBox(width: 5),
                                                    Text(document["time"], style: const TextStyle(fontSize: 14,color: Colors.white70)),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: Row(
                                                  children: [
                                                    const Icon(Icons.location_on, size: 20, color: Colors.tealAccent),
                                                    const SizedBox(width: 5),
                                                    Text(document["place"], style:const TextStyle(fontSize: 14,color: Colors.white70)),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: Colors.tealAccent,
        elevation: 4,
        onPressed: () {
          // Navigate to Add New Found Item Page
          Navigator.of(context).push(MaterialPageRoute(builder: (context)=>const AcquireDetailsScreen(isFoundPage: true,)));
        },
        icon: const Icon(Icons.add, color: Colors.black,size: 20,),
        label: const Text('Add Item',style: TextStyle(color: Colors.black,fontSize: 15),),
      ),
    );
  }
}
