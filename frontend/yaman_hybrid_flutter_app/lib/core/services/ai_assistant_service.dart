abstract class AiAssistantService {
  Future<String> getAnswer({
    required String question,
    String? workOrderId,
    String? customerId,
  });

  Future<String> getSummary({
    required String workOrderId,
  });

  Future<String> getServiceRecommendations({
    required String workOrderId,
  });

  Future<String> getEstimatedCompletionTime({
    required String workOrderId,
  });
}
