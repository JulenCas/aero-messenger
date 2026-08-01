import 'package:aero_messenger/core/utils/identifiers.dart';
import 'package:aero_messenger/features/auth/domain/registration_validator.dart';
import 'package:aero_messenger/features/messaging/domain/message.dart';
import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:flutter_test/flutter_test.dart';
void main(){group('domain',(){test('normalizes usernames',()=>expect(normalizeUsername(' Aero.User '),'aero.user'));test('builds deterministic direct chat ids',(){expect(directChatId('z','a'),'a_z');expect(directChatId('a','z'),directChatId('z','a'));});test('validates registration',()=>expect(validateRegistration(username:'ab',email:'bad',password:'short',confirmation:'other',acceptedTerms:false),containsAll(RegistrationError.values)));test('converts presence safely',(){expect(PresenceStatus.fromValue('away'),PresenceStatus.away);expect(PresenceStatus.fromValue('unknown'),PresenceStatus.offline);});test('message round-trip fields',(){final m=ChatMessage(id:'1',chatId:'c',senderId:'u',type:MessageType.audio,clientCreatedAt:DateTime(2026),durationMs:1200);final map=m.toMap();expect(map['type'],'audio');expect(map['durationMs'],1200);});});}
