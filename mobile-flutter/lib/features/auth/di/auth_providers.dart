import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/core/storage/storage_providers.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:beninconnect/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:beninconnect/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:beninconnect/features/auth/domain/repositories/auth_repository.dart';
import 'package:beninconnect/features/auth/domain/usecases/clear_session.dart';
import 'package:beninconnect/features/auth/domain/usecases/login.dart';
import 'package:beninconnect/features/auth/domain/usecases/register.dart';
import 'package:beninconnect/features/auth/domain/usecases/request_password_reset.dart';
import 'package:beninconnect/features/auth/domain/usecases/resend_verification_code.dart';
import 'package:beninconnect/features/auth/domain/usecases/reset_password.dart';
import 'package:beninconnect/features/auth/domain/usecases/restore_session.dart';
import 'package:beninconnect/features/auth/domain/usecases/save_session.dart';
import 'package:beninconnect/features/auth/domain/usecases/update_cached_user.dart';
import 'package:beninconnect/features/auth/domain/usecases/verify_email.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(apiClientProvider)),
);

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSource(
    ref.watch(secureKeyValueStoreProvider),
    ref.watch(localKeyValueStoreProvider),
  ),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(authLocalDataSourceProvider),
    ref.watch(authTokenHolderProvider),
    ref.watch(apiEndpointProvider),
  ),
);

final loginProvider = Provider((ref) => Login(ref.watch(authRepositoryProvider)));
final registerProvider = Provider((ref) => Register(ref.watch(authRepositoryProvider)));
final verifyEmailProvider = Provider((ref) => VerifyEmail(ref.watch(authRepositoryProvider)));
final resendVerificationCodeProvider =
    Provider((ref) => ResendVerificationCode(ref.watch(authRepositoryProvider)));
final requestPasswordResetProvider =
    Provider((ref) => RequestPasswordReset(ref.watch(authRepositoryProvider)));
final resetPasswordProvider = Provider((ref) => ResetPassword(ref.watch(authRepositoryProvider)));
final restoreSessionProvider = Provider((ref) => RestoreSession(ref.watch(authRepositoryProvider)));
final saveSessionProvider = Provider((ref) => SaveSession(ref.watch(authRepositoryProvider)));
final updateCachedUserProvider = Provider((ref) => UpdateCachedUser(ref.watch(authRepositoryProvider)));
final clearSessionProvider = Provider((ref) => ClearSession(ref.watch(authRepositoryProvider)));
