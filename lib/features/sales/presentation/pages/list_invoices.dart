import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:ventura/core/presentation/themes/app_theme_tokens.dart';
import 'package:ventura/features/sales/domain/entities/invoice_status.dart';
import 'package:ventura/features/sales/presentation/bloc/invoice_bloc.dart';
import 'package:ventura/features/sales/presentation/pages/view_invoice.dart';

class ListInvoices extends StatefulWidget {
  const ListInvoices({super.key});

  @override
  State<ListInvoices> createState() => _ListInvoicesState();
}

class _ListInvoicesState extends State<ListInvoices> {
  final TextEditingController _searchController = TextEditingController();
  Set<InvoiceStatus> _selectedStatuses = {};
  double _minAmount = 0;
  double _maxAmount = 100000;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(InvoiceStatus status, AppColorTokens colors, Color errorColor) {
    switch (status) {
      case InvoiceStatus.paid:         return colors.success;
      case InvoiceStatus.partiallyPaid: return colors.warning;
      case InvoiceStatus.sent:         return colors.info;
      case InvoiceStatus.overdue:      return errorColor;
      case InvoiceStatus.cancelled:    return colors.iconMuted;
      case InvoiceStatus.draft:        return colors.iconMuted;
    }
  }

  String _timeAgo(DateTime? date) {
    if (date == null) return 'Unknown date';
    final diff = DateTime.now().difference(date);
    if (diff.inDays >= 365) return '${(diff.inDays / 365).floor()} year${(diff.inDays / 365).floor() == 1 ? '' : 's'} ago';
    if (diff.inDays >= 30)  return '${(diff.inDays / 30).floor()} month${(diff.inDays / 30).floor() == 1 ? '' : 's'} ago';
    if (diff.inDays >= 7)   return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() == 1 ? '' : 's'} ago';
    if (diff.inDays >= 1)   return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    if (diff.inHours >= 1)  return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
    return 'Just now';
  }

  String _statusLabel(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.draft:
        return 'Draft';
      case InvoiceStatus.sent:
        return 'Sent';
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.partiallyPaid:
        return 'Partially Paid';
      case InvoiceStatus.overdue:
        return 'Overdue';
      case InvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  void _showFilterDialog() {
    var tempStatuses = Set<InvoiceStatus>.from(_selectedStatuses);
    final minController = TextEditingController(
      text: _minAmount.toStringAsFixed(0),
    );
    final maxController = TextEditingController(
      text: _maxAmount.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Filter Invoices',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Status',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: InvoiceStatus.values.map((status) {
                  final selected = tempStatuses.contains(status);
                  final color = _statusColor(status, context.appColors, Theme.of(context).colorScheme.error);
                  return FilterChip(
                    label: Text(_statusLabel(status)),
                    selected: selected,
                    selectedColor: color.withValues(alpha: 0.2),
                    checkmarkColor: color,
                    onSelected: (value) {
                      setDialogState(() {
                        if (value) {
                          tempStatuses.add(status);
                        } else {
                          tempStatuses.remove(status);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text(
                'Min Amount',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: minController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: 'GHS ',
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Max Amount',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: maxController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  prefixText: 'GHS ',
                  hintText: '100000',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedStatuses = {};
                  _minAmount = 0;
                  _maxAmount = 100000;
                });
                Navigator.pop(context);
              },
              child: const Text('Reset'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  _selectedStatuses = tempStatuses;
                  _minAmount = double.tryParse(minController.text) ?? 0;
                  _maxAmount = double.tryParse(maxController.text) ?? 100000;
                });
                Navigator.pop(context);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search invoices...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 8),
                AspectRatio(
                  aspectRatio: 1,
                  child: IconButton(
                    icon: const Icon(Icons.filter_list),
                    onPressed: _showFilterDialog,
                    tooltip: 'Filter',
                    style: IconButton.styleFrom(
                      backgroundColor:
                          Theme.of(context).inputDecorationTheme.fillColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: Theme.of(context)
                                .inputDecorationTheme
                                .enabledBorder
                                ?.borderSide ??
                            const BorderSide(color: Color(0xFFD4D4D4)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<InvoiceBloc, InvoiceState>(
            builder: (context, state) {
              if (state is InvoiceLoadingState) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200),
                    Center(child: CircularProgressIndicator()),
                  ],
                );
              } else if (state is InvoiceListLoadedState) {
                final query = _searchController.text.toLowerCase();
                final invoices = state.invoices.where((invoice) {
                  final matchesSearch = query.isEmpty ||
                      invoice.invoiceNumber.toLowerCase().contains(query) ||
                      (invoice.customer?.name.toLowerCase().contains(query) ??
                          false) ||
                      invoice.totalAmount
                          .toStringAsFixed(2)
                          .contains(query) ||
                      (invoice.issueDate != null &&
                          DateFormat('dd/MM/yyyy')
                              .format(invoice.issueDate!)
                              .contains(query));

                  final matchesStatus = _selectedStatuses.isEmpty ||
                      _selectedStatuses.contains(invoice.status);

                  final matchesAmount = invoice.totalAmount >= _minAmount &&
                      invoice.totalAmount <= _maxAmount;

                  return matchesSearch && matchesStatus && matchesAmount;
                }).toList();

                if (invoices.isEmpty) {
                  final hasFilters = query.isNotEmpty ||
                      _selectedStatuses.isNotEmpty ||
                      _minAmount > 0 ||
                      _maxAmount < 100000;
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 100),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedFile01,
                              color: Theme.of(context).disabledColor,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No invoices found',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              hasFilters
                                  ? 'Try adjusting your search or filters'
                                  : 'Create your first invoice to get started',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: invoices.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    final colors = context.appColors;
                    final statusColor = _statusColor(invoice.status, colors, Theme.of(context).colorScheme.error);
                    return Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceBase,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: colors.subtleBorder),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => ViewInvoice(invoice: invoice)),
                        ),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Row 1: amount + status
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'GHC ${invoice.totalAmount.toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withAlpha(30),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _statusLabel(invoice.status),
                                      style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // Row 2: customer
                              Text(
                                invoice.customer?.name ?? 'Unknown customer',
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              // Row 3: relative date
                              Text(
                                _timeAgo(invoice.issueDate),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.iconMuted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              } else if (state is InvoiceErrorState) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 100),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedFile01,
                            color: Theme.of(context).colorScheme.error,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading invoices',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              state.message,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Pull to refresh',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).disabledColor,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(child: CircularProgressIndicator()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
