import 'package:dio/dio.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:untitled/features/product/data/models/product_model.dart';

class ApiService{
  final dio = Dio();


  Future<ProductModel> fetchProducts({required int limit,required int skip})async{
    final String baseUrl= 'https://dummyjson.com/products';
    Map<String,dynamic> queryParameters = {
      'limit': limit,
      'skip': skip,
    };
    //check for network connection
    final isConnected = await InternetConnection().hasInternetAccess;
    if(!isConnected){
      throw Exception('No internet connection,please check your connection and try again');
    }
    try{
      final response = await dio.get('https://dummyjson.com/products',queryParameters: queryParameters);
      if(response.statusCode == 200){
        return ProductModel.fromJson(response.data);
      }else{
        throw Exception('Failed to load products, status code: ${response.statusCode}');
      }

    }on DioException catch(e){
      throw Exception("Network Error:$e");
    } on Exception catch(e){
      throw Exception("Error:$e");
    }
  }
}