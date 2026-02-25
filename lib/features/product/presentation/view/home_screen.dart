import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:untitled/core/network/api_servise.dart';
import 'package:untitled/features/product/presentation/manager/product_cubit.dart';

import '../manager/product_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_)=>ProductCubit(ApiService())..getProducts(),
      child: Scaffold(
        appBar: AppBar(
          title: Text('AllProducts',style: TextStyle(fontSize: 22),),
          centerTitle: true,
        ),
        body: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
        child: BlocBuilder<ProductCubit,ProductState>(
            builder: (context,state){
              if(state is ProductLoading){
                return Center(child: CircularProgressIndicator(),);
              }else if(state is ProductError){
                return Center(child: Text(state.errorMessage),);
              }
              final isLoadingMore = (state is ProductSuccess && state.isLoadingMore);
              final hasReachedMax = (state is ProductSuccess && state.hasReachedMax);
              final products = (state is ProductSuccess) ? state.products : [];
                return   NotificationListener(
                onNotification: (ScrollNotification scrollNotification){
                  if(scrollNotification.metrics.pixels >= scrollNotification.metrics.maxScrollExtent-200&&
                  !isLoadingMore&&!hasReachedMax){
                    context.read<ProductCubit>().getProducts(isLoadMore:true);
                  }
                  return true;
                },
                child: RefreshIndicator(
                  onRefresh: ()=>context.read<ProductCubit>().getProducts(),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(padding: EdgeInsets.only(top: 15),
                      sliver: SliverGrid(

                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          crossAxisSpacing: 8,
                          ),
                        delegate: SliverChildBuilderDelegate((context,index){
                          final product = products[index];
                          return ProductCardItem(product: product) ;
                        },childCount: products.length,
                        ),
                      ),
                      ),
                      if(isLoadingMore)
                        SliverToBoxAdapter(
                            child: Center(child: CircularProgressIndicator(),),
                          ),
                      if(hasReachedMax&&!isLoadingMore&&products.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.check_circle_outline_rounded,color: Colors.green,size: 35,),
                                SizedBox(height: 5,),
                                Text("No More Data",
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500),)
                              ],
                            ),
                          ),
                        )

                    ],
                  ),
                ),
              );
            }),),
      ),
    );
  }
}
class ProductCardItem extends StatelessWidget {
  const ProductCardItem({super.key,required this.product});
final dynamic product;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child:Container(
            width: double.infinity,
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(8),
                )
            ),
            child: product.thumbnail!=null?
            Image.network(product.thumbnail,
              fit: BoxFit.cover,
            ):Icon(Icons.image,color: Colors.red,),
          ),

          ),
          Padding(
            padding: EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${product.price}",
                      style: TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.bold

                      ),
                    ),
                    Text(
                      "${product.rating}",
                      style: TextStyle(
                          color: Colors.amber,
                          fontSize: 16,
                          fontWeight: FontWeight.bold

                      ),
                    )
                  ],
                )
              ],
            ),)
        ],
      ),
    );
  }
}
