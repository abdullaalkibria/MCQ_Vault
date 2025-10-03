class MCQ {
  final int? id;
  final String course;
  final String question;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String answer;

  MCQ({
    this.id,
    required this.course,
    required this.question,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.answer,
  });

  // Convert a Map to MCQ object (used in SELECT query)
  factory MCQ.fromMap(Map<String, dynamic> map) {
    return MCQ(
      id: map['id'],
      course: map['course'],
      question: map['question'],
      optionA: map['option_A'],
      optionB: map['option_B'],
      optionC: map['option_C'],
      optionD: map['option_D'],
      answer: map['answer'],
    );
  }

  // Convert MCQ object to Map (used in INSERT query)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course': course,
      'question': question,
      'option_A': optionA,
      'option_B': optionB,
      'option_C': optionC,
      'option_D': optionD,
      'answer': answer,
    };
  }

  // For duplicate checking: Two MCQs are same if question text and course are same
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MCQ &&
        other.course == course &&
        other.question == question &&
        other.optionA == optionA &&
        other.optionB == optionB &&
        other.optionC == optionC &&
        other.optionD == optionD &&
        other.answer == answer;
  }

  @override
  int get hashCode => Object.hash(
    course,
    question,
    optionA,
    optionB,
    optionC,
    optionD,
    answer,
  );
}
