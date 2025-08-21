import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_headset_detector/flutter_headset_detector.dart';

enum AudioRouteType {
	unknown,
	wiredHeadphones,
	bluetoothHeadset,
	builtInSpeaker,
}

class HeadphoneChecker {
	final HeadsetDetector _detector = HeadsetDetector();
	final ValueNotifier<bool> isConnected = ValueNotifier<bool>(false);
	final ValueNotifier<AudioRouteType> routeType =
		ValueNotifier<AudioRouteType>(AudioRouteType.unknown);

	Future<void> initialize() async {
		// On web, the plugin is not supported. Avoid calling platform channel APIs.
		if (kIsWeb) {
			isConnected.value = false;
			routeType.value = AudioRouteType.unknown;
			return;
		}
		try {
			final current = await _detector.getCurrentState;
			_isConnectedFromState(current);
			_detector.setListener(_onEvent);
		} catch (e) {
			debugPrint('HeadphoneChecker init error: $e');
		}
	}

	void dispose() {
		_detector.removeListener();
		isConnected.dispose();
		routeType.dispose();
	}

	void _onEvent(HeadsetChangedEvent event) {
		switch (event) {
			case HeadsetChangedEvent.WIRED_CONNECTED:
				isConnected.value = true;
				routeType.value = AudioRouteType.wiredHeadphones;
				break;
			case HeadsetChangedEvent.WIRED_DISCONNECTED:
				isConnected.value = false;
				routeType.value = AudioRouteType.builtInSpeaker;
				break;
			case HeadsetChangedEvent.WIRELESS_CONNECTED:
				isConnected.value = true;
				routeType.value = AudioRouteType.bluetoothHeadset;
				break;
			case HeadsetChangedEvent.WIRELESS_DISCONNECTED:
				isConnected.value = false;
				routeType.value = AudioRouteType.builtInSpeaker;
				break;
		}
	}

	void _isConnectedFromState(Map<HeadsetType, HeadsetState> state) {
		final wired = state[HeadsetType.WIRED] == HeadsetState.CONNECTED;
		final wireless = state[HeadsetType.WIRELESS] == HeadsetState.CONNECTED;
		if (wired) {
			isConnected.value = true;
			routeType.value = AudioRouteType.wiredHeadphones;
		} else if (wireless) {
			isConnected.value = true;
			routeType.value = AudioRouteType.bluetoothHeadset;
		} else {
			isConnected.value = false;
			routeType.value = AudioRouteType.builtInSpeaker;
		}
	}

	static Future<bool> ensureHeadphonesConnected(BuildContext context) async {
		final checker = HeadphoneChecker();
		await checker.initialize();

		final result = await showDialog<bool>(
			context: context,
			barrierDismissible: false,
			builder: (ctx) {
				return _HeadphoneDialog(checker: checker);
			},
		);

		checker.dispose();
		return result ?? false;
	}
}

class _HeadphoneDialog extends StatefulWidget {
	const _HeadphoneDialog({required this.checker});
	final HeadphoneChecker checker;

	@override
	State<_HeadphoneDialog> createState() => _HeadphoneDialogState();
}

class _HeadphoneDialogState extends State<_HeadphoneDialog> {
	@override
	Widget build(BuildContext context) {
		return ValueListenableBuilder<bool>(
			valueListenable: widget.checker.isConnected,
			builder: (context, connected, _) {
				return AlertDialog(
					title: Text(
						connected
							? 'Headphones Connected'
							: 'No Headphones Detected',
					),
					content: Column(
						mainAxisSize: MainAxisSize.min,
						crossAxisAlignment: CrossAxisAlignment.start,
						children: [
							ValueListenableBuilder<AudioRouteType>(
								valueListenable: widget.checker.routeType,
								builder: (context, route, __) {
									final typeLabel = switch (route) {
										AudioRouteType.wiredHeadphones => 'Wired Headphones',
										AudioRouteType.bluetoothHeadset => 'Bluetooth Headset',
										AudioRouteType.builtInSpeaker => 'Built-in Speaker',
										_ => 'Unknown',
									};
									return Text('Device: $typeLabel');
								},
							),
							const SizedBox(height: 8),
							Text(
								connected
									? 'Proceed to Game Test'
									: 'Please connect headphones to continue',
							),
						],
					),
					actions: [
						TextButton(
							onPressed: () async {
								// Force refresh by re-reading current state where supported
								if (!kIsWeb) {
									try {
										final current = await widget.checker._detector.getCurrentState;
										widget.checker._isConnectedFromState(current);
									} catch (_) {}
								}
							},
							child: const Text('Retry'),
						),
						TextButton(
							onPressed: (connected || kIsWeb)
									? () => Navigator.of(context).pop(true)
									: null,
							child: Text(kIsWeb ? 'Continue (Web)' : 'Continue'),
						),
					],
				);
			},
		);
	}
}


