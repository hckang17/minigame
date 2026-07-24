import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:mygame/model/item_effect_activation.dart';
import 'package:mygame/presenter/widget/item_artwork.dart';

/// 아이템 이미지와 발동 문구만 그리는 표시 전용 위젯.
class ItemEffectNoticeCard extends StatelessWidget {
  const ItemEffectNoticeCard({
    required this.activation,
    this.compact = false,
    super.key,
  });

  final ItemEffectActivation activation;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = itemRarityColor(activation.item.rarity);
    final iconSize = compact ? 42.0 : 50.0;

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: compact ? 270 : 310),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xf2173044), Color(0xf20a1b29)],
          ),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: color.withValues(alpha: .8), width: 1.3),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .2),
              blurRadius: 12,
            ),
            const BoxShadow(color: Colors.black38, blurRadius: 8),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 5 : 7,
            compact ? 4 : 6,
            compact ? 10 : 13,
            compact ? 4 : 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ItemArtwork(item: activation.item, size: iconSize),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  activation.message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 11 : 13,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    shadows: const [
                      Shadow(color: Colors.black, blurRadius: 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 시작 화면과 결과 화면에서 여러 효과를 세로로 쌓아 보여준다.
class ItemEffectNoticeStack extends StatelessWidget {
  const ItemEffectNoticeStack({
    required this.activations,
    this.compact = true,
    this.spacing = 6,
    super.key,
  });

  final List<ItemEffectActivation> activations;
  final bool compact;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < activations.length; index++) ...[
          if (index > 0) SizedBox(height: spacing),
          ItemEffectNoticeCard(
            key: ValueKey(
              'item_effect_${activations[index].ownedItem.instanceId}_'
              '${activations[index].ability.id}',
            ),
            activation: activations[index],
            compact: compact,
          ),
        ],
      ],
    );
  }
}

/// 시작 안내처럼 정적인 효과 목록을 한 번 슬라이드 인한 뒤 페이드아웃한다.
class AnimatedItemEffectNoticeStack extends StatefulWidget {
  const AnimatedItemEffectNoticeStack({
    required this.activations,
    this.displayDuration = const Duration(seconds: 2),
    this.compact = true,
    super.key,
  });

  final List<ItemEffectActivation> activations;
  final Duration displayDuration;
  final bool compact;

  @override
  State<AnimatedItemEffectNoticeStack> createState() =>
      _AnimatedItemEffectNoticeStackState();
}

class _AnimatedItemEffectNoticeStackState
    extends State<AnimatedItemEffectNoticeStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _opacity;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.displayDuration,
    )..addStatusListener(_handleStatus);
    _configureAnimations();
    if (widget.activations.isNotEmpty) {
      _controller.forward();
    }
  }

  void _configureAnimations() {
    _slide = Tween<Offset>(
      begin: const Offset(1.25, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .22, curve: Curves.easeOutCubic),
      ),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 76),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 24,
      ),
    ]).animate(_controller);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _visible = false);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedItemEffectNoticeStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayDuration != widget.displayDuration) {
      _controller.duration = widget.displayDuration;
    }
    if (oldWidget.activations != widget.activations &&
        widget.activations.isNotEmpty) {
      setState(() => _visible = true);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible || widget.activations.isEmpty) {
      return const SizedBox.shrink();
    }
    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _opacity,
        child: ItemEffectNoticeStack(
          activations: widget.activations,
          compact: widget.compact,
        ),
      ),
    );
  }
}

/// 들어온 발동 이벤트를 유실하지 않고 한 건씩 2초 동안 순차 재생한다.
class ItemEffectNoticeQueue extends StatefulWidget {
  const ItemEffectNoticeQueue({
    required this.activations,
    this.displayDuration = const Duration(seconds: 2),
    super.key,
  });

  final Stream<ItemEffectActivation> activations;
  final Duration displayDuration;

  @override
  State<ItemEffectNoticeQueue> createState() => _ItemEffectNoticeQueueState();
}

class _ItemEffectNoticeQueueState extends State<ItemEffectNoticeQueue>
    with SingleTickerProviderStateMixin {
  final Queue<ItemEffectActivation> _pending = Queue();
  StreamSubscription<ItemEffectActivation>? _subscription;
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _opacity;
  ItemEffectActivation? _current;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.displayDuration,
    )..addStatusListener(_handleAnimationStatus);
    _configureAnimations();
    _subscribe();
  }

  void _configureAnimations() {
    _slide = Tween<Offset>(
      begin: const Offset(1.25, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .22, curve: Curves.easeOutCubic),
      ),
    );
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 76),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: 24,
      ),
    ]).animate(_controller);
  }

  void _subscribe() {
    _subscription = widget.activations.listen((activation) {
      _pending.add(activation);
      _playNext();
    });
  }

  void _playNext() {
    if (!mounted || _current != null || _pending.isEmpty) return;
    setState(() => _current = _pending.removeFirst());
    _controller.forward(from: 0);
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() => _current = null);
    _playNext();
  }

  @override
  void didUpdateWidget(covariant ItemEffectNoticeQueue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayDuration != widget.displayDuration) {
      _controller.duration = widget.displayDuration;
    }
    if (oldWidget.activations != widget.activations) {
      _subscription?.cancel();
      _subscribe();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller
      ..removeStatusListener(_handleAnimationStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return IgnorePointer(
      child: SizedBox(
        height: 68,
        child: current == null
            ? const SizedBox.shrink()
            : SlideTransition(
                position: _slide,
                child: FadeTransition(
                  opacity: _opacity,
                  child: ItemEffectNoticeCard(
                    key: ValueKey(
                      'active_item_effect_${current.ownedItem.instanceId}_'
                      '${current.ability.id}',
                    ),
                    activation: current,
                  ),
                ),
              ),
      ),
    );
  }
}
