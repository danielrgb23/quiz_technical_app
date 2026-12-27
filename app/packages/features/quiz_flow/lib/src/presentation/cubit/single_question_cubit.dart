import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:question_bank_module/question_bank.dart';
import 'package:quiz_module/quiz_module.dart';

import 'option_order.dart';
import 'single_question_state.dart';

/// ViewModel do modo questão única (deeplink `/question/{id}`): a explicação
/// SHALL ficar sempre visível ao responder, independente do resultado.
@injectable
class SingleQuestionCubit extends Cubit<SingleQuestionState> {
  SingleQuestionCubit(this._questionRepository, this._answerQuestionUseCase)
    : super(const SingleQuestionState.loading());

  final QuestionRepository _questionRepository;
  final AnswerQuestionUseCase _answerQuestionUseCase;

  bool _confirming = false;

  Future<void> load(String id) async {
    emit(const SingleQuestionState.loading());
    final result = await _questionRepository.getById(id);
    if (result.isFailure) {
      emit(const SingleQuestionState.notFound());
      return;
    }
    final question = result.dataOrNull!;
    emit(
      SingleQuestionState.loaded(
        question: question,
        optionOrder: shuffledOptionOrder(question.options.length),
      ),
    );
  }

  void selectOption(int index) {
    final current = state;
    if (current is! SingleQuestionLoaded || current.answer != null) return;
    emit(current.copyWith(selectedIndex: index));
  }

  Future<void> confirm() async {
    final current = state;
    if (_confirming ||
        current is! SingleQuestionLoaded ||
        current.selectedIndex == null ||
        current.answer != null) {
      return;
    }
    _confirming = true;
    final result = await _answerQuestionUseCase.call(
      question: current.question,
      selectedIndex: current.selectedIndex!,
      elapsedMs: 0,
    );
    _confirming = false;
    if (result.isFailure) {
      emit(SingleQuestionState.error(result.failureOrNull!.message));
      return;
    }
    emit(current.copyWith(answer: result.dataOrNull));
  }
}
