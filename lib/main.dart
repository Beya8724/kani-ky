import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod



// ==================== ADMIN IMPORTS ====================

import 'package:cafe_system_new/admin/admin_login.dart';

import 'package:cafe_system_new/admin/admin_panel.dart';



// ==================== USER IMPORTS =====================

import 'package:cafe_system_new/user/login.dart';

import 'package:cafe_system_new/user/register.dart';

import 'package:cafe_system_new/user/menu.dart';

import 'package:cafe_system_new/user/cart.dart';

import 'package:cafe_system_new/user/checkout.dart';

import 'package:cafe_system_new/user/order_history.dart';

import 'package:cafe_system_new/user/track_order.dart';

import 'package:cafe_system_new/user/payment.dart';

import 'package:cafe_system_new/user/rate_drink.dart';

// NOTE: 'drink_details.dart' was imported but not added to routes. We will add it.

import 'package:cafe_system_new/user/drink_details.dart';



// =================================================================

// MAIN FUNCTION: Supabase, Initialization, and Riverpod Setup

// =================================================================



Future<void> main() async {

 // 1. Ensure Flutter binding is initialized

 WidgetsFlutterBinding.ensureInitialized();



 // 2. Initialize Supabase

 await Supabase.initialize(

  url: 'https://xzgiapfajdlbdrbhgdrm.supabase.co',

  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inh6Z2lhcGZhamRsYmRyYmhnZHJtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU2MzI5NzgsImV4cCI6MjA4MTIwODk3OH0.1PFxRVoCRenUtqmKFXcAWxJBFLeL9-WTfqNchQtuU7c',

 );

 

 // NOTE: This signOut is usually for development/testing purposes.

 // In production, you might check if a session exists instead.

 await Supabase.instance.client.auth.signOut();



 // 3. Run the app wrapped in ProviderScope

 runApp(

  const ProviderScope( // Required for all Riverpod state management

   child: MyApp(),

  ),

 );

}



// =================================================================

// MY APP WIDGET: Theme and Routing Setup

// =================================================================



class MyApp extends StatelessWidget {

 const MyApp({super.key});



 @override

 Widget build(BuildContext context) {

  return MaterialApp(

   debugShowCheckedModeBanner: false,

   title: 'Brew Bliss Cafe',



   theme: ThemeData(

    brightness: Brightness.dark,

    colorScheme: ColorScheme.fromSeed(

     seedColor: const Color(0xFFD4A056), // Your main gold/brown color

     brightness: Brightness.dark,

    ),

    useMaterial3: true,

   ),



   // Initial route: The starting screen when the app opens

   initialRoute: '/userLogin',



   routes: {

    // ================= ADMIN ROUTES =================

    '/adminLogin': (_) => const AdminLogin(),

    '/adminPanel': (_) => const AdminPanel(),



    // ================= USER ROUTES =================

    '/userLogin': (_) => const UserLogin(),

    '/register': (_) => const Register(),

    '/menu': (_) => const MenuPage(),

    

    // Detailed Pages (often requires arguments, but defined here)

    '/drinkDetails': (_) => const DrinkDetails(), // Added the imported screen

    

    // Checkout Flow

    '/cart': (_) => const Cart(),

    '/checkout': (_) => const Checkout(),

    '/payment': (_) => const Payment(),

    

    // Post-Order & History

    '/orderHistory': (_) => const OrderHistory(),

    '/trackOrder': (_) => const TrackOrder(),

    '/rateDrink': (_) => const RateDrink(),

   },

   

   // OPTIONAL: Define the onGenerateRoute for routes that require arguments

   // e.g., navigating to /drinkDetails with a specific Drink object.

   // onGenerateRoute: (settings) {

   // if (settings.name == '/drinkDetails') {

   //  final args = settings.arguments as Drink; // Assuming 'Drink' model

   //  return MaterialPageRoute(

   //   builder: (context) {

   //    return DrinkDetails(drink: args);

   //   },

   //  );

   // }

   // return null; 

   // },

  );

 }

}

