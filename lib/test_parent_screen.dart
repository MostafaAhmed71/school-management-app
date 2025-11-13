import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/firebase_service.dart';
import 'providers/subject_provider.dart';
import 'providers/parent_observation_request_provider.dart';
import 'screens/public/parent_observation_request_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await FirebaseService.initialize();
  
  runApp(const TestParentScreenApp());
}

class TestParentScreenApp extends StatelessWidget {
  const TestParentScreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SubjectProvider()),
        ChangeNotifierProvider(create: (_) => ParentObservationRequestProvider()),
      ],
      child: MaterialApp(
        title: 'اختبار شاشة طلب الملاحظة',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const ParentObservationRequestScreen(),
      ),
    );
  }
}

