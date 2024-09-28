import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/default_screens/view/empty_state_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/widgets/custom_loader.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  static const id = 'MaintenanceScreen';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF2F1EF3),
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarDividerColor: Colors.transparent,
        ),
      ),
      extendBodyBehindAppBar: true,
      body: CustomRefreshIndicator(
        onRefresh: () async {
          BaseRepository.cancelAllCalls();
          Navigator.pushNamed(context, SplashScreen.id);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: const EmptyStateScreen(
              title: 'currently under maintenance',
              subtitle: 'other YAPstars will start yapping shortly',
              type: 'maintenance',
              refPageId: MaintenanceScreen.id,
            ),
          ),
        ),
        builder: (
          BuildContext context,
          Widget child,
          IndicatorController controller,
        ) {
          return Stack(
            alignment: Alignment.topCenter,
            children: <Widget>[
              if (!controller.isIdle)
                Positioned(
                  top: 100.0 * controller.value,
                  child: SizedBox(
                      height: 30.h, width: 30.w, child: CustomLoader()),
                ),
              Transform.translate(
                offset: Offset(0, 100.0 * controller.value),
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }
}
