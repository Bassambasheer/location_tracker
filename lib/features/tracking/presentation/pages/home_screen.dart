
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../battery/presentation/bloc/battery_bloc.dart';
import '../bloc/tracking_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: colors.bg,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Location',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        'Tracker',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                  const _BatteryWidget(),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _StatusCard(),
                const SizedBox(height: 20),
                const _CoordinatesCard(),
                const SizedBox(height: 20),
                const _ControlButtons(),
                const SizedBox(height: 20),
                _HistoryButton(colors: colors),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BatteryWidget extends StatelessWidget {
  const _BatteryWidget();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<BatteryBloc, BatteryState>(
      builder: (context, state) {
        int percentage = 0;
        bool hasData = false;

        if (state is BatteryLoaded) {
          percentage = state.battery.percentage;
          hasData = true;
        }

        Color batteryColor = _batteryColor(percentage, colors);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasData ? batteryColor.withValues(alpha: 0.4) : colors.surface,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _BatteryIcon(percentage: percentage, color: batteryColor),
              const SizedBox(width: 6),
              Text(
                hasData ? '$percentage%' : '--',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: batteryColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _batteryColor(int p, AppColors colors) {
    if (p > 50) return colors.success;
    if (p > 20) return const Color(0xFFFFD600);
    return colors.error;
  }
}

class _BatteryIcon extends StatelessWidget {
  const _BatteryIcon({required this.percentage, required this.color});
  final int percentage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(22, 12),
      painter: _BatteryPainter(percentage: percentage, color: color),
    );
  }
}

class _BatteryPainter extends CustomPainter {
  const _BatteryPainter({required this.percentage, required this.color});
  final int percentage;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 1, size.width - 3, size.height - 2),
      const Radius.circular(2),
    );
    canvas.drawRRect(bodyRect, paint);

    final capPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(size.width - 2, size.height * 0.3, 2, size.height * 0.4),
      capPaint,
    );

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final fillWidth = ((size.width - 5) * (percentage / 100)).clamp(0.0, size.width - 5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 3, fillWidth, size.height - 6),
        const Radius.circular(1),
      ),
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BatteryPainter old) =>
      old.percentage != percentage || old.color != color;
}

class _StatusCard extends StatelessWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<TrackingBloc, TrackingState>(
      builder: (context, state) {
        final isTracking = state is TrackingInProgress;
        final color = isTracking ? colors.success : colors.error;
        final label = isTracking ? 'TRACKING ACTIVE' : 'TRACKING INACTIVE';
        final icon = isTracking ? Icons.gps_fixed : Icons.gps_off;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 20,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: isTracking
                    ? _PulsingDot(color: color)
                    : Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: color,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isTracking
                          ? 'Recording every 60 seconds'
                          : 'Press START to begin recording',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white54,
                          ),
                    ),
                  ],
                ),
              ),
              if (isTracking)
                _RecordingDot(color: color),
            ],
          ),
        );
      },
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.color});
  final Color color;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Opacity(
        opacity: _animation.value,
        child: Icon(Icons.gps_fixed, color: widget.color, size: 24),
      ),
    );
  }
}

class _RecordingDot extends StatefulWidget {
  const _RecordingDot({required this.color});
  final Color color;

  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.5 + 0.5 * _controller.value),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.6 * _controller.value),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _CoordinatesCard extends StatelessWidget {
  const _CoordinatesCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<TrackingBloc, TrackingState>(
      builder: (context, state) {
        final isTracking = state is TrackingInProgress;
        final location = isTracking ? state.currentLocation : null;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.surface, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LAST KNOWN POSITION',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white38,
                      letterSpacing: 1.5,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _CoordItem(
                      label: 'Latitude',
                      value: location != null
                          ? location.latitude.toStringAsFixed(6)
                          : '—',
                      icon: Icons.north,
                      color: colors.primary,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 48,
                    color: colors.surface,
                  ),
                  Expanded(
                    child: _CoordItem(
                      label: 'Longitude',
                      value: location != null
                          ? location.longitude.toStringAsFixed(6)
                          : '—',
                      icon: Icons.east,
                      color: colors.secondary,
                    ),
                  ),
                ],
              ),
              if (location != null) ...[
                const SizedBox(height: 12),
                Divider(color: colors.surface, height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _InfoChip(
                      label: 'Accuracy',
                      value: '±${location.accuracy.toStringAsFixed(1)}m',
                      color: colors.primary,
                    ),
                    _InfoChip(
                      label: 'Updated',
                      value: DateFormat('HH:mm:ss').format(location.timestamp),
                      color: colors.secondary,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CoordItem extends StatelessWidget {
  const _CoordItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white38,
                      letterSpacing: 1,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white38,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ControlButtons extends StatelessWidget {
  const _ControlButtons();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return BlocBuilder<TrackingBloc, TrackingState>(
      builder: (context, state) {
        final isTracking = state is TrackingInProgress;

        return Row(
          children: [
            Expanded(
              child: _ActionButton(
                id: 'start_tracking_button',
                label: 'START',
                icon: Icons.play_arrow_rounded,
                color: colors.success,
                enabled: !isTracking,
                onPressed: () =>
                    context.read<TrackingBloc>().add(StartTracking()),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ActionButton(
                id: 'stop_tracking_button',
                label: 'STOP',
                icon: Icons.stop_rounded,
                color: colors.error,
                enabled: isTracking,
                onPressed: () =>
                    context.read<TrackingBloc>().add(StopTracking()),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onPressed,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1.0 : 0.35,
      child: SizedBox(
        height: 60,
        child: ElevatedButton(
          key: ValueKey(id),
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: enabled ? color.withValues(alpha: 0.2) : Colors.white10,
            foregroundColor: color,
            disabledForegroundColor: color.withValues(alpha: 0.4),
            disabledBackgroundColor: Colors.white10,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: enabled ? color.withValues(alpha: 0.5) : Colors.white12,
                width: 1.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: enabled ? color : color.withValues(alpha: 0.4),
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryButton extends StatelessWidget {
  const _HistoryButton({required this.colors});
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        key: const ValueKey('history_button'),
        onPressed: () => context.push(AppRouter.historyPath),
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary.withValues(alpha: 0.4), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_rounded, size: 20, color: colors.primary),
            const SizedBox(width: 10),
            Text(
              'VIEW HISTORY',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    letterSpacing: 2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
