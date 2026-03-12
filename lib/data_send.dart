import 'package:bms_monitor_system/common_drawer.dart';
import 'package:flutter/material.dart';
import 'package:usb_serial/usb_serial.dart';
import 'dart:typed_data';
//import 'main.dart';
class data_send extends StatelessWidget{

  //const data_send({super.key});
  
  final UsbDevice? selectedDevice;

  const data_send({super.key, required this.selectedDevice});

@override
  Widget build(BuildContext context)
  {
    return SecondScreen(selectedDevice: selectedDevice);
       
  }
  
   
}

class SecondScreen extends StatefulWidget{

  final UsbDevice? selectedDevice;

  const SecondScreen({super.key, required this.selectedDevice});
  @override
  State<SecondScreen> createState() => SendScreenData();
   
}
class  SendScreenData extends State<SecondScreen>{
  var port;
 
  // Correct usage
  
  TextEditingController commandController = TextEditingController();

  
  final int byteCount = 16;

  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;

  @override
  void initState() {
    super.initState();

    controllers = List.generate(byteCount, (_) => TextEditingController());
    focusNodes = List.generate(byteCount, (_) => FocusNode());}

     Uint8List getBmsBytes() {
    List<int> bytes = [];

    for (var controller in controllers) {
      String text = controller.text;

      if (text.isEmpty) {
        bytes.add(0);
      } else {
        bytes.add(int.parse(text, radix: 16));
      }
    }

    return Uint8List.fromList(bytes);
  }

  void sendData() {

    if (port != null) {

      try{
          Uint8List data = getBmsBytes();

      port.write(data);
      
      }catch(e){
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("Warning"),
            content: Text("Port Is emty"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("OK"),
              )
            ],
          );
        },
      );
    }
      
    

    }
    }
  
 Widget buildByteBox(int index) {
    return SizedBox(
      width: 50,
      child: TextField(
        controller: controllers[index],
        focusNode: focusNodes[index],
        maxLength: 2,
        keyboardType: TextInputType.number,
           
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          counterText: "",
          border: OutlineInputBorder(),
        ),

        onChanged: (value) {

          // Allow only HEX characters
          if (!RegExp(r'^[0-9]*$').hasMatch(value)) {
            controllers[index].clear();
            return;
          }

          // Auto move next
          if (value.length == 2 && index < byteCount - 1) {
            FocusScope.of(context).requestFocus(focusNodes[index + 1]);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
        drawer: CommonDrawer(
    selectedDevice: null,// Assign here to Data Recive 
  ),
  
     appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text("BMS USB Monitor",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold
          
         ) ),
        
        
      ),

      body:Center(
      child: SingleChildScrollView(
      child:Padding(
        padding: const EdgeInsets.all(10),

        child: Column(
         mainAxisSize: MainAxisSize.min,
           
          children: [

            
           const Text(
              "BMS DATA FRAME",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 15),
             Card(
              elevation: 4,
             child: Padding(
              padding: const EdgeInsets.all(20),

    child: Column ( 
      children: [

         

        const SizedBox(height: 8),

       
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(
            byteCount,
            (index) => SizedBox(
              width: 60,
              child: buildByteBox(index),
            ),
          ),
        ),
      ],
    ),
  ),
),

             const SizedBox(height: 20),
            ElevatedButton(
              onPressed: sendData,
              
              style:ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 68, 157, 230),
              minimumSize: Size(130, 50)),
              child: Text("Send" , style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                 
              )),
            ),
          ],
        ),
      ),
      ),
    ));
  }
} 

        

     