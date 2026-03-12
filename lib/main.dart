
// ignore_for_file: unused_local_variable

import 'package:bms_monitor_system/common_drawer.dart';
import 'package:flutter/material.dart';
import 'package:usb_serial/usb_serial.dart';
import 'dart:async';

import 'dart:typed_data';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: UsbDashboard(),
    );
  }
}

class UsbDashboard extends StatefulWidget {
  const UsbDashboard({super.key});

  @override
  State<UsbDashboard> createState() => _UsbDashboardState();
}

class _UsbDashboardState extends State<UsbDashboard> {

  // ---------------- USB VARIABLES ----------------
  List<UsbDevice> devices = [];
  UsbDevice? selectedDevice;
  UsbPort? port;
  List <String >Buffere=[];
  int maxline=20;


  String receivedData = "";

  // ---------------- BMS SEND VARIABLES ----------------
  final int byteCount = 16;
  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;

final ScrollController scrollController = ScrollController();
  // ---------------------------------------------------

  @override
  void initState() {
    super.initState();
    getDevices();

    controllers =
        List.generate(byteCount, (_) => TextEditingController());

    focusNodes =
        List.generate(byteCount, (_) => FocusNode());
  }

  // ================= GET USB DEVICES =================
  Future<void> getDevices() async {
    List<UsbDevice> deviceList = await UsbSerial.listDevices();

    setState(() {
      devices = deviceList;
    });
  }

  // ================= CONNECT DEVICE =================
  Future<void> connectDevice() async {
    if (selectedDevice == null) {
      showMessage("Please select device first");
      return;
    }

    try {
      port = await selectedDevice!.create();
      bool openResult = await port!.open();

      if (!openResult) return;

      await port!.setDTR(true);
      await port!.setRTS(true);

      await port!.setPortParameters(
        460800,
        UsbPort.DATABITS_8,
        UsbPort.STOPBITS_1,
        UsbPort.PARITY_NONE,
      );

      port!.inputStream!.listen((data) {
        String text = String.fromCharCodes(data);

        setState(() {
          Buffere.add(text);
          //receivedData += text+"\n";
          if(Buffere.length> maxline)
          {
            Buffere.removeAt(0);
          }


        });
    Future.delayed(Duration(milliseconds: 50), () {
    if (scrollController.hasClients) {
      scrollController.jumpTo(
        scrollController.position.maxScrollExtent,
      );
    }
  });

      });

    } catch (e) {
      showMessage("Port Connection Failed");
    }
  }

  // ================= SEND DATA =================
  Uint8List getBmsBytes() {
  List<int> bytes = [];

  for (var controller in controllers) {
    String text = controller.text;

    if (text.isEmpty) {
      bytes.add(0);
    } else {

      int value = int.parse(text);   

      // Safety check (1 byte range)
       
      bytes.add(value);
    }
  }

  return Uint8List.fromList(bytes);
}

  void sendData() {
    if (port == null) {
      showMessage("Connect device first");
      return;
    }

    try {
      Uint8List data = getBmsBytes();
      port!.write(data);
      showMessage("Data Is Send");
      print("TX Decimal -> ${data.join(' ')}");

    } catch (e) {
      showMessage("Invalid Hex Value");
    }
  }

  // ================= MESSAGE DIALOG =================
  void showMessage(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Warning"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  // ================= BYTE INPUT BOX =================
  Widget buildByteBox(int index) {
    return SizedBox(
      width: 55,
      child: TextField(
        controller: controllers[index],
        focusNode: focusNodes[index],
        maxLength: 2,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          counterText: "",
          border: OutlineInputBorder(),
        ),

        onChanged: (value) {

          if (!RegExp(r'^[0-9A]*$').hasMatch(value)) {
            controllers[index].clear();
            return;
          }

          if (value.length == 2 && index < byteCount - 1) {
            FocusScope.of(context)
                .requestFocus(focusNodes[index + 1]);
          }
        },
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CommonDrawer(selectedDevice: selectedDevice),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "BMS USB Monitor",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),

      // ----------- FULL SCROLL PAGE -----------
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= USB SECTION =================
          

              const SizedBox(height: 10),

              DropdownButton<UsbDevice>(
                hint: const Text("Select USB Port"),
                value: selectedDevice,
                isExpanded: true,

                items: devices.map((device) {
                  return DropdownMenuItem(
                    value: device,
                    child: Text(
                        "${device.productName} (VID:${device.vid})"),
                  );
                }).toList(),

                onChanged: (device) {
                  setState(() {
                    selectedDevice = device;
                  });
                },
              ),

              const SizedBox(height: 15),
              Center(

             child: ElevatedButton( onPressed: connectDevice, 
              style:ElevatedButton.styleFrom( 
                backgroundColor: const Color.fromARGB(255, 68, 157, 230) ),
               child: Text("Connect"), ),
              ),

               SizedBox(height: 30),

              ///////////// ================= LIVE DATA =================///////
              ///                                                            ///
              ///                                                            ///
              ///                                                            ///
              ///                                                            ///
              ////////////==============================================////////
              const Text("BMS Live Data",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),

              Card( 
                elevation: 4, 
                child: Padding( 
                  padding: const EdgeInsets.all(20), 
                  child: Column( 
                    crossAxisAlignment: CrossAxisAlignment.start, 
                    mainAxisSize: MainAxisSize.min, 
                     children: [ const Text( "BMS Live Data", 
                     style: TextStyle(fontSize: 18), ), 
                     const SizedBox(height: 10, ), 
                     SizedBox( height: 300, width:400,  
                      child: SingleChildScrollView( 
                        controller:scrollController,
                        child: SelectableText(Buffere.join(" ") ,
                        style: TextStyle( color: const Color.fromARGB(255, 243, 144, 16), 
                        fontSize: 18, fontFamily: "monospace", fontWeight: FontWeight.w900, ), 
                        textAlign: TextAlign.left,
                        ), 
                        ), 
                        ), 
                        ], 
                        ), 
                        ), 
                        ),
              

              const SizedBox(height: 100),

              // ================= SEND FRAME =================
              const Text("BMS DATA FRAME",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),

              const SizedBox(height: 10),

              Card(
                
                child: Padding(
                  
                  padding: const EdgeInsets.all(20),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: List.generate(
                      byteCount,
                      (index) => buildByteBox(index),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: sendData,
                  style:ElevatedButton.styleFrom( 
                backgroundColor: const Color.fromARGB(255, 68, 157, 230) ),
                  child:  Text("Send"),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
