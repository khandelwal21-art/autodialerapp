import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phone_state/phone_state.dart';

void main() {
  runApp(AutoDialerApp());
}

class AutoDialerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AutoDialScreen(),
    );
  }
}

class AutoDialScreen extends StatefulWidget {
  @override
  State<AutoDialScreen> createState() => _AutoDialScreenState();
}

class _AutoDialScreenState extends State<AutoDialScreen> {
  final List<String> numbers = [
    '6378603443',
    '9828271115',
    // add more numbers here
  ];
  int currentIndex = 0;
  bool isDialing = false;
  PhoneStateStatus? lastState;
  bool callHandled = false;

  Future<bool> _requestPermission() async {
    var status = await Permission.phone.status;
    if (!status.isGranted) {
      status = await Permission.phone.request();
    }
    return status.isGranted;
  }

  void _toggleDialer() async {
    if (isDialing) {
      bool granted = await _requestPermission();
      if (!granted) {
        // Handle permission denied (show dialog/toast)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Phone permission is required to start dialing')),
        );
        return;

    }
    } else {
      // Start dialing
      setState(() {
        isDialing = true;
        currentIndex = 0;
        callHandled = false;
      });
      _callCurrentNumber();
    }
  }

  void _callCurrentNumber() async {
    if (currentIndex < numbers.length && isDialing) {
      await FlutterPhoneDirectCaller.callNumber(numbers[currentIndex]);
    }
  }

  void _handlePhoneStateChange(PhoneStateStatus? status) {
    if (!isDialing || callHandled || status == null) return;

    if (status == PhoneStateStatus.CALL_ENDED &&
        lastState != PhoneStateStatus.CALL_ENDED &&
        lastState != PhoneStateStatus.NOTHING) {
      callHandled = true;
      print('Call state changed: last=$lastState current=$status');

      Future.delayed(Duration(seconds: 5), () {

        if (!isDialing) return;
        setState(() {
          currentIndex++;
          callHandled = false;
        });
        if (currentIndex < numbers.length) {
          _callCurrentNumber();
        } else {
          setState(() {
            isDialing = false;
          });
        }
      });
    }
    lastState = status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Auto Dialer')),
      body: StreamBuilder<PhoneState>(
        stream: PhoneState.stream,
        builder: (context, snapshot) {
          PhoneStateStatus? status = snapshot.data?.status;

          _handlePhoneStateChange(status);

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Number to call: ${numbers.isEmpty || currentIndex >= numbers.length ? "-" : numbers[currentIndex]}'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _toggleDialer,
                  child: Text(isDialing ? 'Stop' : 'Start'),
                ),
                SizedBox(height: 20),
                Text(isDialing ? "Dialer Running..." : "Idle"),
                if (snapshot.hasData)
                  Text('Call State: ${snapshot.data}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
