import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/theme/app_spacing.dart';

/// POC da Fase 0: contagem de páginas e renderização de uma página específica.
class PdfPocPage extends StatelessWidget {
  const PdfPocPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('POC — PDF')),
      body: PdfDocumentViewBuilder.asset(
        'assets/pocs/sample.pdf',
        builder: (context, document) {
          if (document == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    'Páginas: ${document.pages.length} — exibindo a página 2',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: PdfPageView(
                    document: document,
                    pageNumber: 2,
                    alignment: Alignment.center,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
