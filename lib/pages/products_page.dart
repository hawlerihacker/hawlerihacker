import "package:flutter/material.dart";
import "package:buckler_inspector/models/product.dart";
import "package:buckler_inspector/services/data_service.dart";

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  static const routeName = "/products";

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final data = DataService.instance;

  void _showProductDialog({Product? product}) {
    final nameController = TextEditingController(text: product?.name ?? "");
    final ingredientController = TextEditingController(text: product?.activeIngredient ?? "");
    final stockController = TextEditingController(text: product?.stockQuantity.toString() ?? "");

    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(product == null ? "Add Product" : "Edit Product"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Product Name")),
                TextField(controller: ingredientController, decoration: const InputDecoration(labelText: "Active Ingredient")),
                TextField(controller: stockController, decoration: const InputDecoration(labelText: "Stock Quantity"), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                final updatedProduct = Product(
                  id: product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  activeIngredient: ingredientController.text.trim(),
                  stockQuantity: int.tryParse(stockController.text.trim()) ?? 0,
                );
                if (product == null) {
                  data.addProduct(updatedProduct);
                } else {
                  data.updateProduct(product.id, updatedProduct);
                }
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _deleteProduct(String id) {
    data.deleteProduct(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final products = data.products;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => _showProductDialog()),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              title: Text(product.name),
              subtitle: Text("${product.activeIngredient} • Stock: ${product.stockQuantity}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(icon: const Icon(Icons.edit, color: Colors.green), onPressed: () => _showProductDialog(product: product)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteProduct(product.id)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
