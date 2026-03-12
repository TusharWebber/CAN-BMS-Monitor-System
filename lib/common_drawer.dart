import 'package:bms_monitor_system/main.dart';
import 'package:flutter/material.dart';
import 'data_send.dart';

class CommonDrawer extends StatelessWidget {

  final dynamic selectedDevice;   // Receive parameter

  const CommonDrawer({super.key, required this.selectedDevice});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [

          const DrawerHeader(
            
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              "Menu",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ),

          //Send data into the page 
          ListTile(
            leading: const Icon(Icons.send),
            title: const Text("Send Data"),

            onTap: () {

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      data_send(selectedDevice: selectedDevice),
                ),
              );

            },
          ),

          ListTile(
            leading: const Icon(Icons.call_received),
            title: const Text("Recive Data"),

            onTap: () {

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UsbDashboard( ),
                ),
              );

            },
          )

        ],
      ),
    );
  }
}
