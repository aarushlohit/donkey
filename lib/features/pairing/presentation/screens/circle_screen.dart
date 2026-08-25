import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:donkey/core/theme/design_tokens.dart';
import 'package:donkey/features/mascots/data/mascot_registry.dart';
import 'package:donkey/features/pairing/data/pairing_repository.dart';
import 'package:donkey/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:donkey/features/pairing/presentation/screens/circle_permissions_screen.dart';
import 'package:donkey/shared/widgets/donkey_button.dart';

class CircleScreen extends StatelessWidget {
  const CircleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pairingRepo = context.watch<PairingRepository>();
    final liveConnections = pairingRepo.activePairings;

    // Default mock preview list if no pairings in Firebase yet
    final connections = liveConnections.isNotEmpty
        ? liveConnections.map((p) => {
              "name": p.controllerName,
              "mascot": "mimi",
              "status": p.isActive ? "ACTIVE" : p.status.toUpperCase(),
              "desc": "Can send reminders",
            }).toList()
        : [
            {
              "name": "Alex",
              "emoji": "💗",
              "mascot": "mimi",
              "status": "ACTIVE",
              "desc": "Can send reminders",
            },
            {
              "name": "Riya",
              "emoji": "🌸",
              "mascot": "bunny",
              "status": "ACTIVE",
              "desc": "Can send reminders",
            },
            {
              "name": "Sam",
              "emoji": "🐾",
              "mascot": "puppy",
              "status": "PENDING",
              "desc": "Can send reminders",
            },
          ];

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "DONKEY CIRCLE",
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: const Color(0xFF5D3A1A),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title & Subtitle Banner
              Center(
                child: Column(
                  children: [
                    Text(
                      "People you trust",
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF5D3A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Friends in your circle can send gentle reminders\nand cheer messages directly to your screen.",
                      style: GoogleFonts.quicksand(
                        fontSize: 12,
                        color: const Color(0xFF795548),
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Active Connections List (Mockup Screen #9)
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: connections.length,
                separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final c = connections[index];
                  final name = c["name"]?.toString() ?? "Alex";
                  final emoji = c["emoji"]?.toString() ?? "💗";
                  final mascotId = c["mascot"]?.toString() ?? "mimi";
                  final status = c["status"]?.toString() ?? "ACTIVE";
                  final desc = c["desc"]?.toString() ?? "Can send reminders";
                  final mascot = MascotRegistry.getById(mascotId);
                  final isActive = status == "ACTIVE";

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.r20),
                      border: Border.all(color: const Color(0xFFE8DFD8), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0x064A3728),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: mascot.lightColor,
                          child: Image.asset(mascot.assetForState('idle'), fit: BoxFit.contain),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "$name $emoji",
                                    style: GoogleFonts.fredoka(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF3E2723),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                desc,
                                style: GoogleFonts.quicksand(
                                  fontSize: 12,
                                  color: const Color(0xFF795548),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isActive ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: isActive ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CirclePermissionsScreen(userName: name),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE0D5C9), width: 1.2),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                          ),
                          child: Text(
                            "Manage",
                            style: GoogleFonts.quicksand(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF5D3A1A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              // Connect Someone Button
              DonkeyButton(
                text: "+ Connect someone",
                height: 52,
                fontSize: 15,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PairingScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
