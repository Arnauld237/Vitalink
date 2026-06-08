import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Champ de saisie avec icône micro pour la reconnaissance vocale
/// 
/// Utilise le package speech_to_text
/// Affiche un indicateur visuel quand l'écoute est active
class ChampSaisieVocale extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  const ChampSaisieVocale({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.maxLines = 3,
    this.onChanged,
    this.validator,
  });

  @override
  State<ChampSaisieVocale> createState() => _ChampSaisieVocaleState();
}

class _ChampSaisieVocaleState extends State<ChampSaisieVocale> {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    await _speech.initialize(
      onError: (error) {
        setState(() {
          _isListening = false;
        });
      },
      onStatus: (status) {
        if (status == 'done') {
          setState(() {
            _isListening = false;
          });
        }
      },
    );
  }

  Future<void> _startListening() async {
    if (!_speech.isAvailable) {
      await _initSpeech();
    }
    
    setState(() {
      _isListening = true;
      _lastWords = '';
    });
    
    await _speech.listen(
      onResult: (result) {
        setState(() {
          _lastWords = result.recognizedWords;
          widget.controller.text = _lastWords;
        });
        if (widget.onChanged != null) {
          widget.onChanged!(_lastWords);
        }
      },
      localeId: 'fr_FR', // TODO: Adapter selon la langue sélectionnée
      listenMode: ListenMode.confirmation,
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() {
      _isListening = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      validator: widget.validator,
      decoration: InputDecoration(
        hintText: widget.hintText ?? 'Décrivez vos symptômes...',
        labelText: widget.labelText,
        suffixIcon: _buildMicButton(),
      ),
    );
  }

  Widget _buildMicButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _isListening ? AppColors.rouge.withOpacity(0.1) : Colors.transparent,
      ),
      child: IconButton(
        onPressed: _isListening ? _stopListening : _startListening,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _isListening
              ? const Icon(
                  Icons.mic,
                  color: AppColors.rouge,
                  key: ValueKey('listening'),
                )
              : const Icon(
                  Icons.mic_none,
                  color: AppColors.grisMoyen,
                  key: ValueKey('not_listening'),
                ),
        ),
        tooltip: _isListening ? 'Arrêter' : 'Parler',
      ),
    );
  }
}
