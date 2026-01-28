import 'package:flutter/material.dart';
import 'package:agrimarket/views/constants/colors.dart';

class CustomAlertDialog extends StatefulWidget {
  final String title;
  final String content;
  final String firstButtonText;
  final String secondButtonText;
  final Color? titleColor;
  final double? titleSize;
  final Color? contentColor;
  final double? contentSize;
  final Color? backgroundColor;
  final double? width;
  final double? height;
  final Color? borderColor;
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;
  final VoidCallback? onFirstButtonPressed;
  final VoidCallback? onSecondButtonPressed;
  final bool autoPop; // إضافة متغير للتحكم في الإغلاق التلقائي

  final Color? firstButtonBackgroundColor;
  final Color? firstButtonTextColor;
  final Color? secondButtonBackgroundColor;
  final Color? secondButtonTextColor;
  final Color? firstButtonBorderColor;
  final Color? secondButtonBorderColor;

  CustomAlertDialog({
    required this.title,
    required this.content,
    required this.firstButtonText,
    required this.secondButtonText,
    this.titleColor,
    this.titleSize,
    this.contentColor,
    this.contentSize,
    this.backgroundColor,
    this.width,
    this.height,
    this.borderColor,
    this.icon,
    this.iconColor,
    this.iconSize,
    this.onFirstButtonPressed,
    this.onSecondButtonPressed,
    this.firstButtonBackgroundColor,
    this.firstButtonTextColor,
    this.secondButtonBackgroundColor,
    this.secondButtonTextColor,
    this.firstButtonBorderColor,
    this.secondButtonBorderColor,
    this.autoPop = true, // القيمة الافتراضية true
  });

  @override
  _CustomAlertDialogState createState() => _CustomAlertDialogState();
}

class _CustomAlertDialogState extends State<CustomAlertDialog>
    with SingleTickerProviderStateMixin {
  double _opacity = 0.0;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    Future.delayed(Duration(milliseconds: 100), () {
      setState(() {
        _opacity = 1.0;
      });
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _opacity,
      duration: Duration(milliseconds: 500),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          width: widget.width ?? 450,
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
            border: Border.all(
              color: widget.borderColor ?? Colors.transparent,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Icon(
                    widget.icon ?? Icons.info_outline,
                    color: widget.iconColor ?? TColors.primary,
                    size: widget.iconSize ?? 70,
                  ),
                ),
              ),
              SizedBox(height: 14),
              Text(
                widget.title,
                style: TextStyle(
                  color: widget.titleColor ?? Colors.black87,
                  fontSize: widget.titleSize ?? 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                widget.content,
                style: TextStyle(
                  color: widget.contentColor ?? Colors.black54,
                  fontSize: widget.contentSize ?? 18,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 44),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        if (widget.onSecondButtonPressed != null) {
                          widget.onSecondButtonPressed!();
                        }
                        if (widget.autoPop) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor:
                            widget.secondButtonTextColor ?? Colors.black,
                        backgroundColor: widget.secondButtonBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                          side: BorderSide(
                            color:
                                widget.secondButtonBorderColor ?? Colors.black,
                            width: 1.5,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Center(
                        child: Text(
                          widget.secondButtonText,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (widget.onFirstButtonPressed != null) {
                          widget.onFirstButtonPressed!();
                        }
                        if (widget.autoPop) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor:
                            widget.firstButtonTextColor ?? Colors.white,
                        backgroundColor: widget.firstButtonBackgroundColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(32),
                          side: BorderSide(
                            color:
                                widget.firstButtonBorderColor ??
                                Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Center(
                        child: Text(
                          widget.firstButtonText,
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
