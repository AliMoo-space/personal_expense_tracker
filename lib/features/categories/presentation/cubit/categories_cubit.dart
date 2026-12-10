import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/category.dart';
import '../../../../domain/repositories/category_repository.dart';
import 'categories_state.dart';

/// Owns category state: loading, adding, editing and deleting.
/// Deleting a category that transactions use requires moving those
/// transactions to a replacement category first (see
/// [CategoryRepository.deleteCategory]).
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._repository) : super(CategoriesState.initial());

  final CategoryRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final categories = await _repository.getAllCategories();
      emit(state.copyWith(categories: categories, isLoading: false));
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  Future<bool> addCategory({
    required String name,
    required CategoryType type,
    required String icon,
    required int color,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _repository.addCategory(
        name: name,
        type: type,
        icon: icon,
        color: color,
      );
      await _reload();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    required String icon,
    required int color,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _repository.updateCategory(
        id: id,
        name: name,
        icon: icon,
        color: color,
      );
      await _reload();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  Future<bool> deleteCategory(int id, {int? moveTransactionsToId}) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _repository.deleteCategory(
        id,
        moveTransactionsToId: moveTransactionsToId,
      );
      await _reload();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  /// Read-only reload without flashing the loading spinner.
  Future<void> refresh() async {
    try {
      final categories = await _repository.getAllCategories();
      emit(state.copyWith(categories: categories));
    } on Failure catch (failure) {
      emit(state.copyWith(errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(errorCode: 'error_generic'));
    }
  }

  Future<void> _reload() async {
    final categories = await _repository.getAllCategories();
    emit(state.copyWith(categories: categories, isSaving: false));
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
