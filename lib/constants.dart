import 'package:flutter/material.dart';

// Couleurs basées sur les maquettes Figma (Page 3)
const Color primaryColor = Color(0xFF44388C); // #44388C (Violet foncé)
const Color secondaryColor = Color(0xFF655209); // #655209 (Vert/Marron - peu utilisé dans la maquette, je vais privilégier accentColor pour l'action)
const Color accentColor = Color(0xFFF25E7A); // #F25E7A (Rose/Rouge vif)
const Color whiteColor = Colors.white;
const Color greyColor = Color.fromARGB(255, 209, 209, 209);
const Color cardColor = Colors.white; // Fond des cartes

// Style du titre SAFARI
const TextStyle safariTitleStyle = TextStyle(
  fontFamily: 'Arial', // Remplacez par une police personnalisée si disponible
  fontSize: 32,
  fontWeight: FontWeight.bold,
  color: whiteColor,
  shadows: [
    Shadow(
      blurRadius: 10.0,
      color: Colors.black38,
      offset: Offset(2.0, 2.0),
    ),
  ],
);

// Style des champs de formulaire
const InputDecoration safariInputDecoration = InputDecoration(
  filled: true,
  fillColor: cardColor,
  contentPadding: EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(8.0)),
    borderSide: BorderSide.none,
  ),
  hintStyle: TextStyle(color: Colors.grey),
);

const LinearGradient backgroundGradient = LinearGradient(
  colors: [accentColor, primaryColor],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

ButtonStyle primaryButtonStyle() {
  return ElevatedButton.styleFrom(
    backgroundColor: accentColor,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );
}