import 'package:equatable/equatable.dart';
import 'package:noq_business/features/service/data/service_model.dart';

abstract class ServiceState extends Equatable {
  const ServiceState();

  @override
  List<Object?> get props => [];
}

class ServiceInitial extends ServiceState {
  const ServiceInitial();
}

class ServiceLoading extends ServiceState {
  const ServiceLoading();
}

class ServiceSuccess extends ServiceState {
  final List<ServiceModel> services;

  const ServiceSuccess({required this.services});

  @override
  List<Object?> get props => [services];
}

class ServiceFailure extends ServiceState {
  final String message;

  const ServiceFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

/// A popular toggle failed. Extends [ServiceSuccess] with the unchanged list so
/// every `is ServiceSuccess` check keeps drawing the catalogue; the screen
/// shows [message] (the API's own wording) once.
class ServicePopularToggleFailure extends ServiceSuccess {
  final String message;

  const ServicePopularToggleFailure({
    required super.services,
    required this.message,
  });

  @override
  List<Object?> get props => [services, message];
}
