import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 
import '../Utils/app_colors.dart'; 
import  '../../services/center_service.dart';
// Adicione as importações necessárias para o Ponto de Coleta
import 'dart:async'; 

// ----------------------------------------------------
// 1. CampaignsScreen (Lista e Funções de Gerenciamento)
// ----------------------------------------------------

class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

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
            'lib/assets/logo_triangulo.png', // Verifique o caminho
            height: 50,
          ),
        ),
      ),
    );
  }

  void _showCampaignForm(BuildContext context, {DocumentSnapshot? document}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: CampaignForm(document: document),
      ),
    );
  }

  Future<void> _toggleCampaignStatus(String docId, bool currentStatus) async {
    try {
      await FirebaseFirestore.instance.collection('campanhas').doc(docId).update({
        'ativo': !currentStatus,
      });
    } catch (e) {
      print('Erro ao alterar status da campanha: $e');
    }
  }

  Future<void> _deleteCampaign(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('campanhas').doc(docId).delete();
    } catch (e) {
      print('Erro ao excluir campanha: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.headerBlue,
      body: Column(
        children: [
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
                      'Gerenciar Campanhas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  
                  // LISTA DE CAMPANHAS
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('campanhas').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.navSelected));
                        }
                        if (snapshot.hasError) {
                          return Center(child: Text('Erro: ${snapshot.error}'));
                        }
                        
                        final docs = snapshot.data?.docs ?? [];
                        if (docs.isEmpty) {
                          return const Center(child: Text('Nenhuma campanha cadastrada.', style: TextStyle(color: AppColors.textSecondary)));
                        }

                        return ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data = docs[index].data() as Map<String, dynamic>;
                            final titulo = data['titulo'] ?? 'Campanha Sem Título';
                            final ativo = data['ativo'] ?? false;
                            
                            // Mostra apenas o título e a descrição
                            final subtitleText = data['descricao'] ?? 'Sem descrição.';

                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                              elevation: 2,
                              color: ativo ? Colors.white : Colors.grey[100],
                              child: ListTile(
                                isThreeLine: true,
                                leading: CircleAvatar(
                                  backgroundColor: ativo ? AppColors.navSelected : Colors.grey,
                                  child: Icon(ativo ? Icons.check : Icons.close, color: Colors.white),
                                ),
                                title: Text(
                                  titulo, 
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold, 
                                    decoration: ativo ? TextDecoration.none : TextDecoration.lineThrough,
                                    color: ativo ? AppColors.textPrimary : AppColors.textSecondary,
                                  )
                                ),
                                subtitle: Text(subtitleText, maxLines: 2, overflow: TextOverflow.ellipsis), 
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Botão de Inativar/Ativar
                                    IconButton(
                                      icon: Icon(
                                        ativo ? Icons.visibility_off : Icons.visibility,
                                        color: ativo ? Colors.orange : Colors.green,
                                      ),
                                      onPressed: () {
                                        _toggleCampaignStatus(docs[index].id, ativo);
                                      },
                                      tooltip: ativo ? 'Inativar Campanha' : 'Ativar Campanha',
                                    ),
                                    // Botão de Editar
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _showCampaignForm(context, document: docs[index]),
                                    ),
                                    // Botão de Excluir
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () async {
                                        bool? confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Confirmar Exclusão'),
                                            content: Text('Tem certeza que deseja excluir a campanha: $titulo?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
                                              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await _deleteCampaign(docs[index].id);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCampaignForm(context),
        backgroundColor: AppColors.navSelected,
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Adicionar Campanha',
      ),
    );
  }
}

// ----------------------------------------------------
// 2. 🎯 Widget de Formulário (CampaignForm)
// ----------------------------------------------------

// Modelo simples para o ponto de coleta
class PontoColeta {
  final String id;
  final String nome;
  PontoColeta({required this.id, required this.nome});
}

class CampaignForm extends StatefulWidget {
  final DocumentSnapshot? document;

  const CampaignForm({super.key, this.document});

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  final _formKey = GlobalKey<FormState>();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late bool _ativo; 
  
  DateTime? _dataInicio;
  DateTime? _dataFim;
  String? _selectedPontoId; // ID do ponto que será salvo no Firebase

  List<PontoColeta> _pontosColeta = [];
  PontoColeta? _selectedPonto; // Objeto selecionado no dropdown
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // 🎯 INICIALIZAÇÃO DE DADOS PARA EDIÇÃO
    final data = widget.document?.data() as Map<String, dynamic>?;
    
    _titleController = TextEditingController(text: data?['titulo'] ?? '');
    _descriptionController = TextEditingController(text: data?['descricao'] ?? '');
    _ativo = data?['ativo'] ?? true; 
    
    // Inicialização das datas (Timestamp para DateTime)
    if (data?['data_inicio'] is Timestamp) {
      _dataInicio = (data!['data_inicio'] as Timestamp).toDate();
    }
    if (data?['data_fim'] is Timestamp) {
      _dataFim = (data!['data_fim'] as Timestamp).toDate();
    }
    
    // Inicialização do Ponto de Coleta
    _selectedPontoId = data?['ponto_coleta_id'] as String?;
    
    _fetchPontosColeta(); // Inicia a busca dos pontos
  }

  // FUNÇÃO PARA BUSCAR PONTOS DE COLETA (Corrigido para usar a coleção 'coletas')
  Future<void> _fetchPontosColeta() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // 🚨 USANDO A COLEÇÃO 'coletas' como na sua tela de pontos
      final snapshot = await FirebaseFirestore.instance.collection('coletas').get();
      
      setState(() {
        _pontosColeta = snapshot.docs.map((doc) {
          final data = doc.data();
          return PontoColeta(
            id: doc.id,
            nome: data['nome'] ?? 'Ponto Sem Nome', // Assumindo 'nome' é o campo
          );
        }).toList();

        // 🎯 LÓGICA DE PRÉ-SELEÇÃO DE DADOS AO EDITAR
        if (_selectedPontoId != null) {
          _selectedPonto = _pontosColeta.firstWhere(
            (p) => p.id == _selectedPontoId,
            // Fallback: Se não for encontrado, usa o primeiro ponto da lista (se houver)
            orElse: () => _pontosColeta.isNotEmpty ? _pontosColeta.first : null!, 
          );
           // Garante que o ID e o objeto selecionado estejam sincronizados
           _selectedPontoId = _selectedPonto?.id;
        } else if (_pontosColeta.isNotEmpty) {
           // Se for novo, inicializa com o primeiro ponto
          _selectedPonto = _pontosColeta.first;
          _selectedPontoId = _pontosColeta.first.id;
        }
      });
    } catch (e) {
      print('Erro ao buscar pontos de coleta (coletas): $e');
    } finally {
       setState(() {
        _isLoading = false;
      });
    }
  }

  // FUNÇÃO PARA SELECIONAR DATA
  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initialDate = isStart ? (_dataInicio ?? DateTime.now()) : (_dataFim ?? (_dataInicio ?? DateTime.now()).add(const Duration(days: 7)));
    final firstDate = DateTime.now().subtract(const Duration(days: 365));
    final lastDate = DateTime.now().add(const Duration(days: 365 * 5));

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      locale: const Locale('pt', 'BR'),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _dataInicio = picked;
          if (_dataFim != null && _dataFim!.isBefore(picked)) {
            _dataFim = picked.add(const Duration(days: 7));
          }
        } else {
          _dataFim = picked;
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveCampaign() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_dataInicio == null || _dataFim == null || _dataFim!.isBefore(_dataInicio!)) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verifique as datas. O Fim não pode ser anterior ao Início.')),
      );
      return;
    }
    // Verifica se _selectedPonto é nulo, o que implica que _selectedPontoId também será.
    if (_selectedPonto == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione um ponto de coleta.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final docId = widget.document?.id;
      final isUpdating = docId != null;
      
      final data = {
        'titulo': _titleController.text.trim(),
        'descricao': _descriptionController.text.trim(),
        'ativo': _ativo, 
        'inicio': Timestamp.fromDate(_dataInicio!),
        'fim': Timestamp.fromDate(_dataFim!),
        // Campos que referenciam o ponto de coleta
        'idColetas': [_selectedPonto!.id],
        'ponto_coleta_nome': _selectedPonto!.nome, 
        'updated_at': FieldValue.serverTimestamp(),
      };
      
      if (isUpdating) {
        await FirebaseFirestore.instance.collection('campanhas').doc(docId).update(data);
      } else {
        data['created_at'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('campanhas').add(data);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Campanha ${isUpdating ? 'atualizada' : 'cadastrada'} com sucesso!')),
      );

    } catch (e) {
      print('Erro ao salvar campanha: $e');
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
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          top: 20.0,
          left: 20.0,
          right: 20.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.0, 
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isUpdating ? 'Editar Campanha' : 'Nova Campanha',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Título da Campanha',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira o título.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição Detalhada',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, insira a descrição.';
                  }
                  return null;
                },
                maxLines: 4,
              ),
              const SizedBox(height: 15),

              // 🎯 CAMPO DE SELEÇÃO DE PONTO DE COLETA
              if (_isLoading)
                 const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Center(child: CircularProgressIndicator(color: AppColors.navSelected)),
                )
              else if (_pontosColeta.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: Center(
                    child: Text(
                      "⚠️ Não há pontos de coleta cadastrados.", 
                      style: TextStyle(color: Colors.red, fontStyle: FontStyle.italic)
                    ),
                  ),
                )
              else
                DropdownButtonFormField<PontoColeta>(
                  decoration: const InputDecoration(
                    labelText: 'Ponto de Coleta Associado',
                    border: OutlineInputBorder(),
                  ),
                  value: _selectedPonto,
                  items: _pontosColeta.map((PontoColeta ponto) {
                    return DropdownMenuItem<PontoColeta>(
                      value: ponto,
                      child: Text(ponto.nome),
                    );
                  }).toList(),
                  onChanged: (PontoColeta? newValue) {
                    setState(() {
                      _selectedPonto = newValue;
                      _selectedPontoId = newValue?.id;
                    });
                  },
                  validator: (value) => value == null ? 'Selecione um ponto de coleta.' : null,
                ),
              const SizedBox(height: 15),
              
              // 🎯 CAMPO DE SELEÇÃO DE DATA DE INÍCIO E FIM
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data de Início',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _dataInicio == null ? 'Selecione a Data' : _dateFormat.format(_dataInicio!),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data de Fim',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _dataFim == null ? 'Selecione a Data' : _dateFormat.format(_dataFim!),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Toggle para ativo/Inativo
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Campanha Ativa:', style: TextStyle(fontSize: 16)),
                  Switch(
                    value: _ativo,
                    onChanged: (bool newValue) {
                      setState(() {
                        _ativo = newValue;
                      });
                    },
                    activeColor: AppColors.navSelected,
                  ),
                ],
              ),
              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: _isLoading ? null : _saveCampaign,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navSelected,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : Text(
                        isUpdating ? 'Salvar Alterações' : 'Adicionar Campanha', 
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