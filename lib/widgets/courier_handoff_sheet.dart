import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/cloud_orders.dart';
import '../services/courier_link.dart';
import '../theme/app_theme.dart';

Future<void> showCourierHandoff(
  BuildContext context, {
  required Map<int, int> items,
  required double paidKzt,
  required String customer,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    builder: (_) =>
        _HandoffSheet(items: items, paidKzt: paidKzt, customer: customer),
  );
}

class _HandoffSheet extends StatefulWidget {
  final Map<int, int> items;
  final double paidKzt;
  final String customer;

  const _HandoffSheet({
    required this.items,
    required this.paidKzt,
    required this.customer,
  });

  @override
  State<_HandoffSheet> createState() => _HandoffSheetState();
}

class _HandoffSheetState extends State<_HandoffSheet> {
  final address = TextEditingController(text: 'Zhandosov St 55, Almaty');
  late final DateTime createdAt = DateTime.now();

  bool? live;
  String? sentAddress;
  late final Stream<CourierStatus> status = CloudOrders.watch(
    CourierLink.decode(link)['id'] as int,
  );

  @override
  void initState() {
    super.initState();
    sendLive();
  }

  Future<void> sendLive() async {
    if (!CloudOrders.enabled || sentAddress == address.text.trim()) return;
    sentAddress = address.text.trim();
    setState(() => live = null);
    final ok = await CloudOrders.send(link);
    if (mounted) setState(() => live = ok);
  }

  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  Uri get link => CourierLink.build(
    items: widget.items,
    paidKzt: widget.paidKzt,
    customer: widget.customer,
    address: address.text.trim(),
    now: createdAt,
  );

  Future<void> openMoodDrop() async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('MoodDrop is not installed here. Scan the QR code.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final offline = !CloudOrders.enabled || live == false;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Send to courier',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              offline
                  ? 'Scan with MoodDrop Courier to deliver this order.'
                  : 'Your order goes to MoodDrop couriers live.',
              style: TextStyle(color: context.palette.muted),
            ),
            const SizedBox(height: 12),
            _LiveStatus(live: offline ? false : live),
            if (live == true) ...[
              const SizedBox(height: 12),
              StreamBuilder<CourierStatus>(
                stream: status,
                builder: (context, snap) =>
                    _CourierTracker(status: snap.data ?? const CourierStatus()),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: address,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => sendLive(),
              decoration: const InputDecoration(
                hintText: 'Delivery address',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            if (offline) ...[
              const SizedBox(height: 16),
              Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.maxWidth.clamp(160.0, 260.0);
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: QrImageView(
                        data: link.toString(),
                        size: size,
                        backgroundColor: Colors.white,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: openMoodDrop,
                icon: const Icon(Icons.delivery_dining),
                label: const Text('Open MoodDrop'),
              ),
            ],
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                sendLive();
                Navigator.pop(context);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourierTracker extends StatelessWidget {
  final CourierStatus status;

  const _CourierTracker({required this.status});

  static const _icons = [
    Icons.cloud_done_rounded,
    Icons.assignment_turned_in_rounded,
    Icons.delivery_dining_rounded,
    Icons.check_circle_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final done = Colors.green.shade600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < CourierStatus.labels.length; i++)
              Expanded(
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        _icons[i],
                        key: ValueKey(i <= status.step),
                        color: i <= status.step ? done : context.palette.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CourierStatus.labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == status.step
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: i <= status.step ? done : context.palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (status.isFree) ...[
          const SizedBox(height: 8),
          Text(
            '🎉 Your order #${status.courierNumber} is free!',
            textAlign: TextAlign.center,
            style: TextStyle(color: done, fontWeight: FontWeight.w800),
          ),
        ],
      ],
    );
  }
}

class _LiveStatus extends StatelessWidget {
  final bool? live;

  const _LiveStatus({required this.live});

  @override
  Widget build(BuildContext context) {
    final (icon, text, color) = switch (live) {
      null => (null, 'Sending to couriers…', context.palette.muted),
      true => (
        Icons.cloud_done_rounded,
        'Sent live — couriers see it in MoodDrop now',
        Colors.green.shade600,
      ),
      false => (
        Icons.qr_code_2_rounded,
        'Offline — scan the QR code with MoodDrop',
        context.palette.muted,
      ),
    };
    return Row(
      children: [
        if (icon == null)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
