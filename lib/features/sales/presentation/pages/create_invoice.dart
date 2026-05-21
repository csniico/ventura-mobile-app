import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:ventura/core/presentation/widgets/ventura_app_bar/ventura_app_bar.dart';
import 'package:ventura/core/services/toast_service.dart';
import 'package:ventura/core/services/user_service.dart';
import 'package:ventura/features/sales/domain/entities/customer_entity.dart';
import 'package:ventura/features/sales/domain/entities/invoice_type.dart';
import 'package:ventura/features/sales/domain/entities/order_entity.dart';
import 'package:ventura/features/sales/presentation/bloc/customer_bloc.dart';
import 'package:ventura/features/sales/presentation/bloc/invoice_bloc.dart';
import 'package:ventura/features/sales/presentation/bloc/order_bloc.dart';
import 'package:ventura/features/sales/presentation/widgets/date_picker_component.dart';
import 'package:ventura/init_dependencies.dart';

class CreateInvoice extends StatefulWidget {
  const CreateInvoice({
    super.key,
    this.preselectedCustomer,
    this.preselectedOrders,
  });

  final Customer? preselectedCustomer;
  final List<Order>? preselectedOrders;

  @override
  State<CreateInvoice> createState() => _CreateInvoiceState();
}

class _CreateInvoiceState extends State<CreateInvoice> {
  final _notesController = TextEditingController();
  Customer? _selectedCustomer;
  final List<String> _selectedOrderIds = [];
  DateTime? _dueDate;
  InvoiceType _invoiceType = InvoiceType.standard;
  late String _businessId;

  bool get _isPreselected =>
      widget.preselectedCustomer != null && widget.preselectedOrders != null;

  @override
  void initState() {
    super.initState();
    _businessId = '';
    _selectedCustomer = widget.preselectedCustomer;
    if (widget.preselectedOrders != null) {
      _selectedOrderIds.addAll(widget.preselectedOrders!.map((o) => o.id));
    }
    _loadBusinessId();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadBusinessId() async {
    final user = await UserService().getUser();
    if (user != null) setState(() => _businessId = user.businessId);
  }

  void _toggleOrderSelection(String orderId) {
    setState(() {
      if (_selectedOrderIds.contains(orderId)) {
        _selectedOrderIds.remove(orderId);
      } else {
        _selectedOrderIds.add(orderId);
      }
    });
  }

  double _calculateTotal(List<Order> orders) =>
      orders.fold(0.0, (sum, o) => sum + o.totalAmount);

  Future<void> _selectDueDate(BuildContext context) async {
    final picked = await DatePickerComponent.showDatePickerBottomSheet(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDay: DateTime.now(),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      title: 'Select due date',
      description: 'Set when this invoice should be paid.',
    );
    if (picked != null && picked != _dueDate) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _showCustomerPicker(
    BuildContext context,
    List<Customer> customers,
  ) async {
    final orderBloc = context.read<OrderBloc>();
    final selected = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _CustomerPickerSheet(customers: customers, selected: _selectedCustomer),
    );
    if (selected != null && selected.id != _selectedCustomer?.id) {
      setState(() {
        _selectedCustomer = selected;
        _selectedOrderIds.clear();
      });
      if (!mounted) return;
      orderBloc.add(
        OrderGetCustomerOrdersEvent(
          customerId: selected.id,
          businessId: _businessId,
        ),
      );
    }
  }

  void _submitForm(BuildContext context) {
    if (_selectedCustomer == null) {
      ToastService.showError('Please select a customer');
      return;
    }
    if (_selectedOrderIds.isEmpty) {
      ToastService.showError('Please select at least one order');
      return;
    }
    context.read<InvoiceBloc>().add(
      InvoiceCreateEvent(
        businessId: _businessId,
        customerId: _selectedCustomer!.id,
        orderIds: _selectedOrderIds,
        dueDate: _dueDate,
        invoiceType: _invoiceType.toJson(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<InvoiceBloc>(create: (_) => serviceLocator<InvoiceBloc>()),
        BlocProvider<CustomerBloc>(
          create: (_) => serviceLocator<CustomerBloc>(),
        ),
        BlocProvider<OrderBloc>(create: (_) => serviceLocator<OrderBloc>()),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: VenturaAppBar(title: 'Create Invoice'),
        body: BlocConsumer<InvoiceBloc, InvoiceState>(
          listener: (context, state) {
            if (state is InvoiceCreateSuccessState) {
              ToastService.showSuccess('Invoice created successfully');
              Navigator.pop(context);
            } else if (state is InvoiceErrorState) {
              ToastService.showError(state.message);
            }
          },
          builder: (context, invoiceState) {
            final isLoading = invoiceState is InvoiceLoadingState;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                _buildTypeCard(context, isLoading),
                const SizedBox(height: 12),
                _buildCustomerCard(context, isLoading),
                const SizedBox(height: 12),
                _buildOrdersCard(context, isLoading),
                const SizedBox(height: 12),
                _buildDetailsCard(context, isLoading),
                const SizedBox(height: 24),
                _buildCreateButton(context, isLoading),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Invoice Type ────────────────────────────────────────────────────────────

  Widget _buildTypeCard(BuildContext context, bool isLoading) {
    final theme = Theme.of(context);
    const types = InvoiceType.values;
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: types.map((type) {
                final selected = _invoiceType == type;
                final isLast = type == types.last;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: isLast ? 0 : 8),
                    child: GestureDetector(
                      onTap: isLoading
                          ? null
                          : () => setState(() => _invoiceType = type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withAlpha(102),
                          ),
                        ),
                        child: Text(
                          type.displayName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface.withAlpha(179),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Customer ────────────────────────────────────────────────────────────────

  Widget _buildCustomerCard(BuildContext context, bool isLoading) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            if (_isPreselected)
              _buildCustomerTile(context, widget.preselectedCustomer!, locked: true)
            else
              BlocBuilder<CustomerBloc, CustomerState>(
                builder: (context, state) {
                  if (state is CustomerListLoadedState) {
                    return _buildCustomerSelector(
                      context,
                      state.customers,
                      isLoading,
                    );
                  }
                  if (state is! CustomerLoadingState) {
                    context.read<CustomerBloc>().add(
                      CustomerGetEvent(businessId: _businessId),
                    );
                  }
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelector(
    BuildContext context,
    List<Customer> customers,
    bool isLoading,
  ) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: isLoading ? null : () => _showCustomerPicker(context, customers),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: _selectedCustomer != null
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Expanded(
              child: _selectedCustomer != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedCustomer!.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_selectedCustomer!.email != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            _selectedCustomer!.email!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(153),
                            ),
                          ),
                        ],
                      ],
                    )
                  : Text(
                      'Select a customer',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha(102),
                      ),
                    ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: theme.colorScheme.onSurface.withAlpha(153),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerTile(
    BuildContext context,
    Customer customer, {
    bool locked = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.primary.withAlpha(26),
          child: Text(
            customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                customer.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (customer.email != null)
                Text(
                  customer.email!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(153),
                  ),
                ),
            ],
          ),
        ),
        if (locked)
          Icon(
            Icons.lock_outline,
            size: 16,
            color: theme.colorScheme.onSurface.withAlpha(102),
          ),
      ],
    );
  }

  // ── Orders ──────────────────────────────────────────────────────────────────

  Widget _buildOrdersCard(BuildContext context, bool isLoading) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Orders',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            if (_isPreselected)
              _buildOrdersSummary(context, widget.preselectedOrders!)
            else if (_selectedCustomer == null)
              _buildOrdersPlaceholder(context, 'Select a customer first')
            else
              BlocBuilder<OrderBloc, OrderState>(
                builder: (context, state) {
                  if (state is OrderLoadingState) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (state is OrderListLoadedState) {
                    final available = state.orders
                        .where(
                          (o) =>
                              o.invoiceId == null &&
                              o.status.name != 'cancelled',
                        )
                        .toList();
                    if (available.isEmpty) {
                      return _buildOrdersPlaceholder(
                        context,
                        'No uninvoiced orders for this customer',
                      );
                    }
                    return _buildOrderCheckList(
                      context,
                      available,
                      isLoading,
                    );
                  }
                  return _buildOrdersPlaceholder(
                    context,
                    'Select a customer first',
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersPlaceholder(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          HugeIcon(
            icon: HugeIcons.strokeRoundedShoppingCart01,
            color: theme.colorScheme.onSurface.withAlpha(77),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(102),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCheckList(
    BuildContext context,
    List<Order> orders,
    bool isLoading,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: List.generate(orders.length, (index) {
        final order = orders[index];
        final isSelected = _selectedOrderIds.contains(order.id);
        final isLast = index == orders.length - 1;
        return Column(
          children: [
            InkWell(
              onTap: isLoading ? null : () => _toggleOrderSelection(order.id),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                          width: 1.5,
                        ),
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check,
                              size: 14,
                              color: theme.colorScheme.onPrimary,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order #${order.orderNumber}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'GHS ${order.totalAmount.toStringAsFixed(2)}  ·  ${order.status.name}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withAlpha(153),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isLast)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 2),
                child: Divider(height: 1),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildOrdersSummary(BuildContext context, List<Order> orders) {
    final theme = Theme.of(context);
    final total = _calculateTotal(orders);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...orders.map((o) {
          final isLast = o == orders.last;
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order #${o.orderNumber}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'GHS ${o.totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              if (!isLast)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1),
                )
              else
                const SizedBox(height: 12),
            ],
          );
        }),
        const Divider(height: 1),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'GHS ${total.toStringAsFixed(2)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Details (Due Date + Notes) ───────────────────────────────────────────────

  Widget _buildDetailsCard(BuildContext context, bool isLoading) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Details',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withAlpha(153),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            // Due Date
            GestureDetector(
              onTap: isLoading ? null : () => _selectDueDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _dueDate != null
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: _dueDate != null
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withAlpha(153),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _dueDate != null
                            ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                            : 'Due date (optional)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: _dueDate != null
                              ? null
                              : theme.colorScheme.onSurface.withAlpha(102),
                        ),
                      ),
                    ),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: theme.colorScheme.onSurface.withAlpha(153),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Notes
            TextField(
              controller: _notesController,
              enabled: !isLoading,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Notes (optional)',
                hintStyle: TextStyle(
                  color: theme.colorScheme.onSurface.withAlpha(102),
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: theme.colorScheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: theme.colorScheme.outline),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Create Button ────────────────────────────────────────────────────────────

  Widget _buildCreateButton(BuildContext context, bool isLoading) {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton(
        onPressed: isLoading ? null : () => _submitForm(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Create ${_invoiceType.displayName}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

// ── Customer Picker Sheet ─────────────────────────────────────────────────────

class _CustomerPickerSheet extends StatefulWidget {
  final List<Customer> customers;
  final Customer? selected;

  const _CustomerPickerSheet({required this.customers, this.selected});

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  late List<Customer> _filtered;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filtered = widget.customers;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    setState(() {
      _filtered = query.isEmpty
          ? widget.customers
          : widget.customers
              .where(
                (c) =>
                    c.name.toLowerCase().contains(query.toLowerCase()) ||
                    (c.email?.toLowerCase().contains(query.toLowerCase()) ??
                        false),
              )
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollController) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withAlpha(51),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Customer',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    color: theme.colorScheme.onSurface.withAlpha(153),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search, size: 20),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Text(
                      'No customers found',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withAlpha(102),
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final c = _filtered[index];
                      final isSelected = c.id == widget.selected?.id;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              theme.colorScheme.primary.withAlpha(26),
                          child: Text(
                            c.name.isNotEmpty
                                ? c.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Text(
                          c.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: c.email != null
                            ? Text(
                                c.email!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withAlpha(153),
                                ),
                              )
                            : null,
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                color: theme.colorScheme.primary,
                                size: 20,
                              )
                            : null,
                        onTap: () => Navigator.pop(context, c),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
