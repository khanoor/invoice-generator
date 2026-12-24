import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:invoice_generator_new/screen/global/global.dart';
import 'package:invoice_generator_new/screen/invoice_details.dart';

// ignore: must_be_immutable
class CreateInvoice extends StatefulWidget {
  final Map? invoice_to_edit;
  CreateInvoice({Key? key, this.invoice_to_edit}) : super(key: key);

  @override
  State<CreateInvoice> createState() => CreateInvoiceState();
}

List ItemList = [];
String name = '';
String address = '';
double Total_Amount = 0.0;

class CreateInvoiceState extends State<CreateInvoice> {
  @override
  void initState() {
    super.initState();
    if (widget.invoice_to_edit != null) {
      // Edit mode
      customer_name.text = widget.invoice_to_edit!['name'];
      customer_address.text = widget.invoice_to_edit!['address'];
      ItemList = List.from(widget.invoice_to_edit!['items']);
      Total_Amount = widget.invoice_to_edit!['total'];
      currentDate = widget.invoice_to_edit!['date'];
    } else {
      // Create mode
      ItemList = [];
      Total_Amount = 0.0;
      customer_name.clear();
      customer_address.clear();
    }
  }

  final box = Hive.box("invoice");

  // Add Item
  Future<void> AddItem(Map<String, dynamic> newItem) async {
    int newKey = await box.add(newItem);
    print(newItem);
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => InvoiceDetails(item_key: newKey)));
  }

  Future<void> UpdateItem(int key, Map<String, dynamic> item) async {
    await box.put(key, item);
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => InvoiceDetails(item_key: key)),
        (Route<dynamic> route) => false);
  }

  String currentDate = DateFormat("dd-MM-yyyy").format(DateTime.now());
  Future<void> PickDate(BuildContext context) async {
    final DateTime? date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now().subtract(const Duration(days: 365 * 4)),
        lastDate: DateTime.now().add(const Duration(days: 90)),
        builder: (context, child) {
          return Theme(data: Theme.of(context).copyWith(), child: child!);
        });
    if (date != null) {
      setState(() {
        currentDate = DateFormat("dd-MM-yyyy").format(date);
      });
    }
  }

  TextEditingController customer_name = TextEditingController();
  TextEditingController customer_address = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.invoice_to_edit == null ? "Create Invoice" : "Edit Invoice"),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: app_color,
        onPressed: () {
          // FocusScope.of(context).unfocus();
          showForm();
        },
        child: Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        child: GestureDetector(
          onTap: () {
            // FocusScope.of(context).unfocus();
          },
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 10, top: 10, right: 10),
                child: TextField(
                  controller: customer_name,
                  decoration: InputDecoration(
                      hintText: "Customer Name",
                      contentPadding: EdgeInsets.fromLTRB(10, 0, 10, 0)),
                ),
              ),
              Padding(
                padding:
                    EdgeInsets.only(left: 10, top: 10, right: 10, bottom: 5),
                child: TextField(
                  controller: customer_address,
                  decoration: InputDecoration(
                      hintText: "Customer Address",
                      contentPadding: EdgeInsets.fromLTRB(10, 0, 10, 0)),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 5),
                  Text("$currentDate"),
                  IconButton(
                      onPressed: () {
                        PickDate(context);
                      },
                      icon: Icon(Icons.calendar_month_outlined)),
                ],
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.black,
              ),
              SizedBox(height: 5),
              FittedBox(
                child: ItemList.isEmpty
                    ? Center(
                        child: Text("No Item Add in List"),
                      )
                    : DataTable(
                        columns: [
                          DataColumn(
                              label: Text('Sr No.',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold))),
                          DataColumn(
                              label: Text('Particular ',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold))),
                          DataColumn(
                              label: Text('Qty',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold))),
                          DataColumn(
                              label: Text('Rate',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold))),
                          DataColumn(
                              label: Text('Amount',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold))),
                        ],
                        rows: List.generate(
                          ItemList.length,
                          (index) => DataRow(
                              onLongPress: () {
                                showDialog(
                                    barrierDismissible: false,
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title:
                                            Text("Are You Sure, Delete This"),
                                        actions: [
                                          TextButton(
                                              onPressed: () {
                                                setState(() {
                                                  Total_Amount = Total_Amount -
                                                      _itemAmount(
                                                          ItemList[index]);
                                                  ItemList.removeAt(index);
                                                });
                                                Navigator.pop(context);
                                              },
                                              child: Text(
                                                "Delete",
                                                style: TextStyle(
                                                    color: Colors.red),
                                              )),
                                          TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text("Cancel"))
                                        ],
                                      );
                                    });
                              },
                              cells: [
                                DataCell(
                                  Text("${index + 1}"),
                                  onTap: () {
                                    showEditForm(index);
                                  },
                                ),
                                DataCell(
                                  Text(ItemList[index]['item_name']),
                                  onTap: () {
                                    showEditForm(index);
                                  },
                                ),
                                DataCell(
                                  Text(_itemQty(ItemList[index])),
                                  onTap: () {
                                    showEditForm(index);
                                  },
                                ),
                                DataCell(
                                  Text(
                                      "${NumberFormat.currency(symbol: '', decimalDigits: 1, locale: 'Hi').format(num.parse(ItemList[index]['item_price'].toString()))}"),
                                  onTap: () {
                                    showEditForm(index);
                                  },
                                ),
                                DataCell(
                                  Text(
                                      "${NumberFormat.currency(symbol: '', decimalDigits: 1, locale: 'Hi').format(_itemAmount(ItemList[index]))}"),
                                  onTap: () {
                                    showEditForm(index);
                                  },
                                ),
                              ]),
                        ).toList(),
                      ),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                padding: EdgeInsets.only(right: 20),
                alignment: Alignment.centerRight,
                child: Text(
                    "Total : ₹ ${NumberFormat.currency(symbol: '', decimalDigits: 1, locale: 'Hi').format(num.parse(Total_Amount.toString()))}",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              ElevatedButton(
                  onPressed: () {
                    if (customer_name.text != "") {
                      final invoiceData = {
                        'name': customer_name.text,
                        'date': currentDate,
                        'address': customer_address.text,
                        'items': ItemList,
                        'total': Total_Amount,
                      };

                      if (widget.invoice_to_edit != null) {
                        UpdateItem(widget.invoice_to_edit!['key'], invoiceData);
                      } else {
                        AddItem(invoiceData);
                      }
                    } else {
                      Fluttertoast.showToast(msg: "Enter Name");
                    }
                  },
                  child: Text(widget.invoice_to_edit == null ? "Generate Invoice" : "Update Invoice"))
            ],
          ),
        ),
      ),
    );
  }

  // Older invoices were saved without quantity; treat them as qty 1.
  String _itemQty(Map item) => (item['item_quantity'] ?? '1').toString();

  // Qty may contain words ("2 pcs", "5 kg"); the first number in it is used
  // for the amount. Text with no number at all (e.g. "Lot") counts as 1.
  // Returns null only when the field is empty.
  double? _qtyNumber(String text) {
    if (text.trim().isEmpty) return null;
    final match = RegExp(r'\d+(\.\d+)?').firstMatch(text);
    return match == null ? 1 : double.parse(match.group(0)!);
  }

  double _itemAmount(Map item) =>
      double.tryParse((item['item_total'] ?? '').toString()) ??
      (_qtyNumber(_itemQty(item)) ?? 1) *
          double.parse(item['item_price'].toString());

  showEditForm(int index) {
    TextEditingController item_name =
        TextEditingController(text: ItemList[index]['item_name']);
    TextEditingController item_quantity =
        TextEditingController(text: _itemQty(ItemList[index]));
    TextEditingController item_price =
        TextEditingController(text: ItemList[index]['item_price']);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Container(
              alignment: Alignment.center,
              height: 340,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Edit Product Details',
                          style: TextStyle(
                            fontSize: 16,
                          )),
                      Spacer(),
                      IconButton(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.clear_outlined)),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10, top: 0, right: 10),
                    child: TextField(
                      controller: item_name,
                      decoration: InputDecoration(hintText: "Work"),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10, top: 10, right: 10),
                    child: TextField(
                      keyboardType: TextInputType.text,
                      controller: item_quantity,
                      decoration: InputDecoration(hintText: "Qty"),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                        left: 10, top: 10, right: 10, bottom: 15),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      controller: item_price,
                      decoration: InputDecoration(hintText: "Rate"),
                    ),
                  ),
                  ElevatedButton(
                      onPressed: () {
                        final qty = _qtyNumber(item_quantity.text);
                        final rate = double.tryParse(item_price.text);
                        if (item_name.text != "" && qty != null && rate != null) {
                          setState(() {
                            double oldAmount = _itemAmount(ItemList[index]);
                            double newAmount = qty * rate;

                            Total_Amount = Total_Amount - oldAmount + newAmount;

                            ItemList[index]['item_name'] = item_name.text;
                            ItemList[index]['item_quantity'] =
                                item_quantity.text;
                            ItemList[index]['item_price'] = item_price.text;
                            ItemList[index]['item_total'] = "$newAmount";

                            print(ItemList);
                            Navigator.pop(context);
                          });
                        } else {
                          Fluttertoast.showToast(msg: "Enter All Details");
                        }
                      },
                      child: Text("UPDATE"))
                ],
              )),
        );
      },
    );
  }

  showForm() {
    TextEditingController item_name = TextEditingController();
    TextEditingController item_quantity = TextEditingController();
    TextEditingController item_price = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          content: Container(
              alignment: Alignment.center,
              height: 340,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add Product Details',
                          style: TextStyle(
                            fontSize: 16,
                          )),
                      Spacer(),
                      // Spacer(),
                      IconButton(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            Navigator.pop(context);
                          },
                          icon: Icon(Icons.clear_outlined)),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10, top: 0, right: 10),
                    child: TextField(
                      controller: item_name,
                      decoration: InputDecoration(hintText: "Work"),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10, top: 10, right: 10),
                    child: TextField(
                      keyboardType: TextInputType.text,
                      controller: item_quantity,
                      decoration: InputDecoration(hintText: "Qty"),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                        left: 10, top: 10, right: 10, bottom: 15),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      controller: item_price,
                      decoration: InputDecoration(hintText: "Rate"),
                    ),
                  ),
                  ElevatedButton(
                      onPressed: () {
                        final qty = _qtyNumber(item_quantity.text);
                        final rate = double.tryParse(item_price.text);
                        if (item_name.text != "" && qty != null && rate != null) {
                          setState(() {
                            final amount = qty * rate;
                            Map<String, String> data = {
                              'item_name': item_name.text,
                              'item_quantity': item_quantity.text,
                              'item_price': item_price.text,
                              'item_total': "$amount",
                            };

                            ItemList.add(data);
                            Total_Amount = Total_Amount + amount;
                            print(ItemList);
                            Navigator.pop(context);
                          });
                        } else {
                          Fluttertoast.showToast(msg: "Enter All Details");
                        }
                      },
                      child: Text("ADD"))
                ],
              )),
        );
      },
    );
  }
}