import 'package:equatable/equatable.dart';
import 'package:untitled/features/product/data/models/products.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}
class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductSuccess extends ProductState {
  final List<Product>products;
  final bool hasReachedMax;
  final bool isLoadingMore;
  const ProductSuccess({
    required this.products,
     this.hasReachedMax=false,
     this.isLoadingMore=false,
  });
}
class ProductError extends ProductState{
  final String errorMessage;
  const ProductError({required this.errorMessage});
}
class ProductNetWork extends ProductState{}