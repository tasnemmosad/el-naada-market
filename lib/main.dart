

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:el_nada_market/core/di/set_up_locator.dart';
import 'package:el_nada_market/core/theme/app_theme.dart';

import 'package:el_nada_market/features/auth/presentation/screens/auth_gate.dart';

import 'package:el_nada_market/features/cart/manager/cart_cubit.dart';

import 'package:el_nada_market/features/products/presentation/manager/products_cubit.dart';

import 'package:el_nada_market/features/orders/presentation/manager/orders_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupServiceLocator();

  runApp(const ElNadaMarket());
}

class ElNadaMarket extends StatelessWidget {
  const ElNadaMarket({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Cart
        BlocProvider<CartCubit>.value(
          value: sl<CartCubit>(),
        ),

        // Products
        BlocProvider<ProductsCubit>(
          create: (_) => sl<ProductsCubit>()..getProducts(),
        ),

        // Customer Orders and Tracking
        BlocProvider<OrdersCubit>(
          create: (_) => sl<OrdersCubit>(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'خضروات وفواكه الندى',
        theme: AppTheme.lightTheme,
        home: const AuthGate(),
      ),
    );
  }
}
