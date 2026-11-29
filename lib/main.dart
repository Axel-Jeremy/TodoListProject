import 'package:flutter/material.dart';

import 'database.dart';

void main() {
  runApp(MaterialApp(home: TodoPage()));
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<TodoItem> todos = [];
  final TextEditingController textController = TextEditingController();

  int selectedPriority = 3; //variabel simpen value radio button defaultnya low

  final AppDatabase db = AppDatabase();

  //function buat item baru kalo tombol add dipencet
  void _addTodo() async {
    if (textController.text.isNotEmpty) {
      await db
          .into(db.todoItems)
          .insert(
            TodoItemsCompanion.insert(
              title: textController.text,
              isDone: false,
              priority: selectedPriority,
            ),
          );

      textController.clear(); //apus input sebelumnya
      _printAllTodos();
    }
  }

  // Fungsi untuk mengambil dan mencetak semua data dari database
  void _printAllTodos() async {
    // ambil semua baris dari tabel todoItems
    final List<TodoItem> allItems = await db.select(db.todoItems).get();

    // cek apakah tabel kosong
    if (allItems.isEmpty) {
      print('Tabel TodoItems kosong.');
      return;
    }
    for (var item in allItems) {
      print(
        'ID: ${item.id} | Title: ${item.title} | isDone: ${item.isDone} | Priority: ${item.priority}',
      );
    }
  }

  void _deleteTodo(int id) async {
    //apus item kalo tombol delete dipencet
    await (db.delete(db.todoItems)
      ..where((tbl) => tbl.id.equals(id))).go();
  }

  void _deleteAll() async {
    //apus semua item kalo tombol delete all dipencet
    setState(() {
      todos.clear();
    });

    await db.delete(db.todoItems).go();
    // _printAllTodos();
  }

  // void _toggleDone(int index) { //kalo tombol check dipencet
  //   setState(() {
  //     todos[index].isDone = !todos[index].isDone;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'To Do List',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 30,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 30, 20, 0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      //buat stretch
                      child: TextField(
                        controller: textController,
                        decoration: InputDecoration(
                          hintText: 'Input new to do...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 20), //jarak antar input dan button

                    ElevatedButton(
                      //button add buat nambah item to do
                      onPressed: _addTodo,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                        backgroundColor: Color(0xFF42A5F5),
                      ),
                      child: Text(
                        'Add',
                        style: TextStyle(fontSize: 15, color: Colors.white),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                Row(
                  //baris buat pilih prioritas
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Priority:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),

                    RadioGroup<int>(
                      //radio group simpen value int, 1 paling tinggi
                      groupValue: selectedPriority,
                      onChanged: (int? value) {
                        setState(() {
                          selectedPriority = value!; //cek value gaboleh null
                        });
                      },
                      child: Row(
                        children: [
                          Radio<int>(value: 1),
                          Text('High'),

                          Radio<int>(value: 2),
                          Text('Med'),

                          Radio<int>(value: 3),
                          Text('Low'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(), //garis pemisah

          Expanded(
            child: StreamBuilder<List<TodoItem>>(
              stream: db.select(db.todoItems).watch(),

              builder: (context, snapshot) {
                // Tampilkan loading saat sedang mengambil data

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                // Tangani jika terjadi error
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Terjadi kesalahan: ${snapshot.error}'),
                  );
                }

                // Ambil data, jika null berikan list kosong
                final todos = snapshot.data ?? [];

                // Jika database kosong
                if (todos.isEmpty) {
                  return Center(child: Text('No to-do available'));
                }

                // Jika ada data, tampilkan dalam ListView
                return ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final item =
                        todos[index]; // Ambil per baris data dari database

                    return Card(
                      color: Colors.white,
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      child: ListTile(
                        leading: Checkbox(
                          value: item.isDone,
                          onChanged: (bool? value) {
                            db.update(db.todoItems)
                                .replace(item.copyWith(isDone: value));
                          },
                        ),
                        title: Text(
                          item.title,
                          style: TextStyle(
                            decoration: item.isDone
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: item.isDone ? Colors.grey : Colors.black,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 14,
                              color: item.priority == 1
                                  ? Colors.red
                                  : (item.priority == 2
                                        ? Colors.orange
                                        : Colors.green),
                            ),
                            SizedBox(width: 25),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[700],
                              ),
                              onPressed: () {
                                _deleteTodo(item.id);
                              },
                              child: Text(
                                'Delete',
                                style: TextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        //tombol apus semua to do
        onPressed: _deleteAll,
        label: Text(
          'Remove All',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        icon: Icon(Icons.delete_forever_rounded, color: Colors.white),
        backgroundColor: Colors.red[700],
      ),
    );
  }
}
