import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'core/theme/app_theme.dart';
import 'features/payment/presentation/bloc/payment_bloc.dart';
import 'injection/injection_container.dart' as di;
import 'routes/app_routes.dart';

void main() async {
  // Ensure that plugin services are initialized before running the app
  WidgetsFlutterBinding.ensureInitialized();

  // Load the environment variables from the .env file in assets
  await dotenv.load(fileName: '.env');

  // Initialize Stripe SDK Publishable Key
  final String stripePublishableKey = dotenv.get('STRIPE_PUBLISHABLE_KEY');
  Stripe.publishableKey = stripePublishableKey;
  
  // Optional but recommended: set merchant ID if you plan to support Apple Pay
  // Stripe.merchantIdentifier = 'merchant.your.identifier';
  
  await Stripe.instance.applySettings();

  // Initialize service locator dependency injection
  await di.initInjection();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PaymentBloc>(
          create: (context) => di.sl<PaymentBloc>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Stripe Payment Integration',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRoutes.router,
      ),
    );
  }
}
