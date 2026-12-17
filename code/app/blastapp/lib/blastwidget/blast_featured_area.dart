import 'dart:math' as math;

import 'package:barcode_widget/barcode_widget.dart';
import 'package:blastapp/blastwidget/blast_widgetfactory.dart';
import 'package:blastmodel/blastfeaturedcontentstyle.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BlastFeaturedArea extends StatefulWidget {
  const BlastFeaturedArea({
    super.key,
    required this.editMode,
    required this.visible,
    required this.style,
    required this.rowNames,
    required this.selectedRow,
    required this.value,
    required this.error,
    required this.onVisibleChanged,
    required this.onStyleChanged,
    required this.onRowChanged,
    required this.onRendered,
  });

  final bool editMode;
  final bool visible;
  final BlastFeaturedContentStyle? style;
  final List<String> rowNames;
  final String? selectedRow;
  final String? value;
  final String? error;
  final ValueChanged<bool> onVisibleChanged;
  final ValueChanged<BlastFeaturedContentStyle> onStyleChanged;
  final ValueChanged<String> onRowChanged;
  final VoidCallback onRendered;

  @override
  State<BlastFeaturedArea> createState() => _BlastFeaturedAreaState();
}

class _BlastFeaturedAreaState extends State<BlastFeaturedArea> {
  int _revision = 0;
  bool _renderFailed = false;

  void _reportRendered(int revision) {
    if (widget.editMode) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          revision != _revision ||
          _renderFailed ||
          widget.editMode ||
          !widget.visible) {
        return;
      }
      widget.onRendered();
    });
  }

  Widget _error(String message, {Color? color}) => Padding(
    padding: const EdgeInsets.all(12),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: BlastWidgetFactory(context).textTheme.bodyMedium
          ?.copyWith(color: color),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final revision = ++_revision;
    _renderFailed = false;
    final style = widget.style ?? BlastFeaturedContentStyle.off;
    if (!widget.editMode &&
        (!widget.visible || style == BlastFeaturedContentStyle.off)) {
      return const SizedBox.shrink();
    }
    final factory = BlastWidgetFactory(context);
    final colors = factory.theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.editMode) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Featured content',
                    style: factory.textTheme.titleMedium,
                  ),
                  value: widget.visible,
                  onChanged: widget.onVisibleChanged,
                ),
                if (widget.visible) ...[
                  DropdownButton<BlastFeaturedContentStyle>(
                    isExpanded: true,
                    value: style,
                    style: factory.textTheme.bodyLarge,
                    dropdownColor: colors.surface,
                    iconEnabledColor: colors.onSurfaceVariant,
                    underline: SizedBox(
                      height: 1,
                      child: ColoredBox(color: colors.outline),
                    ),
                    items: [
                      for (final item in BlastFeaturedContentStyle.values)
                        DropdownMenuItem(
                          value: item,
                          child: Text(
                            item.name,
                            style: TextStyle(color: colors.onSurface),
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) widget.onStyleChanged(value);
                    },
                  ),
                  DropdownButton<String>(
                    isExpanded: true,
                    style: factory.textTheme.bodyLarge,
                    dropdownColor: colors.surface,
                    iconEnabledColor: colors.onSurfaceVariant,
                    iconDisabledColor: colors.onSurface.withValues(alpha: .38),
                    underline: SizedBox(
                      height: 1,
                      child: ColoredBox(color: colors.outline),
                    ),
                    hint: Text(
                      'Select a field',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    value: widget.rowNames.contains(widget.selectedRow)
                        ? widget.selectedRow
                        : null,
                    items: [
                      for (final name in widget.rowNames)
                        DropdownMenuItem(
                          value: name,
                          child: Text(
                            name,
                            style: TextStyle(color: colors.onSurface),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) widget.onRowChanged(value);
                    },
                  ),
                  if (widget.rowNames.isEmpty)
                    Text(
                      'Add a named text or URL field to select it.',
                      style: factory.textTheme.bodyMedium,
                    ),
                ],
              ],
              if (style != BlastFeaturedContentStyle.off)
                if (widget.error != null)
                  _error(widget.error!)
                else if (widget.value == null || widget.value!.isEmpty)
                  _error('The featured field is empty.')
                else
                  _buildContent(factory, style, widget.value!, revision),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BlastWidgetFactory factory,
    BlastFeaturedContentStyle style,
    String value,
    int revision,
  ) {
    switch (style) {
      case BlastFeaturedContentStyle.off:
        return const SizedBox.shrink();
      case BlastFeaturedContentStyle.text:
        _reportRendered(revision);
        return Text(
          value,
          textAlign: TextAlign.center,
          style: factory.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: factory.theme.colorScheme.onSurface,
          ),
        );
      case BlastFeaturedContentStyle.barcode:
        final barcode = Barcode.code128();
        try {
          barcode.verify(value);
          // Verification alone misses some unsupported Unicode characters.
          barcode.make(value, width: 280, height: 140).toList();
        } on BarcodeException {
          return _error('This field cannot be encoded as a Code 128 barcode.');
        }
        _reportRendered(revision);
        return Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: BarcodeWidget(
            barcode: barcode,
            data: value,
            height: 140,
            color: Colors.black,
            style: const TextStyle(color: Colors.black),
            errorBuilder: (_, _) {
              _renderFailed = true;
              return _error(
                'Unable to render this barcode.',
                color: Colors.black,
              );
            },
          ),
        );
      case BlastFeaturedContentStyle.qrcode:
        final result = QrValidator.validate(
          data: value,
          version: QrVersions.auto,
          errorCorrectionLevel: QrErrorCorrectLevel.H,
        );
        if (!result.isValid) {
          return _error('This field cannot be encoded as a QR code.');
        }
        try {
          // QR capacity is checked lazily when the module data is generated.
          QrImage.withMaskPattern(result.qrCode!, 0);
        } on InputTooLongException {
          return _error('This field cannot be encoded as a QR code.');
        }
        return Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = math.min(280.0, constraints.maxWidth);
              return Image.asset(
                'assets/general/app-icon.png',
                width: size * .18,
                height: size * .18,
                errorBuilder: (_, _, _) {
                  _renderFailed = true;
                  return _error('Unable to load the QR code logo.');
                },
                frameBuilder: (context, logo, frame, loadedSynchronously) {
                  if (frame == null) {
                    return SizedBox(width: size, height: size);
                  }
                  _reportRendered(revision);
                  return SizedBox.square(
                    dimension: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        QrImageView.withQr(
                          qr: result.qrCode!,
                          size: size,
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.all(16),
                          errorStateBuilder: (_, _) {
                            _renderFailed = true;
                            return _error(
                              'Unable to render this QR code.',
                              color: Colors.black,
                            );
                          },
                        ),
                        logo,
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
    }
  }
}
