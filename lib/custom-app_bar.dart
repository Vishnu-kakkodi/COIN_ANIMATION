// custom_app_bar.dart
import 'package:flutter/material.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final int balance;

  const CustomAppBar({
    super.key, 
    required this.title,
    this.balance = 250,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<CustomAppBar> createState() => CustomAppBarState();
}

class CustomAppBarState extends State<CustomAppBar>
    with SingleTickerProviderStateMixin {
  final GlobalKey walletKey = GlobalKey();
  late int _currentBalance;
  late AnimationController _balanceAnimationController;
  late Animation<double> _balanceAnimation;

  @override
  void initState() {
    super.initState();
    _currentBalance = widget.balance;
    
    // Animation controller for balance update effect
    _balanceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _balanceAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _balanceAnimationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _balanceAnimationController.dispose();
    super.dispose();
  }

  void updateBalance(int newBalance) {
    setState(() {
      _currentBalance = newBalance;
    });
    
    // Animate the balance text
    _balanceAnimationController.forward().then((_) {
      _balanceAnimationController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color.fromARGB(255, 148, 229, 78),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.3),
      leading: IconButton(
        icon: const Icon(Icons.location_on, color: Colors.black),
        onPressed: () {
          // Handle location icon tap
        },
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      centerTitle: true,
      actions: [
        Row(
          children: [
            // Wallet Balance with animation
            Container(
              key: walletKey,
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: Colors.black,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  AnimatedBuilder(
                    animation: _balanceAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _balanceAnimation.value,
                        child: Text(
                          '₹$_currentBalance',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            shadows: _balanceAnimationController.isAnimating
                                ? [
                                    Shadow(
                                      color: Colors.white.withOpacity(0.8),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Notification Icon
            IconButton(
              icon: const Icon(Icons.notifications, color: Colors.black),
              onPressed: () {
                // Handle notification tap
              },
            ),
          ],
        ),
      ],
    );
  }
}