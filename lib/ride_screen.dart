import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RideScreen extends StatefulWidget {
  final String bikeId;

  const RideScreen({super.key, required this.bikeId});

  @override
  State<RideScreen> createState() => _RideScreenState();
}

class _RideScreenState extends State<RideScreen> {
  Timer? _timer;
  int _durationInSeconds = 0;
  double _cost = 0;
  StreamSubscription<DocumentSnapshot>? _bikeSubscription;
  double _batteryLevel = 100;

  @override
  void initState() {
    super.initState();
    _subscribeToBikeUpdates();
    _startRide();
  }

  void _subscribeToBikeUpdates() {
    _bikeSubscription = FirebaseFirestore.instance
        .collection('/bikes')
        .doc(widget.bikeId)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data() as Map<String, dynamic>;
        setState(() {
          _batteryLevel = (data['battery_level'] ?? 100).toDouble();
        });
      }
    });
  }

  void _startRide() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _durationInSeconds++;
        _calculateCost();
        _drainBattery();

        if (_durationInSeconds % 60 == 0) {
          _timer?.cancel();
          _showPaymentDialog();
        }
      });
    });
  }

  void _showPaymentDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Payment Check'),
          content: const Text('Can you make the payment?'),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
                _endRide(lock: true);
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop();
                _startRide(); // Resume ride
              },
            ),
          ],
        );
      },
    );
  }

  void _calculateCost() {
    if (_durationInSeconds <= 3600) {
      _cost = 120;
    } else {
      final subsequentHours = ((_durationInSeconds - 3600) / 3600).ceil();
      _cost = 120 + (subsequentHours * 50);
    }
  }

  void _drainBattery() {
    FirebaseFirestore.instance.collection('/bikes').doc(widget.bikeId).update({
      'battery_level': FieldValue.increment(-0.1),
    });
  }

  void _endRide({bool lock = false}) {
    _timer?.cancel();
    FirebaseFirestore.instance.collection('/bikes').doc(widget.bikeId).update({
      'status': lock ? 'locked' : 'available',
    });
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bikeSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riding E-Bike'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Battery: ${_batteryLevel.toStringAsFixed(1)}%'),
            const SizedBox(height: 20),
            Text('Duration: $_durationInSeconds seconds'),
            Text('Cost: P$_cost'),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => _endRide(lock: false),
              child: const Text('Stop Riding'),
            ),
          ],
        ),
      ),
    );
  }
}
