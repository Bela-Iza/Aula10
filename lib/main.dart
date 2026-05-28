import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const AppAula10());
}

// APP PRINCIPAL
class AppAula10 extends StatelessWidget {
  const AppAula10({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aula 10 - Câmera e Galeria',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PerfilComFotoPage(),
    );
  }
}

// TELA PRINCIPAL
class PerfilComFotoPage extends StatefulWidget {
  const PerfilComFotoPage({super.key});

  @override
  State<PerfilComFotoPage> createState() => _PerfilComFotoPageState();
}

class _PerfilComFotoPageState extends State<PerfilComFotoPage> {
  final ImagePicker _picker = ImagePicker();

  XFile? _imagemSelecionada;
  bool _carregando = false;
  String _status = 'Nenhuma imagem selecionada.';

  // FUNÇÃO PRINCIPAL (GALERIA E CÂMERA)
  Future<void> _selecionarImagem(ImageSource origem) async {
    setState(() {
      _carregando = true;
      _status = origem == ImageSource.gallery
          ? 'Abrindo galeria...'
          : 'Abrindo câmera...';
    });

    try {
      final XFile? imagem = await _picker.pickImage(
        source: origem,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (!mounted) return;

      // USUÁRIO CANCELou
      if (imagem == null) {
        setState(() {
          _status = 'Ação cancelada. Nenhuma imagem foi selecionada.';
        });
        return;
      }

      // SUCESSO
      setState(() {
        _imagemSelecionada = imagem;
        _status = origem == ImageSource.gallery
            ? 'Imagem selecionada da galeria.'
            : 'Foto tirada com a câmera.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Imagem carregada com sucesso!')),
      );
    } catch (erro) {
      if (!mounted) return;

      // ERRO
      setState(() {
        _status = 'Erro ao carregar imagem.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $erro')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregando = false;
        });
      }
    }
  }

  // BOTÃO EXTRA (DESAFIO)
  void _limparImagem() {
    setState(() {
      _imagemSelecionada = null;
      _status = 'Imagem removida.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil com Foto'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _limparImagem,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PreviewImagem(imagem: _imagemSelecionada),
            const SizedBox(height: 16),

            // STATUS
            Text(
              _status,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // LOADING OU BOTÕES
            if (_carregando)
              const Center(child: CircularProgressIndicator())
            else
              _BotoesImagem(
                aoAbrirGaleria: () =>
                    _selecionarImagem(ImageSource.gallery),
                aoAbrirCamera: () =>
                    _selecionarImagem(ImageSource.camera),
              ),
          ],
        ),
      ),
    );
  }
}

// PREVIEW DA IMAGEM
class _PreviewImagem extends StatelessWidget {
  const _PreviewImagem({required this.imagem});

  final XFile? imagem;

  @override
  Widget build(BuildContext context) {
    if (imagem == null) {
      return Container(
        height: 260,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: const Text('Preview da imagem'),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(
        File(imagem!.path),
        height: 260,
        fit: BoxFit.cover,
      ),
    );
  }
}

// BOTÕES
class _BotoesImagem extends StatelessWidget {
  const _BotoesImagem({
    required this.aoAbrirGaleria,
    required this.aoAbrirCamera,
  });

  final VoidCallback aoAbrirGaleria;
  final VoidCallback aoAbrirCamera;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: aoAbrirGaleria,
            icon: const Icon(Icons.photo_library),
            label: const Text('Galeria'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: aoAbrirCamera,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Câmera'),
          ),
        ),
      ],
    );
  }
}