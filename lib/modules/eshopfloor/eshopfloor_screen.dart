import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quick_change_over/modules/settings/cubit/user_cubit.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:flutter_flavor/flutter_flavor.dart';

// Global variables to persist WebViewController and URL
WebViewController? _globalWebViewController;
String? _globalInstanceUrl;
MqttServerClient? _mqttClient;

class EShopFloorScreen extends StatelessWidget {
  const EShopFloorScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => UserCubit(),
        ),
      ],
      child: const _EShopFloorScreen(),
    );
  }
}

class _EShopFloorScreen extends StatefulWidget {
  const _EShopFloorScreen({Key? key}) : super(key: key);

  @override
  _EShopFloorScreenState createState() => _EShopFloorScreenState();
}

class _EShopFloorScreenState extends State<_EShopFloorScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  bool _isLoading = false;
  bool _isButtonDisabled = false; // Flag to disable the button
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    // if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
    //   // NfcManager.instance.stopSession();
    //   // CustomToast.showToastSuccess('Stop NFC');
    // } else
    if (state == AppLifecycleState.resumed) {
      CustomToast.showToastSuccess('Resumed');

      NfcManager.instance.stopSession();
      await Future.delayed(const Duration(seconds: 1));
      // _authenticateUser();
      _startNFCReading(_email);
    }
  }

  bool _isWebViewLoaded = false;
  String? _email;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _globalWebViewController ??= WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
    if (_globalWebViewController == null || _globalInstanceUrl == null) {
      _authenticateUser();
    } else {
      _isWebViewLoaded = true;
      if (_email != null) {
        _startNFCReading(_email);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _authenticateUser() async {
    if (_isButtonDisabled) return; // Prevent multiple presses
    setState(() {
      _isButtonDisabled = true; // Disable the button
      _isLoading = true; // Start loading
    });
    try {
      final cubit = context.read<UserCubit>();
      await cubit.checkUser();

      final state = cubit.state;
      if (state.userStatus == UserStatus.success) {
        final email = state.user?.email;
        _email = email;

        final response = await http.post(
          // Uri.parse('https://login.dzuliot.my.id/api/Login'),
          // Uri.parse('http://dmksrv02:443/nodered1/api/Login'),
          Uri.parse(FlavorConfig.instance.variables["loginUrl"]),
          body: jsonEncode({'username': email}),
          headers: {'Content-Type': 'application/json'},
        );

        if (response.statusCode == 200) {
          _startNFCReading(email); // Pass email to NFC reading function
          final responseData = jsonDecode(response.body);
          final instanceUrl = responseData['instance'];

          if (instanceUrl != null) {
            setState(() {
              _globalInstanceUrl = instanceUrl;
            });
            if (_globalWebViewController != null) {
              //   await _globalWebViewController!.clearCache();
              // CookieManager manager = CookieManager();
              //     manager.clearCookies();
              //   await manager.clearCookies();
              //   await Future.delayed(Duration(seconds: 1));
              _globalWebViewController!.loadRequest(Uri.parse(instanceUrl));
            }
            _isWebViewLoaded = true;
          } else {
            CustomToast.showToastError('All instances are occupied');
          }
        } else {
          final responseData = jsonDecode(response.body);
          CustomToast.showToastError(responseData);
        }
      }
    } catch (error) {
      CustomToast.showToastError(error.toString());
      print(error);
    } finally {
      await Future.delayed(const Duration(seconds: 5));
      setState(() {
        _isButtonDisabled = false;
        _isLoading = false; // End loading
      });
    }
  }

  Future<void> _startNFCReading(String? email) async {
    final cubit = context.read<UserCubit>();
    await cubit.checkUser();

    final state = cubit.state;
    if (state.userStatus == UserStatus.success) {
      final email = state.user?.email;
      _email = email;
    }
    // final client = MqttServerClient('techpack-iot.duckdns.org', ''); // DEV
    // // final client = MqttServerClient('dmksrv02', ''); // DEV

    // final pubTopic = 'rfid/$email'; // Dynamically set MQTT topic
    // final builder = MqttClientPayloadBuilder();

    // // MQTT Client setup
    // client.logging(on: true);
    // client.setProtocolV311();
    // client.port = 1883;
    // client.keepAlivePeriod = 20;
    // client.onDisconnected = _onDisconnected;
    // client.onConnected = _onConnected;

    try {
      // await client.connect();
      bool isAvailable = await NfcManager.instance.isAvailable();

      if (isAvailable) {
        // NfcManager.instance.stopSession();
        NfcManager.instance.startSession(
          onDiscovered: (NfcTag tag) async {
            print('${tag.data}');
            List<int> identifier = tag.data['nfca']['identifier'];
            int identifierValue = 0;
            for (int i = 0; i < identifier.length; i++) {
              identifierValue |= identifier[i] << (i * 8);
            }

            String identifierString = identifierValue.toString();
            CustomToast.showToastSuccess('RFID Detected');

            // builder.clear();
            // builder.addString(identifierString);
            // client.publishMessage(pubTopic, MqttQos.exactlyOnce, builder.payload!);
            final response = await http.post(
              // Uri.parse('https://login.dzuliot.my.id/api/RFID'),
              // Uri.parse('http://dmksrv02:443/nodered1/api/RFID'),
              Uri.parse(FlavorConfig.instance.variables["rfidUrl"]),

              body: jsonEncode({'username': email, 'rfid': identifierString}),
              headers: {'Content-Type': 'application/json'},
            );
            if (response.statusCode == 200) {
              // CustomToast.showToastError('RFID data successfully sent');
            } else {
              CustomToast.showToastError(
                  'RFID data failed to sent. Please try again');
            }
          },
        );
        // NfcManager.instance.stopSession();
      } else {
        CustomToast.showToastError('NFC not available.');
      }
    } catch (e) {
      CustomToast.showToastError('Error reading NFC: $e');
    }
  }

  // void _onDisconnected() {
  //   print('MQTT Client Disconnected');
  // }

  // void _onConnected() {
  //   print('MQTT Client Connected');
  // }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Ensure the state is retained
    return Scaffold(
      body: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 20.0),
            child: WebViewWidget(
              controller: _globalWebViewController!,
            ),
          ),
          Positioned(
            top: 20.0,
            right: 16.0,
            child: FloatingActionButton(
              onPressed: _isButtonDisabled
                  ? null
                  : _authenticateUser, // Disable button if already pressed
              child: _isLoading
                  ? const CircularProgressIndicator() // Show loading indicator while loading
                  : const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
    );
  }
}
