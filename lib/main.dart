import 'package:flutter/material.dart';

void main() {
  runApp(const MonAppli());
}

class MonAppli extends StatelessWidget {
  const MonAppli({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magazine',
      debugShowCheckedModeBanner: false,
      home: const pageAccueil(),
    );
  }
}

class pageAccueil extends StatelessWidget {
  const pageAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFED25CB),
        title: Text('Magazine Infos'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Action à effectuer lorsque le bouton de menu est pressé
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Action à effectuer lorsque le bouton de recherche est pressé
            },
          ),
        ],
      ),
     body: SingleChildScrollView(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset(
        'assets/images/image.jpeg',
        width: double.infinity,
        height: 200,
        fit: BoxFit.cover,
      ),
      const PartieTitre(),
      const PartieTexte(),
      const PartieIcone(),
      const PartieRubrique(),
    ],
  ),
),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('Tu as clique dessus');
        },
        child: Text('Ajouter'),
        backgroundColor: const Color(0xFFED25CB),
        
      ),
      
    );
  }
}


 class PartieTitre extends StatelessWidget {
  const PartieTitre({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Bienvenue au magazine infos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('Votre magazine numerique votre source d\'inspiration', style: TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class PartieTexte extends StatelessWidget {
  const PartieTexte({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: const Text(
        'Magazine Infos est votre source d\'inspiration pour les dernières tendances, les conseils pratiques et les idées créatives. Découvrez des articles captivants, des interviews exclusives et des astuces pour améliorer votre quotidien.',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}

class PartieIcone extends StatelessWidget {
  const PartieIcone({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            child: Column(
              children: const [
                Icon(Icons.phone, size: 32, color: Color(0xFFED25CB)),
                SizedBox(height: 8),
                Text('TEL'),
              ],
            ),
          ),
           Container(
            child: Column(
              children: const [
                Icon(Icons.email, size: 32, color: Color(0xFFED25CB)),
                SizedBox(height: 8),
                Text('MAIL'),
              ],
            ),
          ),
           Container(
            child: Column(
              children: const [
                Icon(Icons.share, size: 32, color: Color(0xFFED25CB)),
                SizedBox(height: 8),
                Text('PARTAGE'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PartieRubrique extends StatelessWidget {
  const PartieRubrique({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.asset(
              'assets/images/image1.png',
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: Image.asset(
              'assets/images/image2.png',
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          )
        ]
      )
      
    );
  }
}


 

