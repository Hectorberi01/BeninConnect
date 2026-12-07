import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Photo d'offre ou de profil envoyée ; renvoie son chemin.
class UploadServiceImage {
  const UploadServiceImage(this._r);

  final ServicesRepository _r;

  Future<String> call(LocalPhoto photo) => _r.uploadImage(photo);
}
