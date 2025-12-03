import 'ai_assistant_service.dart';
import '../mock/mock_work_orders_repository.dart';

class MockAiAssistantService implements AiAssistantService {
  final MockWorkOrdersRepository _workOrdersRepository = MockWorkOrdersRepository();

  @override
  Future<String> getAnswer({
    required String question,
    String? workOrderId,
    String? customerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final lowerQuestion = question.toLowerCase();

    if (workOrderId != null && workOrderId.isNotEmpty) {
      final workOrderIdInt = int.tryParse(workOrderId) ?? 0;
      final workOrder = await _workOrdersRepository.getWorkOrderById(workOrderIdInt);

      if (workOrder != null) {
        if (lowerQuestion.contains('حالة') ||
            lowerQuestion.contains('status') ||
            lowerQuestion.contains('وين') ||
            lowerQuestion.contains('where')) {
          return _getStatusResponse(workOrder);
        }

        if (lowerQuestion.contains('خدمات') ||
            lowerQuestion.contains('services') ||
            lowerQuestion.contains('تنفيذ')) {
          return _getServicesResponse(workOrder);
        }

        if (lowerQuestion.contains('فاتورة') ||
            lowerQuestion.contains('سعر') ||
            lowerQuestion.contains('المبلغ') ||
            lowerQuestion.contains('price') ||
            lowerQuestion.contains('cost')) {
          return _getPriceResponse(workOrder);
        }

        if (lowerQuestion.contains('وقت') ||
            lowerQuestion.contains('متى') ||
            lowerQuestion.contains('جاهزة') ||
            lowerQuestion.contains('when') ||
            lowerQuestion.contains('time')) {
          return _getTimeEstimateResponse(workOrder);
        }

        if (lowerQuestion.contains('صور') ||
            lowerQuestion.contains('images') ||
            lowerQuestion.contains('before') ||
            lowerQuestion.contains('after')) {
          return _getImagesResponse(workOrder);
        }
      }
    }

    return _getGenericResponse(question);
  }

  @override
  Future<String> getSummary({
    required String workOrderId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final workOrderIdInt = int.tryParse(workOrderId) ?? 0;
    final workOrder = await _workOrdersRepository.getWorkOrderById(workOrderIdInt);

    if (workOrder == null) {
      return 'عذراً، لم أتمكن من العثور على أمر العمل المطلوب.';
    }

    final servicesSummary =
        workOrder.services.map((s) => '• ${s.name} (${s.status})').join('\n');
    final totalTime =
        workOrder.services.fold<int>(0, (sum, s) => sum + s.estimatedTimeMinutes);

    return '''
📋 **ملخص أمر العمل ${workOrder.workOrderNumber}**

🚗 **الحالة الحالية**: ${_getStatusLabel(workOrder.status)}

🔧 **الخدمات المطلوبة**:
$servicesSummary

⏱️ **الوقت المتوقع**: حوالي $totalTime دقيقة (${(totalTime / 60).toStringAsFixed(1)} ساعة)

💰 **المبلغ الإجمالي**: ${workOrder.totalPrice.toStringAsFixed(2)} ريال

📅 **تاريخ الإنشاء**: ${workOrder.createdAt.toString().split(' ')[0]}

النظام جاهز لخدمتك!
''';
  }

  @override
  Future<String> getServiceRecommendations({
    required String workOrderId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 700));

    final workOrderIdInt = int.tryParse(workOrderId) ?? 0;
    final workOrder = await _workOrdersRepository.getWorkOrderById(workOrderIdInt);

    if (workOrder == null) {
      return 'عذراً، لم أتمكن من العثور على أمر العمل.';
    }

    return '''
💡 **التوصيات الموصى بها لسيارتك**

بناءً على الخدمات الحالية (${workOrder.services.map((s) => s.name).join(', ')}):

✅ **الخدمات المشمولة في أمرك الحالي**:
${workOrder.services.map((s) => '• ${s.name}').join('\n')}

💼 **الخدمات الإضافية المقترحة**:
• فحص شامل للمحرك والتجهيزات
• تنظيف وتشحيم المفاصل
• فحص نظام الفرامل بالكامل
• استبدال مرشحات الهواء إن لزم الأمر

📞 تواصل مع فريقنا لإضافة أي خدمات إضافية حسب احتياجاتك.
''';
  }

  @override
  Future<String> getEstimatedCompletionTime({
    required String workOrderId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final workOrderIdInt = int.tryParse(workOrderId) ?? 0;
    final workOrder = await _workOrdersRepository.getWorkOrderById(workOrderIdInt);

    if (workOrder == null) {
      return 'عذراً، لم أتمكن من العثور على أمر العمل.';
    }

    final totalMinutes =
        workOrder.services.fold<int>(0, (sum, s) => sum + s.estimatedTimeMinutes);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    final startTime = workOrder.startedAt ?? DateTime.now();
    final estimatedCompletion = startTime.add(Duration(minutes: totalMinutes));

    return '''
⏰ **الوقت المتوقع للإنجاز**

⏱️ **إجمالي الوقت**: $hours ساعة و $minutes دقيقة

📅 **وقت البدء**: ${startTime.toString().split(' ')[0]} - ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}

🎯 **الوقت المتوقع للانتهاء**: ${estimatedCompletion.toString().split(' ')[0]} - ${estimatedCompletion.hour}:${estimatedCompletion.minute.toString().padLeft(2, '0')}

الحالة الحالية: ${_getStatusLabel(workOrder.status)}

سيتم إخطارك فور انتهاء الخدمات!
''';
  }

  String _getStatusResponse(MockWorkOrder workOrder) {
    final statusLabel = _getStatusLabel(workOrder.status);
    final completedServices =
        workOrder.services.where((s) => s.status == 'completed').length;
    final totalServices = workOrder.services.length;
    final progress = ((completedServices / totalServices) * 100).toStringAsFixed(0);

    return '''
🚗 **حالة أمر العملك**

📋 رقم الأمر: ${workOrder.workOrderNumber}
🔄 الحالة الحالية: $statusLabel
📊 التقدم: $completedServices من $totalServices خدمة مكتملة ($progress%)

الخدمات المكتملة:
${workOrder.services.where((s) => s.status == 'completed').map((s) => '✅ ${s.name}').join('\n')}

الخدمات قيد التنفيذ:
${workOrder.services.where((s) => s.status == 'in_progress').map((s) => '⚙️ ${s.name}').join('\n')}

الخدمات المتبقية:
${workOrder.services.where((s) => s.status == 'pending').map((s) => '⏳ ${s.name}').join('\n')}

استمتع بخدماتنا المميزة! 😊
''';
  }

  String _getServicesResponse(MockWorkOrder workOrder) {
    return '''
🔧 **الخدمات المنفذة**

إجمالي الخدمات: ${workOrder.services.length}

${workOrder.services.asMap().entries.map((e) => '${e.key + 1}. ${e.value.name}\n   • السعر: ${e.value.price.toStringAsFixed(2)} ريال\n   • الحالة: ${_getStatusLabel(e.value.status)}\n   • الوقت المتوقع: ${e.value.estimatedTimeMinutes} دقيقة').join('\n\n')}

إجمالي السعر: ${workOrder.totalPrice.toStringAsFixed(2)} ريال

شكراً لاختيارك خدماتنا! 🙏
''';
  }

  String _getPriceResponse(MockWorkOrder workOrder) {
    final subtotal = workOrder.totalPrice / (1 + workOrder.taxRate);
    final tax = workOrder.totalPrice - subtotal;

    return '''
💰 **تفاصيل الفاتورة**

📋 رقم الأمر: ${workOrder.workOrderNumber}

تفاصيل الخدمات:
${workOrder.services.asMap().entries.map((e) => '${e.key + 1}. ${e.value.name}: ${e.value.price.toStringAsFixed(2)} ريال').join('\n')}

الإجمالي الجزئي: ${subtotal.toStringAsFixed(2)} ريال
الخصم: ${(workOrder.discount).toStringAsFixed(2)} ريال
الضريبة (${(workOrder.taxRate * 100).toStringAsFixed(0)}%): ${tax.toStringAsFixed(2)} ريال

💵 **الإجمالي النهائي**: ${workOrder.totalPrice.toStringAsFixed(2)} ريال

دفع آمن وسهل معنا! ✨
''';
  }

  String _getTimeEstimateResponse(MockWorkOrder workOrder) {
    final totalMinutes =
        workOrder.services.fold<int>(0, (sum, s) => sum + s.estimatedTimeMinutes);
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    return '''
⏰ **الوقت المتوقع**

⏱️ إجمالي الوقت المتوقع: $hours ساعة و $minutes دقيقة

تفصيل الخدمات:
${workOrder.services.map((s) => '• ${s.name}: ${s.estimatedTimeMinutes} دقيقة').join('\n')}

الحالة الحالية: ${_getStatusLabel(workOrder.status)}

في حالة الاستعجالية، يرجى التواصل مع الفريق مباشرة.
''';
  }

  String _getImagesResponse(MockWorkOrder workOrder) {
    final withImages =
        workOrder.services.where((s) => s.beforeImages.isNotEmpty || s.afterImages.isNotEmpty);

    if (withImages.isEmpty) {
      return '''
📸 **الصور**

للأسف، لا توجد صور قبل/بعد متاحة حالياً.

سيتم إضافة الصور عند انتهاء الخدمات.
''';
    }

    return '''
📸 **صور قبل وبعد**

${withImages.map((s) => '''
🔧 ${s.name}
صور قبل: ${s.beforeImages.length}
صور بعد: ${s.afterImages.length}
''').join('\n')}

جميع الصور متاحة في سجل أمرك!
''';
  }

  String _getGenericResponse(String question) {
    final suggestions = [
      'يمكنك السؤال عن حالة السيارة والخدمات المنفذة',
      'اطرح أسئلة حول الأسعار والتكاليف',
      'استفسر عن الوقت المتوقع للإنجاز',
      'اطلب ملخص أمر العمل',
    ];

    return '''
👋 **شكراً لك على استخدام المساعد الذكي**

سؤالك: "$question"

💡 بعض الاستفسارات التي يمكنك طرحها:

${suggestions.map((s) => '• $s').join('\n')}

لا تتردد في طرح أي أسئلة أخرى! 😊
''';
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return '⏳ معلق';
      case 'in_progress':
        return '⚙️ قيد التنفيذ';
      case 'waiting_supervisor':
        return '👨‍💼 بانتظار المشرف';
      case 'ready_for_delivery':
        return '📦 جاهز للتسليم';
      case 'completed':
        return '✅ مكتمل';
      case 'delivered':
        return '🚚 مسلم';
      default:
        return status;
    }
  }
}
