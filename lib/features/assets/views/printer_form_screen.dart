import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../models/printer_model.dart';
import '../../../models/office_model.dart';
import '../../../core/network/api_exception.dart';
import '../data/office_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../colleges/providers/colleges_provider.dart';
import '../providers/assets_provider.dart';

class PrinterFormScreen extends StatefulWidget {
  const PrinterFormScreen({super.key, this.existing});
  final PrinterModel? existing;

  bool get isEditing => existing != null;

  @override
  State<PrinterFormScreen> createState() => _PrinterFormScreenState();
}

class _PrinterFormScreenState extends State<PrinterFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  String? _type;
  String? _collegeId;
  String? _officeId;
  List<OfficeModel> _offices = [];
  bool _officesLoading = false;
  late final OfficeRepository _officeRepository;
  int _collegeFieldVersion = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _codeController = TextEditingController(text: p?.code ?? '');
    _type = p?.type;
    _collegeId = p?.collegeId;
    _officeRepository = OfficeRepository(dio: ApiClient.instance.dio);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final colleges = context.read<CollegesProvider>();
      if (colleges.status == LoadStatus.initial) colleges.loadColleges();
      if (_collegeId != null) _loadOffices(_collegeId);
    });
  }

  Future<void> _loadOffices(String? collegeId) async {
    if (collegeId == null || collegeId.isEmpty) {
      if (mounted) {
        setState(() {
          _offices = [];
          _officeId = null;
        });
      }
      return;
    }
    setState(() => _officesLoading = true);
    try {
      final offices = await _officeRepository.fetchByCollege(collegeId);
      if (!mounted) return;
      setState(() {
        _offices = offices;
        if (!_offices.any((o) => o.id == _officeId)) _officeId = null;
        _officesLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _offices = [];
          _officeId = null;
          _officesLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!context.read<AuthProvider>().isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'ط·آ¥ط·آ¯ط·آ§ط·آ±ط·آ© ط·آ§ط¸â€‍ط·آ£ط·آµط¸ث†ط¸â€‍ ط¸â€¦ط·ع¾ط·آ§ط·آ­ط·آ© ط¸â€‍ط¸â€‍ط¸â€¦ط·آ¯ط¸ظ¹ط·آ± ط¸ظ¾ط¸â€ڑط·آ· ط·آ­ط·آ³ط·آ¨ ط·آµط¸â€‍ط·آ§ط·آ­ط¸ظ¹ط·آ§ط·ع¾ ط·آ§ط¸â€‍ط·آ®ط·آ§ط·آ¯ط¸â€¦.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (widget.isEditing && _collegeId != widget.existing!.collegeId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'ط¸â€‍ط·آ§ ط¸ظ¹ط·آ¯ط·آ¹ط¸â€¦ ط·آ§ط¸â€‍ط·آ®ط·آ§ط·آ¯ط¸â€¦ ط·ع¾ط·ط›ط¸ظ¹ط¸ظ¹ط·آ± ط¸ئ’ط¸â€‍ط¸ظ¹ط·آ© ط·آ§ط¸â€‍ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ© ط·آ¨ط·آ¹ط·آ¯ ط·آ¥ط¸â€ ط·آ´ط·آ§ط·آ¦ط¸â€،ط·آ§ط·â€؛ ط·آ£ط·آ¹ط·آ¯ ط·آ§ط·آ®ط·ع¾ط¸ظ¹ط·آ§ط·آ± ط·آ§ط¸â€‍ط¸ئ’ط¸â€‍ط¸ظ¹ط·آ© ط·آ§ط¸â€‍ط·آ£ط·آµط¸â€‍ط¸ظ¹ط·آ©.'),
            backgroundColor: AppColors.error),
      );
      return;
    }
    if (!widget.isEditing && (_collegeId == null || _officeId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'ط¸ظ¹ط·آ±ط·آ¬ط¸â€° ط·آ§ط·آ®ط·ع¾ط¸ظ¹ط·آ§ط·آ± ط·آ§ط¸â€‍ط¸ئ’ط¸â€‍ط¸ظ¹ط·آ©'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    final provider = context.read<AssetsProvider>();
    final payload = {
      'type': _type,
      if (!widget.isEditing) 'collegeId': _collegeId,
      if (!widget.isEditing) 'officeId': _officeId,
    };

    final success = widget.isEditing
        ? await provider.updatePrinter(widget.existing!.id, payload)
        : await provider.addPrinter(payload);

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.isEditing
              ? 'ط·ع¾ط¸â€¦ ط·ع¾ط·آ­ط·آ¯ط¸ظ¹ط·آ« ط·آ§ط¸â€‍ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ©'
              : 'ط·ع¾ط¸â€¦ط·ع¾ ط·آ¥ط·آ¶ط·آ§ط¸ظ¾ط·آ© ط·آ§ط¸â€‍ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ©'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(provider.errorMessage),
            backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetsProvider = context.watch<AssetsProvider>();
    final collegesProvider = context.watch<CollegesProvider>();
    final collegeOptions = <String, String>{
      for (final c in collegesProvider.colleges) c.id: c.name,
      if (_collegeId != null &&
          !collegesProvider.colleges.any((c) => c.id == _collegeId))
        _collegeId!: _collegeId == widget.existing?.collegeId
            ? widget.existing?.collegeName ?? _collegeId!
            : _collegeId!,
    };
    final typeOptions = <String>{
      'ط¸â€‍ط¸ظ¹ط·آ²ط·آ±',
      'ط¸â€ ط·آ§ط¸ظ¾ط·آ«ط·آ© ط¸â€‍ط¸â€‍ط·آ­ط·آ¨ط·آ±',
      if (_type != null) _type!
    };

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.isEditing
              ? 'ط·ع¾ط·آ¹ط·آ¯ط¸ظ¹ط¸â€‍ ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ©'
              : 'ط·آ¥ط·آ¶ط·آ§ط¸ظ¾ط·آ© ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ© ط·آ¬ط·آ¯ط¸ظ¹ط·آ¯ط·آ©')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _codeController,
                readOnly: true,
                decoration: const InputDecoration(
                    labelText:
                        'ط·آ§ط¸â€‍ط¸â€¦ط·آ¹ط·آ±ط¸â€کط¸ظ¾ (ط¸ظ¹ط¸عˆط¸ث†ط¸â€‍ط¸â€کط·آ¯ ط·ع¾ط¸â€‍ط¸â€ڑط·آ§ط·آ¦ط¸ظ¹ط·آ§ط¸â€¹)'),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(
                    labelText: 'ط·آ§ط¸â€‍ط¸â€ ط¸ث†ط·آ¹ *'),
                items: typeOptions
                    .map((value) =>
                        DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'ط¸ظ¹ط·آ±ط·آ¬ط¸â€° ط·آ§ط·آ®ط·ع¾ط¸ظ¹ط·آ§ط·آ± ط¸â€ ط¸ث†ط·آ¹ ط·آ§ط¸â€‍ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ©'
                    : null,
                onChanged: (v) => setState(() => _type = v),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                key: ValueKey('college-$_collegeFieldVersion'),
                initialValue: _collegeId,
                decoration: const InputDecoration(
                    labelText: 'ط·آ§ط¸â€‍ط¸ئ’ط¸â€‍ط¸ظ¹ط·آ© *'),
                items: collegeOptions.entries
                    .map((c) =>
                        DropdownMenuItem(value: c.key, child: Text(c.value)))
                    .toList(),
                onChanged: (v) {
                  if (widget.isEditing && v != widget.existing!.collegeId) {
                    setState(() => _collegeFieldVersion++);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'ط¸â€‍ط·آ§ ط¸ظ¹ط·آ¯ط·آ¹ط¸â€¦ ط·آ§ط¸â€‍ط·آ®ط·آ§ط·آ¯ط¸â€¦ ط·ع¾ط·ط›ط¸ظ¹ط¸ظ¹ط·آ± ط¸ئ’ط¸â€‍ط¸ظ¹ط·آ© ط·آ§ط¸â€‍ط·آ·ط·آ§ط·آ¨ط·آ¹ط·آ© ط·آ¨ط·آ¹ط·آ¯ ط·آ¥ط¸â€ ط·آ´ط·آ§ط·آ¦ط¸â€،ط·آ§.'),
                      backgroundColor: AppColors.error,
                    ));
                    return;
                  }
                  setState(() {
                    _collegeId = v;
                    _officeId = null;
                    _offices = [];
                  });
                  _loadOffices(v);
                },
              ),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _offices.any(
                  (office) => office.id == _officeId,
                )
                    ? _officeId
                    : null,
                decoration: InputDecoration(
                  labelText: 'المكتب *',
                  hintText: _officesLoading ? '???? ????? ???????...' : null,
                ),
                items: _offices
                    .map(
                      (office) => DropdownMenuItem(
                        value: office.id,
                        child: Text(office.name),
                      ),
                    )
                    .toList(),
                validator: (value) {
                  if (!widget.isEditing && (value == null || value.isEmpty)) {
                    return '???? ?????? ??????';
                  }
                  return null;
                },
                onChanged: _officesLoading
                    ? null
                    : (value) {
                        setState(() {
                          _officeId = value;
                        });
                      },
              ),
              const SizedBox(height: 28),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('ط·آ¥ط¸â€‍ط·ط›ط·آ§ط·طŒ'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: widget.isEditing
                          ? 'ط·آ­ط¸ظ¾ط·آ¸'
                          : 'ط·آ¥ط·آ¶ط·آ§ط¸ظ¾ط·آ©',
                      isLoading: assetsProvider.isSubmitting,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
