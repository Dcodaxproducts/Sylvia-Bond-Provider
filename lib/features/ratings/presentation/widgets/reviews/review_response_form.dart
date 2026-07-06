import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/rating_stars.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_customer_avatar.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ReviewResponseForm extends StatefulWidget {
  final ReviewModel review;

  const ReviewResponseForm({required this.review, super.key});

  @override
  State<ReviewResponseForm> createState() => _ReviewResponseFormState();
}

class _ReviewResponseFormState extends State<ReviewResponseForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _responseController = TextEditingController();

  @override
  void dispose() {
    _responseController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      await RatingsController.find.saveReply(widget.review.id, _responseController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('customer_review'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
          SizedBox(height: 12.sp),
          Container(
            padding: AppPadding.p16,
            decoration: BoxDecoration(
              color: context.theme.cardColor,
              borderRadius: AppRadius.r16,
              border: Border.all(color: context.theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    ReviewCustomerAvatar(initials: widget.review.avatarInitials, radius: 20),
                    SizedBox(width: 12.sp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.review.customerNameKey.tr,
                            style: context.font14.copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 3.sp),
                          Text(
                            widget.review.dateKey.tr,
                            style: context.font12.copyWith(
                              color: context.theme.hintColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    RatingStars(rating: widget.review.rating, size: 14),
                  ],
                ),
                SizedBox(height: 14.sp),
                Text(
                  widget.review.bodyKey.tr,
                  style: context.font12.copyWith(
                    color: context.theme.hintColor,
                    fontWeight: FontWeight.w400,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.sp),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('your_response'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 3.sp),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  'public_visibility_enabled'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.sp),
          CustomTextField(
            controller: _responseController,
            hintText: 'review_response_hint'.tr,
            maxLines: 6,
            validator: _required,
          ),
          SizedBox(height: 16.sp),
          Container(
            padding: AppPadding.p16,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: AppRadius.r16,
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Iconsax.info_circle, color: const Color(0xFF2563EB), size: 20.sp),
                SizedBox(width: 10.sp),
                Expanded(
                  child: Text(
                    'review_response_visibility_note'.tr,
                    style: context.font12.copyWith(
                      color: const Color(0xFF2563EB),
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.sp),
          GetBuilder<RatingsController>(
            autoRemove: false,
            builder: (RatingsController controller) => SizedBox(
              width: double.infinity,
              height: 54.sp,
              child: PrimaryButton(
                text: 'send_reply',
                isLoading: controller.isSavingResponse,
                onPressed: _submit,
              ),
            ),
          ),
          Center(
            child: TextButton(onPressed: AppNav.back, child: Text('cancel'.tr)),
          ),
        ],
      ),
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'field_required'.tr;
    }
    return null;
  }
}
