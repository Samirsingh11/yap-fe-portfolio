import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/widgets/bottom_sheet/bloc/bottom_sheet_bloc.dart';

class AppBlocProvider extends StatefulWidget {
  final Widget child;

  const AppBlocProvider({Key? key, required this.child}) : super(key: key);

  @override
  AppBlocProviderState createState() => AppBlocProviderState();

  static AppBlocProviderState? of(BuildContext context) {
    return context.findAncestorStateOfType<AppBlocProviderState>();
  }

  static void reinitGlobally() {
    _instance?.reinitBlocs();
  }

  static AppBlocProviderState? _instance;
}

class AppBlocProviderState extends State<AppBlocProvider> {
  Key _providerKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    AppBlocProvider._instance = this;
  }

  @override
  void dispose() {
    if (AppBlocProvider._instance == this) {
      AppBlocProvider._instance = null;
    }
    super.dispose();
  }

  void reinitBlocs() {
    setState(() {
      _providerKey = UniqueKey();
    });
  }

  List<BlocProvider> _createBlocProviders() {
    final inventoryBloc = BlocCache.getBloc<InventoryBloc>();
    PurchaseService.instance.setPurchaseBloc(inventoryBloc);
    return [
      BlocProvider<OnboardingBloc>(
          create: (_) => BlocCache.getBloc<OnboardingBloc>()),
      BlocProvider<HomeScreenBloc>(
          create: (_) => BlocCache.getBloc<HomeScreenBloc>()),
      BlocProvider<RedDotInboxBloc>(
          create: (_) => BlocCache.getBloc<RedDotInboxBloc>()),
      BlocProvider<OtherUserMapBloc>(
          create: (_) => BlocCache.getBloc<OtherUserMapBloc>()),
      BlocProvider<InventoryBloc>(create: (_) => inventoryBloc),
      BlocProvider<DataEventsBloc>(
          create: (_) => BlocCache.getBloc<DataEventsBloc>()),
      BlocProvider<AuthBloc>(create: (_) => BlocCache.getBloc<AuthBloc>()),
      BlocProvider<UsersBloc>(create: (_) => BlocCache.getBloc<UsersBloc>()),
      BlocProvider<ProductDetailsBloc>(
          create: (_) => BlocCache.getBloc<ProductDetailsBloc>()),
      BlocProvider<RelationsBloc>(
          create: (_) => BlocCache.getBloc<RelationsBloc>()),
      BlocProvider<InviteBloc>(create: (_) => BlocCache.getBloc<InviteBloc>()),
      BlocProvider<AllDripsBloc>(
          create: (_) => BlocCache.getBloc<AllDripsBloc>()),
      BlocProvider<BottomSheetBloc>(
          create: (_) => BlocCache.getBloc<BottomSheetBloc>()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _providerKey,
      child: MultiBlocProvider(
        providers: _createBlocProviders(),
        child: widget.child,
      ),
    );
  }
}
