import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quick_change_over/models/user.dart';
import 'package:quick_change_over/utils/custom_toast.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_flavor/flutter_flavor.dart';

import '../utils/constant.dart';

class MqttRepository {
  var pongCount = 0; // Pong counter

  /// Create a [AndroidNotificationChannel] for heads up notifications
  static AndroidNotificationChannel androidChannel =
      const AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    // 'This channel is used for important notifications.', // description
    importance: Importance.max,
    enableVibration: true,
    playSound: true,
    enableLights: true,
  );

  Timer? _refreshTimer;
//   Future<void> setupNotificationChannel() async {
//   final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

//   const AndroidNotificationChannel androidChannel = AndroidNotificationChannel(
//     'high_importance_channel', // id
//     'High Importance Notifications', // title
//     importance: Importance.max,
//     enableVibration: true,
//     playSound: true,
//     enableLights: true,
//   );

//   await flutterLocalNotificationsPlugin
//         .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(androidChannel);

// }

  Future<int> setupMqtt() async {
    final service = GetIt.I<FlutterBackgroundService>();
    FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    // await setupNotificationChannel();
    // Battery optimization prompt is disabled temporarily because the
    // third-party plugin is not compatible with the current Android toolchain.

    try {
      if (await service.isRunning()) {
        service.invoke('refresh');
        // setMqtt;
      } else {
        await service.configure(
            iosConfiguration: IosConfiguration(),
            androidConfiguration: AndroidConfiguration(
              // this will be executed when app is in foreground or background in separated isolate
              onStart: setMqtt,

              // auto start service
              autoStart: true,
              autoStartOnBoot: true,
              isForegroundMode: true,

              notificationChannelId: androidChannel.id,
              initialNotificationTitle: 'Quick Change Over',
              initialNotificationContent: 'Sistem notifikasi aktif',
            ));
        // service.startService();
      }
      // _startPeriodicRefresh(service);
    } catch (e) {
      print(e);
    }

    return 1;
  }

  void _startPeriodicRefresh(FlutterBackgroundService service) {
    Timer.periodic(const Duration(minutes: 1), (timer) async {
      CustomToast.showToastSuccess('Refreshing service...');
      setMqtt;
    });
  }

  @pragma('vm:entry-point')
  static Future<int> setMqtt(ServiceInstance serviceInstance) async {
    final broker = _resolveMqttBroker();
    final client = MqttServerClient(broker, '');

    final dir = await getApplicationDocumentsDirectory();
    Hive.registerAdapter(UserAdapter());
    final box = await Hive.openLazyBox(boxUser, path: '${dir.path}/hive_db');
    final user = await box.get(kUserData) as User;
    final String clientId = user.uuid;
    final String topicC = user.roleId.toString();
    final String topic2C = user.email.toString();

    serviceInstance.on('stopService').listen((event) {
      serviceInstance.stopSelf();

      try {
        client.unsubscribe('qco/${user.roleId}');
        client.unsubscribe("handheld/alert/$topic2C");
        client.disconnect();
      } catch (e) {
        print(e);
      }
    });

    serviceInstance.on('refresh').listen((event) {
      try {
        client.unsubscribe('qco/${user.roleId}');
        client.unsubscribe("handheld/alert/$topic2C");
        client.disconnect();
      } catch (e) {
        print(e);
      }
    });

    /// Set logging on if needed, defaults to off
    client.logging(on: true);

    /// Set the correct MQTT protocol for mosquito
    client.setProtocolV311();
    client.port = 1883;

    /// If you intend to use a keep alive you must set it here otherwise keep alive will be disabled.
    client.keepAlivePeriod = 20;

    /// The connection timeout period can be set if needed, the default is 5 seconds.
    client.connectTimeoutPeriod = 8000; // milliseconds

    /// Add the unsolicited disconnection callback
    client.onDisconnected = () async {
      // await Future.delayed(Duration(seconds: 5));
      CustomToast.showToastError('Disconnected, trying to reconnect ...');
      // print('EXAMPLE::OnDisconnected client callback - Client disconnection');
      if (client.connectionStatus!.state == MqttConnectionState.disconnected) {
        bool connected = false;
        while (!connected) {
          try {
            // Attempt to connect
            await client.connect();

            // Subscribe to topics if connected
            if (client.connectionStatus!.state ==
                MqttConnectionState.connected) {
              var topic = "qco/$topicC";
              var topic2 = "handheld/alert/$topic2C";
              client.subscribe(topic, MqttQos.atLeastOnce);
              client.subscribe(topic2, MqttQos.atLeastOnce);
              connected = true; // Connection successful
              CustomToast.showToastSuccess('Reconnected to MQTT broker');
              // print('EXAMPLE::Reconnected to MQTT broker');
              FlutterLocalNotificationsPlugin().show(
                9999,
                'Reconnected',
                'Reconnected to the MQTT broker',
                NotificationDetails(
                  android: AndroidNotificationDetails(
                    androidChannel.id,
                    androidChannel.name,
                    ongoing: true, // Makes the notification sticky
                  ),
                ),
              );
              client.updates!
                  .listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
                handleMqttUpdates(c, topicC, topic2C);
              });
            }
          } catch (e) {
            // Log the error and show notification
            print('EXAMPLE::Connection attempt failed - $e');
            CustomToast.showToastSuccess(
                'Connection attempt failed, retrying ...');
            FlutterLocalNotificationsPlugin().show(
              9999,
              'Disconnected',
              'Reconnecting to the MQTT broker...',
              NotificationDetails(
                android: AndroidNotificationDetails(
                  androidChannel.id,
                  androidChannel.name,
                  ongoing: true, // Makes the notification sticky
                ),
              ),
            );

            // If disconnection is solicited, exit the loop
            if (client.connectionStatus?.disconnectionOrigin ==
                MqttDisconnectionOrigin.solicited) {
              print('EXAMPLE::OnDisconnected callback is solicited, exiting');
              break;
            }
          }

          // Wait before retrying
          await Future.delayed(const Duration(seconds: 10)); // Adjust delay as needed
        }
      }
    };

    /// Add the successful connection callback
    client.onConnected = onConnected;

    /// rejects the subscribe request.
    client.onSubscribed = onSubscribed;

    client.pongCallback = pong;

    /// Create a connection message to use or use the default one. The default one sets the
    /// client identifier, any supplied username/password and clean session,
    /// an example of a specific one below.
    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .withWillTopic('qco') // If you set this you must set a will message
        .withWillMessage('subscribing to qco/$topicC')
        // .startClean() // Non persistent session for testing
        .withWillQos(MqttQos.atLeastOnce);
    print('EXAMPLE::Mosquitto client connecting....');

    client.connectionMessage = connMess;

    try {
      await client.connect();
    } on NoConnectionException catch (e) {
      // Raised by the client when connection fails.
      print('EXAMPLE::client exception - $e');
      CustomToast.showToastError('client exception - $e');
      await Clipboard.setData(ClipboardData(text: "client exception - $e"));
      client.disconnect();
      return 0;
    } on SocketException catch (e) {
      // Raised by the socket layer
      print('EXAMPLE::socket exception - $e');
      CustomToast.showToastError('socket exception - $e');
      await Clipboard.setData(ClipboardData(text: "socket exception - $e"));
      client.disconnect();
      return 0;
    }

    /// Check we are connected
    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      print('EXAMPLE::Mosquitto client connected');
    } else {
      /// Use status here rather than state if you also want the broker return code.
      print(
          'EXAMPLE::ERROR Mosquitto client connection failed - disconnecting, status is ${client.connectionStatus}');
      client.disconnect();
      return (0);
    }

    /// Ok, lets try a subscription
    print('EXAMPLE::Subscribing to the $topicC topic');
    // const topic = '#'; // Not a wildcard topic
    var topic = "qco/$topicC"; // Not a wildcard topic
    client.subscribe(topic, MqttQos.atLeastOnce);

    // Subscribe to additional topics
    var topic2 = "handheld/alert/$topic2C";
    client.subscribe(topic2, MqttQos.atLeastOnce);
    print('EXAMPLE::Subscribing to the $topic2 topic');

    client.updates!.listen((List<MqttReceivedMessage<MqttMessage?>>? c) {
      handleMqttUpdates(c, topicC, topic2C);
    });

    return 1;
  }

  static String _resolveMqttBroker() {
    final mqttBroker =
        FlavorConfig.instance.variables["mqttBroker"]?.toString().trim();
    if (mqttBroker != null && mqttBroker.isNotEmpty) {
      return mqttBroker;
    }

    final baseUrl =
        FlavorConfig.instance.variables["baseUrl"]?.toString().trim();
    if (baseUrl != null && baseUrl.isNotEmpty) {
      final uri = Uri.tryParse(baseUrl);
      if (uri != null && uri.host.isNotEmpty) {
        return uri.host;
      }
    }

    return 'techpack-iot.duckdns.org';
  }

  static void handleMqttUpdates(List<MqttReceivedMessage<MqttMessage?>>? c,
      String topicC, String topic2C) {
    final recMess = c![0].payload as MqttPublishMessage;
    final pt =
        MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
    String topic = c[0].topic;

    if (topic == "qco/$topicC") {
      final message = Map<String, String>.from(json.decode(pt));
      final bodymsg = message['body'];
      CustomToast.showToastSuccess('$bodymsg');
      Vibration.vibrate(pattern: [500, 1000, 500, 2000], intensities: [1, 255]);
      final player = AudioPlayer();
      const alarmAudioPath = "sounds/alarm_pendek.mp3";
      player.play(AssetSource(alarmAudioPath));

      FlutterLocalNotificationsPlugin().show(
        2,
        message['title'],
        message['body'],
        NotificationDetails(
          android: AndroidNotificationDetails(
            androidChannel.id,
            androidChannel.name,
            ongoing: true,
          ),
        ),
      );
    } else if (topic == "handheld/alert/$topic2C") {
      CustomToast.showToastSuccess(pt);
      Vibration.vibrate(pattern: [500, 1000, 500, 2000], intensities: [1, 255]);
      final player = AudioPlayer();
      const alarmAudioPath = "sounds/alarm_pendek.mp3";
      player.play(AssetSource(alarmAudioPath));

      FlutterLocalNotificationsPlugin().show(
        3,
        "eShopFloor",
        pt,
        NotificationDetails(
          android: AndroidNotificationDetails(
            androidChannel.id,
            androidChannel.name,
            ongoing: true,
          ),
        ),
      );
    }
    print(
        'EXAMPLE::Change notification:: topic is <$topic>, payload is <-- $pt -->');
  }

  /// The subscribed callback
  static void onSubscribed(String topic) {
    print('EXAMPLE::Subscription confirmed for topic $topic');
    CustomToast.showToastSuccess('Subscribed to topic : $topic');
  }

  /// The successful connect callback
  static void onConnected() {
    print(
        'EXAMPLE::OnConnected client callback - Client connection was successful');
    CustomToast.showToastSuccess('Connected to MQTT');
  }

  /// Pong callback
  static void pong() {
    print('EXAMPLE::Ping response client callback invoked');
  }
}
