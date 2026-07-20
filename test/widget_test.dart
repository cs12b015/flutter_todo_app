// Regression test for the home-screen "Add Todo" FAB.
//
// The floating "+" button is the only entry point for creating a todo. A prior
// regression left its onPressed handler emitting a debug log instead of calling
// triggerBottomSheet(context), so tapping it did nothing. This test taps the FAB
// by its stable ValueKey and asserts that the add-task bottom sheet appears,
// guarding that exact regression.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:showcaseview/showcaseview.dart';

import 'package:todoapp/controller/analystic_bloc/bloc/analystic_bloc.dart';
import 'package:todoapp/controller/category_controller/bloc/home_bloc_bloc.dart';
import 'package:todoapp/controller/category_controller/data/model/category_model.dart';
import 'package:todoapp/controller/select_category_cubit/selectcategory_cubit.dart';
import 'package:todoapp/controller/todo_controller/bloc/todo_bloc.dart';
import 'package:todoapp/features/home/widgets/floating_widgets/home_floating_widget.dart';

// Lightweight fakes: the real blocs need repository/domain dependencies that a
// widget test cannot construct. Each fake extends the matching Bloc/Cubit with a
// seeded state and no event handlers (the FAB tap never dispatches an event), and
// declares noSuchMethod so the unimplemented domain members compile away.
class _FakeTodoBloc extends Bloc<TodoEvent, TodoState> implements TodoBloc {
  _FakeTodoBloc() : super(TodoInitial(todoList: const []));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAnalysticBloc extends Bloc<AnalysticEvent, AnalysticState>
    implements AnalysticBloc {
  _FakeAnalysticBloc() : super(AnalysticInitial());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSelectcategoryCubit extends Cubit<CategoryModel>
    implements SelectcategoryCubit {
  _FakeSelectcategoryCubit() : super(const CategoryModel(id: 1, name: "All"));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHomeBloc extends Bloc<HomeBlocEvent, HomeBlocState>
    implements HomeBloc {
  _FakeHomeBloc()
    : super(
        LoadedCategoryState(
          categories: const [],
          selectedCategories: const CategoryModel(id: 1, name: "All"),
        ),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('tapping the Add Todo FAB opens the add-task bottom sheet', (
    WidgetTester tester,
  ) async {
    // Providers sit above MaterialApp so the pushed bottom-sheet route can read
    // them through the Navigator.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<TodoBloc>(create: (_) => _FakeTodoBloc()),
          BlocProvider<AnalysticBloc>(create: (_) => _FakeAnalysticBloc()),
          BlocProvider<SelectcategoryCubit>(
            create: (_) => _FakeSelectcategoryCubit(),
          ),
          BlocProvider<HomeBloc>(create: (_) => _FakeHomeBloc()),
        ],
        child: MaterialApp(
          home: ShowCaseWidget(
            builder: (context) =>
                const Scaffold(floatingActionButton: HomeFloatingWidget()),
          ),
        ),
      ),
    );

    expect(find.byType(TaskTodoBottomsheet), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('home-floating-action-button-add-todo')),
    );
    // triggerBottomSheet branches on Platform.isAndroid, which reads the real
    // host OS: on a Linux/CI test host it takes the showCupertinoSheet
    // else-branch. Both branches present a TaskTodoBottomsheet, so this assertion
    // holds regardless of host. We pump fixed durations rather than
    // pumpAndSettle because the FAB's AvatarGlow animates indefinitely.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(TaskTodoBottomsheet), findsOneWidget);

    // Drain the FAB's AvatarGlow startDelay (2s) timer so it is not left pending
    // when the widget tree is torn down.
    await tester.pump(const Duration(seconds: 2));
  });
}
