import 'package:dio/dio.dart';
import 'package:el_nada_market/features/employee/presentation/manager/employee_cubit.dart';
import 'package:el_nada_market/features/employee/presentation/screens/employee_orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:el_nada_market/core/di/set_up_locator.dart';
import 'package:el_nada_market/features/auth/domain/entities/auth_user.dart';
import 'package:el_nada_market/features/auth/presentation/manager/password_auth_state.dart';
import 'package:el_nada_market/features/cart/manager/cart_cubit.dart';
import 'package:el_nada_market/features/home/presentation/screens/home_screen.dart';
import 'package:el_nada_market/features/products/presentation/screens/fruits_screen.dart';
import 'package:el_nada_market/features/products/presentation/screens/vegetables_screen.dart';
import 'package:el_nada_market/features/profile/presentation/manager/profile_cubit.dart';
import 'package:el_nada_market/features/profile/presentation/profile_screen.dart';
import 'package:el_nada_market/features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../manager/password_auth_cubit.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final PasswordAuthCubit _authCubit;

  bool _showRegister = false;
  bool _isChecking = true;
  bool _isAuthenticated = false;

  AuthUser? _currentUser;

  @override
  void initState() {
    super.initState();

    _authCubit = sl<PasswordAuthCubit>();

    _checkAuthentication();
  }

  // GET CURRENT USER FROM BACKEND

  Future<AuthUser> _fetchCurrentUser() async {
    final storage = sl<FlutterSecureStorage>();
    final dio = sl<Dio>();

    final token = await storage.read(key: 'auth_token');

    if (token == null || token.isEmpty) {
      throw const FormatException('Authentication token is missing');
    }

    final response = await dio.get<Map<String, dynamic>>(
      '/auth/me',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final data = response.data;
    final userData = data?['user'];

    if (userData is! Map<String, dynamic>) {
      throw const FormatException('User data is missing');
    }

    final id = userData['id'];
    final phone = userData['phone'];
    final nickname = userData['nickname'];
    final type = userData['type'];

    if (id is! int || phone is! String || type is! String) {
      throw const FormatException('Invalid user data');
    }

    return AuthUser(
      id: id,
      phone: phone,
      nickname: nickname is String ? nickname : '',
      type: type,
    );
  }

  // LOAD CUSTOMER BASKET ONLY

  Future<void> _loadCustomerBasket(AuthUser user) async {
    if (user.type.toLowerCase() != 'customer') {
      return;
    }

    try {
      await sl<CartCubit>().loadBasket();
    } catch (error) {
      debugPrint('Loading basket error: $error');
    }
  }

  // CHECK SAVED AUTHENTICATION SESSION

  Future<void> _checkAuthentication() async {
    final storage = sl<FlutterSecureStorage>();

    try {
      final token = await storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        if (!mounted) return;

        setState(() {
          _currentUser = null;
          _isAuthenticated = false;
          _isChecking = false;
        });

        return;
      }

      final user = await _fetchCurrentUser();

      await _loadCustomerBasket(user);

      if (!mounted) return;

      setState(() {
        _currentUser = user;
        _isAuthenticated = true;
        _isChecking = false;
      });
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401 || statusCode == 403) {
        await storage.delete(key: 'auth_token');
      }

      if (!mounted) return;

      setState(() {
        _currentUser = null;
        _isAuthenticated = false;
        _isChecking = false;
      });
    } catch (error) {
      debugPrint('Authentication check error: $error');

      if (!mounted) return;

      setState(() {
        _currentUser = null;
        _isAuthenticated = false;
        _isChecking = false;
      });
    }
  }

  // AFTER SUCCESSFUL LOGIN OR REGISTER

  void _onAuthenticated() async {
    if (!mounted) return;

    try {
      final user = await _fetchCurrentUser();

      if (!mounted) return;

      sl<CartCubit>().clearCart();

      await _loadCustomerBasket(user);

      if (!mounted) return;

      setState(() {
        _currentUser = user;
        _isAuthenticated = true;
      });
    } catch (error) {
      debugPrint('Loading user data error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحميل بيانات المستخدم. يرجى المحاولة مرة أخرى.'),
        ),
      );
    }
  }

  // OPEN REGISTER

  void _openRegister() {
    setState(() {
      _showRegister = true;
    });
  }

  // OPEN LOGIN

  void _openLogin() {
    setState(() {
      _showRegister = false;
    });
  }

  // LOGOUT

  Future<void> _onLogout() async {
    await _authCubit.logout();

    if (!mounted) return;

    if (_authCubit.state is PasswordAuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((_authCubit.state as PasswordAuthError).message),
        ),
      );

      return;
    }

    sl<CartCubit>().clearCart();

    setState(() {
      _currentUser = null;
      _isAuthenticated = false;
      _showRegister = false;
    });
  }

  // DISPOSE

  @override
  void dispose() {
    _authCubit.close();
    super.dispose();
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    // CHECKING AUTHENTICATION

    if (_isChecking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // AUTHENTICATED USERS

    if (_isAuthenticated && _currentUser != null) {
      switch (_currentUser!.type.trim().toLowerCase()) {
        // ADMIN

        case 'admin':
          return AdminDashboardScreen(user: _currentUser!, onLogout: _onLogout);

        // CUSTOMER

        case 'customer':
          return HomeScreen(
            user: _currentUser!,
            onLogout: _onLogout,

            onFruits: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FruitsScreen()),
              );
            },

            onVegetables: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VegetablesScreen()),
              );
            },

            onProfile: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => sl<ProfileCubit>()..getProfile(),
                    child: ProfileScreen(user: _currentUser!),
                  ),
                ),
              );
            },
          );

        // EMPLOYEE

        case 'employee':
          return BlocProvider<EmployeeCubit>(
            create: (_) => sl<EmployeeCubit>(),
            child: EmployeeOrdersScreen(
              user: _currentUser!,
              onLogout: _onLogout,
            ),
          );
        // UNKNOWN USER TYPE
        default:
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'نوع الحساب غير معروف',
                    style: TextStyle(fontSize: 18),
                  ),

                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: _onLogout,
                    child: const Text('تسجيل الخروج'),
                  ),
                ],
              ),
            ),
          );
      }
    }

    // LOGIN / REGISTER

    return BlocProvider<PasswordAuthCubit>.value(
      value: _authCubit,
      child: _showRegister
          ? RegisterScreen(
              onLogin: _openLogin,
              onAuthenticated: _onAuthenticated,
            )
          : LoginScreen(
              onCreateAccount: _openRegister,
              onAuthenticated: _onAuthenticated,
            ),
    );
  }
}
