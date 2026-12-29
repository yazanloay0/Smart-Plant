import '../../features/Admin/application/admins.dart';
import '../../features/delivery/application/couriers_controller.dart';
import '../../features/experts/application/experts_controller.dart';
import '../../features/vendors/application/vendors_controller.dart';

String? staffAppId({
  required String email,
  required List<Expert> experts,
  required List<Courier> couriers,
  required List<Company> companies,
}) {
  final e = email.trim().toLowerCase();
  // The first accounts have fixed ids, known before the lists load.
  return adminByEmail(e)?.id ??
      kExpertAppIds[e] ??
      kCourierAppIds[e] ??
      kCompanyAppIds[e] ??
      experts.where((x) => x.email == e).firstOrNull?.id ??
      couriers.where((x) => x.email == e).firstOrNull?.id ??
      companies.where((x) => x.email == e).firstOrNull?.id;
}
