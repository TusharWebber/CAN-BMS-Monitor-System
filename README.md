# CAN-BMS-Monitor-System
Overview
VoltLink BMS Console is a WPF-based desktop application developed using C# and .NET for real-time communication with Battery Management Systems (BMS) and CAN diagnostic tools via Serial (COM) ports.
The application enables developers and engineers to monitor incoming device data, send command byte arrays, and perform industrial-level hardware communication testing.

**Features**
✅ Automatic COM Port Detection
✅ Serial Port Connection Management
✅ Continuous Real-Time Data Reception
✅ Byte Array Command Transmission to BMS
✅ Thread-Safe UI Updates using Dispatcher
✅ Industrial Monitoring Friendly Interface
✅ Supports Simultaneous Send & Receive Communication

**Tech Stack**
Language: C#
Framework: .NET WPF
Communication: Serial Port (UART / CAN Tool Interface)
Architecture: Event-Driven UI + Dispatcher Thread Handling

**Hardware Compatibility**
Battery Management Systems (BMS)
CAN Tools
USB to UART Converters
Industrial Serial Communication Devices

**Functional Workflow**
Detect available COM Ports
Select target communication port
Establish serial connection
Receive live data stream from BMS
Send byte-array command packets
Display processed data on UI
