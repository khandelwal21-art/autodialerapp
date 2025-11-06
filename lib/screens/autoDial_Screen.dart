
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phone_state/phone_state.dart';
import 'package:flutter/material.dart';

class AutoDialScreen extends StatefulWidget {
  @override
  State<AutoDialScreen> createState() => _AutoDialScreenState();
}

class _AutoDialScreenState extends State<AutoDialScreen> {
  final List<String> numbers = [
    '6378603443',
    '9828271115',
    '8929072576',
    '7689038247',
    '9893666707',
    '6367686257',
    '9521399708',
    '7357842170',
    // add more numbers here
  ];
  List<String> dropdownItems = ['Option 1', 'Option 2', 'Option 3'];
  String selectedOption = 'Option 1';
  bool interested = false;
  bool dialogShown = false;
  List<String> statuses = [];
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
          SnackBar(
              content: Text('Phone permission is required to start dialing')),
        );
        return;
      }
    } else {
      // Start dialing
      setState(() {
        isDialing = true;
        currentIndex = 0;
        callHandled = false;
        statuses = List.filled(numbers.length, 'Idle');
      });
      _callCurrentNumber();
    }
  }

  void _callCurrentNumber() async {
    if (currentIndex < numbers.length && isDialing) {
      await FlutterPhoneDirectCaller.callNumber(numbers[currentIndex]);
    }
  }

  void _handlePhoneStateChange(PhoneStateStatus? status)
  {
    if (!isDialing || callHandled || status == null) return;

    if (status == PhoneStateStatus.CALL_STARTED && !dialogShown) {
      dialogShown = true;
        _showCallConnectedDialog(numbers[currentIndex]);
    }

      if (status == PhoneStateStatus.CALL_ENDED &&
          lastState != PhoneStateStatus.CALL_ENDED &&
          lastState != PhoneStateStatus.NOTHING) {
        callHandled = true;
        dialogShown = false;
        setState(() {
          statuses[currentIndex] = 'Called'; // mark only current as Called
        });

        Future.delayed(Duration(seconds: 5), () {
          if (!isDialing) return;
          setState(() {
            currentIndex++;
            callHandled = false;
            statuses[currentIndex] = 'Calling'; // mark only current as Called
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
      drawer: Drawer(),
      body: StreamBuilder<PhoneState>(
        stream: PhoneState.stream,
        builder: (context, snapshot) {
          PhoneStateStatus? status = snapshot.data?.status;

          _handlePhoneStateChange(status);

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                    child: ListView.builder(
                        itemCount: numbers.length,
                        itemBuilder: (context, index) {
                          final status = statuses.length > index
                              ? statuses[index]
                              : "Idle";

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
                        }
                    )),
                Text('Number to call: ${numbers.isEmpty ||
                    currentIndex >= numbers.length
                    ? "-"
                    : numbers[currentIndex]}'),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _toggleDialer,
                  child: Text(isDialing ? 'Stop' : 'Start'),
                ),
                SizedBox(height: 20),
                if (snapshot.hasData)
                  Text('Call State: ${snapshot.data}'),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCallConnectedDialog(String number) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5), // dim the background
      builder: (context) {
        bool localInterested = interested;
        String localSelectedOption = selectedOption;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: Colors.white.withOpacity(0.85),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(

                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(number),
                       Switch(
                        value: localInterested,
                        onChanged: (value) {
                          setStateDialog(() {
                            localInterested = value;
                          });
                        },
                      ),
                    ],
                  ),
                  DropdownButton<String>(
                    value: localSelectedOption,
                    items: dropdownItems.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setStateDialog(() {
                        localSelectedOption = newValue!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      interested = localInterested;
                      selectedOption = localSelectedOption;
                    });
                    Navigator.of(context).pop();
                    dialogShown=true;
                  },
                  child: Text('Ok'),
                ),
              ],
            );
          },
        );
      }

    );
  }
}