import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phone_state/phone_state.dart';


class AutoDialerWidget extends StatefulWidget {
  @override
  State<AutoDialerWidget> createState() => _AutoDialerWidgetState();
}
class _AutoDialerWidgetState extends State<AutoDialerWidget> {
  static const EventChannel _phoneStateEventChannel = EventChannel('com.example.phone_state/events');
  final List<String> numbers = [
    '6378603443',
    '9828271115',
    '8929072576',
    '7689038247',
    '9893666707',
    '6367686257',
    '9521399708',
    '7357842170',


    // Add more numbers here
  ];
  bool callInProgress = false;
  List<String> statuses = [];
  int currentIndex = 0;
  bool isDialing = false;
  PhoneStateStatus? lastState;
  bool callHandled = false;
  bool isStreamError = false;
  bool dialogShown=false;
  List<String> dropdownItems = ['option 1','option 2','option 3'];
  String selectedOption = 'Option 1';




  @override
  void initState() {
    super.initState();
    statuses = List.filled(numbers.length, 'Idle');

  }

  void  _startListeningPhoneState(){
    _phoneStateEventChannel.receiveBroadcastStream().listen((event){
      _handlePhoneStateChange(event);
    },onError: (error){
      print("Phone state stream error: $error");
      setState(() {
        isStreamError = true;
      });
    }
    );
  }


  Future<bool> _requestPermission() async
  {
    var status = await Permission.phone.status;
    if (!status.isGranted) {
      status = await Permission.phone.request();
    }


    return status.isGranted;
  }


  void _toggleDialer() async
  {
    if (!isDialing) {
      bool granted = await _requestPermission();
      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Phone permission is required to start dialing')),
        );
        return;
      }
      _startListeningPhoneState();

        setState(() {
          isDialing = true;
          currentIndex = 0;
          callHandled = false;
          statuses = List.filled(numbers.length, 'Idle');
          isStreamError = false;
        });
      // slight delay before first call
      Future.delayed(const Duration(milliseconds: 300), _callCurrentNumber);
    } else {
      setState(() {
        isDialing = false;
      });
    }
  }

  void _callCurrentNumber() async
  {
    if (currentIndex < numbers.length && isDialing) {
      setState(() {
        statuses[currentIndex] = 'Calling';// Mark the number as calling here
        callInProgress=true;
      });
      try {
        await FlutterPhoneDirectCaller.callNumber(numbers[currentIndex]);
      } catch (e) {
        print("Error calling number: $e");
        setState(() {
          statuses[currentIndex] = 'Failed';
          callInProgress = false;
        });
      }
    }
  }

  void _handlePhoneStateChange(dynamic state)
  {
    print('Phone state changed: $state');
    if(state=='CALL_STARTED' && !dialogShown ){
      dialogShown=true;
      callInProgress=true;
      showDialog
        (context: context,
          builder: (context) => AlertDialog(
        title: Text(numbers[currentIndex]),
        content:DropdownButton<String>(
          value: selectedOption,
          items: dropdownItems.map((String value)
          {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? value) {
            setState(() {
              selectedOption=value!;
            });
          },

        ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  dialogShown = false; // reset dialogShown here
                  if (!callInProgress && isDialing) {
                    _moveToNextNumber();
                  }
                },
                child: Text('Ok'),
              ),

            ],
          ),
      );

    }

    if (state == 'CALL_ENDED' && callInProgress ) {
      callHandled = true;
      setState(() {
        statuses[currentIndex] = 'Called';
        callInProgress=false;
      });

      if (!dialogShown) {
        Future.delayed(Duration(seconds: 5), () {
          if (!isDialing) return;
          _moveToNextNumber();
        });
      }
    }
  }
  void _moveToNextNumber() {
    if (currentIndex < numbers.length) {
      setState(() {
        currentIndex++;
        statuses[currentIndex] = 'Calling';
      });
      _callCurrentNumber();
    } else {
      setState(() => isDialing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ All numbers called successfully.")),
      );
    }
  }

  @override
  Widget build(BuildContext context)
  {
    return  Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isStreamError)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Stream error occurred. Please restart the app.',
                style: TextStyle(color: Colors.red),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: numbers.length,
              itemBuilder: (context, index) {
                final status = statuses.length > index ? statuses[index] : "Idle";
                return ListTile(
                  title: Text(numbers[index]),
                  trailing: Text(
                    status,
                    style: TextStyle(
                      color: status == "Calling"
                          ? Colors.orange
                          : status == "Called"
                          ? Colors.green
                          : Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
          Text
            (
              'Number to call: ${numbers.isEmpty || currentIndex >= numbers.length
                  ? "-"
                  : numbers[currentIndex]
              }'),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _toggleDialer,
            child: Text(
                isDialing ? 'Stop' : 'Start '
            ),
          ),
          SizedBox(height: 20),
          Text(isDialing ? "Dialer Running..." : "Idle"),
        ],
      )
    );
    }
}
