import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/centered_tab_bar.dart';

class HomeScreen extends StatefulWidget {
  static const id = 'HomeScreen';

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  int _selectedIndex = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness:
              _selectedIndex == 2 ? Brightness.dark : Brightness.light,
          statusBarColor: Colors.transparent,
          statusBarIconBrightness:
              _selectedIndex == 2 ? Brightness.light : Brightness.dark,
          systemNavigationBarIconBrightness:
              _selectedIndex == 2 ? Brightness.dark : Brightness.light,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
      ),
      extendBodyBehindAppBar: true,
      body: CenteredTabBar(
        defaultSelectedIndex: _selectedIndex,
        onSwitch: (index) {
          _selectedIndex = index;
          setState(() {});
        },
        children: [
          CenteredTabBarChild(
            title: 'add+',
            builder: (_) => const Center(child: Text('add+')),
          ),
          CenteredTabBarChild(
            title: 'inbox',
            builder: (_) => const Center(child: Text('inbox')),
          ),
          CenteredTabBarChild(
            title: 'yap',
            backgroundColor: Colors.blue,
            titleSelectedColor: Theme.of(context).tokens.staticWhite,
            titleUnselectedColor:
                Theme.of(context).tokens.staticWhite.withOpacity(0.5),
            builder: (_) => const Center(child: Text('yap')),
          ),
          CenteredTabBarChild(
            title: 'profile',
            builder: (_) => const Center(child: Text('profile+')),
          ),
          CenteredTabBarChild(
            title: 'settings',
            builder: (_) => const Center(child: Text('settings+')),
          ),
        ],
      ),
    );
  }
}
