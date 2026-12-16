import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/shop_state.dart';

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

Future<void> showCourierTracking(BuildContext context, Uri order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    builder: (_) => _HandoffSheet(saved: order),
  );
}

class _HandoffSheet extends StatefulWidget {
  final Map<int, int> items;
  final double paidKzt;
  final String customer;
  final Uri? saved;

  const _HandoffSheet({
    this.items = const {},
    this.paidKzt = 0,
    this.customer = '',
    this.saved,
  });

  @override
  State<_HandoffSheet> createState() => _HandoffSheetState();
}

class _HandoffSheetState extends State<_HandoffSheet> {
  late final address = TextEditingController(
    text: widget.saved == null
        ? 'Zhandosov St 55, Almaty'
        : CourierLink.decode(widget.saved!)['a'] as String,
  );
  late final DateTime createdAt = DateTime.now();

  String? sentAddress;
  late final Stream<CourierStatus> status = CloudOrders.watch(
    CourierLink.decode(link)['id'] as int,
  );

  @override
  void initState() {
    super.initState();
    send();
  }

  void send() {
    if (widget.saved != null || sentAddress == address.text.trim()) return;
    sentAddress = address.text.trim();
    CloudOrders.send(link);
    context.read<ShopState>().saveLastOrder(link);
  }

  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  Uri get link =>
      widget.saved ??
      CourierLink.build(
        items: widget.items,
        paidKzt: widget.paidKzt,
        customer: widget.customer,
        address: address.text.trim(),
        now: createdAt,
      );

  @override
  Widget build(BuildContext context) {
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
            Text(
              widget.saved == null ? 'Send to courier' : 'Track my order',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Your order goes to MoodDrop couriers live.',
              style: TextStyle(color: context.palette.muted),
            ),
            const SizedBox(height: 12),
            if (!CloudOrders.enabled)
              const _LiveStatus(state: _Live.unavailable)
            else
              StreamBuilder<CourierStatus>(
                stream: status,
                builder: (context, snap) {
                  final s = snap.data;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LiveStatus(
                        state: s == null
                            ? _Live.sending
                            : s.pending
                            ? _Live.queued
                            : _Live.sent,
                      ),
                      const SizedBox(height: 12),
                      _CourierTracker(status: s ?? const CourierStatus()),
                    ],
                  );
                },
              ),
            const SizedBox(height: 12),
            TextField(
              controller: address,
              readOnly: widget.saved != null,
              onSubmitted: (_) => send(),
              decoration: const InputDecoration(
                hintText: 'Delivery address',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                send();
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
            'Your order #${status.courierNumber} is free',
            textAlign: TextAlign.center,
            style: TextStyle(color: done, fontWeight: FontWeight.w800),
          ),
        ],
      ],
    );
  }
}

enum _Live { sending, queued, sent, unavailable }

class _LiveStatus extends StatelessWidget {
  final _Live state;

  const _LiveStatus({required this.state});

  @override
  Widget build(BuildContext context) {
    final muted = context.palette.muted;
    final (icon, text, color) = switch (state) {
      _Live.sending => (null, 'Sending to couriers…', muted),
      _Live.queued => (
        Icons.cloud_upload_outlined,
        'No internet — the order is saved and will be sent automatically',
        Colors.orange.shade700,
      ),
      _Live.sent => (
        Icons.cloud_done_rounded,
        'Sent live — couriers see it in MoodDrop now',
        Colors.green.shade600,
      ),
      _Live.unavailable => (
        Icons.cloud_off_rounded,
        'Couriers can\'t be reached right now',
        muted,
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
