import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:untitled/core/network/api_servise.dart';
import 'package:untitled/features/product/presentation/manager/product_state.dart';

import '../../data/models/products.dart';

class  ProductCubit extends Cubit<ProductState>{
  late StreamSubscription<List<ConnectivityResult>> connectivitySubscription;
  final ApiService apiService;
  ProductCubit(this.apiService) : super(ProductInitial()){
    monitorInternetConnection();
    getProducts();
  }
  final int limit = 20;
  int skip = 0;
  List<Product> products = [];

  void monitorInternetConnection(){
    connectivitySubscription = Connectivity().onConnectivityChanged.listen((results,){
      final isConnected = results.contains(ConnectivityResult.mobile)||
          results.contains(ConnectivityResult.wifi);
      if(isConnected && (state is ProductNetWork || state is ProductInitial)){
      getProducts();
    }
    });
  }
  Future<void> getProducts({ bool isLoadMore=false })async{
    final hasInternet = await InternetConnection().hasInternetAccess;
    if(!hasInternet){
      emit(ProductNetWork());
      return;
    }
    if(!isLoadMore){
      skip = 0;
    products.clear();
    emit(ProductLoading());
    }else{
      emit(ProductSuccess(products: products,isLoadingMore: true));
    }
try{
  final response = await apiService.fetchProducts(limit: limit, skip: skip);
  if(response.products.isNotEmpty){
    products.addAll(response.products);
    skip += limit;

  }
  //check for reach final page
  final hasReachedMax = response.products.isEmpty ||response.products.length<limit;
  emit(ProductSuccess(
      products: products,
      isLoadingMore:false,
      hasReachedMax: hasReachedMax));
} catch(e){
 emit(ProductError(errorMessage: e.toString()));
}

  }
  //close subscription when cubit is closed
  @override
  Future<void> close() {
    connectivitySubscription.cancel();
    return super.close();
  }
}