import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../application/voice_room_controller.dart';

class PhoneAudioShareDialog extends ConsumerStatefulWidget {
  const PhoneAudioShareDialog({super.key});

  @override
  ConsumerState<PhoneAudioShareDialog> createState() => _PhoneAudioShareDialogState();
}

class _PhoneAudioShareDialogState extends ConsumerState<PhoneAudioShareDialog> {
  double _volume = 100.0;
  bool _isSharing = false;

  /// يمنع تكرار رسالة فشل تغيير المستوى أثناء السحب.
  ///
  /// **ولماذا؟** لأن `onChanged` يقع عشرات المرات في السحب الواحد، وكل تنبيه
  /// يقطع ما يقرؤه قارئ الشاشة. فالتنبيه المتكرّر يصير هو نفسه عطلاً.
  bool _volumeWarningShown = false;

  @override
  void initState() {
    super.initState();
    // **الحالة تُقرأ من الخدمة ولا تُفترض.** كانت تُفترض `false` دائماً، فمن
    // أعاد فتح الحوار والمشاركة قائمة يرى «بدء مشاركة الهاتف» ويضغطه، فيبدأ
    // التقاطاً ثانياً فوق التقاط قائم. والقيمة المقروءة هي نفسها التي ستُطبَّق.
    final voice = ref.read(voiceRoomControllerProvider.notifier);
    _isSharing = voice.isPhoneAudioSharing;
    _volume = voice.phoneAudioVolume.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final voiceController = ref.watch(voiceRoomControllerProvider.notifier);

    // **ورفض الإذن قد يصل بعد إعلان النجاح.** أندرويد يفتح نافذة موافقة
    // نظامية ويعود `startScreenCapture` **فوراً** قبل أن يجيب المستخدم، فيُعلن
    // الحوار «تم تفعيل مشاركة الصوت» ويُغلق. فإن رفض بعدها وصل النداء هنا،
    // فنُصحّح ما أُعلن بدل أن يبقى كذباً معلَّقاً يظنّ المستخدم سببه أذنه.
    ref.listen(voiceRoomControllerProvider, (previous, next) {
      if (!next.isPhoneAudioPermissionDenied) return;
      if (previous?.isPhoneAudioPermissionDenied ?? false) return;
      if (!mounted) return;
      // لا شيء أُعلن ⇒ لا شيء يُصحَّح؛ فرسالة الفشل تُعرض في مسار الفشل نفسه.
      if (!_isSharing) return;
      setState(() {
        _isSharing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text('لم يُمنح إذن التقاط الشاشة، فلا يمكن مشاركة صوت الهاتف.'),
          ),
        ),
      );
    });

    return Semantics(
      namesRoute: true,
      explicitChildNodes: true,
      focused: true,
      child: AlertDialog(
        title: Text(strings.text('مشاركة صوت الهاتف')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.text('هل تريد مشاركة صوت الهاتف الداخلي في الغرفة؟')),
            const SizedBox(height: 16),
            // **المستوى يُعرض ويُنطق.** كان هنا `Text(': %')` — نصّ بلا معنى
            // يقرؤه قارئ الشاشة «نقطتان بالمئة» — والقيمة **لا تُعرض أبداً**.
            // والمفتاح `'مستوى صوت الهاتف'` كان مترجماً في اللغات الثلاث
            // و**لا يُستعمل في أي مكان**. وهذا الحوار كان الوحيد في المشروع
            // الذي يخالف قاعدة الوصولية، والمفتاح المترجم كان الدليل.
            Text(strings.text('مستوى صوت الهاتف: {value}%', {'value': _volume.round()})),
            Slider(
              value: _volume,
              min: 0,
              max: 100,
              divisions: 100,
              // `label` يظهر فقاعة فوق الشريط، و`semanticFormatterCallback`
              // هو الذي يجعل قارئ الشاشة ينطق «٤٠ بالمئة» بدل رقم مجرّد.
              label: '${_volume.round()}%',
              semanticFormatterCallback: (val) => '${val.round()}%',
              onChanged: (val) {
                setState(() {
                  _volume = val;
                });
                if (_isSharing) {
                  // النتيجة تُفحص: شريط لا يغيّر شيئاً أسوأ من شريط غائب.
                  unawaited(() async {
                    final applied = await voiceController
                        .updatePhoneAudioVolume(val.toInt());
                    if (!mounted || !context.mounted) return;
                    if (applied || _volumeWarningShown) return;
                    _volumeWarningShown = true;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          strings.text('تعذّر تغيير مستوى صوت الهاتف.'),
                        ),
                      ),
                    );
                  }());
                }
              },
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(strings.text('إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_isSharing) {
                // **ونتيجة الإيقاف تُفحص أيضاً، وهي أخطر من نتيجة البدء.**
                // فمن أوقف المشاركة ينتظر أن يعود صوت هاتفه خاصاً؛ ولو أعلنّا
                // «تم إيقاف مشاركة الصوت» ولم يقع، بقي صوته في الغرفة وهو
                // يظنّ أنه حجبه — وهذا كشف لا مجرد عطل.
                final stopped = await voiceController.togglePhoneAudioSharing(
                  false,
                );
                if (!context.mounted) return;
                if (!stopped) {
                  // تبقى الحالة «مشاركة» كي يعيد المحاولة، ولا يُغلق الحوار.
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(strings.text('تعذّر إيقاف مشاركة الصوت.')),
                    ),
                  );
                  return;
                }
                setState(() {
                  _isSharing = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.text('تم إيقاف مشاركة الصوت'))),
                );
                Navigator.of(context).pop();
              } else {
                // **والنتيجة تُفحص، ولا يُعلن نجاح لم يقع.** كان الحوار يعرض
                // «تم تفعيل مشاركة الصوت» دائماً لأن `togglePhoneAudioSharing`
                // كانت تُبتلع أخطاءها. فإذا رفض المستخدم إذن تسجيل الشاشة —
                // أو احتاج أندرويد ١٤ خدمة `mediaProjection` غير المعلَنة —
                // يقول له التطبيق «تم» وهو لا يسمع شيئاً.
                final started = await voiceController.togglePhoneAudioSharing(
                  true,
                  volume: _volume.toInt(),
                );
                if (!context.mounted) return;
                if (!started) {
                  // والحوار يبقى مفتوحاً كي يستطيع إعادة المحاولة. والسبب
                  // يُفرَّق: «رُفض الإذن» يحتاج فعلًا من المستخدم، و«تعذّر»
                  // يحتاج محاولة أخرى — وكلاهما مختلف عن الصمت.
                  final denied = voiceController.isPhoneAudioPermissionDenied;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        denied
                            ? strings.text(
                                'لم يُمنح إذن التقاط الشاشة، فلا يمكن مشاركة صوت الهاتف.',
                              )
                            : strings.text('تعذّر بدء مشاركة الصوت.'),
                      ),
                    ),
                  );
                  return;
                }
                setState(() {
                  _isSharing = true;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(strings.text('تم تفعيل مشاركة الصوت'))),
                );
                // ── **ولا يُغلق الحوار بعد البدء** ────────────────────────
                //
                // كان هنا `Navigator.of(context).pop()`. وأثره أن شريط مستوى
                // صوت الهاتف — وهو الشيء الوحيد الذي يضبط ما يسمعه الآخرون —
                // يصير غير قابل للوصول: يُفتح الحوار، يبدأ البثّ، يُغلق، ولا
                // طريق لضبط المستوى أو لإيقاف المشاركة من داخله. والضغط على
                // عنصر «إجراءات الغرفة» بعدها كان يُوقف المشاركة فوراً بدل
                // أن يفتح شيئاً. فالميزة كانت تعمل مرة واحدة بلا تحكّم.
                //
                // والإبقاء مفتوحاً هو المقصود: زرّه صار «إيقاف المشاركة»
                // والشريط صار حيّاً (`_isSharing` صحيح)، فيُضبط المستوى
                // ويُوقف البثّ من الموضع نفسه.
              }
            },
            child: Text(
              _isSharing
                  ? strings.text('إيقاف المشاركة')
                  : strings.text('بدء مشاركة الهاتف'),
            ),
          ),
        ],
      ),
    );
  }
}
