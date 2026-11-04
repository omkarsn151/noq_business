import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import 'package:noq_business/core/common/app_search_field.dart';
import 'package:noq_business/core/utils/app_colors.dart';
import 'package:noq_business/features/address/bloc/address_search_cubit.dart';
import 'package:noq_business/features/address/bloc/address_search_state.dart';
import 'package:noq_business/features/address/data/address_details_model.dart';
import 'package:noq_business/features/address/data/address_suggestion_model.dart';
import 'package:noq_business/features/address/repository/address_repository.dart';
import 'package:noq_business/features/categories/presentation/widgets/picker_sheet_parts.dart';

class AddressSearchSheet {
  AddressSearchSheet._();

  /// Returns the picked address, or null if the user closed the sheet or
  /// chose to type the address by hand.
  static Future<AddressDetailsModel?> show(BuildContext context) {
    return showModalBottomSheet<AddressDetailsModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5.13.w)),
      ),
      // A fresh cubit per sheet == a fresh session token per search.
      builder: (_) => BlocProvider(
        create: (_) => AddressSearchCubit(AddressRepository()),
        child: const _AddressSearchSheetBody(),
      ),
    );
  }
}

class _AddressSearchSheetBody extends StatefulWidget {
  const _AddressSearchSheetBody();

  @override
  State<_AddressSearchSheetBody> createState() =>
      _AddressSearchSheetBodyState();
}

class _AddressSearchSheetBodyState extends State<_AddressSearchSheetBody> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    // Rebuild so the clear button tracks the text.
    setState(() {});
    context.read<AddressSearchCubit>().queryChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return BlocListener<AddressSearchCubit, AddressSearchState>(
      listener: (context, state) {
        if (state is AddressDetailsLoaded) {
          Navigator.pop(context, state.details);
        }
      },
      child: SizedBox(
        height: 90.sh,
        child: Padding(
          padding: EdgeInsets.fromLTRB(4.w, 1.5.h, 4.w, 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PickerSheetHeader(
                title: 'Search Location',
                subtitle: 'Find your shop address to fill in the form',
              ),
              SizedBox(height: 1.8.h),
              AppSearchField(
                controller: _searchController,
                hintText: 'Search shop address',
                autofocus: true,
                onChanged: _onQueryChanged,
                onClear: () {
                  _searchController.clear();
                  _onQueryChanged('');
                },
              ),
              Expanded(
                child: BlocBuilder<AddressSearchCubit, AddressSearchState>(
                  builder: (context, state) =>
                      _buildContent(context, state, keyboardInset),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AddressSearchState state,
    double keyboardInset,
  ) {
    if (state is AddressSearchLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is AddressSearchUnavailable) {
      return PickerSheetMessage(
        icon: Icons.location_off_outlined,
        iconColor: AppColors.error,
        title: 'Address search is unavailable',
        message: state.message,
        actionLabel: 'Type address manually',
        onAction: () => Navigator.pop(context),
      );
    }

    if (state is AddressNotFound) {
      return const PickerSheetMessage(
        icon: Icons.location_searching_rounded,
        title: 'That address has expired',
        message: 'Please search for your address again.',
      );
    }

    if (state is AddressSearchFailure) {
      return PickerSheetMessage(
        icon: Icons.wifi_off_rounded,
        iconColor: AppColors.error,
        title: 'Could not search addresses',
        message: state.message,
        actionLabel: 'Retry',
        onAction: () => context.read<AddressSearchCubit>().retry(),
      );
    }

    final List<AddressSuggestionModel> suggestions;
    String? loadingPlaceId;
    if (state is AddressSuggestionsLoaded) {
      suggestions = state.suggestions;
    } else if (state is AddressDetailsLoading) {
      suggestions = state.suggestions;
      loadingPlaceId = state.selectedPlaceId;
    } else {
      return const PickerSheetMessage(
        icon: Icons.search_rounded,
        title: 'Search for your shop',
        message: 'Type at least 3 characters of your address.',
      );
    }

    if (suggestions.isEmpty) {
      return PickerSheetMessage(
        icon: Icons.search_off_rounded,
        title: 'No matches found',
        message: 'Keep typing, or close this and enter the address manually.',
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(0, 1.6.h, 0, 1.6.h + keyboardInset),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: suggestions.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, color: AppColors.borderLight),
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return _SuggestionTile(
          suggestion: suggestion,
          isLoading: suggestion.placeId == loadingPlaceId,
          onTap: loadingPlaceId == null
              ? () => context.read<AddressSearchCubit>().suggestionSelected(
                  suggestion,
                )
              : null,
        );
      },
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final AddressSuggestionModel suggestion;
  final bool isLoading;
  final VoidCallback? onTap;

  const _SuggestionTile({
    required this.suggestion,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 1.4.h),
        child: Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
              size: 20.sp,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.mainText,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (suggestion.secondaryText.isNotEmpty) ...[
                    SizedBox(height: 0.3.h),
                    Text(
                      suggestion.secondaryText,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isLoading) ...[
              SizedBox(width: 3.w),
              SizedBox(
                width: 18.sp,
                height: 18.sp,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
