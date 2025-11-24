import 'package:flutter/material.dart';

class RescueGuidePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Guide de Sauvetage'),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade800, Colors.blue.shade400],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildSection(
                'Numéros d\'Urgence',
                [
                  _buildEmergencyContact('SAMU', '190', Icons.local_hospital),
                  _buildEmergencyContact('Pompiers', '198', Icons.fire_truck),
                  _buildEmergencyContact('Police', '197', Icons.local_police),
                ],
              ),
              _buildSection(
                'Signes de Noyade',
                [
                  _buildInfoCard(
                    'Signes Physiques',
                    '• Tête basse dans l\'eau\n'
                        '• Bouche au niveau de l\'eau\n'
                        '• Yeux vitreux ou fermés\n'
                        '• Cheveux sur le front ou les yeux\n'
                        '• Mouvements de pédalage verticaux',
                    Icons.warning,
                    Colors.orange,
                  ),
                  _buildInfoCard(
                    'Comportements',
                    '• Silence\n'
                        '• Incapacité à appeler à l\'aide\n'
                        '• Difficulté à respirer\n'
                        '• Hyperventilation\n'
                        '• Tentatives de nager sans avancer',
                    Icons.psychology,
                    Colors.red,
                  ),
                ],
              ),
              _buildSection(
                'Protocole de Sauvetage',
                [
                  _buildProtocolStep(
                    '1. Évaluation',
                    'Évaluez rapidement la situation et les risques',
                    Icons.search,
                  ),
                  _buildProtocolStep(
                    '2. Alerte',
                    'Alertez les secours et demandez de l\'aide',
                    Icons.notification_important,
                  ),
                  _buildProtocolStep(
                    '3. Approche',
                    'Approchez la victime par l\'arrière avec un support flottant',
                    Icons.directions_run,
                  ),
                  _buildProtocolStep(
                    '4. Sécurisation',
                    'Stabilisez et sécurisez la victime',
                    Icons.security,
                  ),
                  _buildProtocolStep(
                    '5. Extraction',
                    'Sortez la victime de l\'eau en protégeant sa colonne vertébrale',
                    Icons.exit_to_app,
                  ),
                ],
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildEmergencyContact(String title, String number, IconData icon) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text(number),
        trailing: IconButton(
          icon: Icon(Icons.phone),
          onPressed: () {
            // Implement phone call functionality
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, IconData icon, Color color) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }

  Widget _buildProtocolStep(String title, String description, IconData icon) {
    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title),
        subtitle: Text(description),
      ),
    );
  }
}