import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:noq_business/core/api/api_exception.dart';
import 'package:noq_business/features/service/bloc/service_event.dart';
import 'package:noq_business/features/service/bloc/service_state.dart';
import 'package:noq_business/features/service/data/service_model.dart';
import 'package:noq_business/features/service/repository/service_repository.dart';

class ServiceBloc extends Bloc<ServiceEvent, ServiceState> {
  final ServiceRepository _repository;

  ServiceBloc(this._repository) : super(const ServiceInitial()) {
    on<ServicesRequested>(_onServicesRequested);
    on<ServiceDeleteRequested>(_onServiceDeleteRequested);
    on<ServicePopularToggled>(_onServicePopularToggled);
  }

  Future<void> _onServicesRequested(
    ServicesRequested event,
    Emitter<ServiceState> emit,
  ) async {
    emit(const ServiceLoading());
    try {
      final services = await _repository.getServices();
      emit(ServiceSuccess(services: services));
    } on ApiException catch (e) {
      emit(ServiceFailure(message: e.message));
    } catch (e) {
      emit(ServiceFailure(message: e.toString()));
    }
  }

  Future<void> _onServiceDeleteRequested(
    ServiceDeleteRequested event,
    Emitter<ServiceState> emit,
  ) async {
    emit(const ServiceLoading());
    try {
      await _repository.deleteService(event.serviceId);
      final services = await _repository.getServices();
      emit(ServiceSuccess(services: services));
    } on ApiException catch (e) {
      emit(ServiceFailure(message: e.message));
    } catch (e) {
      emit(ServiceFailure(message: e.toString()));
    }
  }

  /// Updates the row in place - no [ServiceLoading], so the list doesn't flash.
  Future<void> _onServicePopularToggled(
    ServicePopularToggled event,
    Emitter<ServiceState> emit,
  ) async {
    final current = state;
    if (current is! ServiceSuccess) return;
    // Drop any previous toggle failure first, so an identical failure (same
    // list, same message) still counts as a new state and its message shows.
    if (current is ServicePopularToggleFailure) {
      emit(ServiceSuccess(services: current.services));
    }
    try {
      final updated = await _repository.setPopular(
        event.serviceId,
        event.isPopular,
      );
      emit(
        ServiceSuccess(
          services: [
            for (final s in _latestServices(current)) s.id == updated.id ? updated : s,
          ],
        ),
      );
    } on ApiException catch (e) {
      emit(
        ServicePopularToggleFailure(
          services: _latestServices(current),
          message: e.message,
        ),
      );
    } catch (e) {
      emit(
        ServicePopularToggleFailure(
          services: _latestServices(current),
          message: e.toString(),
        ),
      );
    }
  }

  /// The list may have been re-fetched while the request was in flight.
  List<ServiceModel> _latestServices(ServiceSuccess fallback) {
    final latest = state;
    return latest is ServiceSuccess ? latest.services : fallback.services;
  }
}
