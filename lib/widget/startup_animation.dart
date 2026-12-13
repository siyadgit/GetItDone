
import 'package:flutter/material.dart';

const cream = Color(0xFFF6E7CF);
const ink = Color(0xFF141414);
const yellow = Color(0xFFFBD92F);
const orange = Color(0xFFF47B2A);

class StartupAnimation extends StatefulWidget {
  const StartupAnimation({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<StartupAnimation> createState() =>
      _StartupAnimationState();
}

class _StartupAnimationState extends State<StartupAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<double> fade;
  late final Animation<double> scale;

  bool finished = false;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    fade = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
    );

    scale = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.elasticOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.forward();
      }
    });

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;

      setState(() {
        finished = true;
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (finished) {
      return widget.child;
    }

    return Scaffold(
      backgroundColor: cream,
      body: Center(
        child: Container(
          decoration: BoxDecoration(
            color: yellow,
            border: Border.all(
              color: ink,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: ink,
                offset: Offset(7, 7),
              ),
            ],
          ),
          padding: const EdgeInsets.all(30),
          child: FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: scale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_box,
                    size: 65,
                    color: ink,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'GET IT DONE',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'YOUR TASKS. YOUR FOCUS.',
                    style: TextStyle(
                      fontSize: 10,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: 180,
                    child: LinearProgressIndicator(
                      backgroundColor: cream,
                      color: orange,
                      minHeight: 7,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
