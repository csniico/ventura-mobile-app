import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/ventura_app_bar.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/core/services/user_service.dart';
import 'package:ventura/features/sales/presentation/bloc/customer_bloc.dart';
import 'package:ventura/init_dependencies.dart';

class CreateCustomers extends StatefulWidget {
  const CreateCustomers({super.key});

  @override
  State<CreateCustomers> createState() => _CreateCustomersState();
}

class _CreateCustomersState extends State<CreateCustomers> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  late String _businessId;

  @override
  void initState() {
    super.initState();
    _loadBusinessId();
  }

  Future<void> _loadBusinessId() async {
    final user = await UserService().getUser();
    if (user != null) {
      setState(() {
        _businessId = user.businessId;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitForm(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<CustomerBloc>().add(
        CustomerCreateEvent(
          businessId: _businessId,
          name: _nameController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          phone: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocProvider(
      create: (context) => serviceLocator<CustomerBloc>(),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: VenturaAppBar(title: 'Create Customer'),
        body: BlocConsumer<CustomerBloc, CustomerState>(
          listener: (context, state) {
            if (state is CustomerCreateSuccessState) {
              ToastService.showSuccess('Customer created successfully');
              Navigator.of(context).pop();
            } else if (state is CustomerErrorState) {
              ToastService.showError(state.message);
            }
          },
          builder: (context, state) {
            final isLoading = state is CustomerLoadingState;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              HugeIcon(
                                icon: HugeIcons.strokeRoundedIdea01,
                                color: theme.colorScheme.onPrimary,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Why add a customer?',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Customer profiles let you track purchase history, speed up appointment booking, and keep personal notes to build client loyalty.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onPrimary.withAlpha(220),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _FieldSection(
                            label: 'Customer Name *',
                            child: TextFormField(
                              controller: _nameController,
                              style: theme.textTheme.bodyMedium,
                              decoration: _inputDecoration(context, hint: 'e.g. Kofi Agyeman'),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                            ),
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          _FieldSection(
                            label: 'Email (optional)',
                            child: TextFormField(
                              controller: _emailController,
                              style: theme.textTheme.bodyMedium,
                              keyboardType: TextInputType.emailAddress,
                              decoration: _inputDecoration(
                                context,
                                hint: 'e.g. kofi.agyeman@example.com',
                              ),
                            ),
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          _FieldSection(
                            label: 'Phone (optional)',
                            child: TextFormField(
                              controller: _phoneController,
                              style: theme.textTheme.bodyMedium,
                              keyboardType: TextInputType.phone,
                              decoration: _inputDecoration(context, hint: '0241234567'),
                            ),
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          _FieldSection(
                            label: 'Notes (optional)',
                            child: TextFormField(
                              controller: _notesController,
                              style: theme.textTheme.bodyMedium,
                              minLines: 3,
                              maxLines: 5,
                              decoration: _inputDecoration(
                                context,
                                hint:
                                    'e.g. Likes extra spicy food, allergic to peanuts...',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: isLoading ? null : () => _submitForm(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Create Customer',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FieldSection extends StatelessWidget {
  final String label;
  final Widget child;
  const _FieldSection({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(102),
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(BuildContext context, {required String hint}) {
  final theme = Theme.of(context);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: theme.colorScheme.onSurface.withAlpha(77), fontSize: 14),
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    contentPadding: const EdgeInsets.symmetric(vertical: 10),
    errorStyle: TextStyle(color: theme.colorScheme.error, fontSize: 11),
  );
}
