import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../models/computer_model.dart';
import '../../../models/office_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../colleges/providers/colleges_provider.dart';
import '../../employees/providers/employees_provider.dart';
import '../providers/assets_provider.dart';
import '../data/office_repository.dart';

class ComputerFormScreen extends StatefulWidget {
  const ComputerFormScreen({super.key, this.existing});

  final ComputerModel? existing;

  bool get isEditing => existing != null;

  @override
  State<ComputerFormScreen> createState() => _ComputerFormScreenState();
}

class _ComputerFormScreenState extends State<ComputerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeController;
  late final TextEditingController _processorController;
  late final TextEditingController _motherboardController;
  late final TextEditingController _diskSizeController;
  late final OfficeRepository _officeRepository;

  late ComputerType _type;

  String? _diskType;
  String? _ram;
  String? _graphicsCard;
  String? _collegeId;
  String? _officeId;
  String? _employeeId;

  List<OfficeModel> _offices = [];
  bool _officesLoading = false;

  @override
  void initState() {
    super.initState();

    final computer = widget.existing;

    _codeController = TextEditingController(text: computer?.code ?? '');
    _processorController =
        TextEditingController(text: computer?.processor ?? '');
    _motherboardController =
        TextEditingController(text: computer?.motherboard ?? '');
    _diskSizeController = TextEditingController(text: computer?.diskSize ?? '');

    _type = computer?.type ?? ComputerType.desktop;
    _diskType = computer?.diskType;
    _ram = computer?.ram;
    _graphicsCard = computer?.graphicsCard;
    _collegeId = computer?.collegeId;
    _employeeId = computer?.employeeId;

    _officeRepository = OfficeRepository(
      dio: ApiClient.instance.dio,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final colleges = context.read<CollegesProvider>();
      if (colleges.status == LoadStatus.initial) {
        colleges.loadColleges();
      }

      final employees = context.read<EmployeesProvider>();
      if (employees.status == LoadStatus.initial) {
        employees.loadEmployees();
      }

      if (_collegeId != null) {
        _loadOffices(_collegeId);
      }
    });
  }

  Future<void> _loadOffices(String? collegeId) async {
    if (collegeId == null || collegeId.isEmpty) {
      setState(() {
        _offices = [];
        _officeId = null;
      });
      return;
    }

    setState(() {
      _officesLoading = true;
      _offices = [];
      _officeId = null;
    });

    try {
      final offices = await _officeRepository.fetchByCollege(collegeId);

      if (!mounted) return;

      setState(() {
        _offices = offices;
        _officesLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _offices = [];
        _officeId = null;
        _officesLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'ط·آ·ط¹آ¾ط·آ·ط¢آ¹ط·آ·ط¢آ°ط·آ·ط¢آ± ط·آ·ط¹آ¾ط·آ·ط¢آ­ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¸آ¹ط·آ¸أ¢â‚¬â€چ ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¦â€™ط·آ·ط¢آ§ط·آ·ط¹آ¾ط·آ·ط¢آ¨ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸ط¦â€™ط·آ¸أ¢â‚¬â€چط·آ¸ط¸آ¹ط·آ·ط¢آ©'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _processorController.dispose();
    _motherboardController.dispose();
    _diskSizeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!context.read<AuthProvider>().isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'ط·آ·ط¢آ¥ط·آ·ط¢آ¯ط·آ·ط¢آ§ط·آ·ط¢آ±ط·آ·ط¢آ© ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ£ط·آ·ط¢آµط·آ¸ط«â€ ط·آ¸أ¢â‚¬â€چ ط·آ¸أ¢â‚¬آ¦ط·آ·ط¹آ¾ط·آ·ط¢آ§ط·آ·ط¢آ­ط·آ·ط¢آ© ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ¯ط·آ¸ط¸آ¹ط·آ·ط¢آ± ط·آ¸ط¸آ¾ط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ·.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (!widget.isEditing && (_collegeId == null || _officeId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸ط¦â€™ط·آ¸أ¢â‚¬â€چط·آ¸ط¸آ¹ط·آ·ط¢آ© ط·آ¸ط«â€ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ¸ط¦â€™ط·آ·ط¹آ¾ط·آ·ط¢آ¨'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final provider = context.read<AssetsProvider>();

    final payload = {
      'type': _type == ComputerType.laptop ? 'laptop' : 'desktop',
      if (!widget.isEditing) 'collegeId': _collegeId,
      if (!widget.isEditing) 'officeId': _officeId,
      if (_employeeId != widget.existing?.employeeId) 'employeeId': _employeeId,
      'processor': _processorController.text.trim(),
      'motherboard': _motherboardController.text.trim(),
      'hardDiskType': _diskType,
      'hardDiskSpace': _diskSizeController.text.trim(),
      'ramType': _ram,
      'graphicsCard': _graphicsCard,
    };

    final success = widget.isEditing
        ? await provider.updateComputer(
            widget.existing!.id,
            payload,
          )
        : await provider.addComputer(payload);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'ط·آ·ط¹آ¾ط·آ¸أ¢â‚¬آ¦ ط·آ·ط¹آ¾ط·آ·ط¢آ­ط·آ·ط¢آ¯ط·آ¸ط¸آ¹ط·آ·ط¢آ« ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ­ط·آ·ط¢آ§ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ·ط¢آ¨'
                : 'ط·آ·ط¹آ¾ط·آ¸أ¢â‚¬آ¦ط·آ·ط¹آ¾ ط·آ·ط¢آ¥ط·آ·ط¢آ¶ط·آ·ط¢آ§ط·آ¸ط¸آ¾ط·آ·ط¢آ© ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ­ط·آ·ط¢آ§ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ·ط¢آ¨',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final assetsProvider = context.watch<AssetsProvider>();
    final collegesProvider = context.watch<CollegesProvider>();
    final employeesProvider = context.watch<EmployeesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? 'ط·آ·ط¹آ¾ط·آ·ط¢آ¹ط·آ·ط¢آ¯ط·آ¸ط¸آ¹ط·آ¸أ¢â‚¬â€چ ط·آ·ط¢آ­ط·آ·ط¢آ§ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ·ط¢آ¨'
              : 'ط·آ·ط¢آ¥ط·آ·ط¢آ¶ط·آ·ط¢آ§ط·آ¸ط¸آ¾ط·آ·ط¢آ© ط·آ·ط¢آ­ط·آ·ط¢آ§ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ·ط¢آ¨ ط·آ·ط¢آ¬ط·آ·ط¢آ¯ط·آ¸ط¸آ¹ط·آ·ط¢آ¯',
        ),
      ),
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
                      'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ¹ط·آ·ط¢آ±ط·آ¸أ¢â‚¬ع©ط·آ¸ط¸آ¾ ط·آ¸ط¸آ¹ط·آ¸ط¹ث†ط·آ¸ط«â€ ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬ع©ط·آ·ط¢آ¯ ط·آ·ط¹آ¾ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ§ط·آ·ط¢آ¦ط·آ¸ط¸آ¹ط·آ¸أ¢â‚¬آ¹ط·آ·ط¢آ§',
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<ComputerType>(
                isExpanded: true,
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ ط·آ¸ط«â€ ط·آ·ط¢آ¹ *',
                ),
                items: const [
                  DropdownMenuItem(
                    value: ComputerType.desktop,
                    child: Text('ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¦â€™ط·آ·ط¹آ¾ط·آ·ط¢آ¨ط·آ¸ط¸آ¹'),
                  ),
                  DropdownMenuItem(
                    value: ComputerType.laptop,
                    child: Text(
                        'ط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ­ط·آ¸أ¢â‚¬آ¦ط·آ¸ط«â€ ط·آ¸أ¢â‚¬â€چ'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value ?? ComputerType.desktop;
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _collegeId,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸ط¦â€™ط·آ¸أ¢â‚¬â€چط·آ¸ط¸آ¹ط·آ·ط¢آ© *',
                ),
                items: collegesProvider.colleges
                    .map(
                      (college) => DropdownMenuItem(
                        value: college.id,
                        child: Text(college.name),
                      ),
                    )
                    .toList(),
                validator: (value) => value == null
                    ? 'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸ط¦â€™ط·آ¸أ¢â‚¬â€چط·آ¸ط¸آ¹ط·آ·ط¢آ©'
                    : null,
                onChanged: widget.isEditing
                    ? null
                    : (value) {
                        setState(() {
                          _collegeId = value;
                          _officeId = null;
                          _offices = [];
                        });
                        _loadOffices(value);
                      },
              ),
              const SizedBox(height: 14),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _offices.any(
                  (office) => office.id == _officeId,
                )
                    ? _officeId
                    : null,
                decoration: InputDecoration(
                  labelText: 'المكتب *',
                  hintText: _officesLoading
                      ? 'ط·آ·ط¢آ¬ط·آ·ط¢آ§ط·آ·ط¢آ±ط·آ¸ط¸آ¹ ط·آ·ط¹آ¾ط·آ·ط¢آ­ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¸آ¹ط·آ¸أ¢â‚¬â€چ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ¸ط¦â€™ط·آ·ط¢آ§ط·آ·ط¹آ¾ط·آ·ط¢آ¨...'
                      : null,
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
                  if (value == null || value.isEmpty) {
                    return 'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ¸ط¦â€™ط·آ·ط¹آ¾ط·آ·ط¢آ¨';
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
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _employeeId,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ¸ط«â€ ط·آ·ط¢آ¸ط·آ¸ط¸آ¾ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ³ط·آ·ط¢آ¤ط·آ¸ط«â€ ط·آ¸أ¢â‚¬â€چ (ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ±ط·آ¸ط¸آ¹)',
                ),
                items: employeesProvider.employees
                    .map(
                      (employee) => DropdownMenuItem(
                        value: employee.id,
                        child: Text(employee.fullName),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _employeeId = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _processorController,
                label:
                    'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ¹ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ¬ ط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ«ط·آ¸أ¢â‚¬â€چ Core i5 *',
                validator: Validators.required,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _motherboardController,
                label:
                    'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬â€چط·آ¸ط«â€ ط·آ·ط¢آ­ط·آ·ط¢آ© ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ£ط·آ¸أ¢â‚¬آ¦ *',
                validator: Validators.required,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _graphicsCard,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ·ط¢آ¨ط·آ·ط¢آ·ط·آ·ط¢آ§ط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ© ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ±ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¹آ¾ *',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'INTEGRATED',
                    child:
                        Text('ط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ¯ط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ¬ط·آ·ط¢آ©'),
                  ),
                  DropdownMenuItem(
                    value: 'SEPARATE',
                    child: Text(
                        'ط·آ¸أ¢â‚¬آ¦ط·آ¸أ¢â‚¬آ ط·آ¸ط¸آ¾ط·آ·ط¢آµط·آ¸أ¢â‚¬â€چط·آ·ط¢آ©'),
                  ),
                ],
                validator: (value) => value == null
                    ? 'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± ط·آ·ط¢آ¨ط·آ·ط¢آ·ط·آ·ط¢آ§ط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ© ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ±ط·آ·ط¢آ³ط·آ¸ط«â€ ط·آ¸أ¢â‚¬آ¦ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¹آ¾'
                    : null,
                onChanged: (value) {
                  setState(() {
                    _graphicsCard = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _diskType,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ¸أ¢â‚¬آ ط·آ¸ط«â€ ط·آ·ط¢آ¹ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ±ط·آ·ط¢آµ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آµط·آ¸أ¢â‚¬â€چط·آ·ط¢آ¨ *',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'SATA',
                    child: Text('SATA'),
                  ),
                  DropdownMenuItem(
                    value: 'IDE',
                    child: Text('IDE'),
                  ),
                ],
                validator: (value) => value == null
                    ? 'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± SATA ط·آ·ط¢آ£ط·آ¸ط«â€  IDE'
                    : null,
                onChanged: (value) {
                  setState(() {
                    _diskType = value;
                  });
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _diskSizeController,
                label:
                    'ط·آ·ط¢آ­ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ¦ ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ¸أ¢â‚¬ع‘ط·آ·ط¢آ±ط·آ·ط¢آµ ط·آ¸أ¢â‚¬آ¦ط·آ·ط¢آ«ط·آ¸أ¢â‚¬â€چ 512 ط·آ·ط¢آ£ط·آ¸ط«â€  1TB *',
                validator: Validators.required,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _ram,
                decoration: const InputDecoration(
                  labelText:
                      'ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ°ط·آ·ط¢آ§ط·آ¸ط¦â€™ط·آ·ط¢آ±ط·آ·ط¢آ© RAM *',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'DDR3',
                    child: Text('DDR3'),
                  ),
                  DropdownMenuItem(
                    value: 'DDR4',
                    child: Text('DDR4'),
                  ),
                  DropdownMenuItem(
                    value: 'DDR5',
                    child: Text('DDR5'),
                  ),
                ],
                validator: (value) => value == null
                    ? 'ط·آ¸ط¸آ¹ط·آ·ط¢آ±ط·آ·ط¢آ¬ط·آ¸أ¢â‚¬آ° ط·آ·ط¢آ§ط·آ·ط¢آ®ط·آ·ط¹آ¾ط·آ¸ط¸آ¹ط·آ·ط¢آ§ط·آ·ط¢آ± ط·آ·ط¢آ§ط·آ¸أ¢â‚¬â€چط·آ·ط¢آ°ط·آ·ط¢آ§ط·آ¸ط¦â€™ط·آ·ط¢آ±ط·آ·ط¢آ©'
                    : null,
                onChanged: (value) {
                  setState(() {
                    _ram = value;
                  });
                },
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                          'ط·آ·ط¢آ¥ط·آ¸أ¢â‚¬â€چط·آ·ط·â€؛ط·آ·ط¢آ§ط·آ·ط·إ’'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: widget.isEditing
                          ? 'ط·آ·ط¢آ­ط·آ¸ط¸آ¾ط·آ·ط¢آ¸'
                          : 'ط·آ·ط¢آ¥ط·آ·ط¢آ¶ط·آ·ط¢آ§ط·آ¸ط¸آ¾ط·آ·ط¢آ©',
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
