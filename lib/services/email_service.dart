import 'dart:io';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart' as mailer_smtp;

class EmailService {
  // Configuration SMTP - À modifier selon votre serveur email
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 587;
  static const String smtpUsername = 'votre-email@gmail.com';
  static const String smtpPassword = 'votre-mot-de-passe';
  
  // Email du destinataire
  static const String recipientEmail = 'direction@novarea-textiles.com';
  
  /// Envoie un email avec un fichier joint
  static Future<bool> sendSurveyEmail({
    required String departmentName,
    required String filePath,
    required String recipient,
  }) async {
    try {
      final smtpServer = mailer_smtp.gmail(smtpUsername, smtpPassword);
      
      final message = Message()
        ..from = Address(smtpUsername, 'Novarea Survey App')
        ..recipients = [recipient]
        ..subject = 'Survey $departmentName - ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'
        ..text = '''
Bonjour,

Veuillez trouver ci-joint le survey du département "$departmentName" généré par l'application Novarea Textiles Survey.

Ce survey a été créé par :
Manuel D. - Développeur IT

Date de génération: ${DateTime.now().toString().split('.')[0]}

Cordialement,
Novarea Textiles TOGO
'''
        ..attachments = [
          FileAttachment(File(filePath)),
        ];
      
      await send(message, smtpServer);
      return true;
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de l\'email: $e');
      return false;
    }
  }
  
  /// Envoie un email simple sans pièce jointe
  static Future<bool> sendSimpleEmail({
    required String subject,
    required String body,
    required String recipient,
  }) async {
    try {
      final smtpServer = mailer_smtp.gmail(smtpUsername, smtpPassword);
      
      final message = Message()
        ..from = Address(smtpUsername, 'Novarea Survey App')
        ..recipients = [recipient]
        ..subject = subject
        ..text = body;
      
      await send(message, smtpServer);
      return true;
    } catch (e) {
      debugPrint('Erreur lors de l\'envoi de l\'email: $e');
      return false;
    }
  }
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
