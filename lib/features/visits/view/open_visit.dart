import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/audio/voice_recorder.dart';
import '../../../core/config/branding_cubit.dart';
import '../../../core/location/location_service.dart';
import '../../plan/data/plan_models.dart';
import '../bloc/visit_cubit.dart';
import '../data/visit_models.dart';
import '../data/visit_repository.dart';
import 'visit_screen.dart';

/// Opens the visit screen (check-in and report) for [visit]. Used by Today
/// and by the doctor profile (AXILR-168).
Future<void> openVisitScreen(
  BuildContext context, {
  required VisitRepository repository,
  required LocationService location,
  required VoiceRecorder Function() recorder,
  required VisitRecord visit,
  PlanAccount? account,
  String? subtitle,
}) {
  final radius = context.read<BrandingCubit>().state.config.visitRadiusM;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => VisitCubit(
          repo: repository,
          location: location,
          recorder: recorder(),
          visit: visit,
          account: account,
          radiusM: radius,
        ),
        child: VisitScreen(subtitle: subtitle),
      ),
    ),
  );
}
