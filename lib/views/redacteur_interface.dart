import 'package:flutter/material.dart';

import '../modele/redacteur.dart';
import '../services/database_manager.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final DatabaseManager _databaseManager = DatabaseManager();

  List<Redacteur> _redacteurs = [];
  List<Redacteur> _filteredRedacteurs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applySearchFilter);
    _loadRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRedacteurs() async {
    final redacteurs = await _databaseManager.getAllRedacteurs();
    setState(() {
      _redacteurs = redacteurs;
      _filteredRedacteurs = _applyFilter(redacteurs, _searchController.text);
      _isLoading = false;
    });
  }

  Future<void> _clearFields() async {
    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
  }

  List<Redacteur> _applyFilter(List<Redacteur> redacteurs, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return redacteurs;
    }
    return redacteurs.where((redacteur) {
      return redacteur.nom.toLowerCase().contains(normalizedQuery) ||
          redacteur.prenom.toLowerCase().contains(normalizedQuery) ||
          redacteur.email.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  void _applySearchFilter() {
    setState(() {
      _filteredRedacteurs = _applyFilter(_redacteurs, _searchController.text);
    });
  }

  bool _isEmailValid(String email) {
    final RegExp regex = RegExp(
      r"^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}",
    );
    return regex.hasMatch(email);
  }

  Future<void> _addRedacteur() async {
    final String nom = _nomController.text.trim();
    final String prenom = _prenomController.text.trim();
    final String email = _emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      _showSnackBar('Veuillez remplir tous les champs.');
      return;
    }

    if (!_isEmailValid(email)) {
      _showSnackBar('Veuillez saisir une adresse email valide.');
      return;
    }

    final redacteur = Redacteur.withoutId(
      nom: nom,
      prenom: prenom,
      email: email,
    );

    await _databaseManager.insertRedacteur(redacteur);
    await _clearFields();
    await _loadRedacteurs();
    _showSnackBar('Rédacteur ajouté avec succès.');
  }

  Future<void> _editRedacteur(Redacteur redacteur) async {
    final TextEditingController nomController = TextEditingController(text: redacteur.nom);
    final TextEditingController prenomController = TextEditingController(text: redacteur.prenom);
    final TextEditingController emailController = TextEditingController(text: redacteur.email);

    final bool? updated = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Modifier le rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                final String updatedNom = nomController.text.trim();
                final String updatedPrenom = prenomController.text.trim();
                final String updatedEmail = emailController.text.trim();
                if (updatedNom.isEmpty || updatedPrenom.isEmpty || updatedEmail.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez remplir tous les champs.')),
                  );
                  return;
                }

                if (!_isEmailValid(updatedEmail)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Veuillez saisir une adresse email valide.')),
                  );
                  return;
                }

                final Redacteur updatedRedacteur = Redacteur(
                  id: redacteur.id,
                  nom: updatedNom,
                  prenom: updatedPrenom,
                  email: updatedEmail,
                );
                _databaseManager.updateRedacteur(updatedRedacteur).then((_) {
                  Navigator.of(context).pop(true);
                });
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (updated == true) {
      await _loadRedacteurs();
      _showSnackBar('Rédacteur modifié.');
    }
  }

  Future<void> _confirmDelete(Redacteur redacteur) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le rédacteur'),
          content: Text('Voulez-vous vraiment supprimer ${redacteur.prenom} ${redacteur.nom} ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && redacteur.id != null) {
      await _databaseManager.deleteRedacteur(redacteur.id!);
      await _loadRedacteurs();
      _showSnackBar('Rédacteur supprimé.');
    }
  }

  Future<void> _confirmDeleteAll() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Vider tous les rédacteurs'),
          content: const Text('Voulez-vous vraiment supprimer tous les rédacteurs enregistrés ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _databaseManager.deleteAllRedacteurs();
      await _loadRedacteurs();
      _showSnackBar('Tous les rédacteurs ont été supprimés.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildForm() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _addRedacteur,
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _confirmDeleteAll,
                  icon: const Icon(Icons.delete_sweep),
                  label: const Text('Vider tout'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRedacteurItem(Redacteur redacteur) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        title: Text('${redacteur.prenom} ${redacteur.nom}'),
        subtitle: Text(redacteur.email),
        leading: const Icon(Icons.person),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _editRedacteur(redacteur),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(redacteur),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          labelText: 'Rechercher',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des rédacteurs'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildForm(),
          _buildSearchField(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRedacteurs.isEmpty
                    ? const Center(child: Text('Aucun rédacteur correspondant.'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: _filteredRedacteurs.length,
                        itemBuilder: (context, index) {
                          final redacteur = _filteredRedacteurs[index];
                          return _buildRedacteurItem(redacteur);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
