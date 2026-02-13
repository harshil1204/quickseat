import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:get_it/get_it.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/get_dashboard_stats.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/reservation/data/datasources/reservation_remote_datasource.dart';
import '../../features/reservation/data/repositories/reservation_repository_impl.dart';
import '../../features/reservation/domain/repositories/reservation_repository.dart';
import '../../features/reservation/domain/usecases/cancel_reservation.dart';
import '../../features/reservation/domain/usecases/check_availability.dart';
import '../../features/reservation/domain/usecases/create_reservation.dart';
import '../../features/reservation/domain/usecases/get_all_reservations.dart';
import '../../features/reservation/domain/usecases/get_waitlist_reservations.dart';
import '../../features/reservation/domain/usecases/move_waitlist_to_confirmed.dart';
import '../../features/reservation/domain/usecases/update_reservation.dart';
import '../../features/reservation/presentation/bloc/reservation_bloc.dart';
import '../../features/tables/data/datasources/table_remote_datasource.dart';
import '../../features/tables/data/repositories/table_repository_impl.dart';
import '../../features/tables/domain/repositories/table_repository.dart';
import '../../features/tables/domain/usecases/create_table.dart';
import '../../features/tables/domain/usecases/delete_table.dart';
import '../../features/tables/domain/usecases/get_all_tables.dart';
import '../../features/tables/domain/usecases/get_available_tables.dart';
import '../../features/tables/domain/usecases/update_table.dart';
import '../../features/tables/presentation/bloc/table_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // BLoCs
  sl.registerFactory(
    () => ReservationBloc(
      getAllReservations: sl(),
      createReservation: sl(),
      cancelReservation: sl(),
      updateReservation: sl(),
      checkAvailability: sl(),
      getWaitlistReservations: sl(),
      moveWaitlistToConfirmed: sl(),
      tableDataSource: sl(),
    ),
  );

  sl.registerFactory(
    () => DashboardBloc(
      getDashboardStats: sl(),
      reservationDataSource: sl(),
      tableDataSource: sl(),
    ),
  );

  sl.registerFactory(
    () => AuthBloc(
      signIn: sl(),
      signOut: sl(),
      getCurrentUser: sl(),
    ),
  );

  sl.registerFactory(
    () => TableBloc(
      getAllTables: sl(),
      createTable: sl(),
      updateTable: sl(),
      deleteTable: sl(),
      getAvailableTables: sl(),
    ),
  );

  // Use cases - Reservation
  sl.registerLazySingleton(() => GetAllReservations(sl()));
  sl.registerLazySingleton(() => CreateReservation(sl()));
  sl.registerLazySingleton(() => CancelReservation(sl()));
  sl.registerLazySingleton(() => UpdateReservation(sl()));
  sl.registerLazySingleton(() => CheckAvailability(sl()));
  sl.registerLazySingleton(() => GetWaitlistReservations(sl()));
  sl.registerLazySingleton(() => MoveWaitlistToConfirmed(sl()));

  // Use cases - Dashboard
  sl.registerLazySingleton(() => GetDashboardStats(sl()));

  // Use cases - Auth
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));

  // Use cases - Table
  sl.registerLazySingleton(() => GetAllTables(sl()));
  sl.registerLazySingleton(() => CreateTable(sl()));
  sl.registerLazySingleton(() => UpdateTable(sl()));
  sl.registerLazySingleton(() => DeleteTable(sl()));
  sl.registerLazySingleton(() => GetAvailableTables(sl()));

  // Repositories
  sl.registerLazySingleton<ReservationRepository>(
    () => ReservationRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl(), sl()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<TableRepository>(
    () => TableRepositoryImpl(sl()),
  );

  // Data sources
  sl.registerLazySingleton<ReservationRemoteDataSource>(
    () => ReservationRemoteDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl(), sl()),
  );

  sl.registerLazySingleton<TableRemoteDataSource>(
    () => TableRemoteDataSourceImpl(sl()),
  );

  // External
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => firebase_auth.FirebaseAuth.instance);
}
