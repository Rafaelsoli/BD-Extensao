import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart'; // Pacote para Geocodificação
import 'package:image_picker/image_picker.dart'; // Pacote para imagem
import 'package:firebase_storage/firebase_storage.dart'; // Pacote para Storage
import '../Utils/app_colors.dart'; 
// Importe outras dependências necessárias

// Lista predefinida de tipos de doação
const List<String> availableDonationTypes = [
  'Roupas',
  'Alimentos Não Perecíveis',
  'Higiene Pessoal',
  'Brinquedos',
  'Materiais Escolares',
  'Móveis',
];

// ----------------------------------------------------
// 1. CollectionPointsScreen (Visualização e Gerenciamento)
// (Não alterado, pois sua lógica de listagem estava correta)
// ----------------------------------------------------

class CollectionPointsScreen extends StatelessWidget {
  const CollectionPointsScreen({super.key});

  Widget _buildCustomHeader() {
    return Container(
      height: 140, 
      color: AppColors.headerBlue,
      alignment: Alignment.center,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Image.asset(
            'lib/assets/logo_triangulo.png', 
            height: 50,
          ),
        ),
      ),
    );
  }

  void _showCollectionPointForm(BuildContext context, {DocumentSnapshot? document}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        // Ajusta o padding para o teclado
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: CollectionPointForm(document: document),
      ),
    );
  }

  Future<void> _deleteCollectionPoint(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('coletas').doc(docId).delete();
      // Opcional: Adicionar lógica para excluir imagem do Storage
    } catch (e) {
      print('Erro ao excluir ponto de coleta: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... Código do build() permanece o mesmo para listagem
    return Scaffold(
      backgroundColor: AppColors.headerBlue,
      body: Column(
        children: [
          // HEADER (com botão de voltar)
          Stack(
            children: [
              _buildCustomHeader(),
              Positioned(
                top: 40,
                left: 0,
                child: SafeArea(
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),

          // CONTEÚDO PRINCIPAL
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 15),
                    child: Text(
                      '📍 Gerenciar Pontos de Coleta',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  
                  // LISTA DE PONTOS DE COLETA
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('coletas').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.navSelected));
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text('Erro: ${snapshot.error}'));
                        }
                        
                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const Center(child: Text('Nenhum ponto de coleta cadastrado.', style: TextStyle(color: AppColors.textSecondary)));
                        }

                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data = docs[index].data() as Map<String, dynamic>;
                            final nome = data['nome'] ?? 'Ponto de Coleta Sem Nome';
                            final address = data['address'] ?? 'Endereço Indisponível';
                            final types = (data['tipos_doacao'] as List<dynamic>? ?? []).join(', ');

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                              elevation: 2,
                              child: ListTile(
                                leading: const Icon(Icons.pin_drop, color: AppColors.navSelected),
                                title: Text(nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('$address\nTipos: $types'),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _showCollectionPointForm(context, document: docs[index]),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        bool? confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Confirmar Exclusão'),
                                            content: Text('Tem certeza que deseja excluir o ponto: $nome?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
                                              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await _deleteCollectionPoint(docs[index].id);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Botão flutuante para adicionar novo ponto
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCollectionPointForm(context),
        backgroundColor: AppColors.navSelected,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Adicionar Ponto de Coleta',
      ),
    );
  }
}


// ----------------------------------------------------
// 2. 🎯 Widget de Formulário para Adicionar/Editar Ponto de Coleta
// ----------------------------------------------------

class CollectionPointForm extends StatefulWidget {
  final DocumentSnapshot? document;

  const CollectionPointForm({super.key, this.document});

  @override
  State<CollectionPointForm> createState() => _CollectionPointFormState();
}

class _CollectionPointFormState extends State<CollectionPointForm> {
  final _formKey = GlobalKey<FormState>();
  
  // Controladores de Texto
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _hoursController;
  late TextEditingController _cepController;
  late TextEditingController _numberController;
  late TextEditingController _addressController; 
  
  // Localização
  double? _latitude;
  double? _longitude;

  // Imagem e Categorias
  XFile? _pickedImage;
  String? _currentImageUrl;
  Set<String> _selectedDonationTypes = {}; // Usamos Set para seleção múltipla
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final data = widget.document?.data() as Map<String, dynamic>?;
    
    // Inicializa Controladores
    _nameController = TextEditingController(text: data?['nome'] ?? '');
    _descriptionController = TextEditingController(text: data?['descricao'] ?? '');
    _hoursController = TextEditingController(text: data?['horario_funcionamento'] ?? '');
    _cepController = TextEditingController(); // Inicializado vazio
    _numberController = TextEditingController(); // Inicializado vazio
    // Inicializa Endereço, Lat/Lng (CEP e Número não são persistidos, apenas o resultado)
    _addressController = TextEditingController(text: data?['address'] ?? '');
    _latitude = data?['latitude'] as double?;
    _longitude = data?['longitude'] as double?;
    
    // Inicializa Imagem e Tipos de Doação
    _currentImageUrl = data?['image_url'] as String?;
    _selectedDonationTypes = Set<String>.from(data?['tipos_doacao'] ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _hoursController.dispose();
    _cepController.dispose();
    _numberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------
  // Funções de Utilitário
  // ----------------------------------------------------

  // 🌍 1. GEOLOCALIZAÇÃO: Converte CEP/Número em Lat/Lng e Endereço Completo
  Future<void> _geocodeAddress() async {
    if (_cepController.text.isEmpty || _numberController.text.isEmpty) {
      return;
    }
    
    setState(() {
      _isLoading = true;
    });

    final addressQuery = 'CEP ${_cepController.text}, N° ${_numberController.text}, Brasil';

    try {
      // O pacote geocoding funciona melhor com um endereço completo
      // Nota: A precisão depende do serviço de geocodificação subjacente (Google Maps)
      List<Location> locations = await locationFromAddress(addressQuery);
      
      if (locations.isNotEmpty) {
        final firstLocation = locations.first;
        
        // Geocodificação Reversa para obter o endereço formatado
        List<Placemark> placemarks = await placemarkFromCoordinates(
          firstLocation.latitude, 
          firstLocation.longitude,
        );
        
        final placemark = placemarks.first;
        final fullAddress = '${placemark.street}, ${placemark.subLocality}, ${placemark.locality} - ${placemark.administrativeArea}, ${placemark.postalCode}, ${placemark.country}';

        setState(() {
          _latitude = firstLocation.latitude;
          _longitude = firstLocation.longitude;
          _addressController.text = fullAddress;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Localização encontrada com sucesso!')),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível encontrar o endereço para o CEP/Número fornecido.')),
        );
      }
    } catch (e) {
      print('Erro de geocodificação: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao buscar localização: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 🖼️ 2. IMAGEM: Seleciona do dispositivo
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _pickedImage = pickedFile;
        // Limpa a URL antiga ao selecionar uma nova imagem
        _currentImageUrl = null; 
      });
    }
  }
  
  // ☁️ 3. STORAGE: Upload da imagem
  Future<String?> _uploadImage(String docId) async {
    if (_pickedImage == null) {
      return _currentImageUrl; // Retorna a URL existente se não houver nova imagem
    }

    try {
      final file = File(_pickedImage!.path);
      final storageRef = FirebaseStorage.instance.ref().child('coleta_images/$docId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      
      final uploadTask = storageRef.putFile(file);
      final snapshot = await uploadTask.whenComplete(() {});
      
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Erro ao fazer upload da imagem: $e');
      return null;
    }
  }

  // ----------------------------------------------------
  // Salvar Ponto de Coleta
  // ----------------------------------------------------

  Future<void> _saveCollectionPoint() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, localize o endereço usando o botão de busca.')),
      );
      return;
    }
    
    if (_selectedDonationTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione pelo menos um Tipo de Doação.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });
    
    String? docId = widget.document?.id;
    final isUpdating = docId != null;

    try {
      // 1. Crie o documento (ou obtenha o ID) ANTES de subir a imagem
      if (!isUpdating) {
        // Cria um documento com um ID temporário se for novo
        docId = FirebaseFirestore.instance.collection('coletas').doc().id;
      }
      
      // 2. Upload da Imagem
      final imageUrl = await _uploadImage(docId!);

      // 3. Salva os dados
      final data = {
        'nome': _nameController.text.trim(),
        'descricao': _descriptionController.text.trim(),
        'horario_funcionamento': _hoursController.text.trim(),
        'address': _addressController.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
        'tipos_doacao': _selectedDonationTypes.toList(), // Salva a lista de tipos
        'image_url': imageUrl, // Salva a URL da imagem
        'updated_at': FieldValue.serverTimestamp(),
      };
      
      if (isUpdating) {
        // Atualizar
        await FirebaseFirestore.instance.collection('coletas').doc(docId).update(data);
      } else {
        // Criar
        data['created_at'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('coletas').doc(docId).set(data);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ponto de coleta ${isUpdating ? 'atualizado' : 'cadastrado'} com sucesso!')),
      );

    } catch (e) {
      print('Erro ao salvar ponto de coleta: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdating = widget.document != null;
    
    // Inicialização tardia dos controladores de CEP/Número para não preencher ao editar
    if (_cepController == null) {
      _cepController = TextEditingController();
    }
    if (_numberController == null) {
      _numberController = TextEditingController();
    }
    
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isUpdating ? 'Editar Ponto de Coleta' : 'Novo Ponto de Coleta',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),
              
              // 1. Nome do Ponto
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome do Ponto', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor, insira o nome.' : null,
              ),
              const SizedBox(height: 15),

              // 2. Descrição
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor, insira a descrição.' : null,
                maxLines: 3,
              ),
              const SizedBox(height: 15),

              // 3. Horário de Funcionamento
              TextFormField(
                controller: _hoursController,
                decoration: const InputDecoration(labelText: 'Horário de Funcionamento (Ex: Seg-Sex 9h-17h)', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'Por favor, insira o horário.' : null,
              ),
              const SizedBox(height: 25),

              // --- LOCALIZAÇÃO (CEP, NÚMERO e BOTÃO DE BUSCA) ---
              const Text('Localização (Busca por CEP)', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cepController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'CEP', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 100,
                    child: TextFormField(
                      controller: _numberController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Número', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    icon: _isLoading ? 
                      const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : 
                      const Icon(Icons.search, color: AppColors.navSelected),
                    onPressed: _isLoading ? null : _geocodeAddress,
                    tooltip: 'Buscar Endereço',
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // 4. Endereço Completo (Preenchido automaticamente/manualmente)
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Endereço Completo', border: OutlineInputBorder()),
                validator: (value) => (value == null || value.isEmpty) ? 'O endereço não pode estar vazio.' : null,
                maxLines: 2,
              ),
              const SizedBox(height: 10),

              // Exibe Lat/Lng (apenas para visualização/confirmação)
              Text(
                _latitude != null ? 'Latitude: ${_latitude!.toStringAsFixed(6)}, Longitude: ${_longitude!.toStringAsFixed(6)}' : 'Aguardando geolocalização...', 
                style: TextStyle(fontSize: 12, color: _latitude != null ? AppColors.textPrimary : Colors.orange),
              ),
              const SizedBox(height: 25),

              // --- TIPOS DE DOAÇÃO (CHIPS) ---
              const Text('Tipos de Doação Aceitos', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              
              Wrap(
                spacing: 8.0,
                children: availableDonationTypes.map((type) {
                  final isSelected = _selectedDonationTypes.contains(type);
                  return FilterChip(
                    label: Text(type),
                    selected: isSelected,
                    selectedColor: AppColors.navSelected.withOpacity(0.7),
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimary),
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedDonationTypes.add(type);
                        } else {
                          _selectedDonationTypes.remove(type);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 25),
              
              // --- IMAGEM ---
              const Text('Imagem do Ponto de Coleta', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Selecionar Imagem'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200], foregroundColor: AppColors.textPrimary),
                  ),
                  const SizedBox(width: 10),
                  if (_pickedImage != null)
                    Expanded(child: Text('Nova imagem selecionada: ${_pickedImage!.name}', overflow: TextOverflow.ellipsis))
                  else if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty)
                    Expanded(child: Text('Imagem atual já salva.', overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.green)))
                  else
                    const Expanded(child: Text('Nenhuma imagem selecionada.', style: TextStyle(color: AppColors.textSecondary))),
                ],
              ),
              
              if (_currentImageUrl != null && _pickedImage == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Image.network(
                    _currentImageUrl!, 
                    height: 100, 
                    width: 100, 
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 25),

              // --- BOTÃO SALVAR ---
              ElevatedButton(
                onPressed: _isLoading ? null : _saveCollectionPoint,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navSelected,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : Text(
                        isUpdating ? 'Salvar Alterações' : 'Adicionar Ponto', 
                        style: const TextStyle(fontSize: 16, color: Colors.white)
                      ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}