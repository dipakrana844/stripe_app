import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import '../core/network/api_client.dart';
import '../core/services/stripe_service.dart';
import '../features/payment/data/datasource/payment_remote_data_source.dart';
import '../features/payment/data/repositories/payment_repository_impl.dart';
import '../features/payment/domain/repositories/payment_repository.dart';
import '../features/payment/domain/usecases/create_payment_intent_usecase.dart';
import '../features/payment/domain/usecases/get_payment_history_usecase.dart';
import '../features/payment/domain/usecases/process_stripe_payment_usecase.dart';
import '../features/payment/presentation/bloc/payment_bloc.dart';
import '../features/payment/presentation/bloc/payment_history_bloc.dart';

final sl = GetIt.instance;

Future<void> initInjection() async {
  // --- External Dependencies ---
  final String apiBaseUrl = dotenv.get('API_URL', fallback: 'http://localhost:3000');
  
  sl.registerLazySingleton<Dio>(() => Dio(BaseOptions(baseUrl: apiBaseUrl)));
  
  // --- Core Services ---
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<Dio>()));
  sl.registerLazySingleton<StripeService>(() => StripeServiceImpl());

  // --- Data Sources ---
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(sl<ApiClient>()),
  );

  // --- Repositories ---
  sl.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(
      sl<PaymentRemoteDataSource>(),
      sl<StripeService>(),
    ),
  );

  // --- Use Cases ---
  sl.registerLazySingleton<CreatePaymentIntentUseCase>(
    () => CreatePaymentIntentUseCase(sl<PaymentRepository>()),
  );
  sl.registerLazySingleton<GetPaymentHistoryUseCase>(
    () => GetPaymentHistoryUseCase(sl<PaymentRepository>()),
  );
  sl.registerLazySingleton<ProcessStripePaymentUseCase>(
    () => ProcessStripePaymentUseCase(sl<PaymentRepository>()),
  );

  // --- Bloc ---
  sl.registerFactory<PaymentBloc>(
    () => PaymentBloc(
      createPaymentIntentUseCase: sl<CreatePaymentIntentUseCase>(),
      processStripePaymentUseCase: sl<ProcessStripePaymentUseCase>(),
    ),
  );
  sl.registerFactory<PaymentHistoryBloc>(
    () => PaymentHistoryBloc(
      getPaymentHistoryUseCase: sl<GetPaymentHistoryUseCase>(),
    ),
  );
}
