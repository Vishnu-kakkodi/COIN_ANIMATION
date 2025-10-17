// home_screen.dart
import 'package:discount/custom-app_bar.dart';
import 'package:flutter/material.dart';
import 'coin_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _buttonKey = GlobalKey();
  int _balance = 250;

  void _onButtonPressed() {
    print('Button pressed!');
    
    // Add a small delay to ensure the widget tree is stable
    Future.delayed(const Duration(milliseconds: 50), () {
      if (!mounted) return;
      
      // Get the wallet key from the app bar
      final appBarState = context.findAncestorStateOfType<CustomAppBarState>();
      final walletKey = appBarState?.walletKey;

      print('App bar state found: ${appBarState != null}');
      print('Wallet key found: ${walletKey != null}');

      if (walletKey != null && appBarState != null) {
        // Start coin animation
        CoinAnimationHelper.startCoinAnimation(
          context: context,
          buttonKey: _buttonKey,
          walletKey: walletKey,
          coinCount: 8,
          onComplete: () {
            print('Animation completed!');
            if (!mounted) return;
            
            // Update balance after animation completes
            setState(() {
              _balance += 50; // Add some coins to balance
            });
            
            // Update the app bar balance
            appBarState.updateBalance(_balance);
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Coins collected! 💰'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        );
      } else {
        // Enhanced fallback: show animation with better position calculation
        print('Using enhanced fallback animation');
        _showEnhancedFallbackAnimation();
      }
    });
  }

  void _showEnhancedFallbackAnimation() {
    // Get screen dimensions and calculate more accurate positions
    final screenSize = MediaQuery.of(context).size;
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final appBarHeight = kToolbarHeight;
    
    // Get button position
    final RenderBox? buttonBox = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    final buttonPosition = buttonBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final buttonSize = buttonBox?.size ?? Size.zero;
    
    final startPosition = Offset(
      buttonPosition.dx + buttonSize.width / 2,
      buttonPosition.dy + buttonSize.height / 2,
    );
    
    // Calculate precise AppBar wallet position
    // AppBar layout: [Location Icon] [Title (centered)] [Wallet Balance] [Notification Icon]
    // Wallet is typically positioned at: screen width - notification icon width - wallet width/2
    final endPosition = Offset(
      screenSize.width - 80, // More accurate wallet position
      statusBarHeight + appBarHeight / 2, // Center of AppBar
    );
    
    print('Fallback positions - Start: $startPosition, End: $endPosition');
    
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) => CoinAnimationOverlay(
        startPosition: startPosition,
        endPosition: endPosition,
        coinCount: 8,
        onAnimationComplete: () {
          if (!mounted) return;
          
          setState(() {
            _balance += 50;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Coins collected! 💰'),
              duration: Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Home Page',
        balance: _balance,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Tap the button to collect coins!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              key: _buttonKey,
              onPressed: _onButtonPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 148, 229, 78),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 5,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.monetization_on, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Collect Coins',
                    style: TextStyle(
                      fontSize: 16,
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
}