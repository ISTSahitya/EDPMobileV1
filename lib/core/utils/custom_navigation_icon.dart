import 'dart:developer';

import 'package:flutter/material.dart';

class NavigationIconWidget extends StatefulWidget {
  final Widget icon;
  final bool? isShadowWidget;
  final void Function()? onTap;
  final double? height;
  final double? width;
  const NavigationIconWidget({
    super.key,
    required this.icon,
    this.isShadowWidget = false,
    this.onTap,
    this.height,
    this.width,
  });

  @override
  State<NavigationIconWidget> createState() => _NavigationIconWidgetState();
}

class _NavigationIconWidgetState extends State<NavigationIconWidget> {
  bool _isTappedOnce = false;

  void handleTap() {
    log('tapped once');
    if (_isTappedOnce) {
      return;
    } else {
      setState(() {
        _isTappedOnce = true;
      });

      // Call the onTap callback if it exists
      widget.onTap?.call();

      // Optionally, you can reset the state after a delay
      // Future.delayed(const Duration(milliseconds: 500), () {
      //   // setState(() {
      //   _isTappedOnce = false; // Re-enable taps after 1 second
      //   // });
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return GestureDetector(
      // onTap: (!_isTappedOnce) ? _handleTap : () {},
      onTap: widget.onTap,
      onTapCancel: () {},
      onDoubleTap: () {},
      onDoubleTapCancel: () {},
      child: Container(
        height: widget.height ?? size.width * 0.1,
        width: widget.width ?? size.width * 0.1,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).scaffoldBackgroundColor,
            border: Border.all(
                color: Theme.of(context).disabledColor.withOpacity(0.4),
                width: 0.5),
            boxShadow: widget.isShadowWidget!
                ? [
                    BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.1),
                        spreadRadius: 3,
                        blurRadius: 3)
                  ]
                : null),
        child: Center(child: widget.icon),
      ),
    );
  }
}
