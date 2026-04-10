import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

class CloudFunctionsClient {
  CloudFunctionsClient(this._functions);

  final FirebaseFunctions _functions;

  Future<Map<String, dynamic>> invokeCallable(
    String name,
    Map<String, dynamic> payload,
  ) async {
    try {
      final callable = _functions.httpsCallable(name);
      final response = await callable.call(payload);
      return Map<String, dynamic>.from(response.data as Map? ?? {});
    } on FirebaseFunctionsException catch (error, stack) {
      debugPrint(
        'FUNCTIONS_ERROR [$name]: code=${error.code} message=${error.message} details=${error.details}',
      );
      debugPrintStack(stackTrace: stack);
      rethrow;
    } catch (error, stack) {
      debugPrint('FUNCTIONS_UNKNOWN_ERROR [$name]: $error');
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }
}
