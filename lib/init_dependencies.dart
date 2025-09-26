import 'package:blog_app/cors/common/cubit/app_user_cubit.dart';
import 'package:blog_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:blog_app/features/blogs/data/datasource/blog_remote_data_source.dart';
import 'package:blog_app/features/blogs/data/repository/blog_repository.dart';
import 'package:blog_app/features/blogs/domain/repository/blog_repository.dart';
import 'package:blog_app/features/blogs/domain/usecase/upload_blog.dart';
import 'package:blog_app/features/blogs/presentation/bloc/blog_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'cors/network/connection_checker.dart';
import 'cors/secrets/app_secrects.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repository/auth_repository_impl.dart';
import 'features/auth/domain/repository/auth_repository.dart';
import 'features/auth/domain/usecase/current_user.dart';
import 'features/auth/domain/usecase/user_login.dart';
import 'features/auth/domain/usecase/user_signup.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  _initAuth();
  _initBlog();
  final supabase = await Supabase.initialize(
    url: AppSecrets.supabaseUrl,
    anonKey: AppSecrets.supabaseAnonKey,
  );

  serviceLocator.registerLazySingleton(() => supabase.client);

  //core
  serviceLocator.registerLazySingleton<AppUserCubit>(() => AppUserCubit());

  // Register InternetConnection before ConnectionChecker
  serviceLocator.registerLazySingleton<InternetConnection>(
        () => InternetConnection(),
  );

  // Register ConnectionChecker
  serviceLocator.registerLazySingleton<ConnectionChecker>(
        () => ConnectionCheckerImpl(
      internetConnection: serviceLocator<InternetConnection>(),
    ),
  );

}

void _initAuth() {
  //Datasource
  serviceLocator.registerFactory<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(supabaseClient: serviceLocator()),
  );

  //Repository
  serviceLocator.registerFactory<AuthRepository>(
    () => AuthRepositoryImpl(serviceLocator(),remoteDataSource: serviceLocator())
  );

  //UseCases
  serviceLocator.registerFactory(
    () => UserSignUp(repository: serviceLocator()),
  );
  serviceLocator.registerFactory(
    () => UserLogin(authRepository: serviceLocator()),
  );
  serviceLocator.registerFactory(
    () => CurrentUser(authRepository: serviceLocator()),
  );

  //Bloc
  serviceLocator.registerLazySingleton(
    () => AuthBloc(
      userLogin: serviceLocator(),
      currentUser: serviceLocator(),
      appUserCubit: serviceLocator(),
      userSignup: serviceLocator(),
    ),
  );
}

void _initBlog() {
  //datasource
  serviceLocator
    ..registerFactory<BlogRemoteDataSource>(
      () => BlogRemoteDataSourceImpl(supabaseClient: serviceLocator()),
    )
    //repository
    ..registerFactory<BlogRepository>(
      () => BlogRepositoryImpl(blogRemoteDataSource: serviceLocator()),
    )
    //usecase
    ..registerFactory(() => UploadBlog(blogRepository: serviceLocator()))
    //bloc
    ..registerLazySingleton(() => BlogBloc(serviceLocator()));
}
