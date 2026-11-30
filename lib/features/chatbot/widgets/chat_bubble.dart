import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'bubble_painter.dart';

class ChatBubble extends StatelessWidget {
  final Widget child;
  final bool isUser;

  static const double tailHeight = 28;

  const ChatBubble({super.key, required this.child, required this.isUser});

  factory ChatBubble.text(String text, {Key? key, required bool isUser}) {
    return ChatBubble(
      key: key,
      isUser: isUser,
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, height: 1.25, color: Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.82;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 110,
          maxWidth: maxWidth,
        ),
        child: CustomPaint(
          painter: BubblePainter(
            color: AppColors.bubble,
            isUser: isUser,
            tailHeight: tailHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16 + tailHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}