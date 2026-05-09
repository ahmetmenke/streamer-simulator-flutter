import 'dart:ui';

import 'package:flutter/material.dart';

class TasksPanel extends StatefulWidget {
  final List<Map<String, dynamic>> dailyTasks;
  final List<Map<String, dynamic>> sponsorTasks;
  final GlobalKey targetKey;
  final Function(int, String) onCollect;

  const TasksPanel({
    super.key,
    required this.dailyTasks,
    required this.sponsorTasks,
    required this.targetKey,
    required this.onCollect,
  });

  @override
  State<TasksPanel> createState() => _TasksPanelState();
}

class _TasksPanelState extends State<TasksPanel> with TickerProviderStateMixin {
  int activeTab = 0; // 0: Günlük, 1: Sponsor
  final Set<String> _collectingTaskIds = {};

  @override
  Widget build(BuildContext context) {
    bool hasUncollectedDaily = widget.dailyTasks.any(
      (t) => t['done'] && !t['collected'],
    );
    bool hasUncollectedSponsor = widget.sponsorTasks.any(
      (t) => t['done'] && !t['collected'],
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24, width: 1.5),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tab Başlıkları
              Row(
                children: [
                  _tabHeader("GÜNLÜK", 0, hasUncollectedDaily),
                  const SizedBox(width: 10),
                  _tabHeader("SPONSOR", 1, hasUncollectedSponsor),
                ],
              ),
              const Divider(color: Colors.white10, height: 20),

              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children:
                        (activeTab == 0
                                ? widget.dailyTasks
                                : widget.sponsorTasks)
                            .map((task) {
                              return _taskItem(task);
                            })
                            .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabHeader(String label, int index, bool showDot) {
    bool isActive = activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => activeTab = index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.orange : Colors.white54,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              letterSpacing: 1.0,
            ),
          ),
          if (showDot)
            Positioned(
              top: -2,
              right: -6,
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _taskItem(Map<String, dynamic> task) {
    bool isDone = task['done'] ?? false;
    bool isCollected = task['collected'] ?? false;
    final taskId = task['id'].toString();
    final isCollecting = _collectingTaskIds.contains(taskId);
    GlobalKey itemKey = GlobalKey();

    return GestureDetector(
      onTap: (isDone && !isCollected && !isCollecting)
          ? () {
              setState(() => _collectingTaskIds.add(taskId));
              _startFlightAnimation(itemKey, task['reward'], taskId);
            }
          : null,
      child: Container(
        key: itemKey,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDone && !isCollected
              ? Colors.orange.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDone && !isCollected
                ? Colors.orange.withValues(alpha: 0.4)
                : Colors.white10,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isCollected || isCollecting
                  ? Icons.check_circle
                  : (isDone
                        ? Icons.pending_rounded
                        : Icons.radio_button_unchecked),
              color: isCollected || isCollecting
                  ? Colors.greenAccent
                  : (isDone ? Colors.orange : Colors.white24),
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCollected ? Colors.white38 : Colors.white,
                      fontSize: 11,
                      decoration: isCollected
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (isDone && !isCollected && !isCollecting)
                    Text(
                      "ÖDÜLÜ AL: ${task['reward']}₺",
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (isCollecting)
                    const Text(
                      "ÖDÜL ALINIYOR...",
                      style: TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startFlightAnimation(GlobalKey itemKey, int reward, String taskId) {
    final RenderBox? itemBox =
        itemKey.currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? targetBox =
        widget.targetKey.currentContext?.findRenderObject() as RenderBox?;

    if (itemBox != null && targetBox != null) {
      final itemPos = itemBox.localToGlobal(Offset.zero);
      final targetPos = targetBox.localToGlobal(Offset.zero);

      _showFlyingCoin(itemPos, targetPos, reward, taskId);
    }
  }

  void _showFlyingCoin(Offset start, Offset end, int reward, String taskId) {
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _FlyingCoin(
        startPos: start,
        endPos: end,
        onComplete: () {
          entry.remove();
          widget.onCollect(reward, taskId);
          if (mounted) {
            setState(() => _collectingTaskIds.remove(taskId));
          }
        },
      ),
    );
    Overlay.of(context).insert(entry);
  }
}

class _FlyingCoin extends StatefulWidget {
  final Offset startPos;
  final Offset endPos;
  final VoidCallback onComplete;

  const _FlyingCoin({
    required this.startPos,
    required this.endPos,
    required this.onComplete,
  });

  @override
  State<_FlyingCoin> createState() => _FlyingCoinState();
}

class _FlyingCoinState extends State<_FlyingCoin>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = Tween<Offset>(begin: widget.startPos, end: widget.endPos)
        .animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeInOutExpo),
        );
    _controller.forward().then((_) => widget.onComplete());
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
      builder: (context, child) {
        return Positioned(
          left: _animation.value.dx,
          top: _animation.value.dy,
          child: const Icon(
            Icons.monetization_on,
            color: Colors.amber,
            size: 24,
          ),
        );
      },
    );
  }
}
