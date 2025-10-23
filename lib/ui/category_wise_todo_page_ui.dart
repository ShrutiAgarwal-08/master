// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:todo_bloc_app/bloc/category_page/category_page_bloc.dart';
//
// import '../model/todo.dart';
//
// class CategoryWiseTodoPage extends StatelessWidget {
//   final String category;
//   final List<Todo> todos;
//
//   const CategoryWiseTodoPage({
//     super.key,
//     required this.category,
//     required this.todos,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('$category Todos'),
//         backgroundColor: Colors.purple[200],
//       ),
//       body: todos.isEmpty
//           ? Center(child: const Text('No todos in this category yet'))
//           : ListView.builder(
//               itemCount: todos.length,
//               itemBuilder: (context, index) {
//                 return BlocConsumer<CategoryPageBloc, CategoryPageState>(
//                   listener: (context, state) {
//                     if(state is CategoryPageSuccess){
//
//                     }
//                   },
//                   builder: (context, state) {
//                     return Card(
//                       child: ListTile(
//                         leading: InkWell(
//                             onTap: (){},
//                             child: Icon(Icons.check_box_outline_blank)),
//                         title: Text(todos[index].title),
//                         subtitle: Text(todos[index].description!),
//                         trailing: Text(todos[index].dueDate!.toLocal().toString()),
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_bloc_app/bloc/category_page/category_page_bloc.dart';
import '../model/todo.dart';

class CategoryWiseTodoPage extends StatefulWidget {
  final String category;
  final List<Todo> todos;

  const CategoryWiseTodoPage({
    super.key,
    required this.category,
    required this.todos,
  });

  @override
  State<CategoryWiseTodoPage> createState() => _CategoryWiseTodoPageState();
}

class _CategoryWiseTodoPageState extends State<CategoryWiseTodoPage> {
  final ScrollController _scrollController = ScrollController();
  final int _pageSize = 9;
  late List<Todo> _displayedTodos;
  int _currentMax = 0;

  @override
  void initState() {
    super.initState();
    _loadMore(); // initially load first 9
    //scroll position reaches the end of the list → _loadMore()
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _loadMore();
      }
    });
  }

  void _loadMore() {
    final nextMax = _currentMax + _pageSize;
    if (_currentMax < widget.todos.length) {
      setState(() {
        _displayedTodos = widget.todos.sublist(
          0,
          nextMax > widget.todos.length ? widget.todos.length : nextMax,
        );
        _currentMax = _displayedTodos.length;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category} Todos'),
        backgroundColor: Colors.purple[200],
      ),
      body: widget.todos.isEmpty
          ? const Center(child: Text('No todos in this category yet'))
          : ListView.builder(
        controller: _scrollController,
        itemCount: _displayedTodos.length +
            (_currentMax < widget.todos.length ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _displayedTodos.length) {
            // Show loading indicator at bottom
            return const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final todo = _displayedTodos[index];
          return BlocConsumer<CategoryPageBloc, CategoryPageState>(
            listener: (context, state) {
              if (state is CategoryPageSuccess) {
                // handle success if needed
              }
            },
            builder: (context, state) {
              return Card(
                child: ListTile(
                  leading: InkWell(
                    onTap: () {},
                    child: const Icon(Icons.check_box_outline_blank),
                  ),
                  title: Text(todo.title),
                  subtitle: Text(todo.description ?? ''),
                  trailing: Text(
                    todo.dueDate?.toLocal().toString() ?? '',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
