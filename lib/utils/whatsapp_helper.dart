import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/client.dart';
import '../models/checklist.dart';

class WhatsappHelper {

  static String _cleanPhone(String phone) {
    // Remove tudo que não for número
    return phone.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static Future<void> sendBudget(Budget budget, Client client) async {
    final currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    
    // Construct the message
    StringBuffer msg = StringBuffer();
    msg.writeln('Olá, *${client.name}*!');
    msg.writeln('Segue o resumo do seu orçamento nº ${budget.id}:');
    msg.writeln('');
    
    msg.writeln('*Serviços e Materiais*:');
    for (var item in budget.items) {
      msg.writeln('• ${item.quantity}x ${item.itemName} - ${currencyFormat.format(item.quantity * item.unitPrice)}');
    }
    
    if (budget.extraFees > 0) {
       msg.writeln('');
       msg.writeln('*Taxas Adicionais*: ${currencyFormat.format(budget.extraFees)}');
    }
    
    msg.writeln('');
    msg.writeln('*Valor Total: ${currencyFormat.format(budget.total)}*');
    msg.writeln('');
    msg.writeln('Qualquer dúvida, estou à disposição!');

    // WhatsApp intent URL
    String cleanNumber = _cleanPhone(client.phone);
    // Assuming a Brazilian number if no country code. 
    // In a real app we might ask for country code, defaulting to 55 (Brazil)
    if (cleanNumber.length == 10 || cleanNumber.length == 11) {
      cleanNumber = '55$cleanNumber';
    }

    final String encodedMsg = Uri.encodeComponent(msg.toString());
    final Uri whatsappUri = Uri.parse('whatsapp://send?phone=$cleanNumber&text=$encodedMsg');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri);
      } else {
        // Fallback to browser URL if app is not installed
        final Uri webUri = Uri.parse('https://wa.me/$cleanNumber?text=$encodedMsg');
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        } else {
           throw 'Não foi possível abrir o WhatsApp';
        }
      }
    } catch (e) {
      // In a real app, show a toast or alert
      print('Erro ao abrir o WhatsApp: $e');
    }
  }

  static Future<void> sendChecklist(Checklist checklist, Client client) async {
    StringBuffer msg = StringBuffer();
    msg.writeln('Olá, *${client.name}*!');
    msg.writeln('Segue o relatório do seu Checklist Técnico nº ${checklist.id}:');
    msg.writeln('');
    
    msg.writeln('*Equipamento*: ${checklist.equipmentName}');
    msg.writeln('*Local*: ${checklist.equipmentLocation}');
    msg.writeln('');
    
    msg.writeln('*Itens Inspecionados*:');
    if (checklist.items.isEmpty) {
      msg.writeln('Nenhum item adicionado à lista.');
    } else {
      for (var item in checklist.items) {
        String status = item.isOk ? '✅ OK' : '❌ NÃO OK';
        msg.writeln('• ${item.description}: $status');
      }
    }
    
    msg.writeln('');
    msg.writeln('*Laudo Técnico / Observações*:');
    msg.writeln(checklist.observations);
    msg.writeln('');
    msg.writeln('Data: ${checklist.createdAt}');
    msg.writeln('Qualquer dúvida, estou à disposição!');

    String cleanNumber = _cleanPhone(client.phone);
    if (cleanNumber.length == 10 || cleanNumber.length == 11) {
      cleanNumber = '55$cleanNumber';
    }

    final String encodedMsg = Uri.encodeComponent(msg.toString());
    final Uri whatsappUri = Uri.parse('whatsapp://send?phone=$cleanNumber&text=$encodedMsg');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri);
      } else {
        final Uri webUri = Uri.parse('https://wa.me/$cleanNumber?text=$encodedMsg');
        if (await canLaunchUrl(webUri)) {
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        } else {
           throw 'Não foi possível abrir o WhatsApp';
        }
      }
    } catch (e) {
      print('Erro ao abrir o WhatsApp: $e');
    }
  }
}
