import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../calls/presentation/providers/call_provider.dart';
import '../../../calls/domain/models/call_state.dart';
import '../../../../core/constants/app_colors.dart';
import 'home_screen.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../memories/presentation/screens/memories_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.currentIndex});
  final int currentIndex;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    // Listen for incoming calls globally
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual(incomingCallProvider, (_, next) {
        final invite = next.value;
        if (invite == null) return;
        context.push('/call/incoming', extra: invite);
      });
    });
  }

  static const _screens = [HomeScreen(), ChatScreen(), MemoriesScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: _screens[widget.currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: widget.currentIndex,
        onTap: (i) {
          switch (i) {
            case 0: context.go('/home');
            case 1: context.go('/chat');
            case 2: context.go('/memories');
            case 3: context.go('/profile');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.auto_awesome_rounded), label: 'Memories'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
