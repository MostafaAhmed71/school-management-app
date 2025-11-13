import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/parent_communication_model.dart';
import '../../providers/parent_communication_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/modern_ui_components.dart';

/// شاشة إنشاء تقرير التواصل مع أولياء الأمور
class CreateParentCommunicationScreen extends StatefulWidget {
  final ParentCommunicationModel? existingCommunication;

  const CreateParentCommunicationScreen({
    super.key,
    this.existingCommunication,
  });

  @override
  State<CreateParentCommunicationScreen> createState() =>
      _CreateParentCommunicationScreenState();
}

class _CreateParentCommunicationScreenState
    extends State<CreateParentCommunicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Controllers
  final _studentNameController = TextEditingController();
  final _classGradeController = TextEditingController();
  final _notesController = TextEditingController();
  final _communicationGoalController = TextEditingController();
  final _otherPersonNameController = TextEditingController();
  final _customReasonController = TextEditingController();
  final _customMethodController = TextEditingController();
  final _customInitiatorController = TextEditingController();

  // Form values
  DateTime _communicationDate = DateTime.now();
  String _semester = 'الفصل الدراسي الأول';
  CommunicationReason _reason = CommunicationReason.academicPerformance;
  CommunicationMethod _method = CommunicationMethod.phoneCall;
  CommunicationInitiator _initiator = CommunicationInitiator.teacher;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.existingCommunication != null;
    if (_isEditing) {
      _loadExistingData();
    }
  }

  void _loadExistingData() {
    final comm = widget.existingCommunication!;
    _studentNameController.text = comm.studentName;
    _classGradeController.text = comm.classGrade;
    _notesController.text = comm.notes;
    _communicationGoalController.text = comm.communicationGoal;
    _otherPersonNameController.text = comm.otherPersonName ?? '';
    _customReasonController.text = comm.customReason ?? '';
    _customMethodController.text = comm.customMethod ?? '';
    _customInitiatorController.text = comm.customInitiator ?? '';

    _communicationDate = comm.communicationDate;
    _semester = comm.semester;
    _reason = comm.reason;
    _method = comm.method;
    _initiator = comm.initiator;
  }

  @override
  void dispose() {
    _studentNameController.dispose();
    _classGradeController.dispose();
    _notesController.dispose();
    _communicationGoalController.dispose();
    _otherPersonNameController.dispose();
    _customReasonController.dispose();
    _customMethodController.dispose();
    _customInitiatorController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _isEditing ? 'تعديل تقرير التواصل' : 'إنشاء تقرير التواصل',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<ParentCommunicationProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSchoolInfoCard(),
                  const SizedBox(height: 16),
                  _buildStudentInfoCard(),
                  const SizedBox(height: 16),
                  _buildCommunicationDetailsCard(),
                  const SizedBox(height: 16),
                  _buildAdditionalInfoCard(),
                  const SizedBox(height: 24),
                  _buildActionButtons(provider),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSchoolInfoCard() {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.school,
                color: AppTheme.primaryColor,
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                'معلومات المؤسسة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('وزارة التعليم', ParentCommunicationModel.ministry),
          _buildInfoRow(
              'إدارة التعليم', ParentCommunicationModel.educationDepartment),
          _buildInfoRow('اسم المدرسة', ParentCommunicationModel.schoolName),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentInfoCard() {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.person, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                'معلومات الطالب',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _studentNameController,
            decoration: const InputDecoration(
              labelText: 'اسم الطالب/ـة',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال اسم الطالب';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _classGradeController,
                  decoration: const InputDecoration(
                    labelText: 'الصف/الفصل',
                    prefixIcon: Icon(Icons.class_),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال الصف';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDateField(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSemesterDropdown(),
        ],
      ),
    );
  }

  Widget _buildDateField() {
    return InkWell(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'تاريخ التواصل',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${_communicationDate.day}/${_communicationDate.month}/${_communicationDate.year}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _semester,
      decoration: const InputDecoration(
        labelText: 'الفصل الدراسي',
        prefixIcon: Icon(Icons.school_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      items: const [
        DropdownMenuItem(
            value: 'الفصل الدراسي الأول', child: Text('الفصل الدراسي الأول')),
        DropdownMenuItem(
            value: 'الفصل الدراسي الثاني', child: Text('الفصل الدراسي الثاني')),
        DropdownMenuItem(
            value: 'الفصل الدراسي الثالث', child: Text('الفصل الدراسي الثالث')),
      ],
      onChanged: (value) {
        setState(() {
          _semester = value!;
        });
      },
    );
  }

  Widget _buildCommunicationDetailsCard() {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.chat, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                'تفاصيل التواصل',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildReasonDropdown(),
          if (_reason == CommunicationReason.other) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _customReasonController,
              decoration: const InputDecoration(
                labelText: 'حدد السبب',
                prefixIcon: Icon(Icons.edit_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              validator: (value) {
                if (_reason == CommunicationReason.other &&
                    (value == null || value.trim().isEmpty)) {
                  return 'يرجى تحديد السبب';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 16),
          _buildMethodDropdown(),
          if (_method == CommunicationMethod.other) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _customMethodController,
              decoration: const InputDecoration(
                labelText: 'حدد طريقة التواصل',
                prefixIcon: Icon(Icons.edit_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              validator: (value) {
                if (_method == CommunicationMethod.other &&
                    (value == null || value.trim().isEmpty)) {
                  return 'يرجى تحديد طريقة التواصل';
                }
                return null;
              },
            ),
          ],
          const SizedBox(height: 16),
          _buildInitiatorDropdown(),
          if (_initiator == CommunicationInitiator.other) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _customInitiatorController,
              decoration: const InputDecoration(
                labelText: 'حدد من قام بالتواصل',
                prefixIcon: Icon(Icons.edit_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
              validator: (value) {
                if (_initiator == CommunicationInitiator.other &&
                    (value == null || value.trim().isEmpty)) {
                  return 'يرجى تحديد من قام بالتواصل';
                }
                return null;
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReasonDropdown() {
    return DropdownButtonFormField<CommunicationReason>(
      initialValue: _reason,
      decoration: const InputDecoration(
        labelText: 'سبب التواصل',
        prefixIcon: Icon(Icons.info_outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      items: CommunicationReason.values.map((reason) {
        String text;
        switch (reason) {
          case CommunicationReason.appreciation:
            text = 'تكريم';
            break;
          case CommunicationReason.absence:
            text = 'غياب';
            break;
          case CommunicationReason.lateness:
            text = 'تأخر';
            break;
          case CommunicationReason.academicPerformance:
            text = 'الأداء الدراسي';
            break;
          case CommunicationReason.behavior:
            text = 'سلوك';
            break;
          case CommunicationReason.other:
            text = 'أخرى';
            break;
        }
        return DropdownMenuItem(value: reason, child: Text(text));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _reason = value!;
        });
      },
    );
  }

  Widget _buildMethodDropdown() {
    return DropdownButtonFormField<CommunicationMethod>(
      initialValue: _method,
      decoration: const InputDecoration(
        labelText: 'طريقة التواصل',
        prefixIcon: Icon(Icons.contact_phone),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      items: CommunicationMethod.values.map((method) {
        String text;
        switch (method) {
          case CommunicationMethod.phoneCall:
            text = 'مكالمة هاتفية';
            break;
          case CommunicationMethod.message:
            text = 'رسالة';
            break;
          case CommunicationMethod.platform:
            text = 'المنصة';
            break;
          case CommunicationMethod.whatsapp:
            text = 'واتساب';
            break;
          case CommunicationMethod.inPerson:
            text = 'حضوري';
            break;
          case CommunicationMethod.paperNotice:
            text = 'إشعار ورقي';
            break;
          case CommunicationMethod.other:
            text = 'أخرى';
            break;
        }
        return DropdownMenuItem(value: method, child: Text(text));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _method = value!;
        });
      },
    );
  }

  Widget _buildInitiatorDropdown() {
    return DropdownButtonFormField<CommunicationInitiator>(
      initialValue: _initiator,
      decoration: const InputDecoration(
        labelText: 'من قام بالتواصل',
        prefixIcon: Icon(Icons.person_pin),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      items: CommunicationInitiator.values.map((initiator) {
        String text;
        switch (initiator) {
          case CommunicationInitiator.studentAdvisor:
            text = 'الموجه الطلابي';
            break;
          case CommunicationInitiator.studentDeputy:
            text = 'الوكيل الطلابي';
            break;
          case CommunicationInitiator.principal:
            text = 'قائد المدرسة';
            break;
          case CommunicationInitiator.vicePrincipal:
            text = 'وكيل المدرسة';
            break;
          case CommunicationInitiator.teacher:
            text = 'المعلم';
            break;
          case CommunicationInitiator.other:
            text = 'آخر';
            break;
        }
        return DropdownMenuItem(value: initiator, child: Text(text));
      }).toList(),
      onChanged: (value) {
        setState(() {
          _initiator = value!;
        });
      },
    );
  }

  Widget _buildAdditionalInfoCard() {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.note_add, color: AppTheme.primaryColor),
              SizedBox(width: 8),
              Text(
                'معلومات إضافية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _communicationGoalController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'الهدف من التواصل',
              prefixIcon: Icon(Icons.flag_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال الهدف من التواصل';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'ملاحظة',
              prefixIcon: Icon(Icons.note_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'يرجى إدخال الملاحظة';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _otherPersonNameController,
            decoration: const InputDecoration(
              labelText: 'اسم آخر (مدير المدرسة/اسم المدير)',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ParentCommunicationProvider provider) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: provider.isLoading ? null : () => _saveDraft(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: provider.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'حفظ كمسودة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed:
                provider.isLoading ? null : () => _submitForReview(provider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: provider.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    _isEditing ? 'تحديث وإرسال' : 'إرسال للمراجعة',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _communicationDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) {
      setState(() {
        _communicationDate = date;
      });
    }
  }

  Future<void> _saveDraft(ParentCommunicationProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) {
      _showErrorSnackBar('خطأ في المصادقة');
      return;
    }

    final communication = _createCommunicationModel(
      user,
      CommunicationStatus.draft,
    );

    bool success;
    if (_isEditing) {
      success = await provider.updateCommunication(communication);
    } else {
      final id = await provider.createCommunication(communication);
      success = id != null;
    }

    if (success) {
      _showSuccessSnackBar('تم حفظ المسودة بنجاح');
      Navigator.pop(context);
    } else {
      _showErrorSnackBar(provider.errorMessage ?? 'فشل في حفظ المسودة');
    }
  }

  Future<void> _submitForReview(ParentCommunicationProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) {
      _showErrorSnackBar('خطأ في المصادقة');
      return;
    }

    final communication = _createCommunicationModel(
      user,
      CommunicationStatus.submitted,
    );

    bool success;
    if (_isEditing) {
      success = await provider.updateCommunication(communication);
    } else {
      final id = await provider.createCommunication(communication);
      success = id != null;
    }

    if (success) {
      _showSuccessSnackBar('تم إرسال التقرير للمراجعة بنجاح');
      Navigator.pop(context);
    } else {
      _showErrorSnackBar(provider.errorMessage ?? 'فشل في إرسال التقرير');
    }
  }

  ParentCommunicationModel _createCommunicationModel(
    dynamic user,
    CommunicationStatus status,
  ) {
    final now = DateTime.now();

    return ParentCommunicationModel(
      id: _isEditing ? widget.existingCommunication!.id : '',
      teacherId: user.id,
      teacherName: user.name.isNotEmpty
          ? user.name
          : (user.email.isNotEmpty ? user.email : 'غير محدد'),
      studentName: _studentNameController.text.trim(),
      communicationDate: _communicationDate,
      classGrade: _classGradeController.text.trim(),
      semester: _semester,
      notes: _notesController.text.trim(),
      reason: _reason,
      customReason: _reason == CommunicationReason.other
          ? _customReasonController.text.trim()
          : null,
      method: _method,
      customMethod: _method == CommunicationMethod.other
          ? _customMethodController.text.trim()
          : null,
      initiator: _initiator,
      customInitiator: _initiator == CommunicationInitiator.other
          ? _customInitiatorController.text.trim()
          : null,
      communicationGoal: _communicationGoalController.text.trim(),
      otherPersonName: _otherPersonNameController.text.trim().isNotEmpty
          ? _otherPersonNameController.text.trim()
          : null,
      status: status,
      createdAt: _isEditing ? widget.existingCommunication!.createdAt : now,
      updatedAt: now,
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
