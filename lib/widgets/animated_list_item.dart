// lib/widgets/animated_list_item.dart
import 'dart:async';
import 'package:flutter/material.dart';

class AnimatedListItem extends StatefulWidget {
  final Widget child;
  final int index;

  const AnimatedListItem({Key? key, required this.child, required this.index})
    : super(key: key);

  @override
  _AnimatedListItemState createState() => _AnimatedListItemState();
}

class _AnimatedListItemState extends State<AnimatedListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    // Penundaan berdasarkan index agar animasi muncul berurutan
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    // Mulai animasi setelah jeda waktu
    Timer(Duration(milliseconds: widget.index * 100), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 0.3), // Mulai dari bawah
          end: Offset.zero, // Berakhir di posisi normal
        ).animate(_animation),
        child: widget.child,
      ),
    );
  }
}
