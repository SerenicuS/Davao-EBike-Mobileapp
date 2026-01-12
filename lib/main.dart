
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:myapp/ride_screen.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  User? _user;

  @override
  void initState() {
    super.initState();
    _signInAnonymously();
  }

  Future<void> _signInAnonymously() async {
    try {
      final userCredential = await FirebaseAuth.instance.signInAnonymously();
      setState(() {
        _user = userCredential.user;
      });
    } catch (e) {
      print('Failed to sign in anonymously: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Real-time Bike Data'),
      ),
      body: _user == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('/bikes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final stationName = data['station_name'] ?? 'N/A';
                    final batteryLevel = data['battery_level'] ?? 'N/A';
                    final bikeId = docs[index].id;
                    final status = data['status'] ?? 'available';

                    return ListTile(
                      title: Text(stationName),
                      subtitle: Text('Battery: $batteryLevel% - Status: $status'),
                      trailing: ElevatedButton(
                        onPressed: status == 'available'
                            ? () {
                                FirebaseFirestore.instance
                                    .collection('/bikes')
                                    .doc(bikeId)
                                    .update({'status': 'in_use'});
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => RideScreen(bikeId: bikeId),
                                  ),
                                );
                              }
                            : null,
                        child: const Text('Ride'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
