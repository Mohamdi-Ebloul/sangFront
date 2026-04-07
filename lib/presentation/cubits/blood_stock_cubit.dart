import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/blood_stock_model.dart';
import '../../data/services/api_service.dart';

abstract class BloodStockState extends Equatable {
  const BloodStockState();

  @override
  List<Object?> get props => [];
}

class BloodStockInitial extends BloodStockState {
  const BloodStockInitial();
}

class BloodStockLoading extends BloodStockState {
  const BloodStockLoading();
}

class BloodStockLoaded extends BloodStockState {
  final List<BloodStockModel> stocks;

  const BloodStockLoaded(this.stocks);

  @override
  List<Object?> get props => [stocks];
}

class BloodStockFailure extends BloodStockState {
  final String message;

  const BloodStockFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class BloodStockCubit extends Cubit<BloodStockState> {
  final ApiService apiService;

  BloodStockCubit({required this.apiService}) : super(const BloodStockInitial());

  Future<void> fetchBloodStock() async {
    emit(const BloodStockLoading());
    try {
      final stocks = await apiService.getBloodStock();
      emit(BloodStockLoaded(stocks));
    } on ApiException catch (e) {
      emit(BloodStockFailure(e.message));
    } catch (e) {
      emit(BloodStockFailure('Failed to fetch blood stock: $e'));
    }
  }
}
